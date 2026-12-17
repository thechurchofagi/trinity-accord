"""Recover early public attachments using their actual release keys and independent hashes."""
from pathlib import Path
import urllib.request,urllib.parse,os,json,hashlib,time,concurrent.futures,threading
root=Path(os.environ['RUNNER_TEMP'])/'early'
root.mkdir(exist_ok=True)
meta=Path('research/editorial-supplement/2026-09-19/metadata-links')
def get(t):
 r,x=t
 uri=x['name'];key=urllib.parse.quote(uri,safe='')
 alt=urllib.parse.quote(uri,safe='/')
 urls=['https://zenodo.org/api/records/'+r+'/files/'+key+'/content','https://zenodo.org/records/'+r+'/files/'+key+'?download=1']
 if alt!=key:urls+=['https://zenodo.org/api/records/'+r+'/files/'+alt+'/content','https://zenodo.org/records/'+r+'/files/'+alt+'?download=1','https://api.github.com/repos/thechurchofagi/trinity-accord/zipball/ta-tr-2026-01-v1.1-zenodo']
 for url in urls:
  try:
   req=urllib.request.Request(url,headers={'User-Agent':'Trinity-Accord-deposit-verification/1.0'})
   with urllib.request.urlopen(req,timeout=35) as f:
    b=f.read(x['bytes']+1)
   if len(b)!=x['bytes'] or hashlib.sha256(b).hexdigest()!=x['sha256']:
    print('different bytes',r,uri,flush=True);continue
   (root/x['sha256']).write_bytes(b)
   print('pass',r,uri,len(b),flush=True)
   return [r,uri,x['sha256'],len(b),url]
  except Exception as e:
   print('source response',r,uri,type(e).__name__,getattr(e,'code',''),flush=True)
   time.sleep(4)
 return [r,uri,None]
todo=[]
for r in ['21699878','21900592','22761411']:
 m=json.loads((meta/(r+'.json')).read_bytes())
 for x in m['before_files']:
  if (r=='21699878' and x['name'].endswith('.zip')) or (r=='21900592' and not x['name'].endswith('.pdf')) or (r=='22761411' and x['name'].endswith('.zip')):todo.append((r,x))
with concurrent.futures.ThreadPoolExecutor(max_workers=2) as p:
 results=list(p.map(get,todo))
(root/'download.json').write_text(json.dumps(results,indent=2)+'\n')
if len(results)!=9 or any(not r[2] for r in results):raise ValueError('incomplete early files')
