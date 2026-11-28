#!/bin/sh
# Runs the smoke test against an environment of the local cluster, through its ingress and TLS.
set -eu

environment=${1:-staging}
host=$([ "$environment" = prod ] && echo open-notebook.localhost || echo "$environment.open-notebook.localhost")

docker build --quiet --target dev --tag open-notebook-backend:dev backend > /dev/null
# Host names under .localhost are not resolved inside containers by every resolver.
docker run --rm --network host --add-host "$host:127.0.0.1" \
  --volume "$PWD/.local/tls/ca.crt:/ca.crt:ro" \
  --env SMOKE_BASE_URL="https://$host:8443" --env SMOKE_CA_FILE=/ca.crt \
  open-notebook-backend:dev pytest -q -p no:cacheprovider tests/smoke
