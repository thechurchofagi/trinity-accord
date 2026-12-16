"""Offline coverage of two real public receipts and incomplete readbacks."""
import hashlib
import io
import json
import runpy
import sys
import urllib.request
from pathlib import Path

import pytest


ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "downloads/record-chain-receipt-check.py"
CHECK = runpy.run_path(str(SCRIPT))
R242 = "5bf277aec81349c2de1cde439bebdf5f39a5112cd5cbe60dd09e057238c1f8ae"
R247 = "e11c771b8cc98061eedc481a7e1fc5ddcc3191c76a2ea4214357c1d3348db42e"
ORIGINAL = ROOT / "record-chain/heartbeat/attempts/hwb-20261216.submission.json"


def cli(monkeypatch, *args):
    monkeypatch.setattr(sys, "argv", [str(SCRIPT), *map(str, args)])
    return CHECK["main"]()


def test_published_checker_matches_agent_instructions():
    guide = json.loads((ROOT / "api/agent-start.v2.json").read_bytes())["static_receipt_recovery"]
    assert ROOT / guide["tool"].lstrip("/") == SCRIPT
    assert hashlib.sha256(SCRIPT.read_bytes()).hexdigest() == guide["sha256"]
    assert guide["tool"] in (ROOT / "agent-start.md").read_text()


def test_default_offline_and_snapshot(monkeypatch, capsys):
    monkeypatch.setattr(urllib.request, "build_opener", lambda *_: pytest.fail("network"))
    assert cli(monkeypatch, "--file", ORIGINAL) == 0
    out = capsys.readouterr().out
    assert R247 in out and "Digest only" in out
    assert cli(monkeypatch, "--file", ORIGINAL, "--repo", ROOT) == 0
    assert "R-000000247" in capsys.readouterr().out
    # The stored R242 submission has a different digest after redaction.
    assert cli(monkeypatch, "--sha256", R242, "--repo", ROOT) == 0
    assert "R-000000242" in capsys.readouterr().out


@pytest.mark.parametrize("part", ["index", "receipt", "archive", "status", "record"])
def test_missing_or_mismatched(part, monkeypatch, capsys):
    parts = iter(["index", "receipt", "archive", "status", "record"])

    def read(path):
        obj = CHECK["local"](path)
        if next(parts) == part:
            if part == "status":
                raise FileNotFoundError
            key = dict(index="receipt_path", receipt="receipt_sha256",
                       archive="record_type", record="record_sha256")[part]
            obj[key] = "mismatch"
        return obj

    monkeypatch.setitem(CHECK["main"].__globals__, "local", read)
    assert cli(monkeypatch, "--sha256", R247, "--repo", ROOT) == 2
    assert "Do not automatically resubmit" in capsys.readouterr().err


def test_site_get_only_no_redirects(monkeypatch):
    calls = []
    origin = "https://www.trinityaccord.org/"

    def open_local(self, request, timeout):
        assert any(isinstance(h, CHECK["StopRedirect"]) for h in self.handlers)
        assert request.get_method() == "GET" and request.data is None
        assert request.full_url.startswith(origin)
        calls.append(request.full_url)
        response = io.BytesIO((ROOT / request.full_url[len(origin):]).read_bytes())
        response.status = 200
        return response

    monkeypatch.setattr(urllib.request.OpenerDirector, "open", open_local)
    assert cli(monkeypatch, "--site", "--sha256", R242) == 0
    assert len(calls) == 5
    assert CHECK["StopRedirect"]().redirect_request(None, None, 302, "", {}, origin) is None
