#!/bin/sh
# scripts/gate/settings.sh: the tools read their settings from ./pyproject.toml and from nowhere else.
# A second settings file, a list of excused type errors, or an ignored file that is committed anyway, would switch checks off without an owner.
files=$(git -c core.quotePath=false ls-files --cached --others --exclude-standard) || { echo "settings: git could not run" >&2; exit 2; }
hidden=$(git -c core.quotePath=false ls-files --cached --ignored --exclude-standard) || exit 2
rivals=$(printf '%s\n' "$files" | grep -E '(^|/)(\.?ruff\.toml|\.coveragerc[^/]*|(based)?pyrightconfig\.json|\.?pytest\.(ini|toml)|tox\.ini|setup\.cfg|\.?pylintrc[^/]*|\.importlinter|\.gitleaks[^/]*|\.?zizmor\.ya?ml|actionlint\.ya?ml)$|(^|/)(uv\.toml|\.(rg)?ignore)$|^(GNUm|m)akefile$|/pyproject\.toml$|(^|/)\.basedpyright/')
[ -z "$rivals$hidden" ] && exit 0
[ -z "$rivals" ] || echo "settings: second settings file: $rivals" >&2
[ -z "$hidden" ] || echo "settings: committed although .gitignore hides it from the tools: $hidden" >&2
exit 1
