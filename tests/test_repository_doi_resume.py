"""Offline checks for resuming an interrupted repository capsule upload."""
import hashlib
import sys
from copy import deepcopy
from functools import partial
from pathlib import Path
from types import SimpleNamespace
from uuid import UUID

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
import publish_preservation_capsule_to_zenodo as pub  # noqa: E402
import publish_preservation_capsule_to_zenodo_v3 as v3  # noqa: E402
import repository_doi_resume as resume  # noqa: E402


SERIES, PREVIOUS, DRAFT = 100001, 100002, 100003
COMMIT = "abcdef123456" + "7" * 28
NAMES = pub.PUBLISHED_FILE_NAMES


def inventory(prefix):
    result = {}
    for name in NAMES:
        data = (prefix + name).encode()
        result[name] = {
            "bytes": len(data),
            "md5": hashlib.md5(data).hexdigest(),
            "sha256": hashlib.sha256(data).hexdigest(),
        }
    return result


def remote_file(name, info):
    file_id = UUID(int=NAMES.index(name) + 1)
    return {
        "filename": name, "filesize": info["bytes"], "checksum": "md5:" + info["md5"],
        "links": {"self": f"{pub.DEFAULT_API}/deposit/depositions/{DRAFT}/files/{file_id}"},
    }


@pytest.fixture
def attempt():
    prior = {
        "deposition_id": PREVIOUS, "record_id": PREVIOUS, "doi": f"10.5281/zenodo.{PREVIOUS}",
        "capsule_id": "repository-" + "a" * 12, "git_commit_sha": "a" * 40,
        "package_identity_sha256": "b" * 64, "files": inventory("old:"),
    }
    state = {
        "concept_record_id": str(SERIES), "concept_doi": f"10.5281/zenodo.{SERIES}",
        "latest_record_id": PREVIOUS, "latest_doi": prior["doi"],
        "latest_capsule_id": prior["capsule_id"], "versions": [prior],
    }
    package = {
        "capsule_id": "repository-" + COMMIT[:12], "git_commit_sha": COMMIT,
        "package_identity_sha256": "c" * 64, "files": inventory("intended:"),
        "metadata": {
            "description": "Test description", "access_right": "open",
            "publication_date": "2026-12-16", "upload_type": "software", "license": "other-closed",
        },
    }
    spec = {
        "source_git_commit_sha": COMMIT, "package_identity_sha256": package["package_identity_sha256"],
        "started_utc": "2026-12-16T08:26:50Z", "failed_utc": "2026-12-16T08:29:20Z",
    }
    draft = {
        "id": DRAFT, "created": "2026-12-16T08:27:08.123456+00:00",
        "state": "unsubmitted", "submitted": False, "conceptrecid": str(SERIES),
        "metadata": dict(package["metadata"], title=pub.PACKAGE_TITLE, version=package["capsule_id"]),
        "links": {"bucket": f"{pub.DEFAULT_API}/files/00000000-1111-2222-3333-444444444444"},
        "files": [],
    }
    spec.update(draft_id=DRAFT, created=draft["created"])
    package.update(inventory=package["files"], git_tree_oid="d" * 40)
    return draft, state, spec, package


@pytest.mark.parametrize("pattern", ["", "o", "n", "o-n-on", "o" * 8, "n" * 8, "no" * 4])
def test_accepts_empty_inherited_and_partially_replaced_inventories(attempt, pattern):
    draft, state, _, package = attempt
    inventories = {"o": state["versions"][-1]["files"], "n": package["files"]}
    draft["files"] = [
        remote_file(name, inventories[source][name])
        for name, source in zip(NAMES, pattern) if source != "-"
    ]
    assert resume.validate_draft(*attempt) is None


