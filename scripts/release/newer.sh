#!/usr/bin/env bash
# scripts/release/newer.sh <tag> <file with the tags of all releases>: is this tag newer than every release?
# An old tag, or an old run that somebody starts again, must not put an older website over a newer one.
# A release whose name is not vX.Y.Z does not count. Exit 1: not newer. Exit 2: could not check.
set -uo pipefail
[ $# -eq 2 ] && [ -f "$2" ] && [ -r "$2" ] || { echo "release: the list of releases cannot be read: could not check" >&2; exit 2; }
released=$(grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' "$2" || true)
newest=$(printf '%s\n' "$released" "$1" | sort -V | tail -1)
if [ "$newest" != "$1" ] || grep -qxF -- "$1" <<<"$released"; then
  echo "release: $1 is not newer than every release" >&2; exit 1
fi
echo "release: $1 is newer than every release"
