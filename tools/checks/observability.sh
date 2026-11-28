#!/bin/sh
# Checks the recording and alerting rules and their unit tests with promtool.
set -eu

image=prom/prometheus:v3.16.0@sha256:e04987641b57704f408e31f6373ba4138ecf27cb4a165d24aabb6c38fddd0f06
docker run --rm --network none --entrypoint promtool --user "$(id -u):$(id -g)" \
  --volume "$PWD/observability/rules:/rules:ro" --workdir /rules "$image" \
  check rules recording.yml alerts.yml
docker run --rm --network none --entrypoint promtool --user "$(id -u):$(id -g)" \
  --volume "$PWD/observability/rules:/rules:ro" --workdir /rules "$image" \
  test rules tests.yml
