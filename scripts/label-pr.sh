#!/usr/bin/env bash
# Labels a PR major, minor or patch from its commit messages.
#
# Usage: GH_TOKEN=... PR_NUMBER=12 scripts/label-pr.sh
set -euo pipefail
: "${PR_NUMBER:?PR_NUMBER is required}"

headlines=$(gh pr view "$PR_NUMBER" --json commits --jq '.commits[].messageHeadline')
bodies=$(gh pr view "$PR_NUMBER" --json commits --jq '.commits[].messageBody')

label="patch"
if grep -qiE '^[a-z]+(\(.+\))?!:' <<< "$headlines" || grep -qi 'BREAKING CHANGE' <<< "$bodies"; then
  label="major"
elif grep -qiE '^feat(\(.+\))?:' <<< "$headlines"; then
  label="minor"
fi
echo "Determined label: $label"

for other in major minor patch; do
  gh pr edit "$PR_NUMBER" --remove-label "$other" 2> /dev/null || true
done
# The label may not exist yet in this repo.
gh label create "$label" --description "Release type: $label" --force
gh pr edit "$PR_NUMBER" --add-label "$label"
