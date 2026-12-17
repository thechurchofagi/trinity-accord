"""Upload one fixed candidate, reconcile by digest and confirm a full authenticated download."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from dataverse import *
import secrets,datetime
target=read(ROOT/'target.json')
i=target['id'];pid=target['pid']
check(i==14560127 and pid=='doi:10.7910/DVN/MGYOIO' and target['source']==SOURCE,'target settings')
def query(op):return '/api/datasets/:persistentId/'+op+'?'+urllib.parse.urlencode({'persistentId':pid})
def digest(p):
 with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def stamp():return datetime.datetime.now(datetime.timezone.utc).isoformat()
def credentials():
 account()
 check(old()==target['prior'],'protected inventory drift')
def remote(strict=True):
 v,state=snapshot(i,pid)
 if strict:check(state=='DRAFT','not editable: '+state)
 result={}
 for x in v.get('files',[]):
  df=x['dataFile'];name=df['filename']
  check(not x.get('directoryLabel') and name not in result and not x.get('restricted') and not df.get('restricted'),'unexpected path or access')
  c=df['checksum'];check(c['type'].upper().replace('-','')=='SHA256','remote digest type')
  result[name]=dict(bytes=df['filesize'],sha256=c['value'],id=df['id'])
 return result,state
def checkset(actual,expected,full=False):
 check(set(actual)<=set(expected),'unexpected file')
 if full:check(set(actual)==set(expected),'coverage mismatch')
 for name,x in actual.items():
  check(x['bytes']==expected[name]['bytes'] and x['sha256']==expected[name]['sha256'],'remote mismatch: '+name)
def checkurl(url):
 o=urllib.parse.urlsplit(url);host=o.hostname or ''
 check(o.scheme=='https' and (host=='dataverse.harvard.edu' or host.endswith('.amazonaws.com')) and not o.username,'storage host')
def readback(fid,entry,public=False):
 for j in range(4):
  try:
   url=SERVER+'/api/access/datafile/'+str(int(fid))+'?format=original'
   req=urllib.request.Request(url,headers={} if public else headers())
   try:res=opener.open(req,timeout=180)
   except urllib.error.HTTPError as e:
    if e.code not in (301,302,303,307,308):raise
    loc=e.headers['Location'];checkurl(loc)
    res=opener.open(urllib.request.Request(loc),timeout=420)
   h=hashlib.sha256();n=0
   with res:
    check(res.status==200,'readback status')
    while b:=res.read(4*1024*1024):
     n+=len(b);check(n<=entry['bytes'],'oversize');h.update(b)
   check(n==entry['bytes'] and h.hexdigest()==entry['sha256'],'readback identity')
   return
  except Exception as e:
   if j==3:raise RuntimeError('readback failed '+str(fid)+' code '+str(getattr(e,'code',0))) from None
   time.sleep(3*(j+1))
def put(url,body):
 checkurl(url)
 fields=urllib.parse.parse_qs(urllib.parse.urlsplit(url).query)
 hs={'Content-Length':str(len(body))}
 if 'x-amz-tagging' in ';'.join(fields.get('X-Amz-SignedHeaders',fields.get('x-amz-signedheaders',[]))).lower().split(';'):hs['x-amz-tagging']='dv-state=temp'
 for j in range(4):
  try:
   with opener.open(urllib.request.Request(url,data=body,headers=hs,method='PUT'),timeout=500) as r:
    check(r.status in (200,201,204),'storage PUT');return r.headers.get('ETag')
  except Exception as e:
   if j==3:raise RuntimeError('storage error '+str(getattr(e,'code',0))) from None
   time.sleep(4*(j+1))
def upload(p,entry):
 size=entry['bytes']
 alloc=api(query('uploadurls')+'&size='+str(size))
 sid=alloc['storageIdentifier'];check(bool(sid),'allocation')
 if alloc.get('url'):put(alloc['url'],p.read_bytes())
 else:
  step=int(alloc['partSize']);need=alloc['urls'];tags={}
  check(step>0,'part size')
  with p.open('rb') as f:
   for j in range(1,len(need)+1):
    b=f.read(step);check(b,'short source')
    tag=put(need[str(j)],b);check(tag,'part ETag')
    tags[str(j)]=tag
   check(f.tell()==size,'multipart extent')
  u=urllib.parse.urljoin(SERVER+'/',alloc['complete'])
  check(u.startswith(SERVER+'/api/'),'completion host')
  api(u[len(SERVER):],'PUT',tags)
 meta=dict(description=entry['description']+' SHA-256 '+entry['sha256']+'.',categories=['Data'],restrict='false',directoryLabel='',storageIdentifier=sid,fileName=p.name,mimeType='application/octet-stream',fileSize=size,checksum={'@type':'SHA-256','@value':entry['sha256']})
 delim='Harvard'+secrets.token_hex(15)
 payload=('--'+delim+'\r\nContent-Disposition: form-data; name="jsonData"\r\n\r\n'+json.dumps(meta,ensure_ascii=False)+'\r\n--'+delim+'--\r\n').encode()
 try:api(query('add'),'POST',data=payload,kind='multipart/form-data; boundary='+delim)
 except RuntimeError as e:print('Checking registration state once',p.name,str(e),flush=True)
def transfer(folder,manifest):
 check(manifest in ("accepted.json","evidence.json"),"approved stage")
 expect=read(ROOT/manifest)
 check(expect['pid']==pid and expect['source']==SOURCE and expect['cold_recovery']=='pass','fixed candidate')
 entries=expect['files'];check(set(entries)=={p.name for p in folder.iterdir()},'local coverage')
 for n,entry in entries.items():
  p=folder/n
  check(p.is_file() and not p.is_symlink() and p.parent==folder and p.stat().st_size==entry['bytes'] and digest(p)==entry['sha256'],'local '+n)
 credentials();current,_=remote();checkset(current,entries)
 cap=quota(i);limits=cap.get('uploadlimits')
 check(isinstance(limits,dict),'target upload limit query failed')
 lim=limits.get('uploadLimits',{})
 check(lim.get('numberOfFilesRemaining',10000)>=len(entries)-len(current),'file limit')
 check(lim.get('storageQuotaRemaining',10**12)>=sum(v['bytes']for k,v in entries.items() if k not in current),'space limit')
 record=dict(pid=pid,id=i,source=SOURCE,started=stamp(),prior=target['prior'],capacity=cap,candidate_sha256=digest(ROOT/manifest),files={},submitted=False)
 path=Path(os.environ['RUNNER_TEMP'])/'epoch3-upload.json';save(path,record)
 for n in sorted(entries,key=lambda n:entries[n]['bytes']):
  if n not in current:
   print('Adding',n,entries[n]['bytes'],flush=True)
   upload(folder/n,entries[n]);current,_=remote();checkset(current,entries)
  check(n in current,'missing registration '+n)
  readback(current[n]['id'],entries[n])
  record['files'][n]={**current[n],'readback':'pass','checked':stamp()};save(path,record)
  print('SHA256 READBACK PASS',n,flush=True)
 actual,state=remote();checkset(actual,entries,True)
 check(old()==target['prior'],'previous datasets')
 record.update(state=state,finished=stamp(),full_download='pass',file_count=len(entries),bytes=sum(x['bytes'] for x in entries.values()))
 save(path,record);print('Readback completed',manifest,pid,len(entries),record['bytes'],flush=True)
if __name__=='__main__':transfer(Path(sys.argv[1]),sys.argv[2])
