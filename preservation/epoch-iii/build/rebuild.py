#!/usr/bin/env python3
"""Rebuild both pinned portable ZIPs, then the English documented tarball. Uses only public downloads."""
import argparse, concurrent.futures, gzip, hashlib, io, json, lzma, tarfile, tempfile, time, urllib.request, zipfile
from pathlib import Path, PurePosixPath
from urllib.parse import urlparse

BASE='https://github.com/thechurchofagi/trinity-accord/releases/download/'
TAG='chronicle-sidechain-evidence-v2-f64cc872b3b5'
PTAG='chronicle-polygon-ethereum-settlement-v1-f64cc872b3b5'
OLD='Trinity-Accord-Chain-Verification-20261216.zip'
KIT='Trinity-Accord-Four-Chains-Offline-20261217.zip'
OUT='Four-Chain-Offline.tar.gz'
HASH={
 OLD:'2369e9d615b1c4d58e4ddebade7272444e6542d3a9035d3f9a268b923e4d3be9',
 KIT:'29a3ddfb606ab71af3c35762a0c9fba2672c283d5b6f10d896abf06747a17825',
 OUT:'d01b12e56a2fd24f884ca6abe6a85a8232a8d5c3ed5199cbc3870b2f80513d0c'}
DATA='cd833273dfbfa42544e92dcdbb976540bb394df318076e076e795a9c06d1858e'
def sha(data):return hashlib.sha256(data).hexdigest()
def require(ok,label):
    if not ok:raise ValueError(label)
def inputs():
    d=Path(__file__).with_name('replay-data.xz').read_bytes()
    require(sha(d)==DATA,'recipe checksum')
    header,raw=lzma.decompress(d).split(b'\n',1)
    recipe=json.loads(header)
    for m in [recipe['archive'],recipe['inner']['embedded'],recipe['outer']['embedded']]:
        for name,(start,n) in list(m.items()):m[name]=raw[start:start+n]
    return recipe

def request(url):
    return urllib.request.urlopen(urllib.request.Request(url,headers={'User-Agent':'Trinity-Accord-preservation-replay/1.0'}),timeout=180)
def fetch(urls,dest,expected):
    if dest.is_file() and digest(dest)==expected:return dest
    for attempt in range(2):
        for url in urls:
            try:
                with request(url) as res, dest.open('wb') as f:
                    while chunk:=res.read(1024*1024):f.write(chunk)
                require(digest(dest)==expected,'digest')
                return dest
            except Exception as exc:
                print('Retrying',dest.name,type(exc).__name__,flush=True)
        time.sleep(1+attempt)
    raise RuntimeError('Could not retrieve verified '+dest.name)
def digest(path):
    with path.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()

def wheels(material,cache):
    specs=json.loads(material['Wheel-Inventory.json'])
    def load(spec):
        dest=cache/spec['wheel']
        if not dest.exists() or digest(dest)!=spec['sha256']:
            meta='https://pypi.org/pypi/{name}/{version}/json'.format(**spec)
            for attempt in range(3):
                try:
                    with request(meta) as r:urls=json.load(r)['urls']
                    break
                except Exception:
                    if attempt==2:raise
                    time.sleep(2)
            url,=[u['url'] for u in urls if u['filename']==dest.name and u['digests']['sha256']==spec['sha256']]
            require(urlparse(url).scheme=='https' and urlparse(url).hostname=='files.pythonhosted.org','wheel source')
            fetch([url],dest,spec['sha256'])
        return 'packages/'+dest.name,dest.read_bytes()
    with concurrent.futures.ThreadPoolExecutor(4) as pool:return dict(pool.map(load,specs))

def project(idx,index,source):
    mapping={a['asset_id']:'network/'+a['chain']['name']+'/'+a['origin']['transaction_hash']+'.json' for a in json.loads(index)['records']}
    require(len(mapping)==217 and set(mapping.values())<=set(idx),'sidechain index')
    result={}
    fields=('asset_id','transaction_index','block_header_rlp','transaction_proof_nodes_rlp','receipt_proof_nodes_rlp')
    with tarfile.open(source,'r|gz',bufsize=1024*1024) as archive:
        for t in archive:
            if not t.isfile() or not t.name.endswith('/witness.json') or '/l2/' not in '/'+t.name:continue
            require(t.size<100*1024*1024,'witness size')
            w=json.load(archive.extractfile(t))
            n=mapping[w['asset_id']]
            data=json.dumps({k:w[k] for k in fields},separators=(',',':')).encode()
            require(sha(data)==idx[n],n)
            result[n]=data
    require(len(result)==217,'incomplete witness recovery')
    return result

