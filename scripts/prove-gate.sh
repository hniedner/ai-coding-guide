#!/usr/bin/env bash
# scripts/prove-gate.sh: remove one line of the gate at a time. If `prove` still reports success, that line is unproven.
set -uo pipefail
root=$(git rev-parse --show-toplevel) || exit 2
[ -z "$(git -C "$root" status --porcelain)" ] || { echo "prove-gate: commit first" >&2; exit 2; }
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
export GIT_AUTHOR_NAME=prove GIT_AUTHOR_EMAIL=prove@example.invalid
export GIT_COMMITTER_NAME=$GIT_AUTHOR_NAME GIT_COMMITTER_EMAIL=$GIT_AUTHOR_EMAIL
# If `prove` already fails with every line in place, its failure proves nothing about a removed line
bash "$root/scripts/prove.sh" >"$work/out" 2>&1 || { echo "prove-gate: prove fails before any line is removed" >&2; tail -5 "$work/out" >&2; exit 2; }
unproven=0
while IFS=: read -r number line; do
  git clone -q "$root" "$work/r" && awk -v skip="$number" 'NR != skip' Makefile >"$work/r/Makefile" &&
    git -C "$work/r" commit -qam "without a line" || { echo "prove-gate: could not remove: $line" >&2; exit 2; }
  if (cd "$work/r" && STOP_AT_FIRST_MISS=1 bash scripts/prove.sh) >"$work/out" 2>&1; then
    echo "UNPROVEN $line"; unproven=$((unproven + 1))
  elif reason=$(grep -m1 -oE '(MISSED|red before).*' "$work/out"); then
    echo "proven  $line  <- $reason"
  else
    echo "COULD NOT CHECK  $line"; tail -3 "$work/out"; unproven=$((unproven + 1))
  fi
  rm -rf "$work/r"
done < <(awk '/^(static|test|changed):/ {on=1; next} /^[^\t]/ {on=0} on && /^\t/ {sub(/^\t/, ""); print NR ":" $0}' Makefile)
echo "$unproven unproven"
[ "$unproven" -eq 0 ]
