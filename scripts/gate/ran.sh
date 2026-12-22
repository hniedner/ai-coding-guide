#!/bin/sh
# scripts/gate/ran.sh: no test was skipped or excused. pytest counts an expected failure as skipped in its report.
[ -s tests.xml ] || { echo "ran: no test report: could not check" >&2; exit 2; }
grep -q ' skipped="0"' tests.xml && exit 0
echo "ran: a test was skipped or marked as expected to fail" >&2
exit 1
