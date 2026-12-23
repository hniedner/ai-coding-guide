#!/usr/bin/env bash
# scripts/release/check.sh <tag> [<file for the notes>]: may HEAD be released under this tag?
# The tag is vX.Y.Z and the version in pyproject.toml, HEAD was a state of main, and CHANGELOG.md has notes for it.
# MAIN names the branch that counts as main. Exit 1: refused. Exit 2: could not check.
set -uo pipefail
[ $# -ge 1 ] || { echo "usage: check.sh <tag> [<file for the notes>]" >&2; exit 2; }
tag=$1 main=${MAIN:-origin/main}
[[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "release: $tag is not vX.Y.Z" >&2; exit 1; }
version=$(uv version --short) || { echo "release: uv could not read the version: could not check" >&2; exit 2; }
[ "$tag" = "v$version" ] || { echo "release: $tag is not the version in pyproject.toml, which is $version" >&2; exit 1; }
commit=$(git rev-parse HEAD) && states=$(git rev-list --first-parent "$main") ||
  { echo "release: git could not read HEAD or $main: could not check" >&2; exit 2; }
# first-parent: a commit of a merged branch was never a state of main
grep -qx "$commit" <<<"$states" || { echo "release: $commit is not a state of $main" >&2; exit 1; }
grep -qxF "## $version" CHANGELOG.md 2>/dev/null || { echo "release: CHANGELOG.md has no section for $version" >&2; exit 1; }
# The section ends at the next heading of its level. Blank lines before its first text are left out
notes=$(awk -v heading="## $version" '$0 == heading {on = 1; next} /^## / {on = 0} on && (text || NF) {text = 1; print}' CHANGELOG.md)
[ -n "$notes" ] || { echo "release: the section for $version in CHANGELOG.md is empty" >&2; exit 1; }
[ $# -lt 2 ] || printf '%s\n' "$notes" >"$2" || { echo "release: could not write $2: could not check" >&2; exit 2; }
echo "release: $tag is $commit, a state of $main, with notes"
