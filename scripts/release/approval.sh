#!/usr/bin/env bash
# scripts/release/approval.sh <file with the environment as JSON>: does a person have to approve before publishing?
# The file is GitHub's answer to GET /repos/OWNER/REPO/environments/NAME. Without a required reviewer, a job that names
# the environment starts at once. Exit 1: nobody has to approve. Exit 2: could not check.
set -uo pipefail
[ $# -eq 1 ] || { echo "usage: approval.sh <file with the environment as JSON>" >&2; exit 2; }
reviewers=$(jq -e '.protection_rules | arrays | map(select(.type == "required_reviewers") | .reviewers | length) | add // 0' "$1" 2>/dev/null) ||
  { echo "release: the environment cannot be read: could not check" >&2; exit 2; }
[ "$reviewers" -gt 0 ] || { echo "release: nobody has to approve in this environment" >&2; exit 1; }
echo "release: a person has to approve, out of $reviewers named"
