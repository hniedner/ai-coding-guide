#!/bin/sh
# scripts/gate/indent.sh: in the guide, what stands inside a list item is indented by four spaces for each level.
# GitHub is content with two or three. The website is not: it counts nested points as steps, or ends the list, and its
# build reports nothing. What stands inside a fenced code block is free, the fences are not.
export LC_ALL=C
# Without the setting, git prints a path with a letter like ü in quotes
files=$(git -c core.quotePath=false ls-files --cached --others --exclude-standard -- docs/guide | grep '\.md$')
[ -n "$files" ] || { echo "indent: no page of the guide found: could not check" >&2; exit 2; }
set -f
IFS='
'
found=$(awk '
  FNR == 1 { fence = "" }
  { sub(/\r$/, ""); text = $0; sub(/^ +/, "", text); indent = length($0) - length(text) }
  fence != "" { # it ends with a line that holds only the same sign, at least as often
    rest = text; gsub(substr(fence, 1, 1), "", rest)
    if (index(text, fence) != 1 || rest !~ /^ *$/) next
    fence = ""; text = "end"
  }
  text != "" && indent % 4 { print FILENAME ":" FNR ":" $0 }
  { sub(/^([-*+]|[0-9]+[.)]) +/, "", text) } # a block can open on the line of its list item
  match(text, /^(```+|~~~+)/) && substr(text, RLENGTH + 1) !~ /`/ { fence = substr(text, 1, RLENGTH) }' $files) || { echo "indent: could not check" >&2; exit 2; }
[ -z "$found" ] && exit 0
printf '%s\n' "indent: not a multiple of four spaces, so the website can show a list wrongly:" "$found" >&2
exit 1
