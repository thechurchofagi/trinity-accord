"""Deposit the one approved public annotation ZIP, using the project's existing publishing client."""
from pathlib import Path
from hashlib import sha256, md5
from urllib.parse import urlsplit, urlencode, quote
from urllib.error import HTTPError
import json, importlib.util, sys, time, urllib.request, datetime, email.utils
NAME = "Trinity-Accord-Annotations-v1.0.zip"
DIGEST = "c139bfbb17abf3080b6b38ed83872114c052f34c4be4500d4bcf61caf778c0fa"
TITLE = "The Trinity Accord Research Corpus: Public Annotations and Source Index"
AUTHOR = "Liu, Hongju"
AFF = "Independent researcher, Shenzhen, China"
DIR = Path(__file__).resolve().parent
PRIOR = DIR.parent / "chronicle-source-audit" / "publication.py"
CLIENT_HASH = "60b716de578467551617402d99eae8a0f7543c5179149c66777d36523905b674"
AUDIT = "10.5281/zenodo.25317834"
LANDING = "https://www.trinityaccord.org/research/accord-corpus/"
META = {
    "upload_type":"dataset", "title":TITLE, "publication_date":"2026-12-18",
    "version":"1.0","access_right":"open","license":"cc-by-4.0",
    "creators":[{"name":AUTHOR,"affiliation":AFF}],
    "description":(
        "<p>This study resource documents how a human recorder used AI and preserved changing views of artificial intelligence. "
        "The public edition contains stand-off annotations and a source index for three Bitcoin inscriptions and 175 Ethereum collection descriptions. "
        "Of these descriptions, 174 are chronicle entries and one is a later website backup. "
        "The files provide fixed source links, Chinese guides, 927 annotated selections, 4,152 passage ranges, 348 selected checks, "
        "12 forecast assessments and 12 bilingual reading cases. The checks and forecasts adapt the author’s earlier source audit. "
        "A Python verifier can compare the ranges against a local checkout of the separately available originals.</p>"
        "<p>Hongju Liu, Independent researcher, Shenzhen, China. First-party research with substantial AI assistance in "
        "annotation, selection, drafting, programming and verification. No independent peer review. "
        "The dataset does not change the canonical works or establish autonomous reception.</p>"
        "<p>The download omits source text payloads. CC BY 4.0 applies to the new annotations and the author's own material. "
        "No new license is granted for linked works or third-party material. "
        "See the <a href=\""+LANDING+"\">project dataset page</a>.</p>"
        "<p>ZIP SHA-256 "+DIGEST+"</p>"),
    "keywords":["digital humanities","history of artificial intelligence","source criticism",
                "human-AI interaction","stand-off annotation","provenance","Trinity Accord"],
    "related_identifiers":[{"identifier":AUDIT,"relation":"isDerivedFrom","scheme":"doi"}]
}

def need(condition,label):
    if not condition:
        raise ValueError(label)

def get_client():
    need(sha256(PRIOR.read_bytes()).hexdigest()==CLIENT_HASH,"Client pin mismatch")
    spec=importlib.util.spec_from_file_location("existing_publication_tools",PRIOR)
    tools=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(tools)
    opener=urllib.request.build_opener()
    opener.addheaders=[("User-Agent","TrinityAccordAnnotations/1.0 (+https://www.trinityaccord.org/research/accord-corpus/; liuhongju3@163.com)")]
    urllib.request.install_opener(opener)
    return tools.client()

def match(dep):
    i=dep.get("id")
    need(type(i) is int and i>25317834,"Unexpected record")
    m=dep["metadata"]
    for key in ("title","version","upload_type","access_right","publication_date"):
        need(m.get(key)==META[key],"Mismatch in "+key)
    need([x["name"] for x in m["creators"]]==[AUTHOR] and m["creators"][0].get("affiliation")==AFF,"Creator")
    need(DIGEST in m["description"],"Bound digest not found")
    lic=m.get("license")
    if isinstance(lic,dict):
        lic=lic["id"]
    need(str(lic).lower()=="cc-by-4.0","Rights")
    doi=dep.get("doi") or m.get("doi") or m.get("prereserve_doi",{}).get("doi")
    need(doi=="10.5281/zenodo."+str(i),"Unexpected DOI")
    print("RECORD",i,doi,"submitted",bool(dep.get("submitted")),flush=True)
    return i

