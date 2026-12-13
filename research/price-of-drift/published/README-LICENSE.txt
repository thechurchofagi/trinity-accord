Rare outcomes and the price of drift in sequential testing
Hongju Liu
Independent researcher, Shenzhen, China
Author contact: liuhongju3@163.com
TA-TR-2026-30 v1.0 | 2026-12-13 | https://doi.org/10.5281/zenodo.25156333

Read price-of-drift-v1.0.pdf. To typeset the source, run XeLaTeX twice on
price-of-drift-v1.0.tex. The PDF digest identifies the deposited edition.
Rebuilding with other fonts, dates or engines may change the bytes.

In a single directory with all files, run:
  sha256sum -c SHA256SUMS.txt
  set -eo pipefail
  for x in audit_joint ordered variation_bounds variation_paths erasure_check
  do
    python3 "$x.py" | diff -u "$x.txt" -
  done
Use Bash and Python 3.12 with assertions enabled. No extra Python packages are needed.
AUDIT-RECEIPT.json refers to the source before DOI reservation. To recover
that source, replace both occurrences of 10.5281/zenodo.25156333 in the TeX file
with DOIBIND. SHA256SUMS.txt covers the final files except itself.

Copyright 2026 Hongju Liu. Original contributions are available under
Creative Commons Attribution 4.0 International to the extent rights are held.
https://creativecommons.org/licenses/by/4.0/
Give credit, link the license and indicate any changes. Cited works retain
their own rights. See REVIEW-AND-SOURCES.md for scope and disclosure.
