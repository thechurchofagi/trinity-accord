"""Reconcile an interrupted repository upload. Never create a version here."""
from datetime import datetime
import hashlib
import http.client
import html
import re
import time

import publish_preservation_capsule_to_zenodo as pub
import publish_preservation_capsule_to_zenodo_v3 as v3

API = pub.DEFAULT_API
NAMES = pub.PUBLISHED_FILE_NAMES


def require(ok, message):
    if not ok:
        raise SystemExit(message)


def transient(exc):
    return (re.search(r"HTTP (429|50[0234])\b", str(exc)) is not None
            or isinstance(exc.__cause__, (TimeoutError, ConnectionError)) or str(exc).startswith("Upload transport interrupted")
            or "timed out" in str(exc))


class Client(pub.ZenodoClient):
    """Automatic retries are confined to reads."""
    def request(self, method, url, **kwargs):
        require(self._url(url).startswith(API + "/"), "Unexpected record origin")
        if method == "PUT" and kwargs.get("content_type") == "application/octet-stream":
            return self.put_stream(url, kwargs["data"])
        for attempt in range(4):
            try:
                return super().request(method, url, **kwargs)
            except SystemExit as exc:
                if method != "GET" or attempt == 3 or not transient(exc):
                    raise
                time.sleep(10 * (attempt + 1))

    def put_stream(self, url, data):
        """Send one HTTPS PUT in bounded writes, as in the witness uploader."""
        require(re.fullmatch(API + r"/files/[0-9a-fA-F-]{36}/[a-zA-Z0-9_.-]+", url)
                and url.rsplit("/", 1)[1] in NAMES, "Unexpected upload target")
        size = len(data)
        headers = self._headers("application/octet-stream")
        headers["Content-Length"] = str(size)
        sent = 0
        conn = http.client.HTTPSConnection("zenodo.org", timeout=900)
        try:
            conn.putrequest("PUT", url.removeprefix("https://zenodo.org"))
            for key, value in headers.items():
                conn.putheader(key, value)
            conn.endheaders()
            block = 512 * 1024
            for i in range(0, size, block):
                piece = data[i:i+block]
                conn.send(piece)
                sent += len(piece)
                if sent == size or sent % (32 * 1024 * 1024) == 0:
                    print("Upload progress", url.rsplit("/", 1)[1], sent, size, flush=True)
            response = conn.getresponse()
            response.read()
            if not 200 <= response.status < 300:
                raise SystemExit(f"Zenodo API PUT failed with HTTP {response.status}")
        except (OSError, http.client.HTTPException) as exc:
            raise SystemExit(f"Upload transport interrupted after {sent} bytes") from exc
        finally:
            conn.close()

    def request_bytes(self, url):
        require(self._url(url).startswith(API + "/") or url.startswith("https://zenodo.org/records/"),
                "Unexpected download origin")
        return super().request_bytes(url)


def previous(state):
    matches = [v["files"] for v in state["versions"] if v["doi"] == state["latest_doi"]]
    require(len(matches) == 1 and set(matches[0]) == set(NAMES), "Unverified predecessor files")
    return matches[0]


def timestamp(value):
    try:
        t = datetime.fromisoformat(value.replace("Z", "+00:00"))
        require(t.tzinfo is not None, "Missing time zone")
        return t.timestamp()
    except (ValueError, TypeError, AttributeError):
        raise SystemExit("Invalid draft creation time") from None


def as_text(s):
    return " ".join(html.unescape(re.sub(r"</?p>|<br\s*/?>", " ", str(s or ""))).split())


def classify(record, state, package):
    old = previous(state)
    fresh = package.get("inventory") or package["files"]
    require(set(fresh) == set(NAMES), "Incomplete local inventory")
    out = {}
    require(isinstance(record.get("files"), list), "Missing draft files")
    for item in record["files"]:
        name = pub.remote_name(item)
        require(name in NAMES and name not in out, "Unrecognized or duplicate file")
        signature = pub.remote_size(item), str(item.get("checksum", "")).split(":")[-1].lower()
        eligible = [v[name] for v in (fresh, old)
                    if (v[name]["bytes"], v[name]["md5"]) == signature]
        require(eligible and len({v["sha256"] for v in eligible}) == 1,
                "Ambiguous draft file or unexpected bytes")
        out[name] = (item, eligible[0])
    return out


