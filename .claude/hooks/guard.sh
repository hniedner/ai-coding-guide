#!/usr/bin/env bash
# PreToolUse hook. Exit 2 blocks the call and shows stderr to the agent; exit 0 leaves the normal permission flow.
# A guard against mistakes, not a security boundary: isolation and missing credentials are the boundary.
set -uo pipefail
command=$(jq -er '.tool_input.command // ""') || { echo "guard: cannot read hook input" >&2; exit 2; }
block() { echo "Blocked: $1 Ask a person." >&2; exit 2; }
case "$command" in
  *"--no-verify"* | *"commit -n"* | *"SKIP="*) block "a hook may not be skipped." ;;
  *"push "*"--force"* | *"push --force"* | *"push -f"* | *"--force-with-lease"* | *"push "*" +"*) block "shared history may not be rewritten." ;;
  *"pkill"* | *"killall"*) block "stop only a process you started, by its process id." ;;
  *"gh pr merge"* | *"push "*" main"* | *"push "*":main"* | *"push "*"refs/heads/main"*) block "merging is a person's decision (SOP-07)." ;;
esac
# The short flags, alone or bundled, anywhere in the same command
no_verify='git commit[^;&|[:cntrl:]]* -[aeiopqsvz]*n[aeiopqsvz]*( |$)'
force='git push[^;&|[:cntrl:]]* -[dnquv]*f[dnquv]*( |$)'
[[ $command =~ $no_verify ]] && block "a hook may not be skipped."
[[ $command =~ $force ]] && block "shared history may not be rewritten."
exit 0
