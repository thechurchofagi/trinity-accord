"""Only local fixtures. No network services or GitHub login required."""
from __future__ import annotations

from pathlib import Path
import subprocess
import sys

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
import repository_doi_request as req  # noqa: E402


@pytest.fixture
def push(tmp_path, monkeypatch):
    root = tmp_path / "work"
    root.mkdir()
    monkeypatch.setattr(req, "ROOT", root)
    monkeypatch.setattr(req, "load_expected_contract", lambda path: None)
    monkeypatch.delenv("ZENODO_ACCESS_TOKEN", raising=False)
    for name in ("GIT_INDEX_FILE", "GIT_WORK_TREE", "GIT_DIR"):
        monkeypatch.delenv(name, raising=False)
    git = req.git
    git("init", "--initial-branch=main")
    git("config", "user.name", "Local test")
    git("config", "user.email", "test@example.invalid")
    git("config", "commit.gpgsign", "false")
    state = dict(latest_doi="10.5281/zenodo.22020122", concept_doi=req.SERIES,
                 latest_package_identity_sha256="a"*64, latest_git_commit_sha="b"*40,
                 latest_git_tree_oid="c"*40)
    req.write_json(root / req.STATE, state)
    req.write_json(root / req.CATALOG, {"test": True})
    git("add", ".")
    git("commit", "-m", "source")
    source = git("rev-parse", "HEAD")
    spec = req.expected(source, git("rev-parse", "HEAD^{tree}"), state)
    path = root / req.REQUESTS / (source + ".json")
    req.write_json(path, spec)
    git("add", ".")
    git("commit", "-m", "request only")
    head = git("rev-parse", "HEAD")
    event = dict(before=source, after=head, sender={"login": req.OWNER},
                 repository={"full_name": req.REPO}, ref=req.MAIN, forced=False, deleted=False)
    env = dict(GITHUB_SHA=head, GITHUB_EVENT_NAME="push", GITHUB_REF=req.MAIN,
               GITHUB_REPOSITORY=req.REPO, GITHUB_ACTOR=req.OWNER, GITHUB_TRIGGERING_ACTOR=req.OWNER,
               GITHUB_WORKFLOW_REF=req.REPO+"/.github/workflows/repository-integrity.yml@"+req.MAIN,
               TRINITY_PRESERVATION_REFRESH_EXECUTOR="1", ZENODO_API_BASE=req.DEFAULT_API)
    return env, event, spec, path


def test_request_binds_source_and_checks_environment(push):
    env, event, spec, _ = push
    assert req.authorize(env, event) == spec
    for key in env:
        with pytest.raises(SystemExit):
            req.authorize({**env, key: "wrong"}, event)
    with pytest.raises(SystemExit, match="Rights"):
        req.authorize(dict(env, PRESERVATION_CAPSULE_ZENODO_RIGHTS_ACK="conflict"), event)
    for patch in ({"sender": {"login": "someone"}}, {"forced": True}, {"ref": "other"},
                  {"repository": {"full_name": "owner/other"}}, {"before": "0"*40}):
        with pytest.raises(SystemExit):
            req.authorize(env, {**event, **patch})


@pytest.mark.parametrize("change", ["extra", "later", "previous", "rights", "wrong_tree", "type"])
def test_stale_replayed_and_mixed_requests_fail_closed(push, change):
    env, event, spec, path = push
    if change in {"extra", "later"}:
        (req.ROOT / "unrelated").write_text("new")
    else:
        key = {"previous": "previous_repository_version_doi", "rights": "zenodo_rights_acknowledgement",
               "wrong_tree": "source_git_tree_oid", "type": "non_amending_boundary"}[change]
        spec[key] = 1 if change == "type" else "wrong"
        req.write_json(path, spec)
    req.git("add", ".")
    if change == "later":
        req.git("commit", "-m", "advance")
    else:
        req.git("commit", "--amend", "--no-edit")
        env["GITHUB_SHA"] = event["after"] = req.git("rev-parse", "HEAD")
    with pytest.raises(SystemExit):
        req.authorize(env, event)


