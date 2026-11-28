# Phase 8 – GitOps

- **Date:** 2026-11-28
- **Commits:** from `55ab406` (Flux, #17) to `17ca502` (#23)
- **Environment:** local k3d cluster, Flux 2.10 from the community chart

Everything below happened through Git and Flux; no application object was changed by hand, except the drift and signature experiments, which exist to show that Flux undoes or refuses such changes.

## 1. Automated release to staging

Every merge that changes the application produced a signed chart and a commit by the release workflow, which Flux applied:

| Merge | Release run | Commit by the workflow | Ready on staging |
|---|---|---|---|
| #17 | [46187757976](https://github.com/ISlothI/open-notebook/actions/runs/46187757976) | `d1daa89 chore(deploy): release 0.1.5 to staging` | failed, see 4 |
| #19 | 0.1.7 | `chore(deploy): release 0.1.7 to staging` | 34 s after the reconciliation |

## 2. Promotion to prod

`make promote` checked that staging was ready with 0.1.7, verified the signatures and opened [#20](https://github.com/ISlothI/open-notebook/pull/20), which changed one line. After the merge:

- the `publish-release` workflow created the GitHub release `v0.1.7` with notes;
- Flux upgraded prod from 0.1.4 in 35 s; the health endpoint answered `ok` throughout (checked every 10 s);
- a page written before the upgrade was unchanged afterwards (`"written at 21:49:08"`).

## 3. Drift, signatures

| Experiment | Result |
|---|---|
| `kubectl scale deployment open-notebook-api --replicas 0` in prod | Flux reported `DriftDetected`, then `DriftCorrected`: 2 replicas again after 15 s |
| `OCIRepository` expecting another signer | `no matching CertificateIdentity found` |
| `OCIRepository` of an unsigned artifact (`open-notebook-backend:0.1.7-amd64`) | `no signatures found` |
| The real release | `SourceVerified=True: verified signature of revision 0.1.7@sha256:e2310880...` |

The two test objects lived in a temporary namespace, which was deleted afterwards.

## 4. Failures found by the first real releases

| Finding | Effect | Fix |
|---|---|---|
| Flux appends `+<digest>` to the chart version; the `helm.sh/chart` label became invalid | 0.1.1–0.1.3 could not be installed by Flux | label sanitised; the chart check now renders such a version and validates labels (#16) |
| Every deployment added a pod during a release while the database pod was replaced; the database no longer fitted the quota | the 0.1.5 upgrade of staging timed out | worker and embedder replace their pod instead (#18, #19) |
| `upgrade.remediation.retries: 0` means no remediation at all in Flux | staging stayed broken instead of rolling back | one retry with rollback (#18); afterwards staging rolled back to 0.1.4 by itself |
| Changing a deployment strategy to `Recreate` is refused when applied server-side over an existing deployment | 0.1.6 could not be applied over 0.1.4 | `RollingUpdate` with `maxSurge: 0`; the clean room now upgrades from the release on staging instead of only installing (#19) |

## 5. Manual rollback, and the incident it caused

Prod was rolled back by reverting the promotion ([#21](https://github.com/ISlothI/open-notebook/pull/21)). Flux applied 0.1.4, whose old rollout strategy filled the quota while the database pod was being replaced: **prod was unavailable from 22:07:40 to 22:10:33 UTC**. The quota was raised by OpenTofu at 22:10:01, the database started at 22:10:25, prod answered again at 22:10:33 and finished the rollback to 0.1.4 at 22:10:56. No data was lost. The fix was merged as [#22](https://github.com/ISlothI/open-notebook/pull/22). The blameless review is part of phase 10; the raw events are in [incidents/raw](../incidents/raw/).

Since then, `make cluster-check` reports no difference between code and cluster.
