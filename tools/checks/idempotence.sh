#!/bin/sh
# Applies the cluster code once more and fails if anything would change.
set -eu

recap=$(tools/dev/ops.sh sh -c 'cd infra/ansible && ansible-playbook cluster.yml' | tee /dev/stderr | grep -E '^localhost')
case $recap in
  *"changed=0"*"failed=0"*) echo "ansible: nothing changed" ;;
  *) echo "ansible changed the host or the cluster: $recap" >&2; exit 1 ;;
esac

set +e
tools/dev/ops.sh tofu -chdir=infra/tofu plan -input=false -detailed-exitcode -lock=false > /dev/null
result=$?
set -e
case $result in
  0) echo "opentofu: no differences" ;;
  2) echo "opentofu: the cluster differs from the code" >&2; exit 1 ;;
  *) exit "$result" ;;
esac
