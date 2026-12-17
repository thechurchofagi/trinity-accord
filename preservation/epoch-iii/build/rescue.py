"""Retrieve version records and the few missing attachments for local recovery.
Public unauthenticated requests only. Output in runner's temporary directory.
"""
import base64,hashlib,json,lzma,os,time,urllib.parse,urllib.request,urllib.error
from pathlib import Path
root=Path(os.environ['RUNNER_TEMP'])/'collection'
records=root/'receipts';assets=root/'assets'
for d in [records,assets]:d.mkdir(parents=True,exist_ok=True)
def write(path,data):path.write_text(json.dumps(data,indent=1,ensure_ascii=False)+'\n')
def check(cond,why):
 if not cond:raise ValueError(why)
src=json.loads(lzma.decompress(base64.b64decode(Path(__file__).with_name('sources.b64.txt').read_bytes())))
catalog=json.loads(src['catalog'])['works'];files=[];results=[];errors=[]
last=0
def get(url):
 global last
 for retry in range(3):
  time.sleep(max(0,last+1.3-time.monotonic()))
  last=time.monotonic()
  try:
   req=urllib.request.Request('https://zenodo.org/api/records/'+url,headers={'User-Agent':'Trinity-Accord-preservation/1.0'})
   with urllib.request.urlopen(req,timeout=60) as resp:
    data=resp.read(120000001);check(len(data)<=120000000,'oversize');return data
  except (OSError,urllib.error.URLError) as e:
   if retry==2 or getattr(e,'code',0) in (404,403,410):raise
   time.sleep(5+retry*10)
for w in sorted(catalog,key=lambda x:(not x['work_id'].startswith('TA-TR-'),x['work_id'])):
 k=w['work_id'];doi=w['doi'];rid=doi.split('.')[-1]
 try:
  check(rid.isdigit(),'record id')
  d=json.loads(get(rid));md=d['metadata']
  check(d['doi'].lower()==doi.lower() and str(d['id'])==rid and d.get('is_published',True) and d.get('submitted',True) and md['access_right']=='open','version/access')
  record=dict(id=k,doi=doi,title=md['title'],version=md.get('version'),date=md.get('publication_date'),license=md.get('license'),creator_names=[i['name'] for i in md.get('creators',[])],files=[{q:x[q] for q in ['key','checksum','size']} for x in d['files']])
  results.append(record);write(records/'records.json',results)
  check(len(record['files'])==w['public_file_count'],'count')
  check(any(x['key']==w['pdf_filename']for x in record['files']),'preferred pdf')
  for x in record['files']:
   n=x['key'];check(n==Path(n).name and n not in ('.','..',''),'file name')
   prior=src['works'][k]['files'].get(n)
   if prior and prior['evidence']!='receipt_only':continue
   b=get(rid+'/files/'+urllib.parse.quote(n,safe='')+'/content')
   cs=hashlib.md5(b).hexdigest();sha=hashlib.sha256(b).hexdigest()
   check(len(b)==x['size'] and x['checksum']=='md5:'+cs,'identity')
   if prior:check(prior['sha256']==sha,'prior SHA-256')
   (assets/sha).write_bytes(b)
   files.append(dict(id=k,doi=doi,filename=n,bytes=len(b),md5=cs,sha256=sha))
  print(k,'OK',flush=True)
 except Exception as exc:
  errors.append([k,type(exc).__name__,str(getattr(exc,'code',''))]);print(k,'failed',errors[-1],flush=True)
write(records/'files.json',files);write(records/'errors.json',errors)
print('Metadata records',len(results),'additional objects',len(files),'errors',len(errors))
check(len(results)==44 and len(files)==9 and not errors,'review required')
