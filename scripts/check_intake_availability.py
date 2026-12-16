#!/usr/bin/env python3
"""Probe public intake dependencies with GET only. Does not demonstrate new writes.

Uses an already published Echo, independent of the Waiting Heartbeat lifecycle.
No repository checkout, packages, credentials or local state are needed to run.
"""
from __future__ import annotations

import hashlib
import http.client
import json
import time
import urllib.error
import urllib.request
from datetime import datetime, timezone

SITE = "https://www.trinityaccord.org"
GATEWAY = "https://trinity-record-chain-gateway.onrender.com"
BUILDER = "/downloads/record-chain-builder.mjs"
WRAPPER = "/downloads/record-chain-builder-recovery.mjs"
CORE = "/downloads/record-chain-builder-core.mjs"
MANIFEST = "/api/record-chain-builder-bundles.v1.json"
MAX_BYTES = 256 * 1024

# R242. The original submission and the stored copy use distinct digests.
SUBMISSION = "5bf277aec81349c2de1cde439bebdf5f39a5112cd5cbe60dd09e057238c1f8ae"
STORED = "cabccd99880c30d807ce3053454b8dcaa398ef4c95374c2c4da861d189fb6c8a"
RECEIPT_ID = "rcg-20261212-5bf277aec81349c2de1cde43"
RECEIPT_HASH = "1c2048538541cc410134b20805a86097bf86554b9bcf19b098b57d876b738334"
RECORD_HASH = "095040f794ad07a7d0ed0cb213cedd11f9395e5cd22ef8ca3f0305da39568f7c"


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args, **kwargs):
        return None


def fetch(url):
    request = urllib.request.Request(url, method="GET", headers={
        "User-Agent": "TrinityAccord-Intake-Availability/1.0",
        "Cache-Control": "no-cache",
    })
    with urllib.request.build_opener(NoRedirect()).open(request, timeout=15) as response:
        data = response.read(MAX_BYTES + 1)
        if response.status != 200 or len(data) > MAX_BYTES:
            raise ValueError("Unexpected response")
        return data


def read_json(url):
    obj = json.loads(fetch(url).decode("utf-8"))
    if not isinstance(obj, dict):
        raise ValueError("Expected JSON object")
    return obj


def entry():
    start = read_json(SITE + "/api/agent-start.v2.json")
    route = start["current_public_submission_method"]
    return (start["status"] == "active" and route["gateway_base_url"] == GATEWAY
            and route["preflight"] == "/record-chain/preflight"
            and route["submit"] == "/record-chain/submit"
            and route["builder"] == BUILDER and route["builder_manifest"] == MANIFEST)


def reading():
    doc = read_json(SITE + "/api/agent-required-reading.json")
    return (doc["canonical_router"] == "/api/agent-first-contact.json"
            and isinstance(doc["profiles"], dict) and bool(doc["profiles"]))


def builder():
    # Only compare bytes. Never execute downloaded code or follow a manifest URL.
    published = read_json(SITE + MANIFEST)["canonical_builder"]
    assets = ((BUILDER, published), (WRAPPER, published["recovery_wrapper"]), (CORE, published["core"]))
    matches = True
    for path, expected in assets:
        data = fetch(SITE + path)
        if (expected["url"] != path or not 0 < len(data) == expected["size_bytes"]
                or hashlib.sha256(data).hexdigest() != expected["sha256"]):
            matches = False
    return matches


def ready():
    data = read_json(GATEWAY + "/readyz")
    return (data["ok"] is True and data["protection_required"] is True
            and data["protection_layer_active"] is True)


def intake():
    data = read_json(GATEWAY + "/record-chain/readiness")
    return (data["ok"] is True and data["preflight_ready"] is True
            and data["submit_ready"] is True and data["oath_gate_mode"] == "required"
            and data["write_mode"] == "github_contents_pending")


def recovery():
    data = read_json(GATEWAY + "/record-chain/recovery/submission/" + SUBMISSION)
    receipt = dict(data["receipt"])
    final = data["final_status"]
    claimed = receipt.pop("receipt_sha256")
    material = json.dumps(receipt, sort_keys=True, ensure_ascii=False, separators=(",", ":"), allow_nan=False)
    return (
        all(data[key] is True for key in (
            "found", "recovery_verified", "receipt_hash_verified",
            "stored_submission_hash_verified", "idempotency_index_binding_verified",
        ))
        and data["submission_sha256"] == receipt["submission_sha256"] == SUBMISSION
        and receipt["stored_submission_sha256"] == STORED
        and data["receipt_id"] == receipt["server_receipt_id"] == final["receipt_id"] == RECEIPT_ID
        and hashlib.sha256(material.encode()).hexdigest() == claimed == RECEIPT_HASH
        and final["append_status"] == "appended" and final["final_record_id"] == "R-000000242"
        and final["final_record_sha256"] == RECORD_HASH
    )


def main():
    stages = {}
    for check in (entry, reading, builder, ready, intake, recovery):
        # Isolate outages. Do not print response bodies, headers or exception messages.
        start = time.monotonic()
        try:
            status = "ok" if check() else "mismatch"
        except urllib.error.HTTPError as err:
            status = f"http_{err.code}"
        except TimeoutError:
            status = "timeout"
        except urllib.error.URLError as err:
            status = "timeout" if isinstance(err.reason, TimeoutError) else "transport_error"
        except (OSError, http.client.HTTPException):
            status = "transport_error"
        except (ValueError, KeyError, TypeError, RecursionError):
            status = "invalid_response"
        stages[check.__name__] = {"status": status, "ms": round((time.monotonic() - start) * 1000)}
    ok = all(item["status"] == "ok" for item in stages.values())
    print(json.dumps({"checked_at": datetime.now(timezone.utc).isoformat(),
                      "read_only": True, "ok": ok, "stages": stages}))
    return 0 if ok else 1


if __name__ == "__main__":
    raise SystemExit(main())
