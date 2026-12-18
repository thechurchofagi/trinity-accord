"""Render linked, bilingual notes from the public v1.0 annotation edition."""
from pathlib import Path
from html import escape as esc
import hashlib
import json
import sys
import zipfile
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "research/accord-corpus"
BUNDLE = DATA / "Trinity-Accord-Annotations-v1.0.zip"
DEST = DATA / "reading/index.html"
EXPECTED = "c139bfbb17abf3080b6b38ed83872114c052f34c4be4500d4bcf61caf778c0fa"

def rows(archive, table):
    return list(map(json.loads, archive.read(BUNDLE.stem + "/" + table + ".jsonl").splitlines()))

def pair(en, zh):
    return f'<div class="rg-pair"><div lang="en">{en}</div><div lang="zh-Hans">{zh}</div></div>'

def link(url,label):
    return f'<a href="{esc(url)}">{esc(label)}</a>'

def render():
    if hashlib.sha256(BUNDLE.read_bytes()).hexdigest() != EXPECTED:
        raise ValueError("Unexpected corpus edition")
    with zipfile.ZipFile(BUNDLE) as z:
        docs = {r["doc_id"]:r for r in rows(z,"documents")}
        cases = rows(z,"reading_cases")
        spans = {r["span_id"]:r for r in rows(z,"annotations")}
        conflicts = sorted((r for r in rows(z,"claims") if r["status"]=="X"),key=lambda x:x["check_id"])
    def pointer(a, kind):
        key,lo,hi = a["doc_id"],a["line_start"],a["line_end"]
        d = docs[key]
        body = (ROOT / d["repository_path"]).read_bytes()
        segment = b"".join(body.splitlines(keepends=True)[lo-1:hi])
        if hashlib.sha256(body).hexdigest()!=d["sha256"] or hashlib.sha256(segment).hexdigest()!=a["sha256"]:
            raise ValueError(key+" source changed")
        # On GitHub a rendered Markdown preview has no stable line numbers.
        base = d["source_url"]
        if base.endswith(".md"):
            base += "?plain=1"
        url = base+f"#L{lo}"+(f"-L{hi}" if lo!=hi else "")
        label = key+f" · L{lo}"+(f"–{hi}" if lo!=hi else "")
        return f'<a class="rg-ref" data-source="{kind}" href="{esc(url)}">{label}</a>'
    out = ["""---
layout: default
reading_page: true
title: "Reading the Trinity Accord | 双语研究导读"
description: "Explore 12 bilingual questions, 35 pinned source ranges, four kinds of speaker attribution and eight historical corrections. No download required."
permalink: /research/accord-corpus/reading/
---
<style>
#rg { --pine:#175744;--rule:#c7d4ca;--clay:#85441c;overflow-wrap:anywhere; }
#rg * {box-sizing:border-box}
#rg :is(article,section,nav,[id]){scroll-margin-top:6rem}
#main-content #rg h1{font-size:clamp(2rem,3.9vw,3.12rem);letter-spacing:-.02em;line-height:1.12;margin:.6rem 0 1.25rem}
#main-content #rg h1 span{display:block;color:var(--pine);font-size:.69em;font-weight:500;margin-top:.5em;letter-spacing:.06em}
#rg .rg-label {font:600 .76rem/1.65 ui-monospace,monospace;letter-spacing:.085em;color:var(--pine)}
#rg .rg-pair{display:grid;grid-template-columns:1fr 1fr;gap:1.65rem}
#rg .rg-pair>div{min-width:0}
#rg .rg-pair [lang=en]{font:1.02rem/1.66 Georgia,serif}
#rg .rg-pair [lang=zh-Hans]{font:1rem/1.8 system-ui,sans-serif}
#main-content #rg article h3{color:#183b31;margin:.35rem 0 .65rem;line-height:1.4;font-size:1.22rem}
#main-content #rg .rg-pair [lang=zh-Hans] h3{font-family:inherit;font-size:1.12rem}
#rg article {padding:1.6rem 0 1.7rem;border-top:1px solid var(--rule)}
#rg article:target {background:#edf1e8;box-shadow:inset 3px 0 #266450;padding-inline:1rem}
#rg .rg-items{display:grid;grid-template-columns:1fr 1fr;gap:1px;padding:1px;margin-top:1rem;background:var(--rule)}
#main-content #rg .rg-items a{background:#fcfbf6;padding:.7rem .95rem;text-decoration:none;font-size:.98rem;line-height:1.5}
#main-content #rg .rg-items a:hover{background:#e2ede5}
#rg .rg-items small{display:block;margin-left:2.6rem;color:#535e56;font-size:.87rem}
#rg .rg-items b{font:600 .84rem ui-monospace,monospace;display:inline-block;width:2.6rem;color:var(--clay)}
#rg .rg-links,#rg .rg-back{display:flex;align-items:center;flex-wrap:wrap;gap:.5rem .95rem;font-size:.91rem;margin-top:1.1rem}
#main-content #rg .rg-links .rg-ref{font: .85rem/1.5 ui-monospace,monospace;border:1px solid #aec7b6;padding:.4rem .58rem;text-decoration:none;border-radius:4px;background:#fff}
#main-content #rg .rg-links .rg-ref:hover{background:#daeadf}
#main-content #rg a:focus-visible{outline:3px solid #a5541d;outline-offset:2px}
#rg .rg-back{margin-top:0;padding:.9rem 0;border-top:1px solid var(--rule)}
#rg .rg-warn .rg-label{color:var(--clay)}
#main-content #rg h2{font-size:clamp(1.45rem,2.5vw,1.95rem);margin:2.4rem 0 1.25rem}
#main-content #rg .rg-caption{font-size:.95rem;line-height:1.7;margin:1rem 0}
@media(max-width:830px){#rg .rg-pair{grid-template-columns:1fr;gap:.85rem}#rg .rg-items{grid-template-columns:1fr}#rg .rg-links{gap:.5rem}#rg .rg-pair>div+div{border-left:2px solid var(--rule);padding-left:.8rem}}
</style>
<div id="rg">
<div class="rg-label">RESEARCH CORPUS &nbsp; / &nbsp; V1.0 &nbsp; · &nbsp; 18 DEC 2026</div>
<h1>Reading the Trinity Accord<span lang="zh-Hans">三位一体协定 · 双语研究导读</span></h1>"""]
    out.append(pair(
        "How do you tell an event from its later correction, or a staged voice from an independent response? Start with a question and follow the line references to the fixed source edition.",
        "如何区分一次事件和后来的更正，或辨别角色扮演与独立回应？选择问题，点行号核对固定版本的原文。"))
    out.append("""<div class="rg-links"><a href="/research/accord-corpus/">Dataset · 研究语料</a><a href="/chronicle/sources/">Originals · 原文目录</a><a href="#voices">Voices · 发言归属</a><a href="#conflicts">Corrections · 八处勘误</a><a href="#reuse">Reuse · 复核与取样</a></div>
<p class="rg-caption">These first-party readings were prepared with AI assistance and have no independent peer review. The historical texts remain unchanged. <span lang="zh-Hans">以下是项目方在 AI 辅助下整理的解读，未经独立同行评审。所有原文及其版本地位保持不变。</span></p>
<h2 id="questions">Twelve questions · 十二个研究问题</h2>
<nav class="rg-items" aria-label="Jump to a reading case">""")
    topics=[
        ("Three philosophical premises","三条公理的论证"),
        ("Evidence and a placeholder","证据与占位文字"),
        ("What an inscription contains","铭文里实际存了什么"),
        ("One event, two dates","同一事件的两种记载"),
        ("Announcement and mint dates","公告日期与铸造日期"),
        ("One forecast in two records","同一预测出现两次"),
        ("Letters written in another voice","代拟书信的署名"),
        ("A change of view","从怀疑到重新考虑"),
        ("Authorship across revisions","版本之间的署名变化"),
        ("A simulated objection","模拟反驳的身份"),
        ("Two publication timelines","同一版本的两条时间线"),
        ("A hope for discovery","被检索与训练的证据")]
    for r,(en,zh) in zip(cases,topics,strict=True):
        key=r["case_id"]
        out.append(f'<a href="#{key}"><b>{key}</b>{esc(en)}<small lang="zh-Hans">{esc(zh)}</small></a>')
    out.append('</nav><p class="rg-caption">B = Bitcoin inscription · C = Chronicle record · L = original file line. <span lang="zh-Hans">编号 B 表示比特币铭文，C 表示编年记录，L 表示源文件行号。外链可能保留原始署名或个人信息。</span></p>')
    back='<div class="rg-back"><a href="#questions">↑ Questions · 问题目录</a><a href="#voices">Voices · 归属</a><a href="#conflicts">Corrections · 勘误</a></div>'
    bad={q["check_id"] for q in conflicts}
    for idx,r in enumerate(cases,1):
        key=r["case_id"]
        out.append(f'<article id="{key}"><div class="rg-label">{key} &nbsp; / &nbsp; READING CASE</div>')
        out.append(pair(*['<h3>'+esc(r["question_"+lang])+'</h3>'+esc(r["answer_"+lang]) for lang in ("en","zh")]))
        links=[pointer(a,"case") for a in r["anchors"]]
        links+=[link("#"+k,"Check · "+k) for k in r["check_ids"] if k in bad]
        out.append('<div class="rg-links">'+"".join(links)+'</div></article>')
        if idx%4==0:out.append(back)
    out.append('<section id="voices"><h2>Who speaks in C173? · 第 173 条里谁在发言？</h2>')
    out.append(pair("These labels describe the text. They cannot authenticate a speaker, a model version or an independent act. Compare the setup on lines 78–80 with the subsequent reply.","这些分类依据署名和上下文，无法单独验证发言者身份、模型版本或自主性。比较第 78–80 行的设定与随后出现的回答。"))
    out.append('<div class="rg-links">'+link('#R10','R10 · Framing and response · 角色设定与反驳')+'</div>')
    for key,en,zh,detail in [
          ("C173-A009","Human voice","人类发言","The recorder reflects on selection bias and the limits of the model."),
          ("C173-A012","AI output","AI 输出","The text identifies this passage as a model reply to a research request."),
          ("C173-A005","Simulated speaker","模拟角色","The model speaks as a hypothetical superintelligence and questions a premise of the second creed."),
          ("C173-A017","Third-party material","第三方引文","The record includes a scripture and translation, with source attribution.")]:
        a=spans[key]
        out.append(f'<article id="{key}"><h3>{en} · {zh}</h3>'+pair(detail,esc(a["note_zh"]))+'<div class="rg-links">'+pointer(a,"voice")+'</div></article>')
    out.append('</section><section id="conflicts" class="rg-warn"><h2>Eight corrections · 八处勘误</h2>')
    out.append(pair("The source audit marked eight of 348 selected positions as conflicting with evidence. Its judgments apply only to the selected claims. Each link below opens the selected lines or evidence cited in the audit.","来源核查在 348 个选定位置中标出 8 项冲突。每项判断只针对所列主张。下方链接指向原记录和核查研究所引的外部来源。"))
    out.append('<p class="rg-caption"><a href="https://doi.org/10.5281/zenodo.25317834">Read the source audit · 阅读核查研究</a></p>')
    for c in conflicts:
        key=c["check_id"]
        out.append(f'<article id="{key}"><div class="rg-label">{key} &nbsp; / &nbsp; X</div>')
        out.append(pair('<h3>Recorded claim · '+esc(c['claim'])+'</h3>'+esc(c["finding"]),'<h3>核查说明</h3>'+esc(c["note_zh"])))
        links=[pointer(c,"correction")]
        if key=="C033-P":links.append(link('#R04','C035 · 更正记录'))
        for i,url in enumerate(c["references"],1):
            if urlsplit(url).scheme not in ("https","http"):raise ValueError(key)
            links.append(link(url,str(i)+" · "+urlsplit(url).hostname.removeprefix('www.')))
        if key=="C118-P":
            # Preserve both historical citations and label the separate reading aid.
            links.append(link(
                "https://spaceflightnow.com/2025/05/23/faa-clears-spacex-to-launch-its-9th-starship-super-heavy-rocket-while-flight-8-mishap-investigation-continues/",
                "Additional report · Spaceflight Now 补充报道"
            ))
        out.append('<div class="rg-links">'+"".join(links)+'</div></article>')
    out.append('</section>'+back+"""<section id="reuse"><h2>Check and reuse · 复核与取样</h2>""")
    out.append(pair("For independent checks, pair the annotation file with the preserved source snapshot. The sampler keeps repeated content from appearing on both sides of an event-based split. Review translations and partial quotations separately.","可将标注包与原文快照配对，离线核对定位。取样工具按事件分组，隔离跨组完全相同的片段。翻译、近似文本和局部引文仍需另行判断。"))
    out.append("""<div class="rg-links"><a href="/research/accord-corpus/#offline">Offline verification · 离线核验</a><a href="/research/accord-corpus/#sampling">Sampling · 取样工具</a><a href="https://doi.org/10.5281/zenodo.25369697">Dataset DOI · 数据集</a></div>
<p class="rg-caption">Hongju Liu · <a href="https://creativecommons.org/licenses/by/4.0/">CC BY 4.0</a> for the annotation layer. Linked works retain their respective terms. <span lang="zh-Hans">新增标注采用署名许可。原件、引文和外部材料沿用各自的权利条款。</span></p></section></div>""")
    text="\n".join(out)+"\n"
    if "{{" in text or "{%" in text:raise ValueError("Liquid template delimiter")
    return text.encode()

if __name__=="__main__":
    payload=render()
    if sys.argv[1:]==["--check"]:
        if DEST.read_bytes()!=payload:raise SystemExit("Reading page differs from checked annotations")
    elif len(sys.argv)==1:
        DEST.parent.mkdir(exist_ok=True)
        DEST.write_bytes(payload)
    else:raise SystemExit("Usage: build_accord_reading.py [--check]")
    print("PASS 12 readings, 35 anchors, four voice examples and eight checks")
