#!/bin/sh
# Runs the load test against an environment of the local cluster; fails when an objective is missed.
set -eu

environment=${1:-staging}
host=$([ "$environment" = prod ] && echo open-notebook.localhost || echo "$environment.open-notebook.localhost")
image=grafana/k6:2.4.0@sha256:d41bb79cd8de5a7ad619b53570e3712633e8bff0937010a5c6c57a4747e7a276

mkdir -p .local/reports/load
docker run --rm --network host --add-host "$host:127.0.0.1" --user "$(id -u):$(id -g)" \
  --volume "$PWD/load:/load:ro" --volume "$PWD/.local/reports/load:/reports" \
  --volume "$PWD/.local/tls/ca.crt:/etc/ssl/certs/open-notebook-ca.crt:ro" \
  --env SSL_CERT_FILE=/etc/ssl/certs/open-notebook-ca.crt --env BASE_URL="https://$host:8443" \
  "$image" run --quiet --summary-export /reports/summary.json /load/notebook.js
