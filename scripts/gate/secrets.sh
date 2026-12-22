#!/usr/bin/env bash
# scripts/gate/secrets.sh <base> <head>: scan the added lines and the commit messages of base..head.
# Two passes. As text, gitleaks also sees messages and files marked -diff. In its git mode it knows the file names,
# which some rules need.
set -euo pipefail
base=$1 head=$2
count=$(git rev-list --count "$base..$head")
if [ "$count" -eq 0 ]; then
  echo "secrets: no commit in $base..$head: could not check" >&2; exit 2
fi
for file in .gitleaksignore .gitleaks.toml; do
  if [ -e "$file" ]; then echo "secrets: $file is not allowed: it can empty the rules" >&2; exit 1; fi
done
git log --patch --text --no-textconv --no-ext-diff --no-color -U0 --diff-merges=first-parent \
  --output-indicator-new=' ' "$base..$head" |
  LC_ALL=C sed '/^-/d' |
  gitleaks stdin --ignore-gitleaks-allow --redact --no-banner
gitleaks git --log-opts="$base..$head" --ignore-gitleaks-allow --redact --no-banner .
echo "secrets: $count commit(s) scanned twice"
