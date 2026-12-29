#!/bin/sh
# scripts/gate/ran.sh: every test in tests/ ran with all its cases, and none failed, was skipped or excused. The report counts, not the exit
# code of pytest, which other code can change. pytest counts an expected failure as skipped.
[ -s tests.xml ] || { echo "ran: no test report: could not check" >&2; exit 2; }
status=0
# In a message of a test the report writes < as &lt;, so only pytest's own line starts with <testsuite
if ! grep -qE '<testsuite [^>]* errors="0" failures="0" skipped="0" ' tests.xml; then
  echo "ran: a test failed, was skipped or marked as expected to fail" >&2; status=1
fi
# pytest says nothing about a test it does not find, in a file or a class whose name it does not know. A fixture is no test
names=$(find tests -name '*.py' -exec awk '/^ *@([A-Za-z_]+[.])?fixture([^A-Za-z0-9_]|$)/ {fixture = 1}
  /^ *(async +)?def / {if (!fixture && match($0, /def +test_[A-Za-z0-9_]+/)) {name = substr($0, RSTART, RLENGTH); sub(/def +/, "", name); print name}; fixture = 0}' {} +) || exit 2
# Two files may hold a test of the same name, so each name must have run as often as it is written
found=$(grep -oE 'classname="[^"]*" name="test_[A-Za-z0-9_]+' tests.xml | sort -u | sed 's/.*"/ran /')
printf '%s\n' "$found" "$names" | awk '$1 == "ran" {ran[$2]++; next} NF {written[$1]++}
  END {for (name in written) if (ran[name] < written[name]) {print "ran: " name " is in tests/ and did not run. If it is no test, give it another name"; bad = 1}; exit bad}' >&2 || status=1
# A hook or a setting can leave out one case of a test whose other cases run. So count what pytest found, and what the report holds
[ -s cases.txt ] || { echo "ran: no list of the cases, which pytest_itemcollected in tests/conftest.py writes: could not check" >&2; exit 2; }
{ sort -u cases.txt | sed 's/[[:cntrl:]].*//; s/^/found /'; grep -oE 'classname="[^"]*" name="[^"]*' tests.xml | sort -u | sed 's/.* name="//; s/\[.*//; s/^/ran /'; } |
  awk '{kind = $1; sub(/^[a-z]+ /, ""); count[kind, $0]++; names[$0] = 1}
  END {for (name in names) if (count["ran", name] < count["found", name]) {print "ran: " name ": pytest found " count["found", name] " cases, and " count["ran", name] + 0 " ran"; bad = 1}; exit bad}' >&2 || status=1
exit "$status"