@pytest.mark.parametrize(("field", "value"), [
    ("conceptrecid", str(SERIES + 1)), ("conceptrecid", None),
    ("conceptdoi", "10.5281/zenodo.999999"), ("id", PREVIOUS), ("id", PREVIOUS - 1),
    ("submitted", True), ("state", "done"), ("doi", f"10.5281/zenodo.{DRAFT}"),
    ("created", "2026-12-15T08:27:08Z"), ("created", "2026-12-17T08:27:08Z"),
    ("created", "invalid"), ("created", None), ("files", None),
])
def test_rejects_other_or_unverifiable_deposition(attempt, field, value):
    attempt[0][field] = value
    if field == "created":
        attempt[2]["created"] = value  # Exercise the window independently of the draft pin.
    with pytest.raises(SystemExit):
        resume.validate_draft(*attempt)


@pytest.mark.parametrize(("field", "value"), [
    ("title", "Another capsule"), ("version", "repository-" + "a" * 12),
    ("description", "Another description"), ("access_right", "closed"),
    ("license", "cc-by-4.0"), ("publication_date", "2026-12-15"), ("upload_type", "dataset"),
])
def test_rejects_unexpected_metadata(attempt, field, value):
    attempt[0]["metadata"][field] = value
    with pytest.raises(SystemExit):
        resume.validate_draft(*attempt)


@pytest.mark.parametrize(("field", "value"), [
    ("source_git_commit_sha", COMMIT[:12] + "e" * 28),
    ("package_identity_sha256", "d" * 64),
])
def test_requires_full_local_package_identity_even_if_capsule_prefix_matches(attempt, field, value):
    attempt[2][field] = value
    with pytest.raises(SystemExit):
        resume.validate_draft(*attempt)


def test_matching_versions_must_identify_the_source_commit(attempt):
    draft, _, _, package = attempt
    package["capsule_id"] = draft["metadata"]["version"] = "repository-" + "f" * 12
    with pytest.raises(SystemExit):
        resume.validate_draft(*attempt)


@pytest.mark.parametrize("problem", [
    "unknown-name", "duplicate", "duplicate-replaced", "wrong-size", "wrong-checksum",
    "missing-checksum", "missing-size", "other-file", "mixed-signature",
])
def test_rejects_unrecognized_or_ambiguous_file(attempt, problem):
    draft, state, _, package = attempt
    old = state["versions"][-1]["files"]
    new = package["files"]
    name = NAMES[0]
    item = remote_file(name, old[name])
    draft["files"] = [remote_file(NAMES[1], new[NAMES[1]]), item]
    if problem == "unknown-name":
        item["filename"] = "unrelated.txt"
    elif problem == "duplicate":
        draft["files"].append(dict(item))
    elif problem == "duplicate-replaced":
        draft["files"].append(remote_file(name, new[name]))
    elif problem == "wrong-size":
        item["filesize"] += 1
    elif problem == "wrong-checksum":
        item["checksum"] = "md5:" + "0" * 32
    elif problem == "missing-checksum":
        del item["checksum"]
    elif problem == "missing-size":
        del item["filesize"]
    elif problem == "other-file":
        item["filename"] = NAMES[2]
    elif problem == "mixed-signature":
        # Size and checksum must belong to the same version of the same file.
        item["filesize"] = new[name]["bytes"]
    with pytest.raises(SystemExit):
        resume.validate_draft(*attempt)


