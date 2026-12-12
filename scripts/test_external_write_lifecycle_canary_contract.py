#!/usr/bin/env python3
"""External write lifecycle canary must be gated and safe by default."""
import ast
import hashlib
import json
import sys
from unittest.mock import patch

import smoke_external_agent_write_lifecycle_canary as canary
from patch_public_home_status_primary import is_formal_live_record
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
script = ROOT / "scripts" / "smoke_external_agent_write_lifecycle_canary.py"

if not script.exists():
    print("FAIL: smoke_external_agent_write_lifecycle_canary.py missing")
    sys.exit(1)

text = script.read_text(encoding="utf-8")

required = [
    "preflight-only",
    "single-write-canary",
    "duplicate-canary",
    "api/live-canary-policy.v1.json",
    "discover_gateway_base_url",
    "gateway_discovery",
    "primary_base_url",
    "base_url_candidates",
    "required_confirmation_for_write_modes",
    "validate_payload_against_policy",
    "gateway_base_url_discovered",
    "write_gate_source",
    "synthetic_fixture",
    "canary",
    "idempotency_key",
    "before_leaving lifecycle report",
    "public_status_readback_performed",
    "verification_state_by_this_agent",
    "unverified_by_this_agent",
    "Live Write Canary Governance Agent",
    "Trinity source-gated live canary",
    "Synthetic live write canary",
    "This record is test-only, non-authoritative",
    "preflight-only",
    "single-write-canary",
    "duplicate-canary",
    "before_leaving lifecycle report",
]

missing = [phrase for phrase in required if phrase not in text]
if missing:
    print("FAIL: write lifecycle canary missing phrase(s):")
    for phrase in missing:
        print("  -", phrase)
    sys.exit(1)

tree = ast.parse(text)

# POST is allowed only because write modes are gated. Ensure the gate function exists.
if "def require_write_gate" not in text:
    print("FAIL: write canary must define require_write_gate")
    sys.exit(1)

# Ensure default mode is preflight-only.
if 'default="preflight-only"' not in text:
    print("FAIL: write canary default mode must be preflight-only")
    sys.exit(1)

# Forbid old manual requirements
for forbidden in [
    "TRINITY_GATEWAY_URL",
    "TRINITY_LIVE_CANARY_WRITE",
    "secrets.TRINITY_LIVE_CANARY_WRITE",
]:
    if forbidden in text:
        print(f"FAIL: manual configuration dependency remains: {forbidden}")
        sys.exit(1)

# Exercise the real identity classifier without building or submitting a live record.
label = next(n.value.value for n in ast.walk(tree) if isinstance(n, ast.keyword) and n.arg == "actor_label")
record = {"record_id": "R-000000100", "record_index": 100, "record_type": "echo"}
assert is_formal_live_record({**record, "actor_identity": {"label": "Example Agent"}}, {})
assert not is_formal_live_record({**record, "actor_identity": {"label": label}}, {})

receipt_id = "rcg-20260101-" + "a" * 24
digest = "b" * 64
record["record_sha256"] = hashlib.sha256(
    (json.dumps(record, sort_keys=True, separators=(",", ":")) + "\n").encode()
).hexdigest()
receipt = {
    "found": True, "receipt_id": receipt_id, "receipt": {"submission_sha256": digest},
    "receipt_hash_verified": True, "receipt_url_binding_verified": True, "stored_submission_hash_verified": True,
    "final_status": {"append_status": "appended", "final_record_id": record["record_id"],
                     "final_record_sha256": record["record_sha256"]},
}
args = ("https://site.invalid", "https://gateway.invalid", receipt_id, digest, 1)
with patch.object(canary, "fetch_public_json", side_effect=[
    receipt, record, receipt, {**record, "changed": True},
    {**receipt, "receipt_id": "wrong"}, {**receipt, "final_status": {"append_status": "rejected"}},
]) as get:
    assert canary.read_public_status(*args, 10)[0]
    assert not canary.read_public_status(*args, 10)[0]
    assert not canary.read_public_status(*args, 10)[0]
    assert not canary.read_public_status(*args, 10)[0]
    assert not canary.read_public_status(*args, 0)[0]
    assert get.call_count == 6

print("PASS: external write lifecycle canary contract is guarded")
