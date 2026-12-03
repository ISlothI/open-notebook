# 0008 – Flux for GitOps

- **Status:** Accepted
- **Date:** 2026-11-28

## Context

Both environments must follow a desired state stored in Git, accept only signed releases, roll back failed upgrades and undo manual changes. The cluster has about 4.8 GiB for everything.

## Decision

Flux, installed by OpenTofu from the community Helm charts, watches `deploy/envs` on `main`. Each environment has an `OCIRepository` that pins a chart version and verifies its keyless cosign signature against the identity of the release workflow, and a `HelmRelease` with automatic rollback and drift detection.

Release management:

| Step | How |
|---|---|
| Release | Every merge that changes the application produces a signed chart (`release` workflow) |
| Staging | The same workflow commits the new version to `deploy/envs/staging` |
| Prod | `make promote` checks that staging is ready, verifies the signatures and opens a pull request; merging it is the approval |
| Release notes | Merging a promotion creates a GitHub release with notes (`publish-release` workflow) |
| Rollback | Automatic after a failed upgrade; manual by reverting the version commit |

Promotion starts on the development machine, because only it can see the local cluster and the health of staging.

## Alternatives

| Alternative | Why not |
|---|---|
| Argo CD | Its UI and components need several times the memory; the evaluation needs Git history, not a UI |
| Flux image automation | Moves image tags inside the cluster; here the signed chart already pins the images |
| `helm upgrade` from CI | The CI would need credentials for the cluster, and drift would go unnoticed |

## Consequences

- The cluster needs no credential for Git or the registry: both are public.
- A version change is a one-line commit that can be reverted.
- The community chart pins Flux images by tag, not by digest.
- The release workflow pushes to `main` with its own token; such pushes start no workflow, so the commit is not checked by CI, but it changes only one version line.
- A rollback installs an older release with its own resource needs; the quotas leave room for the extra pods of every deployment, after a rollback once caused an outage ([incident review](../incidents/2026-11-28-prod-unavailable-during-rollback.md)).
