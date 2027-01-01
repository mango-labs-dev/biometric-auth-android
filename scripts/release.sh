#!/usr/bin/env bash
# Steps for .github/workflows/release.yml.
#
# Usage:
#   GH_TOKEN=...      scripts/release.sh bump-version
#   NEW_VERSION=1.2.3 scripts/release.sh commit-version
set -euo pipefail

# Prints major, minor or patch: the label of the PR that was just merged, else patch.
bump_type() {
  local number labels
  number=$(git log -1 --pretty=%s | grep -oE '#[0-9]+' | head -1 | tr -d '#' || true)
  if [ -n "$number" ]; then
    labels=$(gh pr view "$number" --json labels --jq '.labels[].name')
    if grep -qx major <<< "$labels"; then echo major; return; fi
    if grep -qx minor <<< "$labels"; then echo minor; return; fi
  fi
  echo patch
}

# Raises LIB_VERSION in gradle.properties and writes the "new" output.
bump_version() {
  local current bump major minor patch new
  current=$(sed -n 's/^LIB_VERSION=//p' gradle.properties)
  if [[ ! "$current" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "::error::LIB_VERSION must look like 1.2.3, got '$current'"
    return 1
  fi
  bump=$(bump_type)
  IFS=. read -r major minor patch <<< "$current"
  case "$bump" in
    major) new="$((major + 1)).0.0" ;;
    minor) new="$major.$((minor + 1)).0" ;;
    *) new="$major.$minor.$((patch + 1))" ;;
  esac
  sed -i "s/^LIB_VERSION=.*/LIB_VERSION=$new/" gradle.properties
  echo "new=$new" >> "$GITHUB_OUTPUT"
  echo "$bump release: $current -> $new"
}

# Commits and tags the version that was just published.
commit_version() {
  : "${NEW_VERSION:?NEW_VERSION is required}"
  git config user.name "github-actions[bot]"
  git config user.email "github-actions[bot]@users.noreply.github.com"
  git add gradle.properties
  git commit -m "chore: bump version to $NEW_VERSION"
  git tag "v$NEW_VERSION"
  git push origin main --tags
}

case "${1:-}" in
  bump-version) bump_version ;;
  commit-version) commit_version ;;
  *)
    echo "Usage: $0 bump-version|commit-version" >&2
    exit 2
    ;;
esac
