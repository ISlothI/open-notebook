#!/bin/sh
# Deploys locally built images to one environment of the local cluster, without the registry.
# For testing changes before they are released, in the preview environment; staging and prod
# follow Git through Flux.
set -eu

environment=${1:-preview}
host=$([ "$environment" = prod ] && echo open-notebook.localhost || echo "$environment.open-notebook.localhost")

tools/dev/ops.sh k3d image import --cluster open-notebook --mode direct \
  open-notebook-backend:local open-notebook-web:local open-notebook-database:local
tools/dev/ops.sh helm upgrade --install open-notebook deploy/chart \
  --namespace "open-notebook-$environment" --wait --timeout 6m \
  --set environment="$environment" --set host="$host" \
  --set images.backend=open-notebook-backend:local \
  --set images.web=open-notebook-web:local \
  --set images.database=open-notebook-database:local
