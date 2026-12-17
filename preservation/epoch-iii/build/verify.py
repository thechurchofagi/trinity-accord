"""Validate the extracted research corpus with the Python standard library."""
from pathlib import Path
import csv,hashlib,io,json,os,re,stat,sys,zipfile
from collections import Counter

def need(ok,msg):
    if not ok:
        raise ValueError(msg)

def sha(data):return hashlib.sha256(data).hexdigest()
def git_id(data):return hashlib.sha1(b'blob '+str(len(data)).encode()+b'\0'+data,usedforsecurity=False).hexdigest()
def md5(data):return hashlib.md5(data,usedforsecurity=False).hexdigest()
def valid_name(s):
    need(isinstance(s,str) and s and s.strip()==s and s not in ('.','..') and not re.search(r'[\x00-\x1f/\\:*?"<>|]',s),'unsafe name')
    return s
def release_name(k,n):
    if k=='TA-TR-2026-01' and n=='thechurchofagi/trinity-accord-ta-tr-2026-01-v1.1-zenodo.zip':
        return clean_path(n)
    return valid_name(n)
def clean_path(p):
    need(all(valid_name(x) for x in p.split('/')),'unsafe path')
    return p
def read_csv(m,key):
    return list(csv.DictReader(io.StringIO(m[key].decode('utf-8'),newline='')))
