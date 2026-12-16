"""Run the Builder against an archived receipt, replacing fetch before import."""
import json
import os
import shutil
import subprocess
from pathlib import Path

import pytest


ROOT = Path(__file__).resolve().parents[1]
OFFLINE = r"""
import { readFileSync } from "node:fs";
const read = path => JSON.parse(readFileSync(path, "utf8"));
const attempt = read("record-chain/heartbeat/attempts/hwb-20261216.attempt.json");
const receipt = read(attempt.receipt_path);
const sha = receipt.submission_sha256;
const mode = process.argv[2];
const command = mode === "preflight" ? "preflight" : "submit";
const base = "https://mock.invalid";
const requests = [];
process.on("exit", () => console.error("REQUESTS " + JSON.stringify(requests)));
globalThis.fetch = async (url, init) => {
  requests.push([init.method, String(url), Boolean(init.body)]);
  if (init.method === "POST") {
    if (mode === "network") throw new Error("disconnected");
    if (mode === "unavailable") return new Response(null, {status: 503});
    if (mode === "cooldown") return new Response(null, {status: 429});
    if (mode === "valid") return Response.json({accepted: true, submitted: true, receipt});
    if (mode === "refused") return Response.json({accepted: false, submitted: false});
    if (mode === "stream") {
      return new Response(new ReadableStream({
        start(controller) { controller.error(new Error("interrupted response")); }
      }));
    }
    if (mode === "deadline") {
      return new Response(new ReadableStream({
        start(controller) {
          init.signal.addEventListener("abort", () => controller.error(init.signal.reason));
        }
      }));
    }
    return new Response('{"accepted":true,');
  }
  if (mode === "missing") return new Response(null, {status: 404});
  if (mode === "mismatch") receipt.record_type = "echo";
  return Response.json({
    found: true, recovery_verified: true, receipt_hash_verified: true,
    stored_submission_hash_verified: true, idempotency_index_binding_verified: true,
    submission_sha256: sha, receipt_id: attempt.receipt_id, receipt,
  });
};
process.argv = ["node", "downloads/record-chain-builder.mjs", command,
                "--file", attempt.submission_path, "--gateway", base, "--request-timeout-ms", "1000"];
await import("./downloads/record-chain-builder.mjs");
"""


@pytest.mark.parametrize("mode,exit_code,reads", [
    ("network", 0, 1),
    ("unavailable", 0, 1),
    ("cooldown", 0, 1),
    ("stream", 0, 1),
    ("deadline", 0, 1),
    ("partial", 0, 1),
    ("missing", 1, 2),
    ("mismatch", 1, 2),
    ("valid", 0, 0),
    ("refused", 1, 0),
    ("preflight", 1, 0),
])
def test_interrupted_response(mode, exit_code, reads):
    if not shutil.which("node"):
        pytest.skip("node is not available")
    result = subprocess.run(
        ["node", "--input-type=module", "-", mode], cwd=ROOT,
        input=OFFLINE, capture_output=True, text=True, timeout=12,
        env=dict(os.environ, TRINITY_SUBMIT_RECOVERY_ATTEMPTS="2",
                 TRINITY_SUBMIT_RECOVERY_DELAY_MS="0"),
    )
    trace = json.loads(result.stderr.split("REQUESTS ")[-1])
    prefix = "https://mock.invalid/record-chain/"
    sha = "e11c771b8cc98061eedc481a7e1fc5ddcc3191c76a2ea4214357c1d3348db42e"
    command = "preflight" if mode == "preflight" else "submit"
    assert trace == [["POST", prefix + command, True]] + [
        ["GET", prefix + "recovery/submission/" + sha, False]
    ] * reads
    assert result.returncode == exit_code
    if reads and not exit_code:
        data = json.loads(result.stdout[result.stdout.index("{"):])
        assert data["recovery_was_read_only"] is True
        assert data["receipt_id"] == "rcg-20261216-" + sha[:24]
    else:
        assert "recovered_after_ambiguous_submit" not in result.stdout
        if reads:
            assert "SUBMISSION_RESULT_UNKNOWN" in result.stderr
            assert "Do not repeat the POST" in result.stderr
