"""Completed paper batches must not depend on a new DOI lookup or write."""
from pathlib import Path

import pytest
import yaml


WORKFLOWS = Path(__file__).resolve().parents[1] / ".github/workflows"
SCHEDULERS = sorted(WORKFLOWS.glob("research-*-ots-arweave-scheduler.yml"))


@pytest.mark.parametrize("path", SCHEDULERS, ids=lambda p: p.stem)
def test_evidence_precedes_doi_and_only_pending_batches_can_write(path: Path) -> None:
    steps = yaml.safe_load(path.read_text())["jobs"]["preserve"]["steps"]
    batch = next(s for s in steps if s.get("id") == "batch")
    doi = next(s for s in steps if "https://doi.org/" in s.get("run", ""))
    ots = next(s for s in steps if s.get("id") == "ots")
    assert steps.index(batch) < steps.index(doi) < steps.index(ots)
    for marker in ("validate_config", "ARWEAVE_READBACK_PASS", "arweave_tx_id",
                   "arweave-receipt.json", "hash_match", "arweave-bundle.json",
                   "readback_sha256", "bundle_sha256"):
        assert marker in batch["run"]
    assert doi["if"] == "steps.batch.outputs.done == 'false'"
    assert not doi.get("continue-on-error")
    assert "raise SystemExit" in doi["run"]
    # always() runs even after a failed checkout or identity check. An absent
    # output must never be treated as permission to commit or archive state.
    finalizers = [s for s in steps if "always()" in s.get("if", "")
                  and ("git push" in s.get("run", "") or "upload-artifact@" in s.get("uses", ""))]
    assert len(finalizers) == 2
    for step in finalizers:
        assert step["if"] == "always() && steps.batch.outputs.done == 'false'"
