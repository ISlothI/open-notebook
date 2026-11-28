#!/bin/sh
# Updates the hash-pinned Ansible requirements of the toolbox.
set -eu

cd "$(dirname "$0")/../.."
image=$(docker build --quiet --target lock backend)
docker run --rm --user "$(id -u):$(id -g)" --env HOME=/tmp --volume "$PWD/tools/toolbox:/work" \
  --workdir /work "$image" uv pip compile --quiet --generate-hashes --python-platform linux \
  --custom-compile-command "tools/dev/lock-ansible.sh" requirements.in --output-file requirements.txt
