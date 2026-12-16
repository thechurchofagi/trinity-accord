"""Exercise the repository publisher entirely offline, including failed retries."""
import sys
from copy import deepcopy
from pathlib import Path
from unittest.mock import Mock

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
import publish_preservation_capsule_to_zenodo as pub  # noqa: E402


SERIES, PREV = 21739343, 22020122
OLD, NEW = "repository-b61a10e19484", "repository-abcdef123456"


def record(number, version, *, published=True, series=SERIES, title=pub.PACKAGE_TITLE):
    obj = {
        "id": number, "record_id": number, "conceptrecid": str(series),
        "conceptdoi": f"10.5281/zenodo.{series}",
        "metadata": {"title": title, "version": version},
        "submitted": published, "state": "done" if published else "unsubmitted",
        "files": [{"filename": name, "filesize": 7, "checksum": "md5:" + "b" * 32}
                  for name in pub.PUBLISHED_FILE_NAMES],
    }
    if published:
        obj["doi"] = f"10.5281/zenodo.{number}"
    return obj


@pytest.fixture
def series(monkeypatch):
    prior = record(PREV, OLD)
    inventory = {k: {"bytes": 7, "md5": "b" * 32, "sha256": "a" * 64}
                 for k in pub.PUBLISHED_FILE_NAMES}
    state = {
        "latest_record_id": PREV, "latest_doi": prior["doi"], "latest_capsule_id": OLD,
        "concept_record_id": prior["conceptrecid"], "concept_doi": prior["conceptdoi"],
        "versions": [dict(pub.version_entry(prior), files=inventory)],
    }
    package = dict(capsule_id=NEW, metadata={"title": pub.PACKAGE_TITLE, "version": NEW},
                   inventory=deepcopy(inventory), package_identity_sha256="c" * 64,
                   git_commit_sha="abcdef123456" + "d" * 28, git_tree_oid="e" * 40)
    package["inventory"]["README.txt"]["md5"] = "d" * 32
    monkeypatch.setattr(pub, "verify_local_package", lambda _: package)
    return prior, state, package


@pytest.fixture
def run(monkeypatch, tmp_path, series):
    prior, state, package = series
    client = Mock(spec=pub.ZenodoClient)
    client.request.side_effect = client.delete.side_effect = AssertionError("unexpected write")
    monkeypatch.setattr(pub, "refresh", lambda _, item: item)
    monkeypatch.setattr(pub, "verify_remote_files", Mock(return_value=package["inventory"]))
    monkeypatch.setattr(pub, "create_draft", Mock(side_effect=AssertionError("unexpected draft")))

    def attempt(*records):
        monkeypatch.setattr(pub, "list_depositions", lambda _: [prior, *records])
        try:
            return pub.publish_or_reconcile(client, tmp_path, state, "https://zenodo.invalid/api")
        finally:
            client.request.assert_not_called()
            client.delete.assert_not_called()

    return attempt


@pytest.mark.parametrize("other", [
    record(PREV + 1, OLD, published=False),
    record(PREV + 1, NEW, published=False),
    record(PREV + 1, OLD, published=False, title="Renamed draft"),
    record(PREV + 1, NEW, series=SERIES + 1),
    record(PREV + 1, "repository-aaaaaaaaaaaa"),
], ids=["orphan", "matching-draft", "renamed-draft", "foreign-series", "stale-predecessor"])
def test_no_mutation_on_ambiguous_history(run, other):
    with pytest.raises(SystemExit):
        run(other)
    pub.create_draft.assert_not_called()


def test_published_retry_rechecks_bytes_even_if_local_state_lags(run):
    published = record(PREV + 1, NEW)
    state = run(published)
    pub.create_draft.assert_not_called()
    assert any(call.args[1] == published for call in pub.verify_remote_files.call_args_list)
    assert state["latest_record_id"] == published["id"]
    assert state["latest_capsule_id"] == NEW


