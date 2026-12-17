from pathlib import Path
import json
BASE=Path(__file__).resolve().parent
from reproduce import read
tables={k:read(k) for k in ['inventory','primary','secondary','coverage','forecasts','repeat']}
template="""<!doctype html><html lang=en><meta charset=utf-8><title>Chronicle | Evidence ledger</title><meta name=viewport content="width=device-width,initial-scale=1">
<style>
*{box-sizing:border-box}body{margin:0;color:#132f3e;background:#f3f5f2;font:16px/1.53 system-ui,sans-serif}
main,header>div{max-width:1020px;margin:auto;padding:18px 23px}
header{background:#102f3d;color:#fff;border-top:6px solid #cf814b}
header>div{padding-block:30px 26px}
h1{font:normal 38px/1.12 Georgia,serif;margin:12px 0}
small,.small{color:#50616a;font-size:13px}
header small{letter-spacing:.11em;color:#b3dbd3}
header p{margin:8px 0;max-width:830px;font-size:15px;color:#d9e7e8}
nav{display:flex;flex-wrap:wrap;gap:7px;margin-bottom:14px}
button,select,input{font:inherit;border:1px solid #acbabc;border-radius:6px;background:white;color:inherit;padding:9px 13px;max-width:100%}
button{cursor:pointer}button[aria-pressed=true]{background:#00665f;color:white;border-color:#00665f}
section{display:flex;flex-wrap:wrap;gap:8px;align-items:center}
input{flex:1;min-width:195px}
article{background:white;padding:18px 22px;margin-bottom:13px;border:1px solid #dbe1dd;border-radius:7px;overflow-wrap:anywhere}
h2{font:bold 20px/1.24 Georgia,serif;margin:7px 0 10px}
p{margin:7px 0 11px}
a{color:#00665f;font-weight:600;text-decoration-thickness:1px;text-underline-offset:3px}
.tag{display:inline-block;font-weight:650;font-size:13px;color:#07534d;background:#dcf1e8;padding:4px 9px;border-radius:4px;margin-right:8px}
.X{color:#932f1c;background:#ffe5de}.Q,.partial,.missed{color:#75440b;background:#faedcc}.N,.U,.indeterminate,.open{color:#435265;background:#e8edf2}
div.sub{border-top:1px solid #e5e9e8;padding-top:13px;margin-top:14px}code{font-size:12px;overflow-wrap:anywhere}
footer{font-size:13px;margin:26px 0;border-top:1px solid #ccd8d6;padding:15px 0}
#count{font-weight:bold;font-size:14px}details{margin-top:8px}
@media(max-width:560px){h1{font-size:30px}main,header>div{padding:16px 12px}article{padding:15px}button{padding:8px;font-size:14px}section>*{width:100%}body{font-size:15px}}
</style><header><div><small>TA-TR-2026-33 v1.0 &nbsp; / &nbsp; 17 DEC 2026</small><h1>Reading the Chronicle Against the Record</h1>
<p>175 items · 174 before closure · 330 assessments, including eight conflicts. The labels apply to selected claims. Open the cited lines before drawing conclusions about an entry.</p></div></header>
<main><noscript>This ledger requires JavaScript for search and display. The replication archive includes the same data as six CSV files.</noscript><nav id=tabs></nav><section><input type=search id=query aria-label="Search by ID or text" placeholder="Try E77, DeepSeek or a source"><select id=f aria-label="Filter"></select><button id=reset>Reset</button></section>
<p id=note class=small></p><p id=count aria-live=polite></p><div id=list></div><footer>Source snapshot 7528d35e · Archive dates in Shenzhen time. Search and filters work offline. External evidence opens in a new tab. ChatGPT performed the coding. No independent human review. For full digests and methods see the companion research package.</footer></main>
<script>
const D=PAYLOAD;
D.conflicts=[...D.primary,...D.secondary].filter(r=>r.status==='X').sort((a,b)=>a.entry-b.entry);
const names={conflicts:"Eight conflicts",primary:"Focal claims",secondary:"Second details",coverage:"Outside events",forecasts:"Forecasts",repeat:"Repeat readings",inventory:"Inventory"};
const labs={S:"Supported",Q:"Qualification",X:"Conflict",U:"Unresolved",N:"No selected fact",hit:"Matched",none:"No match",backup:"Backup",chronicle:"Chronicle"};
const notes={conflicts:"Seven discrepancies and one time-zone error (E79), clarified by the author’s blog feed. E35 corrects E33. Each heading gives the proposition under review. The assessment below it explains the finding.",primary:"Each row tests one selected lead proposition, sometimes with several conditions. Dates measure the difference between the source date label and the mint date, not elapsed hours.",secondary:"A second proposition was sought in each entry. No selected fact means that this reading identified no distinct suitable detail. It does not certify that the text contains none.",coverage:"69 targets from five external lists. A match requires the specific event within 0–14 calendar days. Five targets have incomplete follow-up through E174. A miss is limited to this test.",forecasts:"12 selected expectations, including quoted authors and company schedules. The labels do not measure the recorder’s personal forecasting ability.",repeat:"A separate AI reading of 18 selected entries. Different passages could be chosen. This is not independent human validation.",inventory:"Entries E1–E174 precede closure. E175 is the later backup. The two log positions are preserved as supplied. Source identity is based on the contract, token identifier and mint transaction."};
const $=id=>document.getElementById(id),esc=s=>String(s??'').replace(/[&<>"']/g,t=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[t]));
let tab='conflicts';
const link=(url,txt)=>url&&/^https?:/.test(url)?'<a href="'+esc(url)+'" rel="noopener noreferrer" target="_blank">'+esc(txt)+'</a>':'';
const label=r=>r.status||r.resolution||r.role||(r.entry?'hit':'none');
const badge=v=>'<span class="tag '+esc(v)+'">'+esc(labs[v]||v)+'</span>';
const loc=r=>link(r.archive,r.lines?'Archive · '+(r.lines.includes('-')?'lines ':'line ')+r.lines:'Archive');
function card(r){
let c=r.entry?D.inventory[r.entry-1]:{},id=r.probe?'Probe '+r.probe:'E'+r.entry,aux=r.probe?r.day+' · '+({S:'Stanford',C:'EU Council',O:'OpenAI',D:'DeepSeek',A:'EU AI Act'}[r.panel])+' · '+r.kind:c.mint_cn.slice(0,10)+' · '+c.title;
let inn=badge(label(r))+'<strong>'+esc(id)+'</strong><div class="small" style="margin-top:6px">'+esc(aux)+'</div><h2>'+esc(r.claim||r.forecast||r.target||r.title)+'</h2>';
if(tab==='conflicts')inn+='<div class="small">'+(r.entry===79?'Time-zone error':'External discrepancy')+' · '+(r.entry===60?'Second detail':'Focal claim')+'</div>';
if(r.speaker)inn+='<strong>'+esc(r.speaker)+'</strong> · '+esc(r.horizon);
if(r.primary_status)inn+='Focal reading '+badge(r.primary_status);
if(r.event_date)inn+='<div class="small">Reference '+esc(r.event_date)+' · Day gap '+esc(r.lag_days)+'</div>';
inn+='<p>'+esc(r.finding||r.assessment||r.explanation||r.note||'')+'</p>';
if(tab==='conflicts'&&r.entry===33)inn+='<p>'+link(D.primary[34].archive,'Read the correction in E35')+'</p>';
if(r.probe)inn+='<p class="small">Candidates '+esc(r.candidates||'—')+' · Accepted '+esc(r.entry?'E'+r.entry:'—')+'</p>';
if(r.probe)inn+='<details class=small><summary>Search pattern</summary><code>'+esc(r.pattern)+'</code></details>';
if(r.role)inn+='<p>Mint '+esc(r.mint_cn)+' · Block '+esc(r.block)+' · Group '+esc(r.event_group)+'</p><code>'+esc(r.tx)+'</code><p class="small">Log position '+esc(r.legacy_log)+' (legacy) / '+esc(r.identity_log)+' (identity)</p>';
inn+='<div class="sub small">'+[loc(r),link(r.probe?r.source:r.url,r.probe?'Outside list':'Reference'),link(r.url2,'Second source')].filter(Boolean).join(' &nbsp; · &nbsp; ')+(r.source&&!r.probe?'<p>'+esc(r.source)+'</p>':'')+'</div>';
if(r.span_sha256||r.sha256)inn+='<details class=small><summary>'+(r.sha256?'File':'Passage')+' SHA-256</summary><code>'+esc(r.span_sha256||r.sha256)+'</code></details>';return '<article>'+inn+'</article>'}
function paint(){
let q=$('query').value.trim().toLowerCase(),v=$('f').value;
let a=D[tab].filter(r=>(!v||label(r)===v)&&(!q||(/^e[0-9]+$/.test(q)?r.entry===Number(q.slice(1)):(Object.values(r).join(' ')+' '+(D.inventory[r.entry-1]?.title||'')).toLowerCase().includes(q))));
$('count').textContent=a.length+' of '+D[tab].length+' rows';$('list').innerHTML=a.map(card).join('')||'<p>No matching rows.</p>'}
function change(t){tab=t;$('tabs').innerHTML=Object.keys(names).map(k=>'<button data-key="'+k+'" aria-pressed="'+(k===t)+'">'+names[k]+'</button>').join('');$('f').innerHTML='<option value="">All outcomes</option>'+[...new Set(D[t].map(label))].sort().map(k=>'<option value="'+k+'">'+esc(labs[k]||k)+'</option>').join('');$('f').value='';$('note').textContent=notes[t];paint()}
$('tabs').onclick=e=>{if(e.target.dataset.key)change(e.target.dataset.key)};$('reset').onclick=()=>{$('query').value='';change(tab)};$('query').oninput=paint;$('f').onchange=paint;change('conflicts');
</script></html>"""
(BASE/'Chronicle-Evidence.html').write_text(template.replace('PAYLOAD',json.dumps(tables,ensure_ascii=False).replace('<',r'\u003c')),encoding='utf-8')
