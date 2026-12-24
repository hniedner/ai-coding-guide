#!/bin/sh
# scripts/gate/ran.sh: every test in tests/ ran, and none failed, was skipped or excused. The report counts, not the exit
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
for name in $(printf '%s\n' "$names" | sort -u); do # two files may hold a test of the same name, so both must have run
  want=$(printf '%s\n' "$names" | grep -cx "$name")
  ran=$(grep -oE "classname=\"[^\"]*\" name=\"$name(\"|\[)" tests.xml | sort -u | wc -l)
  [ "$ran" -ge "$want" ] || { echo "ran: $name is in tests/ and did not run. If it is no test, give it another name" >&2; status=1; }
done
exit "$status"
