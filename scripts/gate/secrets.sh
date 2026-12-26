#!/usr/bin/env bash
# scripts/gate/secrets.sh <base> <head>: scan the added lines and the commit messages of base..head.
# Two passes. As text, gitleaks also sees messages and files marked -diff. In its git mode it knows the file names,
# which some rules need. The rules are those of gitleaks and one more, in secrets.toml.
set -euo pipefail
base=$1 head=$2 rules=scripts/gate/secrets.toml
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
  gitleaks stdin --config "$rules" --ignore-gitleaks-allow --redact --no-banner
gitleaks git --config "$rules" --log-opts="$base..$head" --ignore-gitleaks-allow --redact --no-banner .
echo "secrets: $count commit(s) scanned twice"