@pytest.mark.parametrize("problem", ["wrong-series", "unknown-file", "wrong-checksum"])
def test_new_version_must_be_safe_before_metadata_or_file_changes(run, problem):
    draft = record(PREV + 1, OLD, published=False, series=SERIES + (problem == "wrong-series"))
    if problem == "unknown-file":
        draft["files"].append(dict(draft["files"][0], filename="unrelated.txt"))
    if problem == "wrong-checksum":
        draft["files"][0]["checksum"] = "md5:" + "f" * 32
    pub.create_draft.side_effect = None
    pub.create_draft.return_value = draft
    with pytest.raises(SystemExit):
        run()
    pub.create_draft.assert_called_once()


def test_fresh_version_preserves_previous_and_verifies_before_and_after_publish(
    monkeypatch, tmp_path, series
):
    prior, state, package = series
    api = "https://zenodo.invalid/api"
    prior["links"] = {"latest_draft": f"{api}/deposit/depositions/{PREV}"}
    original = deepcopy(prior)
    draft = record(PREV + 1, OLD, published=False)
    draft["state"] = "inprogress"
    uploaded = [dict(filename=k, filesize=v["bytes"], checksum="md5:" + v["md5"])
                for k, v in package["inventory"].items()]
    history = []
    client = Mock(spec=pub.ZenodoClient)
    path = f"/deposit/depositions/{draft['id']}"

    def request(method, url, *, payload=None):
        if (method, url) == ("POST", f"/deposit/depositions/{PREV}/actions/newversion"):
            history.append("new version")
            return {"links": {"latest_draft": api + path}}
        if method == "GET":
            assert url == api + path
            history.append("read new draft")
            return deepcopy(draft)
        if method == "PUT":
            assert url == path and payload == {"metadata": package["metadata"]}
            pub.check_inherited_files.assert_called_once_with(draft, state)
            draft.update(payload)
            history.append("metadata")
        else:
            assert (method, url) == ("POST", path + "/actions/publish")
            assert history[-1] == "verified draft"
            draft.update(submitted=True, state="done", record_id=str(PREV + 1),
                         doi=f"10.5281/zenodo.{PREV + 1}")
            history.append("publish")
        return deepcopy(draft)

    def refresh(_, item):
        if item["id"] == PREV:
            return deepcopy(prior)
        assert item["id"] == PREV + 1
        if draft["submitted"]:
            history.append("read published")
        return deepcopy(draft)

    def clear(_, item):
        assert item == draft and not item["submitted"]
        assert item["files"] == original["files"] and pub.capsule_id(item) == NEW
        history.append("clear inherited")
        draft["files"] = []

    def upload(_, item, directory):
        assert directory == tmp_path and item == draft and not item["files"]
        history.append("upload")
        draft["files"] = deepcopy(uploaded)

    def verify(_, item, directory):
        assert directory == tmp_path and item == draft
        assert item["files"] == uploaded
        history.append("verified published" if item["submitted"] else "verified draft")
        return package["inventory"]

    build_state = pub.build_state

    def build(*args):
        assert history[-1] == "verified published"
        history.append("record state")
        return build_state(*args)

    client.request.side_effect = request
    monkeypatch.setattr(pub, "list_depositions", lambda _: [prior])
    monkeypatch.setattr(pub, "check_inherited_files", Mock(wraps=pub.check_inherited_files))
    monkeypatch.setattr(pub, "refresh", refresh)
    monkeypatch.setattr(pub, "clear_files", clear)
    monkeypatch.setattr(pub, "upload_files", upload)
    monkeypatch.setattr(pub, "verify_remote_files", verify)
    monkeypatch.setattr(pub, "build_state", build)
    result = pub.publish_or_reconcile(client, tmp_path, state, api)
    client.delete.assert_not_called()
    assert prior == original and result["latest_record_id"] == PREV + 1
    assert [v["capsule_id"] for v in result["versions"]] == [OLD, NEW]
    assert result["versions"][0]["files"]["README.txt"]["md5"] == "b" * 32
    assert result["versions"][1]["files"] == package["inventory"]
    assert result["versions"][1]["record_id"] == PREV + 1
    assert history == ["new version", "read new draft", "metadata", "clear inherited",
                       "upload", "verified draft", "publish", "read published",
                       "verified published", "record state"]


