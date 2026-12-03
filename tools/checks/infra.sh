#!/bin/sh
# Static checks of the infrastructure code; needs no cluster.
set -eu

tofu -chdir=infra/tofu fmt -check -diff
tofu -chdir=infra/tofu init -input=false -backend=false -lockfile=readonly > /dev/null
tofu -chdir=infra/tofu validate
cd infra/ansible
for playbook in cluster.yml teardown.yml backup.yml restore.yml; do
  ansible-playbook --syntax-check "$playbook" > /dev/null
  echo "ansible: $playbook is valid"
done
