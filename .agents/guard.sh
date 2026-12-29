#!/usr/bin/env bash
# .agents/guard.sh: run it before every shell command of an agent. How to set that up: .agents/README.md
# It reads one JSON object from standard input, with the command in .tool_input.command. Exit 2 blocks the command, and
# standard error says why. Input that it cannot read, or that holds no such command, is blocked too. Exit 0 leaves the tool's own rules to decide.
# A guard against mistakes, not a security boundary: isolation, missing credentials and the branch rule are the boundary.
# It does not understand the shell, so another spelling can always pass.
set -uo pipefail
block() { echo "Blocked: $1 Ask a person." >&2; exit 2; }
# A command wrapped over several lines with a backslash is read as one line, with single spaces
command=$(jq -er '.tool_input.command | gsub("\\\\\n|\t"; " ") | gsub(" {2,}"; " ")') || { echo "guard: cannot read hook input" >&2; exit 2; }
# Text that is only passed on is left out: comments, what follows << up to its end mark, and a quoted text with a space. A quoted word is a word
words=$(printf '%s\n' "$command" | jq -Rrs 'gsub("<<-? ?\\\\?[\"\u0027]?(?<end>\\w+)[\"\u0027]?(?<rest>[^\n]*)\n([\\s\\S]*?\n)?\\s*\\k<end>\\b"; "<<\(.rest)")
  | gsub("(?<comment>(?<![^\\s;])#[^\n]*)|\"(?<a>[^\\s\"\\\\;&|()]*)\"|\u0027(?<b>[^\\s\u0027;&|()]*)\u0027|\"(\\\\[\\s\\S]|[^\"\\\\])*\"|\u0027[^\u0027]*\u0027"; if .comment then "" else .a // .b // "_" end)') || exit 2
# If a shell is asked to run such text, read it: once with each quote as the start of a command, and once without quotes
shell='(^|[ /;&|({[:cntrl:]])((ba|z|da|k)?sh( -[^ ]+)*( -[a-z]*c |[^;&|[:cntrl:]]*<<)|eval |ssh )|<<[^[:cntrl:]]*[|] ?(ba|z|da|k)?sh'
if [[ $words =~ $shell ]]; then
  words=$(printf '%s\n' "$command" | jq -Rrs 'gsub("[\"\u0027]"; " ; ") + "\n" + gsub("[\"\u0027]"; "")') || exit 2
fi
words=$(printf '%s\n' "$words" | jq -Rrs 'gsub(" ?[0-9&]*>{1,2} ?[^ ;|&\n]*(&[0-9])?"; "")') || exit 2 # without 2>&1 and > file

# A program counts only where a command starts. A flag or branch counts only inside its own git command, which ends at ; & | or a new line
start='(^|[;&|({[:cntrl:]]|(^| )(sudo|exec|xargs|env|nohup|then|do|else|if|while|until|time|!|timeout [0-9]+[smh]?)( -[^ ]+)*) *([A-Za-z_]+=[^ ]* +)*([^ ]*/)?'
git='git( -[Cc] [^ ]+| --[^ ]+)*' rest='[^;&|[:cntrl:]]*' end='([] ;&|<>)[:cntrl:]]|$)' flags='( -[^ ]+( [^- ][^ ]*)?)*'
[[ $words =~ $git\ (commit|push|merge|rebase|am)$rest\ --no-verify$end || $words =~ $git\ commit$rest\ -[aeiopqsvz]*n[a-zA-Z]*$end ||
  $words =~ ((^|[ ;&|])(SKIP|HUSKY)=$rest|export\ (SKIP|HUSKY)=.*)$git\ (commit|push) || $words =~ \ -c\ core\.hooks[pP]ath= ]] && block "a hook may not be skipped."
[[ $words =~ $start(pkill|killall)$end ]] && block "stop only a process you started, by its process id."
[[ $words =~ ${start}gh$flags\ pr$flags\ merge$end || $words =~ ${start}gh\ api$rest/pulls/[^\ ]+/merge$end ]] && block "merging is a person's decision (SOP-07)."
[[ $words =~ $git\ push$rest(\ --force|\ --mirror|\ -[dnquv]*f[dnquv]*$end|\ [+]) ]] && block "shared history may not be rewritten."
[[ $words =~ $git\ push$rest((\ |:)(refs/)?(heads/)?main|\ --all|\ --branches)$end ]] && block "merging is a person's decision (SOP-07)."
# Without a branch, or with HEAD, it pushes the current one. So go through the line command by command, and follow a change of branch.
# Only after && is a change sure to have worked. After anything else, ask git again. Main stays in mind, to be careful
current="$git push($rest (HEAD|@)$end|( -[^ ]+)*( [^- ;&|]+)?( -[^ ]+)* *$)" on=''
while IFS= read -r part; do
  [[ $part = \&* || $on = main ]] || on=''
  part=${part#&}
  if [[ $part =~ $git\ (checkout|switch)(\ -[^\ ]+)*\ main$end ]]; then on=main
  elif [[ $part =~ ^\ *git\ (checkout|switch)\ ([^ ]+\ )*(-[cCbB]|--create)\ ([^ ]+) ]]; then on=${BASH_REMATCH[4]}
  elif [[ $part =~ ^\ *git\ switch\ ([^- ][^ ]*)\ *$ ]]; then on=${BASH_REMATCH[1]}
  elif [[ $part =~ ^\ *git\ switch\ -\ *$ ]]; then on=''
  elif [[ $part =~ $git\ (checkout|switch)\ |^\ *cd\  && $on != main ]]; then on=''; fi # a file, a branch or a folder: it cannot tell
  [[ $part =~ $current ]] || continue
  if [[ $part =~ git\ -C\ ([^ ]+) ]]; then folder=${BASH_REMATCH[1]} branch=''; else folder=. branch=$on; fi
  [ -n "$branch" ] || branch=$(git -C "$folder" symbolic-ref --short -q HEAD 2>/dev/null) || block "could not tell which branch this pushes. Name it."
  [ "$branch" != main ] || block "you are on main, and merging is a person's decision (SOP-07)."
done < <(printf '%s\n' "$words" | jq -Rrs 'gsub("\\s*&&\\s*"; "\u0001") | gsub("[;&|()]"; "\n") | gsub("\u0001"; "\n&")')
exit 0
