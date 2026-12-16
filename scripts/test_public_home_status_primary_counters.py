#!/usr/bin/env python3
from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
STATUS = ROOT / "api" / "public-home-status.json"


def check_reviewed_exclusions(primary: dict) -> None:
    from patch_public_home_status_primary import sidecar, visibility_for, visibility_index

    config = sidecar()
    index = visibility_index(config)
    official = {item["record_id"] for item in primary["official_records"]}
    assert len(official) == primary["official_live_reception"]
    for number in (45, 46, 47, 63, 64, 87, 88, 89, 90):
        rid = f"R-{number:09d}"
        path = ROOT / "record-chain" / "records" / f"{rid}.json"
        record = json.loads(path.read_text(encoding="utf-8"))
        pinned = index[(rid, record["record_sha256"])]
        assert (rid, None) not in index, rid
        assert pinned["reason"].strip() and pinned["counts_toward_primary_counter"] is False, rid
        assert visibility_for(record, index, config) == pinned, rid
        for changed in ({"record_sha256": "0" * 64}, {"record_id": "R-999999999"}):
            assert visibility_for({**record, **changed}, index, config) != pinned, rid
        assert rid not in official, rid

    # Preserve substantive submissions around the June tests, including the same participant.
    assert {"R-000000044", "R-000000049"} <= official
    assert "R-000000242" not in official  # Later human-requested canary.


def main() -> int:
    # This test validates committed public-home-status counter semantics only.
    # Full dynamic homepage drift checks are owned by homepage-status-sync.yml.
    if not STATUS.exists():
        raise SystemExit("api/public-home-status.json missing")

    data = json.loads(STATUS.read_text(encoding="utf-8"))
    assert data["schema"] in ("trinityaccord.public-home-status.v2", "trinityaccord.public-home-status.v3")
    assert "primary_counters" in data
    assert "official_live_reception" in data["primary_counters"]
    check_reviewed_exclusions(data["primary_counters"])
    assert "classification_rule" in data["primary_counters"]
    assert data["primary_counters"]["classification_rule"]["native_chain_length_is_not_primary_counter"] is True
    assert "technical_health" in data
    assert data["technical_health"]["not_primary_counter"] is True
    pipeline = json.loads((ROOT / "api/record-chain-status.json").read_text())["pipeline_status"]
    assert data["pipeline_status"] == pipeline
    from patch_public_home_status_primary import technical_health
    for key in ("ots_archivable_for_arweave", "arweave_archive_needed"):
        assert data["technical_health"][key] is pipeline[key]
        for value in (True, False):
            assert technical_health({"pipeline_status": {key: value}})[key] is value
    assert "technical_chain_length" in data["technical_health"]
    assert "latest_record" in data["technical_health"]
    historic = data["primary_counters"].get("historic_autonomous_agent_reception")
    assert isinstance(historic, dict)
    assert isinstance(historic.get("count"), int)
    assert historic.get("scope") == "official_live_reception_records_only"
    assert historic.get("definition", {}).get("forbids_human_operator_involvement") is True
    assert historic.get("definition", {}).get("allows_human_authorization_only") is True
    print("PASS: public-home-status v3 primary counters + AR wallet")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