def validate_draft(draft, state, spec, package):
    pub.check_series_record(draft, state, published=False)
    rid = pub.deposition_id(draft)
    require(rid > int(state["latest_record_id"]) and rid == spec.get("draft_id", rid)
            and draft.get("state") in ("inprogress", "unsubmitted")
            and not pub.doi(draft), "Unexpected deposition id, assigned DOI or state")
    start, end = timestamp(spec["started_utc"]), timestamp(spec["failed_utc"])
    dt = draft.get("created")
    require(0 < end - start <= 7200 and start <= timestamp(dt) <= end
            and dt == spec.get("created", dt), "Unexpected draft creation time")
    source = spec["source_git_commit_sha"]
    require(package["git_commit_sha"] == source
            and package["package_identity_sha256"] == spec["package_identity_sha256"]
            and pub.capsule_id(draft) == package["capsule_id"] == "repository-" + source[:12],
            "Draft version or package identity differs")
    metadata, intended = pub.metadata(draft), package["metadata"]
    for key in ("access_right", "license", "publication_date", "upload_type"):
        require(metadata.get(key) == intended[key], "Draft metadata differs: " + key)
    for key in ("description", "notes"):
        require(as_text(metadata.get(key)) == as_text(intended.get(key)),
                "Draft metadata differs: " + key)
    require([v.get("name") for v in metadata.get("creators", [])]
            == [v["name"] for v in intended.get("creators", [])], "Draft creators differ")
    bucket = draft["links"]["bucket"].rstrip("/")
    require(re.fullmatch(API + r"/files/[0-9a-fA-F-]{36}", bucket), "Unexpected draft bucket")
    for item, _ in classify(draft, state, package).values():
        require(re.fullmatch(API + f"/deposit/depositions/{rid}/files/[0-9a-fA-F-]{{36}}",
                             item.get("links", {}).get("self", "")), "Unexpected draft file address")


def locate(client, state, spec, package):
    rows = [r for r in pub.list_depositions(client)
            if pub.metadata(r).get("title") == pub.PACKAGE_TITLE
            or pub.concept_record_id(r) == int(state["concept_record_id"])
            or pub.concept_doi(r) == state["concept_doi"]]
    targets = [r for r in rows if pub.capsule_id(r) == package["capsule_id"]]
    require(len(targets) == 1, "A single matching deposit is required")
    rows.remove(targets[0])
    for r in rows:
        pub.check_series_record(r, state, published=True)
    # The deposit listing may expose only the draft of the latest version.
    # Fetch its own identity first, then verify the public head separately.
    draft = pub.refresh(client, targets[0])
    require(pub.deposition_id(draft) == pub.deposition_id(targets[0]), "Deposit changed")
    if spec.get("read_only") and draft.get("submitted") is False:
        pub.check_series_record(draft, state, published=False)
        require(pub.capsule_id(draft) == package["capsule_id"], "Draft version changed")
        timestamp(draft.get("created"))
        print("Inspecting candidate", pub.deposition_id(draft), draft["created"], flush=True)
    if rows:
        prior = max(rows, key=pub.deposition_id)
        require(pub.deposition_id(prior) == int(state["latest_record_id"])
                and pub.doi(prior) == state["latest_doi"]
                and pub.capsule_id(prior) == state["latest_capsule_id"],
                "Repository series changed")
    else:
        previous_id = int(state["latest_record_id"])
        head = client.request("GET", f"/records/{previous_id}/versions/latest")
        pub.require_concept_series(head, state["concept_doi"], int(state["concept_record_id"]))
        expected = draft if draft.get("submitted") is True else {
            "id": previous_id, "doi": state["latest_doi"],
            "metadata": {"version": state["latest_capsule_id"]}}
        require(pub.deposition_id(head) == pub.deposition_id(expected)
                and pub.doi(head) == pub.doi(expected)
                and pub.metadata(head).get("title") == pub.PACKAGE_TITLE
                and pub.capsule_id(head) == pub.capsule_id(expected),
                "Independent public series head differs")
    if draft.get("submitted") is True:
        pub.check_series_record(draft, state, published=True)
        require(pub.deposition_id(draft) == spec.get("draft_id")
                and pub.capsule_id(draft) == package["capsule_id"], "Unexpected publication")
    else:
        validate_draft(draft, state, spec, package)
    return rows, draft


