#!/usr/bin/env bash
set -euo pipefail

BRANCH=${1:-feature/rpm-avatar-proxy}
TITLE="Add Ready Player Me proxy, automatic avatars, integration tests, and CI"
BODY_FILE=PR_BODY.md

git checkout -b "$BRANCH"
git add -A
git commit -m "$TITLE"

if command -v gh >/dev/null 2>&1; then
  gh pr create --fill --title "$TITLE" --body-file "$BODY_FILE"
else
  echo "Branch created: $BRANCH"
  echo "Please push the branch and create a PR manually or install 'gh' to create it automatically:"
  echo "  git push -u origin $BRANCH"
fi
