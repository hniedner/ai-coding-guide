#!/bin/sh
# scripts/gate/measured.sh <base>: every changed Python file outside tests appears in the coverage report.
# diff-cover passes when a file is missing from it, so one `omit` line, or another folder, would hide new code.
changed=$(git diff --name-only --diff-filter=d --merge-base "$1" -- '*.py' ':!tests/') || exit 2
[ -s coverage.xml ] || { echo "measured: no coverage report: could not check" >&2; exit 2; }
status=0
for file in $changed; do
  grep -qF "filename=\"$file\"" coverage.xml && continue
  echo "measured: $file is not in the coverage report" >&2
  status=1
done
exit "$status"
