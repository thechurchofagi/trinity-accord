"""Create a complete, source-only snapshot and the auditable comparison tables."""
import subprocess,sys,json,lzma,hashlib,tarfile,gzip,io,runpy,os,shutil,collections
from pathlib import Path
here=Path(__file__).resolve().parent
helper=runpy.run_path(str(here/'restore-source.py'))
tree=helper['tree'];git=helper['git'];need=helper['need'];sha=lambda b:hashlib.sha256(b).hexdigest()
data=json.loads(lzma.decompress((here/'baseline.json.xz').read_bytes()))
baseline={p:tuple(item)for p,*item in data['files']}
need(len(baseline)==6423 and tree(baseline)=='4474b90825253c41bf2e4159c76fde4b4f07b241','baseline')
def build(src,out):
 out.mkdir(exist_ok=True,parents=True)
 def dump(name,o):(out/name).write_text(json.dumps(o,ensure_ascii=False,indent=1)+'\n')
 ref=helper['COMMIT'];files={};sums={};gs=lambda *a:subprocess.check_output(['git','-C',src,*a])
 need(gs('rev-parse','HEAD').decode().strip()==ref,'wrong checkout')
 with (out/'Source-Snapshot.tar.gz').open('wb') as raw,gzip.GzipFile(filename='',mode='wb',fileobj=raw,mtime=0,compresslevel=6) as gz,tarfile.open(fileobj=gz,mode='w',format=tarfile.PAX_FORMAT) as t:
  for row in gs('ls-tree','-r','-z',ref).split(b'\0'):
   if not row:continue
   meta,name=row.split(b'\t',1);p=name.decode();mode,typ,key=meta.decode().split()
   need(typ=='blob' and mode in ('100644','100755') and not (src/p).is_symlink(),'entry type')
   b=(src/p).read_bytes()
   if git(b'blob',b)!=key:b=gs('cat-file','blob',key)
   need(git(b'blob',b)==key,'git data')
   files[p]=(key,len(b),mode);sums[p]=sha(b)
   h=tarfile.TarInfo(p);h.size=len(b);h.mode=int(mode[-3:],8);h.mtime=0
   t.addfile(h,io.BytesIO(b))
 need(tree(files)==helper['EXPECTED'],'source tree')
 dump('Tracked-Files.json',dict(commit=ref,tree=tree(files),columns=['path','git_blob','bytes','mode','sha256'],files=[[p,*files[p],sums[p]]for p in sorted(files)]))
 shutil.copy(here/'restore-source.py',out/'restore-source.py')
 subprocess.run([sys.executable,'-IB',out/'restore-source.py','--extract',out.parent/'roundtrip'],check=True)
 clean=out.parent/'roundtrip'
 need(all(sha((clean/p).read_bytes())==sums[p] for p in files),'restored sha256')
 added=sorted(set(files)-set(baseline));changed=sorted(k for k in baseline if files[k]!=baseline[k])
 need((len(added),len(changed),len(files))==(3078,207,9501),'delta')
 dump('Source-Changes.json',dict(baseline=data['baseline'],cutoff=data['cutoff'],zenodo=data['zenodo'],new_files=added,removed_files=[],modified_files={p:dict(previous_blob=baseline[p][0],previous_bytes=baseline[p][1],previous_mode=baseline[p][2],current_blob=files[p][0])for p in changed},reconstruction='Start with Tracked-Files.json. Remove new_files and restore previous_blob, previous_bytes and previous_mode for modified_files to reconstruct the baseline Git tree inventory. The baseline bytes remain in Epoch II.'))
 def r(p):return json.loads((clean/p).read_bytes())
 records=[];prev=None
 for i in range(1,249):
  name='R-'+str(i).zfill(9);p='record-chain/records/'+name+'.json';a=r(p)
  need(a['record_id']==name and a['record_index']==i and a.get('previous_record_sha256')==prev,'record linkage '+name)
  if i<=152:need(files[p]==baseline[p],'old record')
  prev=a['record_sha256']
  records.append(dict(record_id=name,record_type=a['record_type'],assigned_at=a['assigned_at'],record_sha256=prev,previous_record_sha256=a.get('previous_record_sha256'),file_sha256=sums[p],present_in_prior_source=i<=152))
 dump('Record-Sequence.json',dict(records=records,counts=dict(collections.Counter(x['record_type'] for x in records)),added_counts=dict(collections.Counter(x['record_type'] for x in records[152:]))))
 res=r('audit/chronicle-logs/resolution.json')
 need(len(res['entries'])==175 and sum(i['legacy_log_index']!=i['log_index'] for i in res['entries'])==173 and res['receipts']==34435 and res['logs']==89182,'mint crosswalk')
 need(all(x['log_index']==x['preceding_logs']+x['receipt_log_position'] for x in res['entries']),'position')
 for p,k in res['source_sha256'].items():need(sums[p]==k,'source reference '+p)
 p='nft-text-descriptions/eth-mint-timestamps.json';need(files[p]==baseline[p],'legacy')
 shutil.copy(clean/p,out/'Historical-Mint-Export.json')
 shutil.copy(clean/'audit/chronicle-logs/resolution.json',out/'Mint-Position-Crosswalk.json')
 texts=[k for k in files if k.startswith('nft-text-descriptions/0x') and k.endswith('.md')]
 diff=[k for k in texts if k in changed];need(len(texts)==175 and len(diff)==1,'76 change')
 p=diff[0];old=data['entry76'].encode()
 need(git(b'blob',old)==baseline[p][0] and sums[p]=='c0cf4b35640c2a2099e163b6c954a12dc7d7eb1d1354a4c0543a593329f30527','entry 76')
 dump('Entry-76-Recovery.json',dict(ordinal=76,path=p,prior_text=old.decode(),prior_sha256=sha(old),restored_sha256=sums[p],prior_bytes=len(old),restored_bytes=files[p][1],metadata_source='10.7910/DVN/W9Y3IV, datafile 14230062, nft-cars-part04.tar.gz',source_note='nft-text-descriptions/README.md',scope='Text recovery from previously archived metadata. No new claim about audio.'))
 for k in ['bitcoin-inscription-proof-annex-v2','ethereum-evidence-annex-v1','nft-proof-annex-v1']:
  sub='evidence/'+k+'/'
  need({p:x for p,x in files.items() if p.startswith(sub)}=={p:x for p,x in baseline.items()if p.startswith(sub)},'annex '+k)
 for i in ('97631551','98369145','98387475'):
  p='bitcoin-inscription-mirrors/raw/'+i+'.txt';need(files[p]==baseline[p],'canonical mirror')
 print('Snapshot PASS',len(files),'records',len(records),collections.Counter(x['record_type']for x in records[152:]),flush=True)
if __name__=='__main__':build(Path(sys.argv[1]),Path(sys.argv[2]))
