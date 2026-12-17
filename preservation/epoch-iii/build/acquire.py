"""Read public version records, match bytes from source or request missing files."""
import base64,hashlib,json,time,urllib.request,urllib.parse,urllib.error,sys,re,subprocess,os,collections
from pathlib import Path
def sh(*cmd):return subprocess.check_output(cmd)
def load(f):return json.loads(Path(f).read_bytes())
def dump(f,d):Path(f).write_text(json.dumps(d,indent=1,ensure_ascii=False)+'\n')
def check(v,why):
 if not v:raise RuntimeError(why)
def sha(b):return hashlib.sha256(b).hexdigest()
base=Path(__file__).resolve().parent
src=Path('research')
catalog=load('api/research-catalog.v1.json')['works']
expected=load(base/'expected.json')
branches=load(base/'branches.json')
work=Path(os.environ['RUNNER_TEMP'])/'collection'
assets=work/'assets'
assets.mkdir(parents=True,exist_ok=True)
meta=work/'receipts'
meta.mkdir(exist_ok=True)
index={}
def cache(b):
 k=(len(b),hashlib.md5(b).hexdigest())
 if k not in index:
  q=assets/sha(b)
  q.write_bytes(b)
  index[k]=q
for p in src.rglob('*'):
 if p.is_file():
  cache(p.read_bytes())
  if p.name=='arweave-bundle.json':
   for item in load(p)['files']:
    b=base64.b64decode(item['base64'])
    check(sha(b)==item['sha256'],'embedded hash')
    cache(b)
for id,ref in branches.items():
 try:
  subprocess.run(['git','fetch','--quiet','--no-tags','--depth=1','https://github.com/thechurchofagi/trinity-accord.git',ref],check=True,timeout=120)
  for entry in sh('git','ls-tree','-rz',ref,'research').split(b'\0'):
   if not entry:continue
   h=entry.split(b'\t')[0].split()[2].decode()
   if h in globals().setdefault('seen',set()):continue
   seen.add(h)
   cache(sh('git','cat-file','blob',h))
 except Exception as e:print('branch unavailable',id,type(e).__name__)
print('Local sources indexed',len(index),flush=True)
last=0
def fetch(s):
 global last
 for trial in range(4):
  time.sleep(max(0,1.2+last-time.monotonic()))
  last=time.monotonic()
  try:
   req=urllib.request.Request('https://zenodo.org/api/records/'+s,headers={'User-Agent':'Trinity-Accord-reproducibility-audit/1.0'})
   with urllib.request.urlopen(req,timeout=70) as r:return r.read(120000000)
  except Exception as e:
   print('GET',s,getattr(e,'code','transport'),flush=True)
   if trial==3 or getattr(e,'code',0) in [403,404,410]:raise
   time.sleep(10*(trial+1))
summary=[];files=[];errors=[]
for w in reversed(catalog):
 k=w['work_id'];doi=w['doi'];rid=doi.split('.')[-1]
 try:
  d=json.loads(fetch(rid));md=d['metadata']
  check(d['doi'].lower()==doi.lower() and str(d['id'])==rid and d.get('is_published',True) and d.get('submitted',True) and md['access_right']=='open','version/access')
  record=dict(id=k,doi=doi,title=md['title'],version=md.get('version'),date=md.get('publication_date'),license=md.get('license'),creator_names=[i['name'] for i in md.get('creators',[])],files=[{q:x[q] for q in ['key','checksum','size']} for x in d['files']])
  summary.append(record)
  dump(meta/'records.json',summary)
  for x in record['files']:
   n=x['key']
   check(Path(n).name==n and n not in ['','.','..'],'file path')
   checksum=x['checksum'].split(':')[-1]; ident=(x['size'],checksum)
   p=index.get(ident)
   if not p:
    buf=fetch(rid+'/files/'+urllib.parse.quote(n,safe='')+'/content')
    cache(buf);p=index.get(ident)
   check(p is not None,'MD5 and size')
   files.append(dict(id=k,doi=doi,filename=n,bytes=ident[0],md5=checksum,sha256=p.name))
   if n==w['pdf_filename']:check(p.name==expected[k],'preferred PDF differs')
  check(len(record['files'])==w['public_file_count'],'file count')
  check(any(x['key']==w['pdf_filename'] for x in record['files']),'PDF absent')
  print(k,len(record['files']),record['license'],'OK',flush=True)
 except Exception as e:
  errors.append([k,type(e).__name__,str(e)[:140]])
  print(errors[-1],flush=True)
dump(meta/'errors.json',errors)
dump(meta/'files.json',files)
for p in assets.iterdir():
 if p.name not in {i['sha256'] for i in files}:p.unlink()
print('Totals',len(summary),len(files),len(list(assets.iterdir())),sum(x['bytes'] for x in files),len(errors))
check(not errors and len(files)==449 and len(summary)==44,'need review')
