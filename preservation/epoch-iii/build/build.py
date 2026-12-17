"""Build the fixed research archive from the collection acquired by acquire.py."""
import argparse,base64,csv,gzip,importlib.util,io,json,lzma,os,tarfile
from pathlib import Path
here=Path(__file__).resolve().parent
vs=importlib.util.spec_from_file_location('research_verifier',here/'verify.py')
v=importlib.util.module_from_spec(vs);vs.loader.exec_module(v)
def dump(x):return (json.dumps(x,indent=2,sort_keys=True,ensure_ascii=False)+'\n').encode()
def tabl(rows):
    o=io.StringIO(newline='');c=csv.DictWriter(o,fieldnames=list(rows[0]),lineterminator='\n');c.writeheader();c.writerows(rows);return o.getvalue().encode()
def tar(m):
    dst=io.BytesIO()
    with gzip.GzipFile(filename='',fileobj=dst,mode='wb',compresslevel=6,mtime=0) as gz:
        with tarfile.open(fileobj=gz,mode='w',format=tarfile.USTAR_FORMAT) as t:
            for key,data in sorted(m.items()):
                ti=tarfile.TarInfo('Research-Corpus/'+key);ti.size=len(data);ti.mtime=0;ti.uid=ti.gid=0;ti.mode=0o644;ti.uname=ti.gname=''
                t.addfile(ti,io.BytesIO(data))
    return dst.getvalue()
