"""Add one verified source pointer to the existing public dataset metadata only."""
import hashlib, importlib.util, json, sys, time, urllib.request, urllib.error
from pathlib import Path

HERE=Path(__file__).resolve().parent
program=HERE.parent/"chronicle-source-audit"/"publication.py"
rid=25369697
doi="10.5281/zenodo.25369697"
snap="10.5281/zenodo.25320371"
study="10.5281/zenodo.25317834"
name="Trinity-Accord-Annotations-v1.0.zip"
checksum="c139bfbb17abf3080b6b38ed83872114c052f34c4be4500d4bcf61caf778c0fa"
sourcehash="366a7501b312ded2c2e5f8ea242ab3bc93d63de68125ad757382f44e0ebc707f"
path="/deposit/depositions/25369697"
note=("<p><strong>Offline source verification.</strong> If GitHub or the project website is unavailable, use "
      "the <a href=\"https://doi.org/"+snap+"\">frozen repository snapshot (DOI "+snap+")</a>. "
      "Download trinity-accord-source.tar.gz (SHA-256 "+sourcehash+"). "
      "Check the digest before unpacking. From the extracted annotation folder, run "
      "python3 verify.py --sources /path/to/trinity-accord using the extracted source directory. "
      "All 178 source files match this snapshot. The annotation ZIP and its source texts are unchanged.</p>")

def need(ok,msg):
    if not ok: raise RuntimeError(msg)

def sha(data):return hashlib.sha256(data).hexdigest()

def validate(m):
    need(m["title"]=="The Trinity Accord Research Corpus: Public Annotations and Source Index" and m["version"]=="1.0","edition")
    need(m["creators"][0]["name"]=="Liu, Hongju" and len(m["creators"])==1 and m["creators"][0]["affiliation"]=="Independent researcher, Shenzhen, China","creator")
    need(m["upload_type"]=="dataset" and m["publication_date"]=="2026-12-18" and m["access_right"]=="open","dataset")
    need(str(m["license"]).lower()=="cc-by-4.0" and checksum in m["description"],"license or digest")
    need(any(r["identifier"]==study and r["relation"]=="isDerivedFrom" for r in m["related_identifiers"]),"study relation")
    need(m["doi"]==doi,"DOI")

def main():
    need(sha((HERE/name).read_bytes())==checksum and sha(program.read_bytes())=="60b716de578467551617402d99eae8a0f7543c5179149c66777d36523905b674","pinned inputs")
    spec=importlib.util.spec_from_file_location("project_publisher",program)
    tools=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(tools)
    opener=urllib.request.build_opener()
    opener.addheaders=[("User-Agent","TrinityAccordAnnotations/1.0 (+https://www.trinityaccord.org/research/accord-corpus/)")]
    urllib.request.install_opener(opener)
    client=tools.client()
    def call(endpoint,method="GET",body=None,public=False):
        for pause in [0,75,120]:
            if pause:time.sleep(pause)
            try:
                return client.request(endpoint,method,body,authenticated=not public)
            except urllib.error.HTTPError as err:
                if err.code!=429 or pause==120 or int(err.headers.get("Retry-After","0") or "0")>75:raise
                print("Zenodo response 429, pausing",flush=True)
    def check(dep):
        need(dep["id"]==rid and dep["doi"]==doi and str(dep["conceptrecid"])=="25369696","record identity")
        validate(dep["metadata"])
        f=dep["files"]
        need(len(f)==1 and f[0]["filename"]==name and f[0]["filesize"]==476469 and f[0]["checksum"].removeprefix("md5:")=="69fec0123e3446960cdad656dd5f14c6","file identity")
    public=call("/records/25369697",public=True)
    need(public["state"]=="done" and public["doi"]==doi and public["submitted"],"public record")
    if sourcehash in public["metadata"]["description"] and any(r["identifier"]==snap for r in public["metadata"]["related_identifiers"]):
        print("PASS metadata already linked");return
    need(sha(public["metadata"]["description"].encode())=="82b4b6707cbf9a6050df14a373b86f3922b92039d0ce611a61cbe0d6c4b03101","public description changed")
    source=call("/records/25320371",public=True)
    need(source["doi"]==snap and source["metadata"]["access_right"]=="open","source snapshot")
    need(any(f["key"]=="trinity-accord-source.tar.gz" and f["size"]==308437288 for f in source["files"]),"archive file")
    original=call(path)
    check(original)
    need(original.get("submitted") and original.get("state")=="done","pre-existing edit, no action taken")
    m=original["metadata"]
    need(m["description"]==public["metadata"]["description"] and snap not in str(m),"base metadata mismatch")
    need(len(m["related_identifiers"])==1,"existing links changed")
    print("PASS public ZIP, source archive, metadata and record checks",flush=True)
    fields=("title","version","publication_date","upload_type","creators","access_right","license","keywords","doi")
    proposal={**m,"description":m["description"]+note,
              "related_identifiers":m["related_identifiers"]+[{"identifier":snap,"relation":"references","scheme":"doi"}]}
    time.sleep(3)
    print("Stage edit of the existing record",flush=True)
    opened=call(path+"/actions/edit","POST")
    need(opened["id"]==rid,"edit target")
    def inspect(updated):
        check(updated)
        u=updated["metadata"]
        need(all(u[k]==m[k] for k in fields),"protected fields")
        need(u["description"].startswith(m["description"]) and sourcehash in u["description"] and snap in u["description"],"new description")
        need(any(i["identifier"]==snap and i["relation"]=="references" for i in u["related_identifiers"]),"snapshot pointer")
    try:
        need(all(opened["metadata"].get(k)==m[k] for k in fields+("description","related_identifiers")),"unexpected server draft")
        inspect(call(path,"PUT",{"metadata":proposal}))
        inspect(call(path))
    except Exception:
        # This session began with a clean published record. Cancel only the metadata edit just opened here.
        call(path+"/actions/discard","POST")
        print("Stage stopped, cancelled the new unsent metadata edit",flush=True)
        raise
    print("PASS staged metadata, DOI, exact ZIP, creator, rights and both relationships",flush=True)
    published=call(path+"/actions/publish","POST")
    need(published["id"]==rid,"record")
    for delay in [4,8,16,45]:
        time.sleep(delay)
        final=call("/records/25369697",public=True)
        if final["doi"]==doi and sourcehash in final["metadata"]["description"] and any(r["identifier"]==snap for r in final["metadata"]["related_identifiers"]):
            need(final["metadata"]["version"]=="1.0" and len(final["files"])==1 and final["files"][0]["key"]==name and final["files"][0]["checksum"]==public["files"][0]["checksum"],"final identity")
            print("PASS public recovery link, unchanged DOI and ZIP",flush=True)
            return
    raise RuntimeError("metadata propagation pending")

if __name__=="__main__":
    try:main()
    except urllib.error.HTTPError as e:
        print("Zenodo response",e.code,flush=True)
        if e.code in (400,422):
            try: print("Fields requiring review:",[x.get("field") for x in json.loads(e.read())["errors"]])
            except Exception:pass
        sys.exit(1)