def j(m,key):return json.loads(m[key])
def verify(m):
    need(all(clean_path(k) for k in m),'path')
    need(len({k.casefold() for k in m})==len(m),'case collision')
    sums={}
    for item in m['SHA256SUMS'].decode('utf-8').splitlines():
        dg,path=item.split('  ',1)
        need(path not in sums and path!='SHA256SUMS','invalid manifest entry')
        sums[path]=dg
    need(set(sums)==set(m)-{'SHA256SUMS'},'manifest coverage')
    for path,exp in sums.items():need(sha(m[path])==exp,'SHA-256 '+path)
    cat=j(m,'catalog.json')
    works={x['work_id']:x for x in cat['works']}
    sources=j(m,'sources.json')
    need(git_id(m['catalog.json'])==sources['catalog_blob'],'catalog blob')
    records=j(m,'receipts/records.json')
    recs={r['id']:r for r in records}
    papers=read_csv(m,'papers.csv')
    papers_by_id={p['work_id']:p for p in papers}
    need(len(works)==len(cat['works'])==len(recs)==len(records)==len(papers)==44 and set(works)==set(recs)==set(papers_by_id)==set(sources['works']),'work inventory')
    ledger=read_csv(m,'files.csv')
    files=j(m,'receipts/files.json')
    by_file={(r['id'],r['filename']):r for r in files}
    index={(r['work_id'],r['name']):r for r in ledger}
    need(len(files)==len(by_file)==len(index)==len(ledger)==449 and set(by_file)==set(index),'file inventory')
    expected_paths=set();count=Counter()
    for k,w in sorted(works.items()):
        r=recs[k];q=papers_by_id[k];src=sources['works'][k]
        pub_path='works/'+valid_name(k)+'/publication-record.json'
        pub=j(m,pub_path);expected_paths.add(pub_path)
        need(git_id(m[pub_path])==src['receipt_origin']['git_blob'],'receipt Git '+k)
        need(r['doi']==pub['doi']==w['doi']==q['doi'],'version DOI '+k)
        need(q['title']==w['title'] and q['relation']==w['relation'] and q['version']==w['version'],'catalog row '+k)
        names={t['key']:t for t in r['files']}
        need(len(names)==len(r['files'])==w['public_file_count']==int(q['file_count']) and w['pdf_filename'] in names,'record entries '+k)
        need(set(names)=={n for i,n in by_file if i==k},'record coverage '+k)
        orig=pub.get('files',pub.get('public_files',[]))
        ref={f['name']:f for f in orig}
        if k not in ('TA-TR-2026-01','TA-TR-2026-02'):
            need(len(orig)==len(ref)==len(names) and set(ref)==set(names),'receipt keys '+k)
        else:
            val=pub.get('standalone_pdf_sha256',pub.get('pdf_sha256'))
            need(val==q['pdf_sha256'],'historical PDF '+k)
            meta_path='works/'+k+'/version-inventory.json'
            ext=j(m,meta_path);expected_paths.add(meta_path)
            need(git_id(m[meta_path])==src['additional_origin']['git_blob'],'historical receipt Git '+k)
            rr=ext['result']
            need(rr['doi']==ext['before_metadata']['doi']==w['doi'] and not rr['body_version_changed'],'historical DOI '+k)
            need(rr['files']==ext['before_files'],'before/after release identity '+k)
            ref={f['name']:f for f in rr['files']}
            need(len(rr['files'])==len(ref)==len(names) and set(ref)==set(names),'historical files '+k)
        hist=r.get('inventory_source')=='historical_project_receipts'
        count['historical_records' if hist else 'zenodo_records']+=1
        for n,t in names.items():
            path='works/'+k+'/files/'+release_name(k,n);expected_paths.add(path)
            data=m[path];row=by_file[k,n];f=index[k,n]
            dg=sha(data);ck=md5(data)
            need(row['doi']==f['doi']==w['doi'] and f['path']==path,'source '+path)
            need(t['size']==len(data)==row['bytes']==int(f['bytes']),'size '+path)
            need(ck==row['md5']==f['md5'],'local MD5 '+path)
            if hist:
                need(t.get('checksum') is None and t['historical_sha256']==dg and f['md5_basis']=='computed only','historical identity '+path)
                count['md5_local_only']+=1
            else:
                need(t['checksum'].lower()=='md5:'+ck and f['md5_basis']=='Zenodo metadata','public record MD5 '+path)
                count['md5_zenodo_matches']+=1
            need(row['sha256']==f['sha256']==dg,'ledger '+path)
            need(n in ref and ref[n]['bytes']==len(data) and ref[n]['sha256']==dg,'publication receipt '+path)
            count['historical_sha256_matches']+=1
            if n.lower().endswith('.zip'):
                with zipfile.ZipFile(io.BytesIO(data)) as z:
                    need(z.testzip() is None,'archive CRC '+path)
                    for member in z.infolist():
                        name=member.filename.replace('\\','/')
                        need(not (name.startswith('/') or '..' in name.split('/') or re.match('^[a-zA-Z]:',name) or stat.S_ISLNK(member.external_attr>>16)),'unsafe archive member '+path)
                count['zip_crc_pass']+=1
            if n==w['pdf_filename']:
                need(q['pdf_path']==path and dg==q['pdf_sha256'] and data.startswith(b'%PDF-'),'preferred PDF '+k)
                count['pdf_bytes']+=len(data);count['pdf_count']+=1
            src_file=src['files'].get(n)
            if src_file:
                need(src_file['sha256']==dg and src_file['bytes']==len(data),'prior SHA-256 '+path)
                method=src_file['evidence']
                if method=='git_blob':need(git_id(data)==src_file['git_blob'],'Git blob '+path)
                elif method=='receipt_reconstruction':
                    got=''.join(ref[name]['sha256']+'  '+name+'\n' for name in src_file['order']).encode()
                    need(got==data,'recreated checksums')
                else:need(method in ('embedded_pdf','receipt_only'),'unknown source')
            else:raise ValueError('missing comparison '+path)
            need(method==f['comparison'],'provenance '+path)
            count[method]+=1;count['release_bytes']+=len(data);count['release_files']+=1
    need({p for p in m if p.startswith('works/')}==expected_paths,'extra work files')
    count['work_count']=len(works)
    need(count['pdf_count']==44 and count['pdf_bytes']==10061414 and count['historical_sha256_matches']==449 and count['receipt_only']==9 and count['md5_local_only']+count['md5_zenodo_matches']==449,'boundaries')
    return dict(sorted(count.items()))
def main():
    root=Path(__file__).resolve().parent
    m={}
    for p in root.rglob('*'):
        if '__pycache__' in p.parts: continue
        need(not p.is_symlink(),'symlink')
        if p.is_file():m[p.relative_to(root).as_posix()]=p.read_bytes()
    print('PASS',json.dumps(verify(m),sort_keys=True))
    print('Offline integrity, source cross-checks and archive CRC only. No external requests or execution of study code.')
if __name__=='__main__':main()