def build(root,out):
    raw=lzma.decompress(base64.b64decode((here/'sources.b64.txt').read_text().strip(),validate=True))
    v.need(v.sha(raw)=='d39572612dd4f01e961abeb3d070e9625507a34674f747d87b6b6e94451faa53','source index')
    src=json.loads(raw);m={'catalog.json':src.pop('catalog').encode(),'verify.py':(here/'verify.py').read_bytes()}
    cat=v.j(m,'catalog.json');works={x['work_id']:x for x in cat['works']}
    if (root/'receipts'/'errors.json').exists():
        v.need(not json.loads((root/'receipts'/'errors.json').read_bytes()),'collection errors')
    for n in ('receipts/files.json','receipts/records.json'):m[n]=(root/n).read_bytes()
    rs=v.j(m,'receipts/records.json');records={x['id']:x for x in rs}
    files=v.j(m,'receipts/files.json');fidx={(x['id'],x['filename']):x for x in files}
    papers=[];ledger=[]
    for k in sorted(works,key=lambda k:(not k.startswith('TA-TR-'),k)):
        w=works[k];r=records[k];s=src['works'][k];pr=s['receipt_origin'];base='works/'+v.valid_name(k)+'/'
        m[base+'publication-record.json']=s.pop('receipt').encode()
        if 'additional_receipt' in s:m[base+'version-inventory.json']=s.pop('additional_receipt').encode()
        hist=r.get('inventory_source')=='historical_project_receipts'
        rel=base+'files/';pn=w['pdf_filename'];pf=fidx[k,pn]
        license=r.get('license')
        if isinstance(license,dict):license=license.get('id',json.dumps(license,sort_keys=True,ensure_ascii=False))
        papers.append(dict(work_id=k,title=w['title'],version=w['version'],date=w['publication_date'],doi=w['doi'],relation=w['relation'],listed_license=license or 'see source terms',file_count=len(r['files']),pdf_path=rel+pn,pdf_sha256=pf['sha256'],receipt_path=base+'publication-record.json',receipt_commit=pr['ref'],receipt_source=pr['path'],receipt_blob=pr['git_blob'],catalog_ai_assisted=w['ai_assisted'],catalog_peer_reviewed=w['peer_reviewed']))
        for item in sorted(r['files'],key=lambda x:x['key']):
            n=v.release_name(k,item['key']);f=fidx[k,n];p=rel+n;dg=f['sha256']
            v.need(len(dg)==64 and all(x in '0123456789abcdef' for x in dg),'asset name')
            asset=root/'assets'/dg;v.need(asset.is_file() and not asset.is_symlink(),'missing asset')
            m[p]=asset.read_bytes();e=s['files'].get(n,{})
            ledger.append(dict(work_id=k,doi=w['doi'],name=n,path=p,bytes=f['bytes'],md5=f['md5'],md5_basis='computed only' if hist else 'Zenodo metadata',sha256=dg,comparison=e['evidence'],source_commit=pr['ref'] if e.get('path') else '',source_path=e.get('path',''),source_blob=e.get('git_blob',''),embedded_path=e.get('embedded_path','')))
    m['papers.csv']=tabl(papers);m['files.csv']=tabl(ledger);m['sources.json']=dump(src)
    m['README.txt']="""Trinity Accord | Research data and publication files
Preservation Epoch III | Research catalog 1.0.7 | 2026-12-17

Start with papers.csv to locate each preferred PDF, version DOI, publication
receipt and record-level license. The 44 distinct works comprise five studies
of the Accord and 39 related works. Translations and revisions stay within
their work's record. The catalog excludes unpublished drafts and editorial
supplements. Each version belongs to its own DOI. Cite the version used.

Directory guide
  works/<work_id>/files/     Published files with original names and bytes
  works/<work_id>/publication-record.json
                             Historical project receipt, preserved verbatim
  catalog.json               Original catalog from the fixed source snapshot
  papers.csv                 One row per work, including its preferred PDF
  files.csv                  One row per deposit file, including its digest
  works/<work_id>/version-inventory.json
                             Additional historical inventories for 01 and 02
  receipts/records.json      Version records and identified historical inputs
  receipts/files.json        Matching file inventory with computed SHA-256
  sources.json               Earlier source paths, commits and hashes
  SHA256SUMS                 Integrity list for every other file in this tree
  verify.py                  Standard-library offline checks for this corpus

Offline check
  1. Check the outer archive against an independently retained checksum.
  2. Extract the archive into an empty location. Enter Research-Corpus.
  3. Run python3 -IB verify.py or py -3 -IB verify.py with Python 3.10+.

The verifier checks the full inventory, source identities, checksums, PDF
signatures and the CRC of each published ZIP. It reads data without executing
the deposited study code. Reproducing results is a separate task. Use a copy,
inspect the study-specific instructions and install the stated dependencies.
External links and data may be needed to rerun individual studies. This
collection does not certify results, peer review, chain finality or external
availability. Hashes checked against the enclosed manifests establish
internal consistency. Preserve the archive checksum independently.

What was compared
Every one of the 449 version-specific file entries was compared by name,
length and SHA-256 against a prior project receipt. The two earliest studies
have additional before/after inventories from the September metadata update.
Both inventories preserve the same file identities. The slash in the name
of study 01's GitHub archive is preserved as a single safe subdirectory.

The files can come from a matching source tree or the public deposit. See
md5_basis in files.csv to distinguish checks against Zenodo metadata from
MD5 computed only on recovered bytes. Entries explicitly marked as
historical_project_receipts use prior evidence if current public metadata
is unavailable. No claim is made of a fresh HTTP transfer of every item.
Each entry has one comparison label in files.csv.

  git_blob                 Same bytes in a pinned main or research branch
  embedded_pdf             PDF decoded from the pinned main timestamp bundle
  receipt_reconstruction   Checksum text recreated in the release build order
  receipt_only             File matched against the historical SHA-256

For 440 entries an earlier source audit obtained or reconstructed matching
bytes. The other nine have a receipt comparison here. All 44 PDFs match
historical project receipts. For study 01 the standalone PDF incorporates
the August correction. A historical repository ZIP can contain the earlier
PDF at the same version number. Preserve the distinction. For study 12 the
PDF is also embedded in main. Its research branch provides the full record
used here. The source comparison commits identify the original audit inputs.
Bibliographic fields in the historical catalog may differ from later record
metadata. Both are retained. Consult the version DOI for current citation.

Rights, provenance and scope
Hongju Liu is the project initiator. Credit each work's author or authors
as listed in the record and retain its attribution and license notices.
The original record terms, component licenses, third-party rights and
exceptions continue to apply. This compilation grants no additional rights.
A record-level license alone does not override a specific component notice.
Published files may retain historic build paths, citations and public author
contact details. No local path from the new assembly is required for reuse.

The catalog records AI assistance for the studies. AI tools also assisted
with this inventory, archive assembly and quality checks. These materials
are noncanonical and have no authority to change the three fixed Bitcoin
originals or the historical Chronicle. They do not amend earlier deposits.
""".encode()
    m['SHA256SUMS']=''.join(v.sha(m[x])+'  '+x+'\n'for x in sorted(m)).encode()
    result=v.verify(m);data=tar(m)
    with tarfile.open(mode='r:gz',fileobj=io.BytesIO(data)) as t:
        unpacked={x.name.removeprefix('Research-Corpus/'):t.extractfile(x).read() for x in t}
        v.need(unpacked==m,'tar roundtrip')
    out.mkdir(parents=True,exist_ok=True);fn='Research-Corpus.tar.gz';target=out/fn
    result.update(archive=fn,archive_bytes=len(data),archive_sha256=v.sha(data),archive_members=len(m))
    target.write_bytes(data);(out/(fn+'.sha256')).write_text(v.sha(data)+'  '+fn+'\n')
    (out/'summary.json').write_bytes(dump(result));print(json.dumps(result,sort_keys=True))
if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--collection',type=Path,default=Path(os.environ.get('RUNNER_TEMP','.'))/'collection')
    parser.add_argument('--output',type=Path,default=here)
    args=parser.parse_args();build(args.collection,args.output)
