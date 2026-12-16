"""Recognise a completed, repository-bound Waiting Heartbeat intake.

Use the scheduler's independent files, never an incoming request, to classify
a historical acceptance. Missing evidence leaves the original cooldown intact.
"""
from __future__ import annotations

import asyncio
import logging
import re
from pathlib import Path
from typing import Any

from .authorship import verify_authorship_proof_submission
from .canonical import parse_json_strict, sha256_canonical_json
from .github_adapter import get_file_text
from .receipts import make_receipt_id

_LOG = logging.getLogger(__name__)
_KEY_POLICY = Path(__file__).resolve().parents[3] / "api" / "waiting-heartbeat-key.v1.json"
_NOTICE = "context_insufficient_notice"


async def confirmed_waiting_heartbeat(commit: dict[str, Any]) -> bool:
    accepted = commit["accepted_at"]
    date = accepted.strftime("%Y%m%d")
    receipt = re.fullmatch(
        rf"intake: materialize (rcg-{date}-[0-9a-f]{{24}}) \(context_insufficient_notice\)",
        commit["message"],
    )
    if not receipt or not re.fullmatch(r"[0-9a-f]{40}", commit["sha"]):
        return False
    heartbeat_id = f"hwb-{date}"
    stem = f"record-chain/heartbeat/attempts/{heartbeat_id}"
    try:
        key = parse_json_strict(_KEY_POLICY.read_bytes())
        if key.get("status") != "active" or key.get("created_for") != "waiting_operational_liveness":
            return False
        attempt_text, submission_text = await asyncio.wait_for(
            asyncio.gather(get_file_text(stem + ".attempt.json"), get_file_text(stem + ".submission.json")),
            timeout=4,
        )
        if not attempt_text or not submission_text:
            return False
        attempt = parse_json_strict(attempt_text)
        if not (
            attempt.get("schema") == "trinityaccord.waiting-heartbeat-attempt.v1"
            and attempt.get("status") == "submitted"
            and attempt.get("heartbeat_id") == heartbeat_id
            and attempt.get("receipt_commit_sha") == commit["sha"]
            and attempt.get("receipt_id") == receipt[1]
            and attempt.get("submission_path") == stem + ".submission.json"
        ):
            return False
        saved = parse_json_strict(submission_text)
        draft = saved["record_draft"]
        block = draft["system_waiting_heartbeat"]
        return (
            saved.get("record_type") == draft.get("record_type") == _NOTICE
            and block.get("schema") == "trinityaccord.system-waiting-heartbeat.v1"
            and block.get("heartbeat_kind") == key["created_for"]
            and block.get("heartbeat_date") == accepted.date().isoformat()
            and block.get("heartbeat_id") == heartbeat_id
            and saved["authorship_proof"]["public_key_sha256"] == key["public_key_sha256"]
            and make_receipt_id(sha256_canonical_json(saved), accepted) == receipt[1]
            and verify_authorship_proof_submission(saved)[0]
        )
    except Exception as exc:
        _LOG.warning("Waiting Heartbeat confirmation unavailable (%s). Retaining cooldown.", type(exc).__name__)
        return False
