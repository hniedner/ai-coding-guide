#!/usr/bin/env bash
# .agents/guard.sh: run it before every shell command of an agent. How to set that up: .agents/README.md
# It reads one JSON object from standard input, with the command in .tool_input.command. Exit 2 blocks the command, and
# standard error says why. Input that it cannot read, or that holds no such command, is blocked too. Exit 0 leaves the tool's own rules to decide.
# A guard against mistakes, not a security boundary: isolation and missing credentials are the boundary.
set -uo pipefail
# A command wrapped over several lines with a backslash is read as one line, with single spaces
command=$(jq -er '.tool_input.command | gsub("(\\\\\n|[ \t])+"; " ")') || { echo "guard: cannot read hook input" >&2; exit 2; }
# The same without quoted text, so that a commit message is not read as a flag
bare=$(jq -nr --arg c "$command" '$c | gsub("\"(\\\\[\\s\\S]|[^\"\\\\])*\"|\u0027[^\u0027]*\u0027"; "_")') || exit 2
block() { echo "Blocked: $1 Ask a person." >&2; exit 2; }

# A flag or branch counts only inside its own git command, which ends at ; & | or a new line
git='git( -[Cc] ("[^"]*"|[^ ]+)| --[^ ]+)*' rest='[^;&|[:cntrl:]]*' end='([]["'\'' ;&|<>)[:cntrl:]]|$)'
no_verify="$git commit$rest -[aeiopqsvz]*n[a-zA-Z]*$end"
force="$git push$rest( --force| -[dnquv]*f[dnquv]*$end| [\"']?[+])"
to_main="$git push$rest( |:|[\"'])(refs/heads/)?main$end"

case "$command" in
  *"--no-verify"* | *"SKIP="*) block "a hook may not be skipped." ;;
  *"pkill"* | *"killall"*) block "stop only a process you started, by its process id." ;;
  *"gh pr merge"*) block "merging is a person's decision (SOP-07)." ;;
esac
[[ $bare =~ $no_verify ]] && block "a hook may not be skipped."
[[ $command =~ $force ]] && block "shared history may not be rewritten."
[[ $command =~ $to_main ]] && block "merging is a person's decision (SOP-07)."
exit 0
