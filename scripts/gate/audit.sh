#!/bin/sh
# scripts/gate/audit.sh: look up every package of uv.lock in a database of known vulnerabilities.
# A package that is not from PyPI may be unknown there, and then it counts as clean. So each one is named, in CI as a warning.
awk -v mark="${GITHUB_ACTIONS:+::warning::}" '/^name = / {name = $3}
  /^source = / && !/registry = "https:\/\/pypi\.org\/simple"|(editable|virtual) = "\."/ {
    print mark "audit: " name " is not from PyPI. If the database does not know it, it counts as clean"}' uv.lock || exit 2
# These variables would leave groups out
env -u UV_NO_DEV -u UV_NO_GROUP -u UV_NO_DEFAULT_GROUPS uv audit --locked --preview-features audit-command
