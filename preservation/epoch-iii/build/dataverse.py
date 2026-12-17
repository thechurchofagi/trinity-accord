"""Harvard Dataverse Epoch III. Metadata and authenticated, read-only checks."""
import hashlib,json,os,time,urllib.request,urllib.parse,urllib.error,sys,re
from pathlib import Path
SERVER='https://dataverse.harvard.edu'
ROOT=Path(__file__).resolve().parent
TITLE='Trinity Accord — Chronicle Provenance, Research Corpus and Offline Verification Data · Preservation Epoch III'
OLD={14153533:('doi:10.7910/DVN/YUCG12',13),14229992:('doi:10.7910/DVN/W9Y3IV',419)}
TERMS_SHA='881ee6b94f3fddaa53d66bcd5c64d6510a6fdf9ce0a7d61bca0ba72555dd361c'
SOURCE='26a2f3af1d2b8c2c50bebf54f365cdd89e713e0c'
def sha(b):return hashlib.sha256(b).hexdigest()
def check(b,label):
 if not b:raise RuntimeError(label)
def read(p):return json.loads(Path(p).read_bytes())
def save(p,v):Path(p).write_text(json.dumps(v,ensure_ascii=False,indent=2)+'\n')
def terms():
 b=Path('preservation/epoch-ii/HARVARD-TERMS-OF-USE.txt').read_bytes()
 check(sha(b)==TERMS_SHA,'terms fingerprint')
 return b.decode().strip()
def desc():return (ROOT/'description.txt').read_text().strip()
def meta(name,v,c='primitive',m=False):
 return dict(typeName=name,value=v,typeClass=c,multiple=m)
def compound(name,k,vs):return meta(name,[{k:meta(k,x)} for x in vs],'compound',True)
def metadata(user):
 fields=[meta('title',TITLE),compound('author','authorName',['Liu, Hongju']),
 meta('datasetContact',[{k:meta(k,user[uk]) for k,uk in [('datasetContactName','displayName'),('datasetContactEmail','email')]}],'compound',True),
 compound('dsDescription','dsDescriptionValue',[desc()]),
 meta('subject',['Arts and Humanities','Computer and Information Science','Social Sciences'],'controlledVocabulary',True),
 compound('keyword','keywordValue',['digital preservation','provenance','event logs','reproducible research','human-AI collaboration','Ethereum','Bitcoin','Trinity Accord']),
 compound('producer','producerName',['Trinity Accord project']),meta('productionDate','2026-12-17'),
 meta('language',['English','Chinese'],'controlledVocabulary',True),
 meta('relatedMaterial',['https://doi.org/'+i for i in ['10.7910/DVN/YUCG12','10.7910/DVN/W9Y3IV','10.5281/zenodo.25320371','10.5281/zenodo.25317834']]+['https://github.com/thechurchofagi/trinity-accord/tree/'+SOURCE],m=True)]
 return {'datasetVersion':{'metadataBlocks':{'citation':{'displayName':'Citation Metadata','fields':fields}}}}
class NoRedirect(urllib.request.HTTPRedirectHandler):
 def redirect_request(self,*args,**kw):return None
opener=urllib.request.build_opener(NoRedirect())
def headers():
 token=os.environ.get('HD_API_TOKEN','').strip()
 check(token,'Harvard integration not configured')
 return {'X-Dataverse-key':token,'User-Agent':'Trinity-Accord-Dataverse-Preservation/3.0'}
def api(path,method='GET',obj=None,data=None,kind='application/json',timeout=180):
 check(path.startswith('/api/') and '..' not in path,'invalid endpoint')
 if method!='GET':
  for i,(p,_) in OLD.items():check(str(i) not in path and p not in urllib.parse.unquote(path),'protected dataset')
 if obj is not None:data=json.dumps(obj,ensure_ascii=False).encode()
 req=urllib.request.Request(SERVER+path,data=data,headers={**headers(),'Accept':'application/json','Content-Type':kind},method=method)
 retries=4 if method=='GET' else 1
 for j in range(retries):
  try:
   with opener.open(req,timeout=timeout) as r:info=json.load(r)
   check(info.get('status')=='OK','API status')
   return info.get('data')
  except Exception as e:
   code=getattr(e,'code',0)
   if code in (400,401,403,404,409) or j==retries-1:raise RuntimeError(method+' '+path.split('?')[0]+' response '+str(code)) from None
   time.sleep(3*(j+1))
