# Phase 7 – Kubernetes

- **Date:** 2026-11-28
- **Commit:** `0dd7a034`
- **Clean room on an empty GitHub runner:** [run 46182393054](https://github.com/ISlothI/open-notebook/actions/runs/46182393054): cluster, second run without change, image build and scan, deployment, smoke and 25 browser tests against staging, deletion
- **Local machine:** macOS on arm64, Docker Desktop with 4.8 GiB

## 1. From scratch, then nothing left to change

`make cluster-down`, then `make cluster` (49 s), then `make cluster-check`:

```text
localhost                  : ok=15   changed=0    unreachable=0    failed=0    skipped=3    rescued=0    ignored=0   
ansible: nothing changed
opentofu: no differences
```

The first run reported `changed=2` (cluster created, credentials stored) and `Apply complete! Resources: 10 added`. Certificates and the backup directory survived the deletion.

## 2. Secrets are generated and stay in the cluster

```text
password length 32
occurrences in state: 0
environments have different passwords
```

The state file contains `"data_wo": null` and no private key.

## 3. Isolation

NetworkPolicies, checked from inside the pods of staging:

| From | database:5432 | embedder:8001 | api:8000 | internet |
|---|---|---|---|---|
| api | open | open | blocked | blocked |
| embedder | blocked | blocked | blocked | blocked |
| web | blocked | – | blocked | – |
| a pod in prod | blocked (staging database) | – | – | – |

Both namespaces enforce the `restricted` Pod Security level; every pod of the chart runs under it.

The quota did its job twice: the first limits of the chart exceeded the staging quota, and the database pod was refused. A second attempt deadlocked: the extra pods of a rolling update and crashing old pods used the quota that the database needed. Limits now follow measurements, and the quota leaves room for one extra pod of the largest kind.

## 4. The application in the cluster

`make deploy-local` (local images, 58 s), `make smoke-cluster`: 3 passed; `make e2e-cluster`: 25 passed, three times in a row. Memory of the k3d node with staging running and the browser tests finished: 1.67 GiB.

One browser test failed in the clean room (offline draft). The cause was the test: request interception of Playwright does not reliably stop a request sent while the page unloads, so the save sometimes really succeeded. The test now switches the whole browser offline.

## 5. Password rotation, exercised

The [runbook](../runbooks/rotate-database-password.md) was followed on staging: secret changed, database and processes restarted, smoke test passed, 67 s in total.

## 6. New vulnerabilities stop the pipeline

Six days after the first release, the gate stopped the pipeline: 1 new finding in the backend image (`libzstd1`) and 58 in the database image. Both images now apply Debian security updates while building; PostgreSQL stays at the version of the pinned digest.
