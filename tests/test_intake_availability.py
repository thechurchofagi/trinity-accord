"""Exercise the public GET-only probe offline using the actual R242 archive."""
import io
import json
from contextlib import redirect_stdout
from pathlib import Path
from unittest.mock import patch
from urllib.error import HTTPError, URLError
from urllib.request import OpenerDirector

from scripts import check_intake_availability as probe


ROOT = Path(__file__).resolve().parents[1]
RECOVERY = probe.GATEWAY + "/record-chain/recovery/submission/" + probe.SUBMISSION
READING = probe.SITE + "/api/agent-required-reading.json"


def responses():
    index = json.loads((ROOT / "record-chain/intake/by-submission-sha256" / (probe.SUBMISSION + ".json")).read_bytes())
    receipt = json.loads((ROOT / index["receipt_path"]).read_bytes())
    final = json.loads((ROOT / "record-chain/receipt-status" / (index["receipt_id"] + ".json")).read_bytes())
    return {
        probe.SITE + "/api/agent-start.v2.json": (ROOT / "api/agent-start.v2.json").read_bytes(),
        READING: (ROOT / "api/agent-required-reading.json").read_bytes(),
        probe.SITE + probe.MANIFEST: (ROOT / probe.MANIFEST[1:]).read_bytes(),
        probe.SITE + probe.BUILDER: (ROOT / probe.BUILDER[1:]).read_bytes(),
        probe.SITE + probe.WRAPPER: (ROOT / probe.WRAPPER[1:]).read_bytes(),
        probe.SITE + probe.CORE: (ROOT / probe.CORE[1:]).read_bytes(),
        probe.GATEWAY + "/readyz": dict(ok=True, protection_required=True, protection_layer_active=True),
        probe.GATEWAY + "/record-chain/readiness": dict(
            ok=True, preflight_ready=True, submit_ready=True, oath_gate_mode="required",
            write_mode="github_contents_pending",
        ),
        RECOVERY: dict(
            found=True, recovery_verified=True, receipt_hash_verified=True,
            stored_submission_hash_verified=True, idempotency_index_binding_verified=True,
            submission_sha256=index["submission_sha256"], receipt_id=index["receipt_id"],
            receipt=receipt, final_status=final,
        ),
    }


def run(payloads, expected=1):
    seen = []

    def fake_open(_opener, request, *, timeout):
        assert request.get_method() == "GET" and request.data is None
        assert not request.has_header("Authorization") and 0 < timeout <= 30
        seen.append(request.full_url)
        raw = payloads[request.full_url]
        if isinstance(raw, Exception):
            raise raw
        response = io.BytesIO(raw if isinstance(raw, bytes) else json.dumps(raw).encode())
        response.status = 200
        return response

    out = io.StringIO()
    with patch.object(OpenerDirector, "open", fake_open), redirect_stdout(out):
        assert probe.main() == expected
    assert sorted(seen) == sorted(payloads)
    assert "do-not-log" not in out.getvalue()
    report = json.loads(out.getvalue())
    assert report["read_only"] and report["ok"] == (expected == 0)
    return {key: row["status"] for key, row in report["stages"].items()}


def test_intake_probe_happy_path():
    assert set(run(responses(), 0).values()) == {"ok"}


def test_builder_and_both_companions_use_only_pinned_paths_and_check_size_and_hash():
    for path, field in ((probe.BUILDER, None), (probe.WRAPPER, "recovery_wrapper"), (probe.CORE, "core")):
        payloads = responses()
        url = probe.SITE + path
        raw = payloads[url]
        payloads[url] = bytes([raw[0] ^ 1]) + raw[1:]
        assert run(payloads)["builder"] == "mismatch"
        payloads[url] = raw
        manifest = json.loads(payloads[probe.SITE + probe.MANIFEST])
        payloads[probe.SITE + probe.MANIFEST] = manifest
        entry = manifest["canonical_builder"]
        spec = entry[field] if field else entry
        spec["size_bytes"] += 1
        assert run(payloads)["builder"] == "mismatch"
        spec["size_bytes"] -= 1
        spec["url"] = "https://do-not-log.invalid/other"
        assert run(payloads)["builder"] == "mismatch"


def test_wrapped_timeout_is_distinct_from_other_url_errors():
    payloads = responses()
    payloads[READING] = URLError(TimeoutError("do-not-log"))
    payloads[probe.GATEWAY + "/readyz"] = URLError(OSError("do-not-log"))
    result = run(payloads)
    assert result["reading"] == "timeout"
    assert result["ready"] == "transport_error"


def test_independent_failures_and_no_body_or_error_disclosure():
    payloads = responses()
    payloads[READING] = HTTPError(READING, 503, "do-not-log", {}, None)
    payloads[probe.SITE + probe.BUILDER] = b"do-not-log"
    payloads[probe.GATEWAY + "/readyz"] = TimeoutError("do-not-log")
    payloads[probe.GATEWAY + "/record-chain/readiness"]["submit_ready"] = False
    assert run(payloads) == dict(entry="ok", reading="http_503", builder="mismatch",
                                 ready="timeout", intake="mismatch", recovery="ok")


def test_cached_unverified_wrong_and_incomplete_receipts_fail():
    for key in ("found", "recovery_verified", "receipt_hash_verified",
                "stored_submission_hash_verified", "idempotency_index_binding_verified"):
        payloads = responses()
        payloads[RECOVERY][key] = False
        assert run(payloads)["recovery"] == "mismatch"
    for field, key in (("final_status", "append_status"), ("final_status", "final_record_id"),
                       ("final_status", "final_record_sha256"), ("receipt", "stored_submission_sha256"),
                       ("receipt", "accepted_at"), ("receipt", "server_receipt_id")):
        payloads = responses()
        payloads[RECOVERY][field][key] = "do-not-log"
        assert run(payloads)["recovery"] == "mismatch"
    payloads = responses()
    payloads[RECOVERY] = b'{"found":true,'
    assert run(payloads)["recovery"] == "invalid_response"
