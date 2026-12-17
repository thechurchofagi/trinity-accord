"""Reproduce the document inventory and sensitivity checks. Standard library only."""
from pathlib import Path
from datetime import datetime, timezone, timedelta
import csv, json, hashlib, re, sys, collections
from urllib.request import urlopen
from urllib.parse import quote

HERE = Path(__file__).resolve().parent
ARCHIVE = 'https://raw.githubusercontent.com/thechurchofagi/trinity-accord/'
REF = '7528d35e87195e0297d0af02115cc4376dd9e227'
LOCAL = timezone(timedelta(hours=8))
def H(b):
    return hashlib.sha256(b).hexdigest()

def load(p):
    return json.loads(p.read_bytes())

def require(ok, message):
    if not ok:
        raise ValueError(message)

def scan(base, fetch=False):
    sources = load(HERE/'sources.json')
    require(sources['commit'] == REF, 'revision')
    for key, sha in sources['sha256'].items():
        p=base/key
        require(base.resolve() in p.resolve().parents, 'path')
        if fetch and not p.exists():
            with urlopen(ARCHIVE+REF+'/'+quote(key), timeout=90) as r:
                b=r.read()
            require(H(b)==sha, key)
            p.parent.mkdir(exist_ok=True, parents=True)
            p.write_bytes(b)
        require(H(p.read_bytes())==sha,key)
    d=base/'nft-text-descriptions'
    chron=load(d/'chronicle-index.json')['entries']
    legacy=load(d/'eth-mint-timestamps.json')
    identities=load(base/'nft-identity-index.json')['assets']
    def key(a):
        return (a['contract'].lower(),str(a['token_id']))
    old={key(a):a for a in legacy}
    assets={(a['contract_address'].lower(),str(a['content']['token_id'])):a for a in identities}
    ords={a['ordinal']:a for a in chron}
    require(len(chron)==len(identities)==len(legacy)==len(old)==len(assets)==175,'size')
    require(set(old)==set(assets)==set(map(key,chron)) and set(ords)==set(range(1,176)), 'identity')
    cars=load(base/'archive/evidence/digest-manifest.json')['items']
    dig={c['path'].replace(chr(92),'/').split('/')[-1]:c for c in cars}
    records=load(base/'api/bitcoin-inscription-mirror-index.json')['records']
    btc={}
    for row in records:
        ins=row['inscription']
        n=int(ins['inscription_number'])
        if n not in [97631551,98369145,98387475,103034280]:
            continue
        c=row['content']
        require(H((base/c['raw_text_path']).read_bytes())==c['mirror_text_sha256'],str(n))
        btc[n]=datetime.fromisoformat(ins['timestamp_utc'].replace('Z','+00:00'))
    t3=btc[98387475]
    full=(d/'chronicle-full.md').read_text(encoding='utf8')
    sections=re.split(r'(?m)^### (\d+)\. (?=\d{4}-\d\d-\d\dT)',full)
    require(list(map(int,sections[1::2]))==list(range(1,176)), 'section order')
    blocks=dict(zip(map(int,sections[1::2]),sections[2::2]))
    terms=['chronicle its own history', '\u8bb0\u5f55\u81ea\u5df1\u7684\u5386\u53f2', '\u81ea\u5df1\u8bb0\u5f55\u5386\u53f2']
    hits=[[i for i,s in blocks.items() if t in s.casefold()] for t in terms]
    deltas=collections.Counter()
    june=[]; dates=[]; check_cars=[]; links={}
    for n,a in sorted(ords.items()):
        o=old[key(a)]; v=assets[key(a)]; m=v['mint']; c=v['content']['metadata']
        require(a['file'] in blocks[n] and a['token_id'] in blocks[n], 'section '+str(n))
        require(o['tx_hash'].lower()==m['transaction_hash'].lower() and int(m['block_number'])==o['block']==a['block'] and a['timestamp']==o['timestamp'], 'mint '+str(n))
        deltas[int(m['log_index'])-int(o['log_index'])]+=1
        at=datetime.fromtimestamp(a['timestamp'],timezone.utc)
        require(at.isoformat().replace('+00:00','Z')==a['datetime'],'timestamp')
        lt=at.astimezone(LOCAL)
        if at<t3:
            dates.append(lt.date())
            if lt.strftime('%Y-%m')=='2025-06':
                june.append(n)
        item=dig.get(c['root_cid']+'.car',{})
        if item and item['sha256']==c['car_sha256'] and item['size_bytes']==c['car_size']:
            check_cars.append(n)
        if n in set(sum(hits,[])) or 166<=n<=175:
            s=(d/a['file']).read_text(encoding='utf8')
            require(s.strip() in blocks[n], 'full text comparison')
            links[n]={'local':lt.isoformat(),'file':a['file'],'transaction':o['tx_hash'],
                      'block':a['block'],'metadata_cid':c['root_cid'],'metadata_car_match':n in check_cars,
                      'old_log_index':int(o['log_index']),'identity_log_index':int(m['log_index'])}
    require(june==list(range(166,175)), 'June stratum')
    with (HERE/'ledger.csv').open(encoding='utf8',newline='') as f:
        ledger=list(csv.DictReader(f))
    require({int(r['ordinal']) for r in ledger}==set(links),'ledger coverage')
    for r in ledger:
        n=int(r['ordinal']); lines=(d/ords[n]['file']).read_text(encoding='utf8').splitlines()
        a,b=map(int,r['lines'].split('-'))
        require(0<a<=b<=len(lines) and H('\n'.join(lines[a-1:b]).encode())==r['span_sha256'], 'span '+str(n))
    require(dates==sorted(dates),'order')
    def cadence(days, end):
        start=dates[0]
        def window(i):
            return sum(0<=(i-x).days<days for x in dates)
        earlier=[window(start+timedelta(days=j)) for j in range(days-1,(end-start).days)]
        return dict(days=days,ending=end.isoformat(),closing=window(end),prior_windows=len(earlier),prior_at_least_as_many=sum(x>=window(end) for x in earlier),prior_peak=max(earlier))
    return dict(n=len(chron),preclosure=len(dates),june=june,term_hits=hits,
                unique_term_hits=len(set(sum(hits,[]))),metadata_inventory_matches=len(check_cars),
                index_differences=dict(sorted(deltas.items())),trace=links,
                june7_to_close_days=(t3.astimezone(LOCAL).date()-dates[167]).days,
                last_two_inscription_seconds=int((t3-btc[98369145]).total_seconds()),
                calendar_checks=[cadence(i,e) for e in (t3.astimezone(LOCAL).date(),dates[-1]) for i in (7,14,21,29)],
                bitcoin={n:v.isoformat() for n,v in btc.items()})
if __name__=='__main__':
    if len(sys.argv)<2 or sys.argv[1] in ['--help','-h']:
        sys.exit('Usage: python3 trace.py SOURCE_DIRECTORY [--fetch]')
    print(json.dumps(scan(Path(sys.argv[1]), '--fetch' in sys.argv),indent=2,sort_keys=True))
