#!/bin/sh
# Disaster recovery exercise: the whole cluster is lost and rebuilt from code and a backup.
# Measures the recovery time (RTO) and the data lost since the backup (RPO).
set -eu

ops=tools/dev/ops.sh
host=open-notebook.localhost
ca=.local/tls/ca.crt
api="https://$host:8443/api"
jar=$(mktemp)
trap 'rm -f "$jar"' EXIT
email="drill-$(date +%s)@example.test"
password="correct horse battery"

say() { echo "$(date -u +%H:%M:%S) $*"; }
call() {
  curl --silent --fail --cacert "$ca" --resolve "$host:8443:127.0.0.1" \
    --cookie "$jar" --cookie-jar "$jar" --header "Content-Type: application/json" "$@"
}
counts() {
  $ops kubectl -n open-notebook-prod exec statefulset/open-notebook-database -- psql -At \
    -U open_notebook -d open_notebook \
    -c "select (select count(*) from users), (select count(*) from nodes), (select count(*) from page_versions)"
}

say "writing known data to prod"
call --data "{\"email\":\"$email\",\"password\":\"$password\"}" "$api/auth/register" > /dev/null
notebook=$(call --data '{"kind":"notebook","title":"Disaster recovery"}' "$api/items" | sed 's/.*"id":"\([^"]*\)".*/\1/')
section=$(call --data "{\"kind\":\"section\",\"title\":\"S\",\"parent_id\":\"$notebook\"}" "$api/items" | sed 's/.*"id":"\([^"]*\)".*/\1/')
page=$(call --data "{\"kind\":\"page\",\"title\":\"Must survive\",\"parent_id\":\"$section\"}" "$api/items" | sed 's/.*"id":"\([^"]*\)".*/\1/')
call --request PUT --data '{"title":"Must survive","content":"Written before the disaster.","base_version":1}' "$api/pages/$page" > /dev/null
before=$(counts)
say "rows before (users, items, versions): $before"

make --no-print-directory backup > /dev/null
backup_time=$(date +%s)
say "backup taken"

say "disaster: the cluster is deleted"
lost=$(date +%s)
make --no-print-directory cluster-down > /dev/null

say "rebuilding the cluster from code"
make --no-print-directory cluster > /dev/null
say "waiting for Flux to deploy prod from Git"
# Flux creates the release only after it has read Git, so its existence is awaited first.
until $ops kubectl -n open-notebook-prod get helmrelease/open-notebook > /dev/null 2>&1; do sleep 5; done
$ops kubectl -n open-notebook-prod wait helmrelease/open-notebook --for=condition=Ready --timeout=15m > /dev/null
say "restoring the newest backup"
make --no-print-directory restore > /dev/null

after=$(counts)
call --data "{\"email\":\"$email\",\"password\":\"$password\"}" "$api/auth/sign-in" > /dev/null
content=$(call "$api/pages/$page" | sed 's/.*"content":"\([^"]*\)".*/\1/')
recovered=$(date +%s)
say "rows after (users, items, versions): $after"
say "page content: $content"

[ "$before" = "$after" ] && [ "$content" = "Written before the disaster." ]
say "recovered; RTO $((recovered - lost)) s, RPO $((lost - backup_time)) s (time between backup and loss)"
