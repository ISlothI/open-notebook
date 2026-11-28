#!/bin/sh
# Sets the chart version that an environment runs; the only line a release changes.
set -eu

environment=$1
version=$2
file="deploy/envs/$environment/release.yaml"

case $version in
  *[!0-9.]* | "") echo "not a release version: $version" >&2; exit 1 ;;
esac
sed -i.bak "s/^    tag: \".*\"$/    tag: \"$version\"/" "$file"
rm -f "$file.bak"
grep -q "^    tag: \"$version\"$" "$file"
