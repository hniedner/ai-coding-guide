#!/bin/sh
# scripts/release/marks.sh <folder>: no built page shows the mark of a list, or a row of a table, in its running text.
# That happens when the empty line above a list is missing: GitHub does not need it, the website does, and its build
# reports nothing. Code blocks may show both.
export LC_ALL=C
pages=$(find "$1" -name '*.html') && [ -n "$pages" ] || { echo "marks: no page in $1: could not check" >&2; exit 2; }
set -f
IFS='
'
found=$(awk '
  FNR == 1 { text = code = 0 }
  /<article/ { text = 1; seen++ }
  /<\/article>/ { text = 0 }
  text && !code {
    line = $0; sub(/^[ \t]*(<(p|li)( [^>]*)?>)*/, "", line)
    if (line ~ /^(([-*+]|[0-9][0-9]?[.)])[ \t]|\|)/) print FILENAME ":" FNR ":" line
  }
  /<pre/ { code = 1 }
  /<\/pre>/ { code = 0 }
  END { if (seen < ARGC - 1) exit 2 }' $pages) || { echo "marks: a page without its text: could not check" >&2; exit 2; }
[ -z "$found" ] && exit 0
printf '%s\n' "marks: the website shows these as plain text. Is an empty line missing above them, or is it 1) and not 1.?" "$found" >&2
exit 1