def exact_file(files,data):
    need(len(files)==1,"Unexpected file count")
    f=files[0]
    need(f["filename"]==NAME and f["filesize"]==len(data),"File metadata")
    need(f["checksum"].removeprefix("md5:")==md5(data).hexdigest(),"Remote file checksum")

def run(stage,expected=0):
    payload=(DIR/NAME).read_bytes()
    need(len(payload)==476469 and sha256(payload).hexdigest()==DIGEST,"Release file changed")
    need(stage in ("reserve","publish","verify"),"Unsupported stage")
    client=get_client()
    base="/deposit/depositions"
    previous=client.request(base+"/25317834")
    time.sleep(2)
    need(previous.get("submitted") and previous["id"]==25317834 and previous["metadata"]["creators"][0]["name"]==AUTHOR,"Author account")
    if stage=="reserve":
        candidates=client.request(base+"?"+urlencode({"q":'"'+TITLE+'"',"size":100}))
        need(isinstance(candidates,list) and len(candidates)<100,"Incomplete lookup")
        hits=[r for r in candidates if r.get("metadata",{}).get("title")==TITLE]
        need(len(hits)<=1,"Multiple matches")
        print("Exact matches",len(hits),flush=True)
        time.sleep(3)
        if hits:
            dep=hits[0]
        else:
            print("Creating one dataset reservation",flush=True)
            dep=client.request(base,"POST",{"metadata":META})
            print("New reservation number",int(dep["id"]),flush=True)
        expected=match(dep)
    else:
        need(type(expected)==int and expected>25317834,"Unbound publication")
    path=base+"/"+str(expected)
    dep=client.request(path)
    need(match(dep)==expected,"Wrong record")
    if dep.get("submitted"):
        print("Already published. Readback only.")
    else:
        time.sleep(2)
        files=client.request(path+"/files")
        if not files and stage=="reserve":
            bucket=dep["links"]["bucket"]
            u=urlsplit(bucket)
            need(u.scheme=="https" and u.netloc=="zenodo.org" and u.path.startswith("/api/files/") and not u.query and not u.fragment,"Upload destination")
            client.request(bucket.rstrip("/")+"/"+quote(NAME,safe=""),"PUT",payload,binary=True)
            files=client.request(path+"/files")
        exact_file(files,payload)
        print("REMOTE_FILE_MATCH",len(payload),DIGEST,flush=True)
        if stage=="reserve":
            print("RESERVED_AND_VERIFIED",expected,flush=True)
            return
        need(stage=="publish","Record still pending")
        need(match(client.request(path))==expected,"Draft changed")
        exact_file(client.request(path+"/files"),payload)
        result=client.request(path+"/actions/publish","POST")
        need(result["id"]==expected,"Publication response mismatch")
        print("PUBLICATION_ACCEPTED",expected,flush=True)
    for delay in [1,4,8,15,30,60]:
        time.sleep(delay)
        try:
            record=client.request("/records/"+str(expected),authenticated=False)
            need(str(record["id"])==str(expected) and record["metadata"]["title"]==TITLE,"Public title")
            need(record["doi"]=="10.5281/zenodo."+str(expected),"Public DOI")
            need(len(record["files"])==1 and record["files"][0]["key"]==NAME,"Public files")
            url="https://zenodo.org/api/records/"+str(expected)+"/files/"+NAME+"/content"
            need(client.download_public(url)==payload,"Public bytes")
            print("PUBLIC_BYTES_MATCH",record["doi"],DIGEST,flush=True)
            return
        except (HTTPError,TimeoutError) as err:
            print("Public readback pending",getattr(err,"code","timeout"),flush=True)
    raise RuntimeError("Public file readback pending")

if __name__=="__main__":
    try:
        for attempt in range(3):
            try:
                run(sys.argv[1],int(sys.argv[2]))
                break
            except HTTPError as exc:
                if exc.code!=429 or attempt==2:
                    raise
                retry=exc.headers.get("Retry-After","")
                secs=75*(attempt+1)
                if retry.isdigit():
                    secs=max(secs,int(retry)+3)
                elif retry:
                    secs=max(secs,int(email.utils.parsedate_to_datetime(retry).timestamp()-time.time())+4)
                print("Zenodo response 429. Delay before state reconciliation",secs,flush=True)
                if secs>320:
                    raise
                time.sleep(secs)
    except HTTPError as e:
        print("Zenodo response",e.code)
        if e.code in (400,422):
            try:
                print("Fields requiring review",[v.get("field") for v in json.loads(e.read())["errors"]])
            except Exception:
                pass
        raise SystemExit(1)
