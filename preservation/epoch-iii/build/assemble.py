"""Re-create the corpus from previously verified Git objects and nine public supplemental files."""
from pathlib import Path
import hashlib,base64,tarfile,lzma,json,sys,shutil,subprocess
here=Path(__file__).resolve().parent
work=Path(sys.argv[1]);stage=work/'staged'
collection=work/'collection';assets=collection/'assets';receipts=collection/'receipts'
assets.mkdir(parents=True,exist_ok=True);receipts.mkdir(exist_ok=True)
src=json.loads(lzma.decompress(base64.b64decode((here/'sources.b64.txt').read_bytes())))
for f in ('records.json','files.json'):
 (receipts/f).write_bytes(lzma.decompress((here/(f+'.xz')).read_bytes()))
want={}
for w in src['works'].values():
 for n,item in w['files'].items():
  if item['evidence'] in ['git_blob','embedded_pdf']:want[item['git_blob']]=item
  elif item['evidence']=='receipt_reconstruction':
   (assets/item['sha256']).write_bytes(''.join(w['files'][x]['sha256']+'  '+x+'\n' for x in item['order']).encode())
  else:
   if item['evidence']!='receipt_only':raise ValueError('unknown acquisition type')
   shutil.copy(work/'early'/item['sha256'],assets/item['sha256'])
def add(b):
 oid=hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
 item=want.pop(oid,None)
 if item is not None:
  if item['evidence']=='embedded_pdf':
   b=base64.b64decode(next(x['base64']for x in json.loads(b)['files']if x['path']==item['embedded_path']))
  if hashlib.sha256(b).hexdigest()!=item['sha256']:raise ValueError('input integrity')
  (assets/item['sha256']).write_bytes(b)
for p in (here.parent/'source-objects').iterdir():add(p.read_bytes())
paths={x['path']for x in want.values()}
with tarfile.open(stage/'Source-Snapshot.tar.gz','r:gz')as f:
 for x in f:
  if x.name in paths:add(f.extractfile(x).read())
if want:raise ValueError('missing research objects '+str(len(want)))
subprocess.run([sys.executable,'-IB',here/'build.py','--collection',collection,'--output',work/'research'],check=True)
shutil.copy(work/'research/Research-Corpus.tar.gz',stage/'Research-Corpus.tar.gz')
for f in (here.parent/'supplement').iterdir():shutil.copy(f,stage/f.name)
for n,row in json.loads((here/'accepted.json').read_bytes())['files'].items():
 p=stage/n
 with p.open('rb')as f:
  if hashlib.file_digest(f,'sha256').hexdigest()!=row['sha256']:raise ValueError(n+' content')
print('All candidate bytes confirmed',flush=True)
