"""Offline replay of coded decisions. Source mode also checks the pinned GitHub copy.
Run with Python 3.10+. Does not make network requests or certify external facts.
"""
from pathlib import Path
from datetime import date,datetime,timedelta
from collections import Counter
from statistics import median
import argparse,hashlib,re,csv,json

HERE=Path(__file__).resolve().parent
REVISION='7528d35e87195e0297d0af02115cc4376dd9e227'
def digest(data):return hashlib.sha256(data).hexdigest()
def check(test,error):
 if not test:raise ValueError(error)
def read(stem):
 with (HERE/(stem+'.csv')).open('r',encoding='utf-8-sig',newline='') as f:
  data=list(csv.DictReader(f))
  for row in data:
   if row.get('entry'):row['entry']=int(row['entry'])
  return data
def tally(rows):return {key:sum(r['status']==key for r in rows) for key in 'SQXUN'}
def lag(days):
 return dict(n=len(days),median=median(days),min=min(days),max=max(days),
  zero_or_one=sum(0<=x<=1 for x in days),zero_to_two=sum(0<=x<=2 for x in days),
  zero_to_seven=sum(0<=x<=7 for x in days),bins=dict(Counter(days)))
def evaluate(root=None):
 inv=read('inventory'); A=read('primary'); B=read('secondary')
 pairs=list(zip(A,B))
 R=read('repeat'); F=read('forecasts'); C=read('coverage')
 check([x['entry'] for x in inv]==list(range(1,176)), 'inventory')
 check(len({x['tx']+x['archive'] for x in inv})==175,'identities')
 check(inv[-1]['role']=='backup' and all(x['role']=='chronicle' for x in inv[:-1]),'exclusions')
 for group in [A,B]:
  check([x['entry'] for x in group]==list(range(1,175)), 'entry order')
  for r in group:
   check(r['status'] in list('SQXUN') and r['claim'] and r['finding'],str(r))
   if r['status'] in list('SQX'):check(r['url'].startswith('http'),r)
 check(len(F)==12 and len(R)==18 and len({x['entry'] for x in F})==12 and len({x['entry'] for x in R})==18,'supplements')
 for i,(a,b) in enumerate(pairs):
  check(a['event_group']==b['event_group']==inv[i]['event_group'],i)
  check(a['archive'].split('#')[0]==b['archive'].split('#')[0]==inv[i]['archive'],i)
  check(bool(a['event_date'])==bool(a['lag_days']),i)
 for i,x in enumerate(inv):
  check(REVISION in x['archive'] and datetime.fromisoformat(x['mint_utc'].replace('Z','+00:00'))==datetime.fromisoformat(x['mint_cn']),i)
  check(datetime.fromisoformat(x['mint_cn']).utcoffset()==timedelta(hours=8),i)
 for row in A+B+F+[z for z in C if z['entry']]:
  low,*high=row['lines'].split('-')
  suffix='#L'+low+('-L'+high[0] if high and high[0]!=low else '')
  check(row['archive']==inv[row['entry']-1]['archive']+suffix and re.fullmatch('[a-f0-9]{64}',row['span_sha256']),row)
 check([int(r['probe']) for r in C]==list(range(1,70)), 'frame order')
 T={x['entry']:date.fromisoformat(x['mint_cn'][:10]) for x in inv}
 texts={}
 if root:
  for line in (HERE/'source-index.sha256').read_text(encoding='utf8').splitlines():
   sha,name=line.split('  ',1)
   check(digest((Path(root)/name).read_bytes())==sha,name)
  d=Path(root)/'nft-text-descriptions'
  idx=json.loads((d/'chronicle-index.json').read_text(encoding='utf8'))['entries']
  legacy={(r['contract'].lower(),r['token_id']):r for r in json.loads((d/'eth-mint-timestamps.json').read_text(encoding='utf8'))}
  alt={(x['contract_address'].lower(),str(x['content']['token_id'])):x['mint'] for x in json.loads((Path(root)/'nft-identity-index.json').read_text(encoding='utf8'))['assets']}
  for item,x in zip(inv,idx,strict=True):
   i=item['entry']; f=item['archive'].split('/')[-1]
   check(x['ordinal']==i and f==x['file'] and x['datetime']==item['mint_utc'] and int(item['block'])==x['block'],i)
   t=datetime.fromisoformat(item['mint_cn'])
   check(int(t.timestamp())==x['timestamp'] and t.utcoffset()==timedelta(hours=8),i)
   key=(x['contract'].lower(),x['token_id']); a=alt[key]; y=legacy[key]
   check(int(a['block_number'])==y['block']==x['block'] and y['timestamp']==x['timestamp'],i)
   check(a['transaction_hash'].lower()==y['tx_hash'].lower()==item['tx'].lower(),i)
   check(str(y['log_index'])==item['legacy_log'] and str(a['log_index'])==item['identity_log'],i)
   data=(d/f).read_bytes()
   check(digest(data)==item['sha256'] and hashlib.sha1(b'blob %d\0'%len(data)+data).hexdigest()==item['blob'],f)
   texts[i]=data.decode('utf8')
  for r in A+B+F+[z for z in C if z['entry']]:
   lines=list(map(int,r['lines'].split('-')))
   raw=texts[r['entry']].splitlines()
   check(1<=lines[0]<=lines[-1]<=len(raw),r)
   span='\n'.join(raw[lines[0]-1:lines[-1]])
   check(digest(span.encode())==r['span_sha256'],r)
 for r in A:
  if r['event_date']:
   check((T[r['entry']]-date.fromisoformat(r['event_date'])).days==int(r['lag_days']),r)
 lagged=[x for x in A if x['event_date']]
 vals=lambda sel:[int(r['lag_days']) for r in sel]
 for r in C:
  day=date.fromisoformat(r['day']); ok=list(map(int,r['candidates'].split()))
  if root:
   pat=re.compile(r['pattern'],re.I)
   check(ok==[i for i in range(1,175) if 0<=(T[i]-day).days<=14 and pat.search(texts[i])],r)
  if r['entry']:check(r['entry'] in ok and int(r['day_gap'])==(T[r['entry']]-day).days,r)
 def cov(lst):
  return dict(n=len(lst),matched=sum(bool(r['entry']) for r in lst))
 groups={'all':C,'named':[r for r in C if r['kind']=='model'],'other':[r for r in C if r['kind']=='other'],
         'economy':[r for r in C if r['panel']=='S'],'policy':[r for r in C if r['panel'] in ['A','C']]}
 for panel in 'SODCA':groups[panel]=[r for r in C if r['panel']==panel]
 for panel in 'OD':
  for k in ['model','other']:groups[panel+'-'+k]=[r for r in C if r['panel']==panel and r['kind']==k]
 for key,ls in list(groups.items()):
  if key in ['all','named','other','economy','policy']:
   groups[key+'-full-window']=[r for r in ls if date.fromisoformat(r['day'])<=T[174]-timedelta(days=14)]
 first=[i for i,r in enumerate(A) if r['entry']==int(r['event_group'])]
 last=[i for i,r in enumerate(A) if r['event_group'] not in {l['event_group'] for l in A[i+1:]}]
 firstpairs=[pairs[i] for i in first]
 def both(pairs):
  clean=[(a,b) for a,b in pairs if a['status']!='N' and b['status']!='N']
  return dict(total=len(pairs),assessable=len(clean),first_only_supported=sum(x['status']=='S' and y['status']!='S' for x,y in clean),
  second_only_supported=sum(x['status']!='S' and y['status']=='S' for x,y in clean),cross=dict(Counter(x['status']+y['status'] for x,y in pairs)),
  any_conflict=[a['entry'] for a,b in pairs if 'X' in (a['status'],b['status'])],
  any_qualified_or_conflict=sum(bool({'Q','X'}&{a['status'],b['status']}) for a,b in pairs),
  S_then_QX=sum(a['status']=='S' and b['status'] in ['Q','X'] for a,b in pairs),
  S_with_detail=sum(a['status']=='S' and b['status']!='N' for a,b in pairs))
 for r in R:check(r['primary_status']==A[r['entry']-1]['status'],r)
 check(all(x['entry'] in range(1,175) for x in R+F),'supplement keys')
 combined=tally(A+B)
 n_pairs=sum(0<=(T[i]-date.fromisoformat(c['day'])).days<=14 for i in range(1,175) for c in C)
 without_anniv=vals([r for r in lagged if r['entry'] not in (62,122)])
 feed79=datetime.fromisoformat('2025-01-06T01:37:29+00:00')
 mint79=datetime.fromisoformat(inv[78]['mint_cn'])
 check((mint79-feed79).total_seconds()==46242 and not A[78]['event_date'],'E79 timing')
 sensitivity={
  'without_anniversaries':lag(without_anniv),
  'without_anniversaries_plus_feed79':lag(without_anniv+[(T[79]-feed79.date()).days]),
  'feed79_seconds_before_mint':int((mint79-feed79).total_seconds()),
  'excluding_distribution_probe_48':cov([c for c in groups['named'] if int(c['probe'])!=48]),
  'requiring_both_variants_probe_34':cov([{**c,'entry':''} if int(c['probe'])==34 else c for c in groups['named']]),
  'requiring_chart_category_probe_23':cov([{**c,'entry':''} if int(c['probe'])==23 else c for c in groups['economy']]),
  'qualify_E51':tally([{**x,'status':'Q'} if x['entry']==51 else x for x in A]+B)}
 return dict(combined=combined,assessed=len(A+B)-combined['N'],window_pairs=n_pairs,sensitivity=sensitivity,
 reverse_QX_then_S=sum(a['status'] in 'QX' and b['status']=='S' for a,b in pairs),
 revision=REVISION,inventory=len(inv),log_discrepancies=sum(x['legacy_log']!=x['identity_log'] for x in inv),
 primary=tally(A),secondary=tally(B),first_in_group=tally([A[i] for i in first]),last_in_group=tally([A[i] for i in last]),
 first_detail=tally([B[i] for i in first]),paired=both(pairs),first_paired=both(firstpairs),
 date_label=lag(vals(lagged)),first_date_label=lag(vals([a for a,b in firstpairs if a['event_date']])),
 utc_mints=lag([(date.fromisoformat(inv[x['entry']-1]['mint_utc'][:10])-date.fromisoformat(x['event_date'])).days for x in lagged]),
 by_period={y:lag(vals([x for x in lagged if T[x['entry']].year==y])) for y in [2024,2025]},
 recheck=dict(n=len(R),changes=[r['entry'] for r in R if r['primary_status']!=r['status']]),
 forecasts=dict(Counter(x['resolution'] for x in F)),coverage={k:cov(ls) for k,ls in groups.items()},
 latest_matched_gap=max(int(r['day_gap']) for r in C if r['entry']),
 URLs=len({r[k] for r in A+B for k in ['url','url2'] if r[k]}))
if __name__=='__main__':
 parser=argparse.ArgumentParser()
 parser.add_argument('--checkout',help='Path to local checkout at '+REVISION)
 opts=parser.parse_args()
 results=evaluate(opts.checkout)
 print(json.dumps(results,indent=2,sort_keys=True))
