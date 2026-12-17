Reading the Chronicle Against the Record: A Source-Critical Audit of the Trinity Accord AI Chronicle
Hongju Liu | Independent researcher, Shenzhen, China
Author contact: liuhongju3@163.com
TA-TR-2026-33 | v1.0 | 17 December 2026 | https://doi.org/10.5281/zenodo.25317834

This English preprint examines the creator's own collection. OpenAI ChatGPT contributed substantially to the design, retrieval, checks, coding, analysis, writing and publication. There has been no independent peer review. The preprint leaves the original Chronicle unchanged.

Start with chronicle-source-audit-v1.0.pdf. Use Chronicle-Evidence.html in a browser for offline search and REVIEW-AND-SOURCES.md for scope, table definitions, methods and source checks. Links to external sources require internet access. The six CSV tables and the two Python scripts provide the underlying data and calculations. For offline replay with Python 3.10 or later run

    python3 reproduce.py > replay.json
    diff -u results.json replay.json

The optional --checkout argument enables original-file checks using the pinned repository tree. Only a reader examining the evidence can reassess the findings. Compile chronicle-source-audit-v1.0.tex twice with pdfLaTeX on a standard TeX Live installation to typeset the paper. Check the publication bytes before making local changes with

    sha256sum -c SHA256SUMS.txt

The edition contains 20 files including this note and the checksum list. Compiler and date metadata can change PDF bytes. Use the deposited PDF for identity and time-stamp checks.

Copyright 2026 Hongju Liu. The author's original material in this deposit is available under CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/). Quoted and linked material remains subject to the rights of its respective holders.
