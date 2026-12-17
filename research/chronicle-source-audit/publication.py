"""Reserve once, validate an exact edition, publish and independently read it back."""
import argparse
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

ROOT = Path(__file__).resolve().parent
REPO = ROOT.parents[1]
BRANCH = "research/chronicle-source-audit-v1-20261217"
TITLE = "Reading the Chronicle Against the Record: A Source-Critical Audit of the Trinity Accord AI Chronicle"
REPORT = "TA-TR-2026-33"
VERSION = "1.0"
DATE = "2026-12-17"
STEM = "chronicle-source-audit"
CLIENT_BLOB = "a0cbc84cc5fd826c06d16456c4adbaa40dabc788"
PROTECTED = {21675727,21699878,21900592,22761411,22804542,22809019,22830239,
             22839629,22840604,22842789,22844927,22844928,22846307,22852884,
             22852885,22854705,22865494,22866205,22866775,22871209,22885976,
             22886276,22934654,22939808,22950904,22991126,23002980,23005587,
             23005588,23008261,23008262,23030207,23030320}

PROTECTED.update({25314696,25219474,25277555,25156333,25148176,25146932,25142319,22839629,23329883,23327394,23314212,23308239,23307124,23299153,23295776,23279189,23272690,23251651,23241982,23206492,23176685,23137088,23131575,23118189,23030320,23002980,22991126,22950904,22939808,22934654,22895832,22886276,22866775,22866205,22865494,22855837,22846307,22842789,22840604,22830239,22809019,22804542,22761411,21900592,21699878})
EDITION = f"{STEM}-v{VERSION}"
CHECKS = {'Chronicle-Evidence.html', 'coverage.csv', 'forecasts.csv', 'inventory.csv', 'primary.csv', 'render_ledger.py', 'repeat.csv', 'reproduce.py', 'results.json', 'secondary.csv', 'source-index.sha256'}
PUBLISHED_FILES = CHECKS | {EDITION+".tex",EDITION+".pdf","AUDIT-RECEIPT.json",
    "citation.bib","citation.ris","citation.csl.json","README-LICENSE.txt",
    "REVIEW-AND-SOURCES.md","SHA256SUMS.txt"}
AFF = "Independent researcher, Shenzhen, China"
EMAIL = "liuhongju3@163.com"
MAX_FILE_BYTES = 16 * 1024 * 1024


def digest(data):
    return hashlib.sha256(data).hexdigest()


def load(name):
    return json.loads((ROOT / name).read_text())


def save(name, value):
    (ROOT / name).write_text(json.dumps(value, indent=2) + "\n")


def persist():
    paths = [str((ROOT / name).relative_to(REPO)) for name in
             ["create-intent.json","deposit.json","preparation-attempt.json",
              "publication-attempt.json","publication-record.json","EXPECTED-PUBLICATION.json",
              "format-checks.json","published"] if (ROOT / name).exists()]
    if not paths:
        return
    subprocess.run(["git","config","user.name","github-actions[bot]"],cwd=REPO,check=True)
    subprocess.run(["git","config","user.email","41898282+github-actions[bot]@users.noreply.github.com"],cwd=REPO,check=True)
    subprocess.run(["git","add","--",*paths],cwd=REPO,check=True)
    if subprocess.run(["git","diff","--cached","--quiet"],cwd=REPO).returncode == 0:
        return
    subprocess.run(["git","diff","--cached","--check"],cwd=REPO,check=True)
    subprocess.run(["git","commit","-m","research: preserve TA33 publication state [skip ci]"],cwd=REPO,check=True)
    for _ in range(3):
        if subprocess.run(["git","push","origin","HEAD:"+BRANCH],cwd=REPO).returncode == 0:
            return
        subprocess.run(["git","fetch","origin",BRANCH,"--prune"],cwd=REPO,check=True)
        subprocess.run(["git","rebase","origin/"+BRANCH],cwd=REPO,check=True)
    raise RuntimeError("Publication checkpoint could not be persisted")