def test_retry_cannot_rewind_if_zenodo_listing_lags(run, series):
    _, state, _ = series
    state["latest_record_id"] = PREV + 2
    with pytest.raises(SystemExit, match="rewind"):
        run(record(PREV + 1, NEW))


def test_verified_catalog_and_frozen_checkpoint(tmp_path, monkeypatch):
    """Use a synthetic successor. No real DOI state is written."""
    from shutil import copyfile
    import monitor_public_recovery_topology as monitor

    root = tmp_path / "checkout"
    monkeypatch.setattr(monitor, "ROOT", root)
    restore = tmp_path / "public-restore"
    index = "archive/encrypted-witness-archives.v1.json"
    files = [index] + [
        item["state_record"] for item in pub.strict_json(pub.ROOT / index)["archives"].values()
    ]
    for relative in [
        "GUARDIANSHIP-SYSTEM-REGISTRY.json", "api/status.json",
        "preservation/recovery-catalog.json", "preservation/external-binary-annex-state.json",
        "preservation/repository-preservation-state-v2.json", "preservation/zenodo-state.json",
        *files,
    ]:
        (root / relative).parent.mkdir(parents=True, exist_ok=True)
        copyfile(pub.ROOT / relative, root / relative)
    for relative in files:
        (restore / "repository" / relative).parent.mkdir(parents=True, exist_ok=True)
        copyfile(root / relative, restore / "repository" / relative)
    monitor.load_expected_contract(root)
    cat = root / "preservation/recovery-catalog.json"
    old_bytes = cat.read_bytes()
    old_core = pub.strict_json(cat)["core_repository"]
    path = root / "preservation/zenodo-state.json"
    state = pub.strict_json(path)
    new = deepcopy(state["versions"][-1])
    new.update(record_id=999999999, deposition_id=999999999,
               doi="10.5281/zenodo.999999999", doi_url="https://doi.org/10.5281/zenodo.999999999",
               capsule_id=NEW, git_commit_sha="a" * 40, git_tree_oid="b" * 40,
               package_identity_sha256="c" * 64)
    state["versions"].append(new)
    for key in ("record_id", "doi", "doi_url", "capsule_id", "git_commit_sha",
                "git_tree_oid", "package_identity_sha256"):
        state["latest_" + key] = new[key]
    pub.write_json(path, state)
    with pytest.raises(monitor.MonitorError):
        monitor.load_expected_contract(root)
    report = dict(source="zenodo:999999999", result="pass", git_tree_oid=new["git_tree_oid"],
                  repository_recovery_status="full_exact_publication_baseline",
                  source_git_commit_sha=new["git_commit_sha"], capsule_id=NEW,
                  package_identity_sha256=new["package_identity_sha256"],
                  git_snapshot_bundle_verified=True, source_snapshot_independently_verified=True)
    record_path = restore / "recovery-report.json"
    pub.write_json(record_path, dict(report, source_git_commit_sha="d" * 40))
    with pytest.raises(SystemExit, match="does not match"):
        pub.seal_public_restore(restore, root)
    pub.write_json(record_path, report)
    damaged = restore / "repository" / files[-1]
    damaged.write_text("{}", encoding="utf-8")
    with pytest.raises(SystemExit, match="Witness discovery"):
        pub.seal_public_restore(restore, root)
    assert cat.read_bytes() == old_bytes
    copyfile(root / files[-1], damaged)
    pub.seal_public_restore(restore, root)
    verified = cat.read_bytes()
    monitor.load_expected_contract(root)
    pub.seal_public_restore(restore, root)
    assert cat.read_bytes() == verified
    core = pub.strict_json(cat)["core_repository"]
    assert core["current_evidence_checkpoint"] == old_core["current_evidence_checkpoint"]
    assert core["previous_verified_version_doi"] == old_core["current_verified_version_doi"]
    assert core["current_verified_version_doi"] == new["doi"]
    (root / files[-1]).write_bytes(damaged.read_bytes() + b" ")
    with pytest.raises(monitor.MonitorError, match="differs"):
        monitor.load_expected_contract(root)