def ident(data):
 return data['protocol']+':'+data['authority']+'/'+data['identifier']
def account():
 u=api('/api/users/:me')
 check(u.get('identifier')=='@Hongju' and u.get('displayName') and '@' in u.get('email',''),'depositor identity')
 return u
def old():
 out=[]
 for i,(p,n) in OLD.items():
  d=api('/api/datasets/'+str(i));v=d['latestVersion']
  check(ident(d)==p and d['id']==i and v['versionState']=='RELEASED' and (v['versionNumber'],v['versionMinorNumber'])==(1,0) and len(v['files'])==n,'frozen source check')
  items=sorted((x['dataFile']['id'],x['dataFile']['filesize'],x['dataFile']['checksum']['value']) for x in v['files'])
  out.append(dict(pid=p,version='1.0',files=n,inventory_sha256=sha(json.dumps(items).encode())))
 return out
def field(v,name):return next((x['value'] for x in v['metadataBlocks']['citation']['fields'] if x['typeName']==name),None)
def snapshot(i,p,strict=True):
 check(type(i)==int and i>0 and i not in OLD and re.fullmatch('doi:10.7910/DVN/[A-Z0-9]+',p) and p not in [a for a,_ in OLD.values()],'invalid target')
 d=api('/api/datasets/'+str(i));v=d['latestVersion']
 check(d['id']==i and ident(d)==p and field(v,'title')==TITLE,'target identity')
 check(field(v,'author')[0]['authorName']['value']=='Liu, Hongju','author')
 check(field(v,'dsDescription')[0]['dsDescriptionValue']['value'].strip()==desc(),'description')
 if strict:check((v.get('termsOfUse') or '').strip()==terms(),'custom terms')
 locks=api('/api/datasets/'+str(i)+'/locks') or []
 state='InReview' if any(x.get('lockType')=='InReview' for x in locks) else v['versionState']
 return v,state
def quota(i):
 out={}
 for q in ['uploadlimits','storage/quota?showInherited=true','storage/use']:
  try:
   v=api('/api/datasets/'+str(i)+'/'+q)
   def trim(d):
    if isinstance(d,dict):return {k:trim(v) for k,v in d.items() if not isinstance(v,str) or v.isdecimal()}
    return d if isinstance(d,(int,bool)) or str(d).isdecimal() else None
   out[q]=trim(v)
  except RuntimeError:out[q]='unavailable'
 print('Target capacity',json.dumps(out)[:500],flush=True)
 return out
def draft():
 out=Path(os.environ['RUNNER_TEMP'])/'epoch3-draft.json'
 u=account()
 before=old()
 print('Authenticated, both old inventories confirmed',flush=True)
 check(api('/api/dataverses/harvard/userPermissions').get('canAddDataset') is True,'collection permission')
 items=api('/api/search?'+urllib.parse.urlencode({'q':'title:"'+TITLE+'"','type':'dataset','per_page':100}))
 check('items' in items and items['total_count']<=100,'incomplete search')
 found=[x for x in items['items'] if x.get('name')==TITLE]
 check(len(found)<2,'multiple existing datasets')
 if found:
  i=int(found[0]['entity_id']);p=found[0]['global_id'];action='recovered'
 else:
  created=api('/api/dataverses/harvard/datasets','POST',metadata(u))
  i=created['id'];p=created.get('persistentId') or created['persistentIdentifier'];action='created'
 record=dict(action=action,id=i,pid=p,title=TITLE,source=SOURCE,prior=before)
 save(out,record);print('Dataset',i,p,action,flush=True)
 v,state=snapshot(i,p,False)
 check(state=='DRAFT' and not (v.get('files') or []),'not an empty draft')
 if (v.get('termsOfUse') or '').strip()!=terms():
  api('/api/datasets/'+str(i)+'/license','PUT',{'customTerms':{'termsOfUse':terms()}})
 v,state=snapshot(i,p)
 check(state=='DRAFT' and not v.get('files') and before==old(),'draft/frozen checks')
 record.update(state=state,files=0,custom_terms_sha256=sha(terms().encode()),description_sha256=sha(desc().encode()),capacity=quota(i))
 save(out,record)
 print('Metadata, custom terms and frozen datasets PASS',flush=True)
if __name__=='__main__':
 check(os.environ.get('GITHUB_RUN_ATTEMPT')=='1','no automatic draft retries')
 draft()
