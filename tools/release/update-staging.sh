#!/bin/sh
# Commits the new version of staging to main. Runs in the release workflow.
# A push with the workflow's token starts no other workflow, so this cannot loop.
set -eu

version=$1
git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"

for attempt in 1 2 3; do
  git fetch --quiet origin main
  git reset --quiet --hard origin/main
  tools/release/set-version.sh staging "$version"
  if git diff --quiet; then
    echo "staging already runs $version"
    exit 0
  fi
  git commit --quiet --all --message "chore(deploy): release $version to staging"
  if git push --quiet origin HEAD:main; then
    echo "staging set to $version"
    exit 0
  fi
  echo "main moved during attempt $attempt; trying again" >&2
done
exit 1
