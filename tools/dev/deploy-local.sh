#!/bin/sh
# Deploys locally built images and the chart of the working tree to the preview environment.
# The environment first gets the release that runs on staging, so that the upgrade from it is
# tested, not only a fresh installation. Staging and prod follow Git through Flux.
set -eu

namespace=open-notebook-preview
host=preview.open-notebook.localhost
released=$(sed -n 's/^    tag: "\(.*\)"$/\1/p' deploy/envs/staging/release.yaml)
ops=tools/dev/ops.sh

if ! $ops helm status open-notebook --namespace "$namespace" > /dev/null 2>&1; then
  echo "installing release $released, which runs on staging"
  $ops helm install open-notebook oci://ghcr.io/islothi/charts/open-notebook --version "$released" \
    --namespace "$namespace" --server-side=true --wait --timeout 6m \
    --set environment=preview --set host="$host"
fi

echo "upgrading to the images and the chart of this working tree"
$ops k3d image import --cluster open-notebook --mode direct \
  open-notebook-backend:local open-notebook-web:local open-notebook-database:local
# Applied server-side, as Flux does.
$ops helm upgrade open-notebook deploy/chart --namespace "$namespace" --server-side=true \
  --wait --timeout 6m \
  --set environment=preview --set host="$host" \
  --set images.backend=open-notebook-backend:local \
  --set images.web=open-notebook-web:local \
  --set images.database=open-notebook-database:local
