The Limits of Evaluating Superintelligence: Information, Time, and Risk Under Strategic Adaptation
Hongju Liu
Independent researcher, Shenzhen, China
Author contact: liuhongju3@163.com
TA-TR-2026-31 v1.0 | 2026-12-15 | https://doi.org/10.5281/zenodo.25219474

Read limits-of-evaluating-superintelligence-v1.0.pdf. To typeset the source, run XeLaTeX three times on
limits-of-evaluating-superintelligence-v1.0.tex. The PDF digest identifies the deposited edition.
Rebuilding with other fonts, dates or engines may change the bytes.

Run the following commands in a directory with all the files.
  sha256sum -c SHA256SUMS.txt
  set -eo pipefail
  for x in core transfer clues binding batch
  do
    python3 "$x.py" | diff -u "$x.txt" -
  done
Use Bash and Python 3.12 with assertions enabled. No extra Python packages are needed.
AUDIT-RECEIPT.json refers to the source before DOI reservation. To recover
that source, replace both occurrences of 10.5281/zenodo.25219474 in the TeX file
with DOIBIND. SHA256SUMS.txt covers the final files except itself.

Copyright 2026 Hongju Liu. Original contributions are available under
Creative Commons Attribution 4.0 International to the extent rights are held.
https://creativecommons.org/licenses/by/4.0/
Give credit, link the license and indicate any changes. Cited works retain
their own rights. See REVIEW-AND-SOURCES.md for scope and disclosure.