def verify_file(client, bucket, name, entry):
    v3.download_verified_bytes(client, [bucket + "/" + name],
                               expected_size=entry["bytes"], expected_sha256=entry["sha256"],
                               name=name, attempts=4)


def finish(client, capsule_dir, state, spec, package):
    require(type(spec.get("draft_id")) is int and spec.get("created"), "Unpinned draft")
    prior, draft = locate(client, state, spec, package)
    rid = spec["draft_id"]

    def sealed(record):
        pub.check_series_record(record, state, published=True)
        require(pub.deposition_id(record) == rid and pub.capsule_id(record) == package["capsule_id"]
                and int(record.get("record_id") or rid) == rid and len(record["files"]) == len(NAMES),
                "Published identity differs")
        v3.verify_remote_files(client, record, capsule_dir)
        return pub.build_state(record, package, API, prior, state)

    if draft["submitted"]:
        return sealed(draft)
    bucket = draft["links"]["bucket"].rstrip("/")
    fresh = package["inventory"]

    def read():
        current = pub.refresh(client, draft)
        validate_draft(current, state, spec, package)
        require(current["links"]["bucket"].rstrip("/") == bucket, "Draft bucket changed")
        return current

    original = classify(draft, state, package)
    for name, (_, info) in original.items():
        verify_file(client, bucket, name, info)
    print("Verified interrupted draft and remaining original bytes", len(original), flush=True)
    for name, (item, info) in original.items():
        if info == fresh[name]:
            continue
        for attempt in range(4):
            now = classify(read(), state, package)
            if name not in now:
                break
            require(now[name][0]["links"]["self"] == item["links"]["self"] and now[name][1] == info,
                    "Draft file changed during recovery")
            try:
                client.request("DELETE", item["links"]["self"])
                break
            except SystemExit as exc:
                if not transient(exc):
                    raise
                time.sleep(10 * (attempt + 1))
    remaining = classify(read(), state, package)
    require(all(info == fresh[name] for name, (_, info) in remaining.items()),
            "Unremoved predecessor copy")
    for name in NAMES:
        if name in remaining:
            continue
        raw = (capsule_dir / name).read_bytes()
        require(hashlib.sha256(raw).hexdigest() == fresh[name]["sha256"], "Upload source changed")
        for attempt in range(4):
            try:
                client.request("PUT", bucket + "/" + name, data=raw, content_type="application/octet-stream")
                break
            except SystemExit as exc:
                if not transient(exc):
                    raise
                time.sleep(10 * (attempt + 1))
                now = classify(read(), state, package)
                if name in now:
                    require(now[name][1] == fresh[name], "Conflicting uploaded file")
                    break
                if attempt == 3:
                    raise
        verify_file(client, bucket, name, fresh[name])
        print("Verified uploaded file", name, flush=True)
    for attempt in range(8):
        staged = classify(read(), state, package)
        if set(staged) == set(NAMES) and all(info == fresh[name] for name, (_, info) in staged.items()):
            break
        time.sleep(5)
    else:
        raise SystemExit("Draft file metadata did not converge")
    for name in NAMES:
        verify_file(client, bucket, name, fresh[name])
    print("Verified complete draft. Requesting publication once.", flush=True)
    try:
        result = client.request("POST", f"/deposit/depositions/{rid}/actions/publish", payload={})
        require(pub.deposition_id(result) == rid, "Unexpected publish response")
    except SystemExit as exc:
        if not transient(exc):
            raise
    for _ in range(6):
        item = pub.refresh(client, draft)
        if item.get("submitted") is True and item.get("state") == "done":
            return sealed(item)
        time.sleep(15)
    raise SystemExit("Publication uncertain. Check the same deposition before any retry.")


def inspect(client, state, spec, package):
    """Read-only. Log only the candidate coordinates for a separate owner decision."""
    _, draft = locate(client, state, spec, package)
    entries = classify(draft, state, package)
    require(draft["submitted"] is False, "Already published")
    print("Validated draft candidate", pub.deposition_id(draft), draft["created"],
          "remaining files", len(entries), flush=True)