@pytest.mark.parametrize("case", ["success", "interrupted", "advanced"])
def test_only_public_recovery_can_commit(push, tmp_path, monkeypatch, case):
    env, event, spec, path = push
    req.write_json(tmp_path / "push.json", event)
    for key, value in env.items():
        monkeypatch.setenv(key, value)
    monkeypatch.delenv("PRESERVATION_CAPSULE_ZENODO_RIGHTS_ACK", raising=False)
    monkeypatch.setenv("GITHUB_RUN_ID", "1")
    monkeypatch.setenv("GITHUB_EVENT_PATH", str(tmp_path / "push.json"))
    monkeypatch.setenv("RUNNER_TEMP", str(tmp_path))
    monkeypatch.setenv("ZENODO_ACCESS_TOKEN", "offline-placeholder")
    monkeypatch.setattr(req.time, "sleep", lambda _: None)
    bare = str(tmp_path / "local.git")
    req.git("init", "--bare", bare)
    req.git("remote", "add", "origin", bare)
    req.git("push", "origin", "HEAD^1:refs/heads/main" if case == "advanced" else "HEAD:refs/heads/main")
    package = dict(git_commit_sha=event["before"], git_tree_oid=spec["source_git_tree_oid"],
                   package_identity_sha256="e"*64)
    monkeypatch.setattr(req, "verify_local_package", lambda _: package)
    log = []

    def fake_run(*args, publish=False):
        if publish:
            assert "--rights-boundary-ack" in args
            log.append("publish")
            state = req.strict_json(req.ROOT / req.STATE)
            state.update(latest_doi="10.5281/zenodo.999999999", latest_record_id=999999999,
                         latest_git_commit_sha=event["before"], latest_package_identity_sha256="e"*64)
            req.write_json(req.ROOT / req.STATE, state)
        elif "verify-public" in args:
            log.append("metadata")
        elif "--deposit-dir" in args or "--zenodo-record-id" in args:
            remote = "--zenodo-record-id" in args
            log.append("public" if remote else "local")
            if remote and case == "interrupted":
                raise subprocess.CalledProcessError(1, "restore")
            req.write_json(Path(args[-1]) / "recovery-report.json",
                           dict(package, result="pass", source_git_commit_sha=event["before"]))

    def seal(public, root):
        assert (public / "recovery-report.json").exists()
        req.write_json(root / req.CATALOG, {"verified": True})
        log.append("seal")

    monkeypatch.setattr(req, "run", fake_run)
    monkeypatch.setattr(req, "seal_public_restore", seal)
    if case == "success":
        req.main()
        assert log == ["local", "publish", "metadata", "public", "seal"]
        assert req.git("rev-parse", "HEAD") == req.git("ls-remote", "origin", req.MAIN).split()[0]
        assert path.with_suffix(".receipt.json").exists()
        with pytest.raises(SystemExit):
            req.main()
        assert log.count("publish") == 1
    else:
        with pytest.raises((SystemExit, subprocess.CalledProcessError)):
            req.main()
        assert req.git("rev-parse", "HEAD") == event["after"]
        assert not path.with_suffix(".receipt.json").exists()
        assert log == (["local"] if case == "advanced"
                       else ["local", "publish"] + ["metadata", "public"] * 3)


@pytest.mark.parametrize("case", ["ok", "mixed", "changed", "other", "wrong-inspection", "wrong-rights"])
def test_explicit_resume_requires_prior_inspection_and_sole_owner_grant(push, case):
    env, event, spec, path = push
    inspect = dict(schema="trinityaccord.repository-doi-inspection.v1",
                   request_commit=event["after"], source_git_commit_sha=event["before"],
                   package_identity_sha256="d"*64, read_only=True)

    def commit_change(name, item):
        event["before"] = event["after"]
        req.write_json(path.parent / (event["before"] + "." + name + ".json"), item)
        req.git("add", ".")
        req.git("commit", "-m", name)
        event["after"] = env["GITHUB_SHA"] = req.git("rev-parse", "HEAD")

    commit_change("inspect", inspect)
    observed = req.authorize(env, event)
    assert observed["recovery"] == inspect and observed["recovery"]["read_only"] is True
    grant = dict(schema="trinityaccord.repository-doi-resume.v1", inspection=inspect,
                 inspection_commit=event["after"], draft_id=1234567, created="2026-12-16T08:27:08Z",
                 publication_confirmation="RESUME_EXACT_REPOSITORY_DRAFT_V1",
                 zenodo_rights_acknowledgement=req.RIGHTS_ACKNOWLEDGEMENT)
    if case == "mixed":
        (req.ROOT / "other").write_text("unexpected")
    elif case == "changed":
        grant["inspection"] = dict(inspect, package_identity_sha256="a"*64)
    elif case == "other":
        env["GITHUB_TRIGGERING_ACTOR"] = "other"
    elif case == "wrong-inspection":
        grant["inspection_commit"] = "b"*40
    elif case == "wrong-rights":
        grant["zenodo_rights_acknowledgement"] = ""
    commit_change("resume", grant)
    if case != "ok":
        with pytest.raises(SystemExit):
            req.authorize(env, event)
    else:
        resolved = req.authorize(env, event)
        assert resolved["recovery"]["read_only"] is False
        assert resolved["recovery"]["draft_id"] == grant["draft_id"]
        assert resolved["source_git_commit_sha"] == spec["source_git_commit_sha"]
