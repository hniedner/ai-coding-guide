#!/bin/sh
# scripts/gate/neutral.sh: this kit belongs to no AI tool. No tracked file names one, and no tool's own files are tracked.
# It looks for the names below in the content and the path of every tracked file, and for the paths below. Any other name
# passes. So does a name that is drawn in a picture, compressed or written in UTF-16, and one in a commit message or on
# the code host.
# A tool's file that is new in .gitignore needs a look here: is its path caught?
# If the title or link of a cited study holds a name, a person adds an exemption for that line.
# Not for your own project if it may name its tools: then delete this script, its line in the Makefile and its planted faults.
export LC_ALL=C # read bytes: in UTF-8, macOS finds no name in a line with a byte that is no text
names='claude|anthropic|codex|openai|chatgpt|gemini|copilot|opencode'
# Files whose path holds no name: those of tools whose name is an ordinary word, and those under .github.
# git prints a path with a letter like ü in quotes
owned='(^"?|/)\.((cursor|pi)(/|"?$)|cursorrules"?$)|^"?\.github/(hooks|agents|skills|prompts|instructions|mcp\.json)(/|"?$)'
files=$(git ls-files --cached) || { echo "neutral: git could not run" >&2; exit 2; }
# Three files must hold the names: what is ignored, what is looked for, and what is planted
# One page cites the makers of models as sources. There only, a numbered line with a link may hold a name
sources=docs/guide/15-why-this-guide.md
search() {
  git grep "$@" -naiE "$names" -- . ':!/.gitignore' ':!/scripts/gate/neutral.sh' ':!/scripts/prove.sh' ":!/$sources"; [ $? -le 1 ] || return
  git grep "$@" -naiE -e "$names" --and --not -e '^[0-9]+\. .*\]\(https://' -- ":/$sources"; [ $? -le 1 ]
}
# In the working copy, and in what a commit would take: they can differ
texts=$(search && search --cached) || { echo "neutral: git could not run" >&2; exit 2; }
paths=$(printf '%s\n' "$files" | grep -iE "$names|$owned")
[ $? -le 1 ] || { echo "neutral: grep could not run" >&2; exit 2; }
[ -z "$texts$paths" ] && exit 0
# printf and not echo: echo stops at a backslash and c, as in a path of Windows
[ -z "$texts" ] || printf '%s\n' "neutral: a text names a tool, in the working copy or as staged (after a correction: git add):" \
  "$(printf '%s\n' "$texts" | sort -u)" >&2
[ -z "$paths" ] || printf '%s\n' "neutral: the file of a tool is tracked: $paths" >&2
exit 1