def network(idx,cache):
    source=fetch([BASE+TAG+'/'+TAG+'.tar.gz',
        'https://zenodo.org/api/records/22012616/files/'+TAG+'.tar.gz/content',
        'https://dataverse.harvard.edu/api/access/datafile/14230055'],cache/(TAG+'.tar.gz'),
        '64152b7fc861dbf8aa9cec447ab7078a6a815136ccfc1b9bb0285aaca2ff1572')
    index=fetch([BASE+TAG+'/SIDECHAIN-NFT-IDENTITY-INDEX.json',
        'https://dataverse.harvard.edu/api/access/datafile/14230043'],cache/'index.json',idx['network/index.json']).read_bytes()
    polygon=fetch([BASE+PTAG+'/POLYGON-ETHEREUM-SETTLEMENT.json',
        'https://dataverse.harvard.edu/api/access/datafile/14230034'],cache/'polygon.json',idx['network/polygon.json']).read_bytes()
    return {'network/index.json':index,'network/polygon.json':polygon,**project(idx,index,source)}

def recover(recipe,repo):
    files=recipe['embedded'].copy()
    for dest,source in recipe['from_snapshot'].items():
        p=repo/source
        require(p.is_file() and not p.is_symlink() and p.resolve().is_relative_to(repo.resolve()),source)
        files[dest]=p.read_bytes()
    return files

def add_zip(title,files,dates):
    count=845 if dates else 223
    require(len(files)==count-1,title+' count')
    files['SHA256SUMS.txt']=''.join(sha(files[n])+'  '+n+'\n' for n in sorted(files,key=PurePosixPath)).encode()
    buffer=io.BytesIO()
    with zipfile.ZipFile(buffer,'w') as z:
        for j,n in enumerate(sorted(files,key=PurePosixPath)):
            timestamp=(2026,12,15,*dates[j]) if dates else (2026,12,17,8,0,0)
            info=zipfile.ZipInfo(n,timestamp)
            info.create_system=3
            info.external_attr=0o100644<<16
            method=zipfile.ZIP_STORED if not dates and n.endswith(('.zip','.whl','.xz','.gz')) else zipfile.ZIP_DEFLATED
            z.writestr(info,files[n],compress_type=method,compresslevel=5 if dates else 6)
    data=buffer.getvalue()
    print(title,len(data),sha(data),flush=True)
    require(sha(data)==HASH[title],title+' did not match the prior ZIP')
    return data

def bundle(files):
    result=io.BytesIO()
    with gzip.GzipFile(fileobj=result,mode='wb',mtime=0,filename='',compresslevel=6) as stream,tarfile.open(fileobj=stream,mode='w',format=tarfile.USTAR_FORMAT) as tf:
        for n,raw in sorted(files.items()):
            info=tarfile.TarInfo('Four-Chain-Offline/'+n)
            info.mode=0o644
            info.mtime=1797465600
            info.size=len(raw)
            tf.addfile(info,io.BytesIO(raw))
    data=result.getvalue()
    print(OUT,len(data),sha(data),flush=True)
    require(sha(data)==HASH[OUT],'tarball identity')
    return data

def build(config,repo,out,cache):
    cache.mkdir(parents=True,exist_ok=True)
    inner=recover(config['inner'],repo)
    inner.update(network(config['projection'],cache))
    outer=recover(config['outer'],repo)
    outer['original/'+OLD]=add_zip(OLD,inner,config['zip_dates'])
    del inner
    material=config['archive']
    outer.update(wheels(material,cache))
    material[KIT]=add_zip(KIT,outer,None)
    out.mkdir(exist_ok=True,parents=True)
    (out/OUT).write_bytes(bundle(material))

if __name__=='__main__':
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--repo',type=Path,required=True,help='Full project tree at commit 26a2f3af1d2b8c2c50bebf54f365cdd89e713e0c')
    ap.add_argument('--out',type=Path,required=True)
    ap.add_argument('--cache',type=Path)
    args=ap.parse_args()
    with tempfile.TemporaryDirectory() as d:build(inputs(),args.repo,args.out,args.cache or Path(d))
