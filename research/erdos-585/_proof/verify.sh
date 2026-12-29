#!/usr/bin/env bash
# Apache-2.0. Run with Bash, Python >=3.10, git, coreutils and elan.
set -euo pipefail
if [[ $# -ne 1 ]]; then echo 'Usage: bash verify.sh /path/to/mathlib4' >&2; exit 2; fi
mathlib="$(cd "$1" && pwd -P)"
cd "$(dirname "$0")"
unset LEAN_PATH LEAN_SRC_PATH
expected=58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf
actual="$(git -C "$mathlib" rev-parse HEAD)"
test "$expected" = "$actual" || { echo "Unexpected mathlib revision $actual" >&2; exit 1; }
git -C "$mathlib" diff --quiet HEAD --
cmp mathlib-manifest.json "$mathlib/lake-manifest.json"
test "$(lean --short-version)" = 4.37.1 || { lean --version; exit 1; }
test "$(cat lean-toolchain)" = "leanprover/lean4:v4.37.1"
sha256sum --quiet -c SHA256SUMS
dep="$(cd "$mathlib" && lake env printenv LEAN_PATH)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export LEAN_PATH="$tmp:$dep"
export LEAN_NUM_THREADS=1
lean --version
echo "mathlib $actual"
python3 verify.py "$tmp"
if [[ "${REPLAY:-0}" = 1 ]]; then
  "$(lean --print-prefix)/bin/leanchecker" -v --fresh Audit585
fi
