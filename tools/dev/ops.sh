#!/bin/sh
# Runs a command in the ops toolbox with access to Docker and the local cluster.
# Access to the Docker socket equals administrator rights on the Docker host (see ADR 0012).
set -eu

socket=/var/run/docker.sock
image=open-notebook-toolbox:ops
socket_group=$(docker run --rm --volume "$socket:$socket" --entrypoint stat "$image" -c %g "$socket")
terminal=$([ -t 0 ] && echo --tty || true)

# shellcheck disable=SC2086 # $terminal is either empty or one option
exec docker run --rm --interactive $terminal --network host \
  --user "$(id -u):$(id -g)" --group-add "$socket_group" \
  --volume "$socket:$socket" --volume "$PWD:/workspace" \
  --env HOST_WORKSPACE="$PWD" --env KUBECONFIG=/workspace/.local/kubeconfig \
  --env TF_PLUGIN_CACHE_DIR=/workspace/.local/tofu/plugins --env TF_IN_AUTOMATION=1 \
  --env TF_VAR_git_branch --env TF_VAR_preview_environment --env GH_TOKEN \
  --env ANSIBLE_FORCE_COLOR="${ANSIBLE_FORCE_COLOR:-0}" \
  "$image" "$@"