class FakeZenodo:
    """Keep readback snapshots distinct from the mutable server-side draft."""

    api_base = pub.DEFAULT_API

    def __init__(self, draft, state, package):
        previous = {
            "id": PREVIOUS, "record_id": PREVIOUS, "doi": state["latest_doi"],
            "conceptrecid": str(SERIES), "conceptdoi": state["concept_doi"],
            "submitted": True, "state": "done",
            "metadata": {"title": pub.PACKAGE_TITLE, "version": state["latest_capsule_id"]},
        }
        self.draft = deepcopy(draft)
        self.records = {PREVIOUS: previous, DRAFT: self.draft}
        self.bucket = draft["links"]["bucket"]
        self.intended = {name: ("intended:" + name).encode() for name in NAMES}
        self.inventory = package["files"]
        self.contents = {NAMES[0]: ("old:" + NAMES[0]).encode(), NAMES[1]: self.intended[NAMES[1]]}
        self.draft["files"] = [
            remote_file(NAMES[0], state["versions"][-1]["files"][NAMES[0]]),
            remote_file(NAMES[1], self.inventory[NAMES[1]]),
        ]
        self.writes = []
        self.lose_delete_response = False
        self.needs_readback = False
        self.verified = []

    def request_bytes(self, url):
        for item in self.draft["files"]:
            name = item["filename"]
            if url in (self.bucket + "/" + name, item["links"]["self"]):
                return self.contents[name]
        pytest.fail(f"Unexpected download {url}")

    def delete(self, url):
        return self.request("DELETE", url)

    def request(self, method, url, **kwargs):
        if method == "GET":
            if url.startswith("/deposit/depositions?"):
                return deepcopy(list(self.records.values()))
            for number, record in self.records.items():
                if url == f"/deposit/depositions/{number}":
                    if number == DRAFT:
                        self.needs_readback = False
                    return deepcopy(record)
            raise SystemExit("Zenodo API GET failed with HTTP 404")

        assert not self.needs_readback, "Refresh after an ambiguous deletion before another write"
        assert not self.draft["submitted"]
        self.writes.append((method, url))
        files = self.draft["files"]
        if method == "DELETE":
            [item] = [item for item in files if item["links"]["self"] == url]
            files.remove(item)
            del self.contents[item["filename"]]
            if self.lose_delete_response:
                self.lose_delete_response = False
                self.needs_readback = True
                raise SystemExit("Zenodo API DELETE failed with HTTP 502")
            return {}
        if method == "PUT":
            name = url.rsplit("/", 1)[-1]
            assert url == self.bucket + "/" + name and name in NAMES
            assert name not in self.contents and kwargs["data"] == self.intended[name]
            self.contents[name] = kwargs["data"]
            item = remote_file(name, self.inventory[name])
            files.append(item)
            return deepcopy(item)
        assert (method, url) == ("POST", f"/deposit/depositions/{DRAFT}/actions/publish")
        assert self.contents == self.intended
        self.draft.update(submitted=True, state="done", record_id=DRAFT, doi=f"10.5281/zenodo.{DRAFT}")
        return deepcopy(self.draft)


@pytest.fixture
def client(attempt, monkeypatch, tmp_path):
    draft, state, _, package = attempt
    fake = FakeZenodo(draft, state, package)
    for name, data in fake.intended.items():
        (tmp_path / name).write_bytes(data)

    def verify(client, record, capsule_dir):
        assert client is fake and record == fake.draft and capsule_dir == tmp_path
        assert fake.contents == fake.intended
        assert not v3.metadata_errors(v3.remote_map(record), package["files"])
        fake.verified.append(record["submitted"])
        return pub.file_inventory(capsule_dir)

    monkeypatch.setattr(v3, "verify_remote_files", verify)
    monkeypatch.setattr(resume, "time", SimpleNamespace(sleep=lambda _: None))
    monkeypatch.setattr(v3, "download_verified_bytes",
                        partial(v3.download_verified_bytes, sleep_fn=lambda _: None))
    return fake


@pytest.mark.parametrize("lost_response", [False, True], ids=["success", "applied-delete-502"])
def test_finish_resumes_mixed_inventory_and_records_one_publication(
    attempt, client, tmp_path, lost_response
):
    _, state, spec, package = attempt
    original = deepcopy(state)
    inherited = client.draft["files"][0]["links"]["self"]
    client.lose_delete_response = lost_response
    result = resume.finish(client, tmp_path, state, spec, package)
    assert not client.lose_delete_response and not client.needs_readback
    assert [url for method, url in client.writes if method == "DELETE"] == [inherited]
    assert len([m for m, _ in client.writes if m == "PUT"]) == len(NAMES) - 1
    assert [method for method, _ in client.writes].count("POST") == 1
    assert client.verified == [True]
    assert state == original and result["versions"][0]["files"] == original["versions"][0]["files"]
    assert [entry["record_id"] for entry in result["versions"]] == [PREVIOUS, DRAFT]
    assert result["latest_doi"] == f"10.5281/zenodo.{DRAFT}"
    assert result["latest_git_commit_sha"] == COMMIT
    assert result["versions"][-1]["files"] == package["files"]
    # The server may have published just before a previous run lost its response.
    client.writes.clear()
    assert resume.finish(client, tmp_path, state, spec, package) == result
    assert client.writes == [] and client.verified == [True, True]


