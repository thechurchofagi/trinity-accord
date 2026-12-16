"""Exercise the scheduled job's failure log without keys, network or repository writes."""
import importlib
import subprocess
from pathlib import Path

import pytest


@pytest.fixture
def heartbeat(monkeypatch, tmp_path):
    monkeypatch.syspath_prepend(str(Path(__file__).resolve().parents[1] / "scripts"))
    hb = importlib.import_module("submit_waiting_heartbeat")
    monkeypatch.setattr(hb, "ROOT", tmp_path)
    monkeypatch.setenv("GITHUB_STEP_SUMMARY", str(tmp_path / "summary"))
    monkeypatch.setenv("GITHUB_OUTPUT", str(tmp_path / "outputs"))
    return hb


@pytest.mark.parametrize("stage,header,error,reason,status", [
    ("doctor", "", "", "builder_error", "unknown"),
    ("preflight", "", "Error: REQUEST_TIMEOUT: ", "timeout", "unknown"),
    ("preflight", "Status: 503\n", "", "http_error", "503"),
    ("submit", "Status: 429\n", "", "http_error", "429"),
    ("submit", "Status: 200\n", "", "unsuccessful_response", "200"),
    ("submit", "", "Error: SUBMISSION_RESULT_UNKNOWN: ", "reply_interrupted", "unknown"),
    ("submit", "", "TypeError: fetch failed", "fetch_failed", "unknown"),
])
def test_failure_is_visible_without_disclosing_inputs(
    heartbeat, monkeypatch, tmp_path, capsys, stage, header, error, reason, status
):
    calls = []

    def fake_run(args, **kwargs):
        calls.append(args[2])
        if args[2] != stage:
            return subprocess.CompletedProcess(args, 0, "private_data", "")
        output = f"Posting to private_url ...\n{header}private_response\nStatus: 418\n"
        return subprocess.CompletedProcess(args, 1, output, error + "private_message")

    monkeypatch.setattr(heartbeat.subprocess, "run", fake_run)
    with pytest.raises(SystemExit, match=f"{stage} failed"):
        heartbeat.submit_existing_submission(
            "private_id", tmp_path / "attempt.json", tmp_path / "private_file", "private_endpoint"
        )
    stages = ["doctor", "preflight", "submit"]
    assert calls == stages[:stages.index(stage) + 1]
    assert not (tmp_path / "outputs").exists()
    log = capsys.readouterr().out.strip()
    assert log.startswith("WAITING_HEARTBEAT_FAILURE at=")
    assert f"stage={stage} " in log
    assert f"reason={reason} http_status={status} elapsed_ms=" in log
    assert ("submit_unconfirmed" in log) == (stage == "submit")
    assert "private" not in log and "http_status=418" not in log
    assert (tmp_path / "summary").read_text() == f"`{log}`\n\n"


def test_summary_failure_and_success_preserve_result(heartbeat, monkeypatch, tmp_path, capsys):
    monkeypatch.setenv("GITHUB_STEP_SUMMARY", str(tmp_path))  # Directory cannot be appended to.
    for code in [0, 1]:
        result = subprocess.CompletedProcess([], code, "private_output", "private_error")
        monkeypatch.setattr(heartbeat.subprocess, "run", lambda *args, **kwargs: result)
        assert heartbeat.run(["node", "builder", "context-insufficient"]) is result
        log = capsys.readouterr().out
        assert "private" not in log
        assert ("stage=build" in log) == bool(code)
