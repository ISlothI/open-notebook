#!/bin/sh
# Proposes the version that runs on staging for prod, as a pull request.
# Runs on the development machine, because only it can see the local cluster.
set -eu

ops=tools/dev/ops.sh
staging=open-notebook-staging
version=$($ops kubectl -n "$staging" get helmrelease open-notebook \
  -o jsonpath='{.status.history[0].chartVersion}' | cut -d+ -f1)
ready=$($ops kubectl -n "$staging" get helmrelease open-notebook \
  -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}')

if [ -z "$version" ] || [ "$ready" != True ]; then
  echo "staging is not healthy; nothing is promoted" >&2
  exit 1
fi
echo "staging runs $version and is ready"

REGISTRY=ghcr.io/islothi REPOSITORY=ISlothI/open-notebook \
  TOOLBOX="docker run --rm open-notebook-toolbox:ops" tools/release/verify.sh "$version" > /dev/null
echo "signatures of $version verified"

# A version may be promoted again after a rollback, so the branch name is unique.
branch="release/prod-$version-$(date -u +%Y%m%d%H%M)"
git switch --quiet --create "$branch" origin/main
tools/release/set-version.sh prod "$version"
git commit --quiet --all --message "chore(deploy): promote $version to prod"
git push --quiet --set-upstream origin "$branch"
gh pr create --base main --head "$branch" --title "chore(deploy): promote $version to prod" \
  --body "Promotes the release that runs on staging, unchanged, to prod. Merging this pull request is the approval; Flux deploys it."