def client():
    path = ROOT.parent / "reading-trinity-accord" / "publish_zenodo.py"
    data = path.read_bytes()
    blob = hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()
    if blob != CLIENT_BLOB:
        raise RuntimeError("Established Zenodo client identity changed")
    spec = importlib.util.spec_from_file_location("verified_ta33_zenodo_client",path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    token = os.environ.get("ZENODO_ACCESS_TOKEN")
    if not token:
        raise RuntimeError("Publication credential unavailable")
    return module.Zenodo(token)


def read(z, path, authenticated=True):
    for attempt in range(4):
        try:
            return z.request(path,authenticated=authenticated)
        except (urllib.error.HTTPError,urllib.error.URLError,TimeoutError):
            if attempt == 3:
                raise
            time.sleep(3 * (attempt + 1))



def source_review():
    policy = load("../AUTHOR_IDENTITY.json")
    if [policy[k] for k in ("display_name","deposit_name","affiliation","author_contact_email","orcid")] != [
            "Hongju Liu","Liu, Hongju",AFF,EMAIL,None]:
        raise ValueError("Author policy changed")
    audit = load("AUDIT-RECEIPT.json")
    if audit["sha256"] != {k:digest((ROOT/k).read_bytes()) for k in CHECKS | {"source.tex"}}:
        raise ValueError("Review mismatch")
    src = (ROOT/"source.tex").read_text()
    if not all(x in src for x in [TITLE,"Hongju Liu",AFF,"Author contact: "+EMAIL,"DOIBIND"]):
        raise ValueError("Missing identity or source field")


def metadata():
    return {"upload_type":"publication","publication_type":"preprint","title":TITLE,
            "creators":[{"name":"Liu, Hongju","affiliation":"Independent researcher, Shenzhen, China"}],
            "description":"<p>This source-critical audit examines the 175 indexed items in the Trinity Accord AI Chronicle and separates a later website backup from 174 historical entries. It compares 330 selected propositions with cited sources. Of these, 253 have support, 61 need qualification, eight conflict with evidence and eight remain unresolved. In 143 dated comparisons the median calendar gap between the source and the mint is one day. A reverse comparison against five external lists finds ten of fourteen named model availability events and none of seventeen other vendor changes within two weeks. The study examines the selection of events, the loss of technical qualifications and the role of revisions. It includes a searchable evidence ledger, six data tables, source locations and executable replication checks. The counts do not estimate the accuracy of the entire text.</p><p>Hongju Liu, "+AFF+". Author contact: "+EMAIL+"</p><p>English research preprint. The author participated in the events and commissioned this study. ChatGPT (OpenAI) assisted substantially with retrieval, translation, coding, interpretation, drafting and preparation for release. No independent peer review. This study has no authority to amend the Trinity Accord.</p>",
            "notes":REPORT+"; version "+VERSION+". A first-party archival study.",
            "publication_date":DATE,"version":VERSION,"access_right":"open","license":"cc-by-4.0",
            "language":"eng","keywords":["history of artificial intelligence","archives","digital history","source criticism","historical evidence","provenance","Trinity Accord"]}


def check_deposit(dep, identity=None):
    rid = dep.get("id")
    if type(rid) is not int or rid <= 0 or rid in PROTECTED:
        raise RuntimeError("Invalid or protected prior record ID")
    md = dep.get("metadata",{})
    if md.get("title") != TITLE or str(md.get("version")) != VERSION:
        raise RuntimeError("Reserved title/version mismatch")
    if [x.get("name") for x in md.get("creators",[])] != ["Liu, Hongju"] or REPORT not in md.get("notes",""):
        raise RuntimeError("Reserved creator/report mismatch")
    if md["creators"][0].get("affiliation") != AFF or EMAIL not in md.get("description",""):
        raise RuntimeError("Deposit affiliation or author contact mismatch")
    doi = dep.get("doi") or md.get("prereserve_doi",{}).get("doi") or md.get("doi")
    if doi != f"10.5281/zenodo.{rid}":
        raise RuntimeError("Reserved DOI mismatch")
    if identity and (rid,doi) != (identity.get("record_id"),identity.get("doi")):
        raise RuntimeError("Reservation changed from checkpoint")
    return rid,doi



def validate_package():
    source_review()
    expected = load("EXPECTED-PUBLICATION.json")
    if (expected.get("report_number"),expected.get("title"),expected.get("version")) != (REPORT,TITLE,VERSION):
        raise RuntimeError("Package identity mismatch")
    rid,doi = expected.get("record_id"),expected.get("doi")
    if type(rid) is not int or rid <= 0 or rid in PROTECTED or doi != f"10.5281/zenodo.{rid}":
        raise RuntimeError("Invalid package record identity")
    rows = expected.get("files",[])
    if expected.get("file_count") != len(PUBLISHED_FILES) or len(rows) != len(PUBLISHED_FILES) or {x.get("name") for x in rows} != PUBLISHED_FILES:
        raise RuntimeError("Package manifest inventory mismatch")
    if {p.name for p in (ROOT / "published").iterdir() if p.is_file()} != PUBLISHED_FILES:
        raise RuntimeError("Local inventory differs from manifest")
    for item in rows:
        data = (ROOT / "published" / item["name"]).read_bytes()
        if len(data) != item["bytes"] or digest(data) != item["sha256"]:
            raise RuntimeError("Exact package changed: " + item["name"])
    if load("deposit.json")["record_id"] != rid:
        raise ValueError("Wrong reservation")
    pkg = ROOT/"published"
    for k in CHECKS | {"AUDIT-RECEIPT.json"}:
        if (pkg/k).read_bytes() != (ROOT/k).read_bytes():
            raise ValueError("Unreviewed supplement")
    if (pkg/(EDITION+".tex")).read_text() != (ROOT/"source.tex").read_text().replace("DOIBIND",doi):
        raise ValueError("Unreviewed source changes")
    return expected,digest((ROOT / "EXPECTED-PUBLICATION.json").read_bytes())


def prepare():
    source_review()
    z = client()
    if (ROOT / "deposit.json").exists():
        identity = load("deposit.json")
        dep = read(z,f"/deposit/depositions/{int(identity['record_id'])}")
        check_deposit(dep,identity)
    else:
        rows = read(z,"/deposit/depositions?"+urllib.parse.urlencode({"q":f'"{TITLE}"',"size":100}))
        hits = [r for r in rows if r.get("metadata",{}).get("title") == TITLE and str(r.get("metadata",{}).get("version")) == VERSION]
        if len(hits) > 1:
            raise RuntimeError("Multiple matching records; reconcile before proceeding")
        if hits:
            dep = hits[0]
        else:
            if (ROOT / "create-intent.json").exists():
                raise RuntimeError("Unresolved prior creation intent; do not create another record")
            save("create-intent.json",{"state":"CREATE_ONCE_INTENT","title":TITLE,"version":VERSION,
                                       "report_number":REPORT,"workflow_run_id":os.environ.get("GITHUB_RUN_ID")})
            persist()
            dep = z.request("/deposit/depositions","POST",{"metadata":metadata()})
    rid,doi = check_deposit(dep)
    if dep.get("submitted"):
        raise RuntimeError("Already published; resume readback without rebuilding frozen files")
    save("deposit.json",{"state":"RESERVED_NOT_PUBLISHED","record_id":rid,"doi":doi,"report_number":REPORT,
                         "title":TITLE,"version":VERSION,"prior_records_modified":False})
    persist()
    save("preparation-attempt.json",{"state":"DOI_RESERVED_AWAITING_FINAL_REVIEW","record_id":rid,"doi":doi,
                                    "workflow_run_id":os.environ.get("GITHUB_RUN_ID")})
    print(json.dumps(load("deposit.json"),indent=2))


def require_publication_review(expected, manifest_hash):
    authorization = load("PUBLISH-AUTHORIZATION.json")
    review = load("FINAL-REVIEW.json")
    required = (REPORT,VERSION,expected["record_id"],expected["doi"],manifest_hash)
    actual = tuple(authorization.get(k) for k in ["report_number","version","record_id","doi","expected_manifest_sha256"])
    if actual != required or authorization.get("authorization") != "PUBLISH_EXACT_REVIEWED_PACKAGE":
        raise RuntimeError("Exact-package authorization mismatch")
    if review.get("state") != "EXACT_DOI_BOUND_PACKAGE_REVIEW_PASS" or review.get("expected_manifest_sha256") != manifest_hash or review.get("pdf_visual_review_pass") is not True:
        raise RuntimeError("Final DOI-bound PDF review missing or mismatched")


def download_public(url):
    parsed = urllib.parse.urlsplit(url)
    if parsed.scheme != "https" or parsed.hostname != "zenodo.org" or parsed.username or parsed.password:
        raise RuntimeError("Unexpected public download host")
    with urllib.request.urlopen(urllib.request.Request(url,headers={"User-Agent":"TA33-PublicReadback/1.0"}),timeout=90) as response:
        data = response.read(MAX_FILE_BYTES + 1)
    if len(data) > MAX_FILE_BYTES:
        raise RuntimeError("Public asset exceeds size limit")
    return data


def resolver_check(doi,rid):
    result = {"state":"RESOLVER_PENDING","matches_record":False}
    for attempt in range(3):
        try:
            with urllib.request.urlopen("https://doi.org/"+doi,timeout=30) as response:
                parsed = urllib.parse.urlsplit(response.url)
                valid = response.status == 200 and parsed.hostname == "zenodo.org" and parsed.path.rstrip("/") in (f"/records/{rid}",f"/record/{rid}")
                result = {"state":"RESOLVER_PASS" if valid else "RESOLVER_TARGET_MISMATCH",
                          "http_status":response.status,"final_url":response.url,"matches_record":valid}
                if valid:
                    return result
        except (urllib.error.HTTPError,urllib.error.URLError,TimeoutError) as error:
            result = {"state":"RESOLVER_PENDING","error_type":type(error).__name__,"matches_record":False}
        if attempt < 2:
            time.sleep(5)
    return result


def publish():
    expected,manifest_hash = validate_package()
    require_publication_review(expected,manifest_hash)
    rid,doi = expected["record_id"],expected["doi"]
    z = client()
    dep = read(z,f"/deposit/depositions/{rid}")
    check_deposit(dep,expected)
    if not dep.get("submitted"):
        dep = z.request(f"/deposit/depositions/{rid}","PUT",{"metadata":metadata()})
        check_deposit(dep,expected)
        remote = {item["filename"]:item for item in read(z,f"/deposit/depositions/{rid}/files")}
        if set(remote) - PUBLISHED_FILES:
            raise RuntimeError("Unexpected draft files; no deletion or publication")
        bucket = dep["links"]["bucket"]
        parsed = urllib.parse.urlsplit(bucket)
        if parsed.scheme != "https" or parsed.hostname != "zenodo.org" or not parsed.path.startswith("/api/files/"):
            raise RuntimeError("Unexpected upload bucket")
        for item in expected["files"]:
            data = (ROOT / "published" / item["name"]).read_bytes()
            previous = remote.get(item["name"])
            md5 = hashlib.md5(data).hexdigest()
            if previous and str(previous.get("checksum","")).removeprefix("md5:") == md5 and previous.get("filesize") == len(data):
                continue
            z.request(bucket.rstrip("/")+"/"+urllib.parse.quote(item["name"],safe=""),"PUT",data,binary=True)
        remote = {item["filename"]:item for item in read(z,f"/deposit/depositions/{rid}/files")}
        if set(remote) != PUBLISHED_FILES:
            raise RuntimeError("Draft inventory mismatch")
        for item in expected["files"]:
            actual = remote[item["name"]]
            data = (ROOT / "published" / item["name"]).read_bytes()
            if actual.get("filesize") != len(data) or str(actual.get("checksum","")).removeprefix("md5:") != hashlib.md5(data).hexdigest():
                raise RuntimeError("Draft checksum mismatch")
        save("publication-attempt.json",{"state":"PUBLICATION_INTENT_FOR_RESERVED_RECORD","record_id":rid,
                                         "doi":doi,"expected_manifest_sha256":manifest_hash,"new_record_creation":False})
        persist()
        check_deposit(z.request(f"/deposit/depositions/{rid}/actions/publish","POST"),expected)

    save("publication-attempt.json",{"state":"SUBMITTED_AWAITING_READBACK","doi":doi,"record_id":rid})
    persist()


def readback():
    expected,manifest_hash = validate_package()
    rid,doi = expected["record_id"],expected["doi"]
    for i in range(6):
        try:
            public = json.loads(download_public(f"https://zenodo.org/api/records/{rid}"))
            break
        except (urllib.error.URLError,TimeoutError):
            if i == 5:
                raise
            time.sleep(10)
    check_deposit(public,expected)
    remote = {item["key"]:item for item in public.get("files",[])}
    if set(remote) != PUBLISHED_FILES:
        raise RuntimeError("Public inventory mismatch")
    verified = []
    for item in expected["files"]:
        url = remote[item["name"]]["links"].get("self") or remote[item["name"]]["links"].get("download")
        for attempt in range(5):
            try:
                data = download_public(url)
                break
            except (urllib.error.URLError, TimeoutError):
                if attempt == 4:
                    raise
                time.sleep(4*(attempt+1))
        if len(data) != item["bytes"] or digest(data) != item["sha256"]:
            raise RuntimeError("Public exact-byte mismatch: " + item["name"])
        verified.append(dict(item,public_url=url))
    resolution = resolver_check(doi,rid)
    receipt = {"state":"PUBLISHED_AND_PUBLIC_READBACK_PASS" if resolution["matches_record"] else "PUBLISHED_PUBLIC_READBACK_PASS_DOI_RESOLUTION_PENDING",
               "report_number":REPORT,"title":TITLE,"version":VERSION,"record_id":rid,"doi":doi,
               "record_url":f"https://zenodo.org/records/{rid}","submitted":True,"file_count":len(verified),
               "files":verified,"expected_manifest_sha256":manifest_hash,"public_readback_authenticated":False,
               "public_file_readback_pass":True,"doi_resolution_pass":resolution["matches_record"],"doi_resolver":resolution,
               "source_commit":subprocess.check_output(["git","rev-parse","HEAD"],cwd=REPO,text=True).strip(),
               "workflow_run_id":os.environ.get("GITHUB_RUN_ID"),"prior_doi_records_modified":False,
               "bitcoin_originals_modified":False,"peer_reviewed":False,"global_originality_certified":False,
               "manuscript_language":"eng"}

    receipt["public_description_contact"] = True
    receipt["orcid_status"] = "PENDING_VERIFICATION"
    try:
        html = download_public(receipt["record_url"]).decode()
        receipt["landing_contact"] = "PASS" if EMAIL in html else "CHECK_REQUIRED"
    except Exception as e:
        receipt["landing_contact"] = "UNCONFIRMED_" + type(e).__name__
    try:
        with urllib.request.urlopen("https://api.openalex.org/works/https://doi.org/"+doi,timeout=20) as r:
            authors = [a["author"]["id"] for a in json.load(r)["authorships"]]
        receipt["openalex_authors"] = authors
        receipt["openalex"] = "PASS" if "https://openalex.org/A5150552024" in authors else "CHECK_REQUIRED"
    except urllib.error.HTTPError as e:
        receipt["openalex"] = "PENDING_INDEXING" if e.code == 404 else "UNCONFIRMED"
    except Exception:
        receipt["openalex"] = "UNCONFIRMED"
    save("publication-record.json",receipt)
    save("publication-attempt.json",{"state":receipt["state"],"record_id":rid,"doi":doi,"phase":"completed"})
    print(json.dumps(receipt,indent=2))


def verify():
    expected,manifest_hash = validate_package()
    require_publication_review(expected,manifest_hash)
    pdf = ROOT/"published"/(EDITION+".pdf")
    first = subprocess.check_output(["pdftotext","-f","1","-l","1",str(pdf),"-"],text=True)
    if not all(k in " ".join(first.split()) for k in [expected["doi"],"Hongju Liu",AFF,"Author contact: "+EMAIL]):
        raise RuntimeError("Missing searchable first page identity")
    print(json.dumps({"state":"EXACT_PACKAGE_HASH_CHECK_PASS","record_id":expected["record_id"],
                      "doi":expected["doi"],"file_count":expected["file_count"],
                      "expected_manifest_sha256":manifest_hash},indent=2))


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("mode",choices=["preflight","readback","prepare","publish","verify","persist"])
    args = parser.parse_args()
    try:
        {"preflight":source_review,"readback":readback,"prepare":prepare,"publish":publish,"verify":verify,"persist":persist}[args.mode]()
    except Exception as error:
        if args.mode in ("prepare","publish"):
            save("preparation-attempt.json" if args.mode == "prepare" else "publication-attempt.json",
                 {"state":"INCOMPLETE_REQUIRES_SAME_RECORD_RESUMPTION","error_type":type(error).__name__,
                  "workflow_run_id":os.environ.get("GITHUB_RUN_ID")})
        print(type(error).__name__+": "+str(error),file=sys.stderr)
        sys.exit(1)
