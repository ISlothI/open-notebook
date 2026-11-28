#!/bin/sh
# Runs the browser tests against an environment of the local cluster.
set -eu

environment=${1:-staging}
host=$([ "$environment" = prod ] && echo open-notebook.localhost || echo "$environment.open-notebook.localhost")

mkdir -p .local/reports/e2e-cluster
docker build --quiet --target e2e --tag open-notebook-web:e2e web > /dev/null
docker run --rm --init --network host --add-host "$host:127.0.0.1" --shm-size 512m \
  --user "$(id -u):$(id -g)" --env HOME=/tmp --env CI="${CI:-}" \
  --env E2E_BASE_URL="https://$host:8443" \
  --volume "$PWD/.local/reports/e2e-cluster:/reports" open-notebook-web:e2e
