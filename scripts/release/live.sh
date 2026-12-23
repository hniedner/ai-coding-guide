#!/usr/bin/env bash
# scripts/release/live.sh <url> <tag> [<tries> [<seconds between tries>]]: does the published website show this version?
# `make site` writes the version into version.txt. A website that cannot be read is "could not check", never a pass.
# Exit 1: it shows another version. Exit 2: could not check.
set -uo pipefail
[ $# -ge 2 ] || { echo "usage: live.sh <url> <tag> [<tries> [<seconds between tries>]]" >&2; exit 2; }
url=${1%/} tag=$2 tries=${3:-20} pause=${4:-30} code=2
[[ "$tries" =~ ^[1-9][0-9]*$ ]] || { echo "release: $tries is not a number of tries: could not check" >&2; exit 2; }
for ((try = 1; try <= tries; try++)); do # a new deployment can need some minutes to reach every server
  if found=$(curl -fsSL --max-time 10 "$url/version.txt") && curl -fsSL --max-time 10 -o /dev/null "$url/index.html"; then
    [ "$found" != "$tag" ] || { echo "release: $url shows $tag"; exit 0; }
    result="shows ${found:-nothing}, not $tag" code=1
  else
    result="cannot be read: could not check" code=2
  fi
  echo "release: try $try of $tries: $url $result" >&2
  [ "$try" -eq "$tries" ] || sleep "$pause"
done
exit "$code"
