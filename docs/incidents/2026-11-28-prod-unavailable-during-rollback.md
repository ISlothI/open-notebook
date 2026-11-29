# Incident review: prod unavailable during a rollback

- **Date:** 2026-11-28, 22:07:40–22:10:33 UTC (about 3 minutes)
- **Impact:** every request to prod failed; no data was lost
- **Severity:** full outage of prod
- **Format:** blameless; the question is what in the system allowed it, not who did it

## Summary

During a planned rollback exercise, prod was moved from 0.1.7 back to 0.1.4 by reverting the promotion. Release 0.1.4 still had the old rollout strategy: every deployment added a pod before removing one. These extra pods used up the memory quota of the namespace while the database pod was being replaced, so the database could not start, and nothing that depends on it became ready.

## Timeline (UTC)

| Time | Event |
|---|---|
| 22:07:33 | Revert merged ([#21](https://github.com/ISlothI/open-notebook/pull/21)); Flux applies 0.1.4 |
| 22:07:40 | The database pod is replaced; its new pod is refused: `exceeded quota` |
| 22:07:44 | Health checks from outside start failing |
| 22:09:26 | Diagnosis: quota full of extra pods of the rollout ([raw events](raw/2026-11-28-prod-rollback-events.txt)) |
| 22:10:01 | Quota raised with OpenTofu from the fix branch |
| 22:10:25 | Database running |
| 22:10:33 | Prod answers again; data checked |
| 22:10:56 | Rollback to 0.1.4 complete |

## Causes

- **Trigger:** rolling back to a release with a rollout strategy that had been fixed later.
- **Contributing:** the quota was sized for one extra pod, but a release adds an extra pod per deployment; the same deadlock had already stopped a staging release the same evening, and only the newer releases were fixed.
- **Contributing:** the clean-room test only installed and upgraded forward; it never rolled back to an older release.

## What went well

- No data was lost: the database volume was untouched; the outage was about scheduling.
- The cause was visible in the Kubernetes events within two minutes.
- The fix was a code change, applied with the normal tool and recorded in a pull request afterwards.

## Actions

| Action | Status |
|---|---|
| Size quotas for the extra pods of every deployment ([#22](https://github.com/ISlothI/open-notebook/pull/22)) | done |
| Worker and embedder replace their pod instead of adding one ([#18](https://github.com/ISlothI/open-notebook/pull/18), [#19](https://github.com/ISlothI/open-notebook/pull/19)) | done |
| Clean room upgrades from the release on staging ([#19](https://github.com/ISlothI/open-notebook/pull/19)) | done |
| Before a rollback, check that the target release fits the current quota | in the [rollback note of ADR 0008](../adr/0008-flux-for-gitops.md) |