@pytest.mark.parametrize("problem", ["old-sha256", "other-id", "other-created", "no-draft"])
def test_finish_refuses_unverified_draft_before_any_write(attempt, client, tmp_path, problem):
    _, state, spec, package = attempt
    if problem == "old-sha256":
        # Size and MD5 metadata still look correct. Only the downloaded bytes reveal the change.
        client.contents[NAMES[0]] = ("bad:" + NAMES[0]).encode()
    elif problem == "other-id":
        spec["draft_id"] = DRAFT + 1
    elif problem == "other-created":
        spec["created"] = "2026-12-16T08:27:09.123456+00:00"
    elif problem == "no-draft":
        del client.records[DRAFT]
    with pytest.raises(SystemExit):
        resume.finish(client, tmp_path, state, spec, package)
    assert client.writes == []


@pytest.mark.parametrize("changed", ["none", "id", "title", "version", "doi", "series"])
def test_draft_only_listing_requires_independent_public_head(attempt, client, monkeypatch, changed):
    _, state, spec, package = attempt
    head = deepcopy(client.records[PREVIOUS])
    if changed in ("version", "title"):
        head["metadata"][changed] = "other"
    elif changed == "series":
        head["conceptrecid"] = str(SERIES+1)
    elif changed != "none":
        head[changed] = 1234
    original = client.request
    seen = []

    def request(method, url, **kwargs):
        assert method == "GET"
        if url.startswith("/deposit/depositions?"):
            return [deepcopy(client.draft)]
        if url == f"/records/{PREVIOUS}/versions/latest":
            seen.append(True)
            return head
        return original(method, url, **kwargs)

    monkeypatch.setattr(client, "request", request)
    spec["read_only"] = True
    if changed == "none":
        resume.inspect(client, state, spec, package)
    else:
        with pytest.raises(SystemExit):
            resume.inspect(client, state, spec, package)
    assert seen and not client.writes

@pytest.mark.parametrize("code", [200, 201, 502])
def test_large_transfer_is_one_fixed_length_request(monkeypatch, code):
    size = 5*1024*1024 + 9
    body = b"x" * size
    requests, pieces, closed, headers = [], [], [], {}

    class Connection:
        def __init__(self, host, timeout):
            assert host == "zenodo.org" and timeout == 900

        def putrequest(self, method, path):
            requests.append((method, path))

        def putheader(self, k, v):
            headers[k] = v

        def endheaders(self):
            pass

        def send(self, piece):
            pieces.append(piece)

        def getresponse(self):
            return SimpleNamespace(status=code, read=lambda: b"{}")

        def close(self):
            closed.append(True)

    monkeypatch.setattr(resume.http.client, "HTTPSConnection", Connection)
    client = resume.Client("offline-placeholder", pub.DEFAULT_API)
    path = "/api/files/00000000-1111-2222-3333-444444444444/" + NAMES[0]
    args = ("PUT", "https://zenodo.org" + path)
    if code >= 400:
        with pytest.raises(SystemExit, match="HTTP 502"):
            client.request(*args, data=body, content_type="application/octet-stream")
    else:
        client.request(*args, data=body, content_type="application/octet-stream")
    assert closed == [True] and requests == [("PUT",path)]
    assert headers["Content-Length"] == str(size)
    assert max(map(len,pieces)) <= 512*1024 and b"".join(pieces) == body
