"""Verify the source archive and, optionally, restore to a new directory."""
from pathlib import Path,PurePosixPath
import hashlib,tarfile,sys,os,json,collections,argparse
EXPECTED='77a9fa534bd93327393e28288ae686b24943d35b'
COMMIT='26a2f3af1d2b8c2c50bebf54f365cdd89e713e0c'
def need(test,msg):
 if not test:raise ValueError(msg)
def git(typ,data):
 return hashlib.sha1(typ+b' '+str(len(data)).encode()+b'\0'+data,usedforsecurity=False).hexdigest()
def tree(d):
 groups=collections.defaultdict(list)
 for p,(k,n,m) in d.items():
  par,_,name=p.rpartition('/')
  groups[par].append((name.encode(),m.encode()+b' '+name.encode()+b'\0'+bytes.fromhex(k)))
  while par:
   par=par.rpartition('/')[0];groups[par]
 for x in sorted(groups,key=lambda x:-len(x)):
  h=git(b'tree',b''.join(v for _,v in sorted(groups[x])))
  if not x:return h
  par,_,name=x.rpartition('/');groups[par].append((name.encode()+b'/',b'40000 '+name.encode()+b'\0'+bytes.fromhex(h)))
def verify(path,index):
 files={};sums={}
 with tarfile.open(path,'r:gz') as f:
  for x in f:
   p=x.name
   need(x.isfile() and p not in files and 0<=x.size<=50000000 and len(files)<9501,'member')
   need(not p.startswith('/') and '\\' not in p and not any(y in ('','.','..','.git') for y in p.split('/')) and x.mode in (420,493),'path or mode')
   b=f.extractfile(x).read();sums[p]=hashlib.sha256(b).hexdigest()
   files[p]=(git(b'blob',b),len(b),oct(0o100000|x.mode)[2:])
 need(len(files)==9501 and tree(files)==EXPECTED and sum(v[1] for v in files.values())==468571305,'Git tree or size')
 m=json.loads(Path(index).read_bytes())
 need(m['commit']==COMMIT and m['tree']==EXPECTED and m['files']==[[p,*files[p],sums[p]] for p in sorted(files)],'tracked files')
 print('PASS 9,501 tracked files, 468,571,305 bytes, all SHA-256 values and tree',EXPECTED)
 return files
def main():
 args=argparse.ArgumentParser(description=__doc__)
 args.add_argument('--extract',type=Path,help='must be a new directory on a case-sensitive filesystem')
 a=args.parse_args();folder=Path(__file__).resolve().parent;path=folder/'Source-Snapshot.tar.gz'
 files=verify(path,folder/'Tracked-Files.json')
 if a.extract:
  a.extract.mkdir()
  with tarfile.open(path,'r:gz') as f:
   for x in f:
    p=a.extract/x.name;p.parent.mkdir(exist_ok=True,parents=True)
    with p.open('xb') as w:w.write(f.extractfile(x).read())
    os.chmod(p,x.mode)
  need(all(git(b'blob',(a.extract/p).read_bytes())==t[0] for p,t in files.items()),'restoration')
  print('PASS restored files')
if __name__=='__main__':main()
