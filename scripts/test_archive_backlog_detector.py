#!/usr/bin/env python3
from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def fail(message: str) -> None:
    print(f"FAIL: {message}", file=sys.stderr)
    raise SystemExit(1)


def require(condition: bool, message: str) -> None:
    if not condition:
        fail(message)


def run(cmd: list[str]) -> subprocess.CompletedProcess[str]:
    return subprocess.run(cmd, cwd=ROOT, text=True, capture_output=True, check=False)


def test_weekly_projection() -> None:
    from unittest.mock import patch
    import generate_record_chain_status as generator

    proof = {"latest_anchor_file": "proof", "latest_record_id": "R-2", "latest_record_sha256": "abc"}
    archive = {
        "native_ots_latest": proof, "manifest_path": "manifest.json", "archive_manifest_sha256": "digest",
        "archive_id": "weekly", "native_latest_record_id": "R-2", "native_latest_record_sha256": "abc",
        "native_record_count": 2, "source_type": "native-record-chain", "mode": "live",
        "archive_status": "archived", "arweave_txid": "tx", "verified": True, "hash_match": True,
    }
    weekly = {"native_ots_embedded": True, "native_ots_record_id": "R-2", "native_ots_record_sha256": "abc"}
    manifest = {"archive_id": "weekly", "archive_manifest_sha256": "digest",
                "source": {"native_ots_latest": proof}, "weekly_continuity": weekly}
    backlog = {"summary": {"pending_upload_count": 3}, "items": [
        {"archive_status": "pending_upload", "record_index": i, "anchor_file": name, "ots_status": "verified"}
        for i, name in enumerate(("older", "proof", "tip"), 1)
    ]}

    def project():
        return generator.weekly_ots_summary(backlog, {"archives": [archive]}, {"latest_record_index": 3})

    with patch.object(generator, "read_json_if_exists", return_value=manifest):
        counts = project()
        require(counts["native_ots_weekly_embedded"] == 1, "only the exact archived proof is embedded")
        require(counts["native_ots_deferred_by_policy"] == 1, "intermediate proof is deferred")
        require(counts["native_ots_arweave_pending"] == 1, "current proof remains pending")
        weekly["native_ots_record_sha256"] = "wrong"
        require(project()["native_ots_weekly_embedded"] == 0, "hash mismatch must not imply embedding")
        weekly["native_ots_record_sha256"] = "abc"
        archive["archive_status"] = "readback_failed"
        counts = project()
        require(counts["native_ots_weekly_readback_failed"] == 1, "readback failure stays visible")
        require(counts["native_ots_weekly_embedded"] == 0, "failed mirror cannot establish embedding")
        require(all(i["archive_status"] == "pending_upload" for i in backlog["items"]), "queue mutated")


def main() -> int:
    test_weekly_projection()
    from detect_archive_backlog import native_ots_scan_checkpoint
    anchors = [(Path(str(i)), {"ots_status": state}, i)
               for i, state in enumerate(("upgraded", "verified", "pending", "verified"), 1)]
    scan = native_ots_scan_checkpoint(anchors, [{"record_index": 2, "archive_status": "pending_upload"}])
    require(scan["upgrade_completed_prefix_record_index"] == 2, "upgrade stops at first immature proof")
    require(scan["arweave_archive_completed_prefix_record_index"] == 1, "mirror stops at first open upload")

    detector = ROOT / "scripts/detect_archive_backlog.py"
    process = ROOT / "scripts/process_archive_backlog.py"
    lib = ROOT / "scripts/archive_backlog_lib.py"
    for path in [detector, process, lib]:
        require(path.exists(), f"missing {path.relative_to(ROOT)}")

    first = run([sys.executable, "scripts/detect_archive_backlog.py"])
    require(first.returncode == 0, first.stderr)
    second = run([sys.executable, "scripts/detect_archive_backlog.py"])
    require(second.returncode == 0, second.stderr)
    require(first.stdout == second.stdout, "detector must be idempotent without --write")
    data = json.loads(first.stdout)

    rc = data["record_chain_arweave"]
    ots = data["native_ots"]
    require(rc["schema"] == "trinityaccord.record-chain-arweave-backlog.v1", "record-chain backlog schema mismatch")
    require(ots["schema"] == "trinityaccord.native-ots-backlog.v1", "native OTS backlog schema mismatch")
    require(rc["boundary"]["arweave_archive_is_mirror_only"] is True, "record-chain mirror-only boundary missing")
    require(rc["boundary"]["arweave_archive_is_not_authority"] is True, "record-chain not-authority boundary missing")
    require(rc["boundary"]["arweave_archive_is_not_attestation"] is True, "record-chain not-attestation boundary missing")
    require(rc["boundary"]["arweave_archive_is_not_amendment"] is True, "record-chain not-amendment boundary missing")
    require(rc["boundary"]["arweave_archive_is_not_successor_reception"] is True, "record-chain not-successor boundary missing")
    require(rc["boundary"]["bitcoin_originals_prevail"] is True, "Bitcoin Originals prevail boundary missing")
    require(ots["boundary"]["native_ots_proof_bundle_arweave_archive_is_mirror_only"] is True, "native OTS mirror-only boundary missing")

    text = detector.read_text(encoding="utf-8")
    for needle in [
        "--github-output",
        "record_chain_arweave_pending",
        "native_ots_pending",
        "arweave_archived",
        "tx_id",
        "native-arweave-bundles",
        "native-arweave-registry.json",
        "all_native_anchors",
        "upgrade_due",
        "upgrade_failed",
        "upgrade_completed_prefix_record_index",
        "arweave_archive_completed_prefix_record_index",
    ]:
        require(needle in text, f"detector missing contract marker: {needle}")

    process_text = process.read_text(encoding="utf-8")
    for needle in ["--max-items", "waiting_for_key", "upload_failed", "readback_failed", "ARKEY/Arweave JWK not configured"]:
        require(needle in process_text, f"processor missing contract marker: {needle}")

    print("PASS: archive backlog detector contract")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
