# Phase 10 – Reliability

- **Date:** 2026-11-29
- **Environment:** local cluster; staging 0.1.9, prod 0.1.4

## 1. Load test (`make load ENV=staging`)

k6, up to 8 virtual users for 5 minutes, each writing pages, searching, listing and sometimes exporting; the thresholds are the objectives of [docs/slo.md](../slo.md).

| Measure | Result | Threshold |
|---|---|---|
| Requests | 2766 (9.2 per second) | more than 500 |
| Failed requests | 0 % | below 0.5 % |
| Search p95 | 97 ms | below 500 ms |
| Save p95 | 44 ms | below 500 ms |
| Checks | 100 % | above 99 % |

All thresholds passed. The first two runs were wrong, not the system: the per-user state of the script did not work, and k6 dropped the session cookie after every iteration (401 for everything). A threshold on the request count was added, so that a run that sends nothing cannot pass. The saturation point was not searched for: the 8 GB development machine was itself the limit (phase 9 evidence).

## 2. Backup and restore

`make backup` (Ansible) streams `pg_dump` out of the database pod into `.local/backups/prod/`, outside the cluster, with a SHA-256 file; the newest 24 are kept. `make restore` checks the checksum and restores in one transaction.

## 3. Disaster recovery: the cluster is lost

`make drill`: known data is written to prod, a backup is taken, the cluster is deleted, rebuilt from code, Flux deploys prod from Git, and the backup is restored.

| Step | Duration |
|---|---|
| Cluster and its base (Ansible, OpenTofu) | 113 s |
| Flux deploys prod from Git | 107 s |
| Restore | 7 s |
| **Recovery time** | **230 s** |

```text
rows before (users, items, versions): 2|6|4
rows after (users, items, versions):  2|6|4
Must survive|Written before the disaster.
Before the upgrade|written at 21:49:08
3 passed (smoke test of prod)
```

**This run was not clean.** It was interrupted twice by the environment, and the times above cover the uninterrupted part (rebuild to verification):

1. The file sharing of Docker Desktop failed (`Resource deadlock avoided`, later `Input/output error`) after the Docker VM had kept about 1800 project files open, 1290 of them loose git objects. Docker Desktop was restarted by the student, the git objects were packed, and the affected files were recreated with the same content.
2. The script waited for the HelmRelease before Flux had created it; it now waits for its existence first.

A second complete run also restored the data (`3|9|6` before and after), but the rebuild step failed: on a fresh cluster Grafana needs longer than the default five minutes of Helm. Its timeout was raised to 15 minutes; `make cluster` and `make cluster-check` then passed.

**RPO:** the data loss equals the time since the last `make backup`; in the drill 2 s. There is no scheduled backup on the development machine, so the planned RPO of one hour is met only if backups are taken at least hourly.

## 4. Failures handled in earlier phases

| Flow | Evidence |
|---|---|
| R1 worker killed during an export | [phase 5](phase-05-pdf-export.md): finished once, 38.6 s after the kill |
| R2 embedder outage | [phase 4](phase-04-search.md): search answered in full-text mode, then hybrid again |
| R3 edit conflict | [phase 3](phase-03-user-interface.md): browser tests |
| Faulty release, rollback, drift | [phase 8](phase-08-gitops.md) |

## 5. Incident review

[Prod unavailable during a rollback](../incidents/2026-11-28-prod-unavailable-during-rollback.md), a real three-minute outage during the rollback exercise of phase 8.
