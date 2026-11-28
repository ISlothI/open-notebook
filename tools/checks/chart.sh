#!/usr/bin/env bash
# Renders the chart and validates it against the Kubernetes schemas and security rules.
set -euo pipefail

chart=deploy/chart
kubernetes_version=1.37.0
rendered=$(mktemp -d)
trap 'rm -rf "$rendered"' EXIT

helm lint --quiet --strict "$chart"
# Rendered as Flux renders a published chart: with build metadata in its version.
helm package --version 0.0.0+0123456789ab --app-version 0.0.0 --destination "$rendered" "$chart" > /dev/null
helm template open-notebook "$rendered/open-notebook-0.0.0+0123456789ab.tgz" --set api.replicas=2 \
  > "$rendered/manifests.yaml"
kubeconform -strict -summary -kubernetes-version "$kubernetes_version" "$rendered/manifests.yaml"
/opt/ansible/bin/python tools/checks/labels.py "$rendered/manifests.yaml"
