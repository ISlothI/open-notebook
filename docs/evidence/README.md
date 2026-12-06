# Evidence index

Where each grading area is proven. Every file states its date, commit and the commands that produced it.

| Area | Points | Evidence |
|---|---:|---|
| G1 System and architecture | 5 | [plan, sections 3–6](../project-plan.md), [ADRs](../adr/README.md); flows F1–F4 and R1–R4 in phases [2](phase-02-note-taking.md)–[5](phase-05-pdf-export.md) |
| G2 Local environment, repository | 5 | [phase 0](phase-00-foundation.md) (clean clone with Docker, git and make), [phase 1](phase-01-walking-skeleton.md), [phase 7](phase-07-kubernetes.md) (cluster from scratch, also in the `clean-room` workflow) |
| G3 Tests, CI | 9 | [phase 1](phase-01-walking-skeleton.md) (CI red on a deliberate error), [2](phase-02-note-taking.md) (coverage), [3](phase-03-user-interface.md) (browser and accessibility tests), [4](phase-04-search.md) (search quality), [5](phase-05-pdf-export.md) (SSRF test verified by mutation) |
| G4 Artifacts, security, SBOM, secrets | 7 | [phase 6](phase-06-supply-chain.md) (signatures, SBOM, provenance, vulnerability gate), [phase 7](phase-07-kubernetes.md) (generated secrets, not in state; rotation), [security notes](../security.md) |
| G5 Deployment, environments, rollback | 9 | [phase 7](phase-07-kubernetes.md) (isolation), [phase 8](phase-08-gitops.md) (upgrade, automatic and manual rollback) |
| G6 GitOps | 5 | [phase 8](phase-08-gitops.md) (automatic staging release, promotion, drift, signature checks) |
| G7 IaC, configuration | 5 | [phase 7](phase-07-kubernetes.md) (`changed=0`, no OpenTofu difference), [ADR 0011](../adr/0011-layers-of-infrastructure-code.md) |
| G8 Observability | 7 | [phase 9](phase-09-observability.md) (dashboard, tested alerts, request followed through logs), [SLOs](../slo.md) |
| G9 Reliability | 4 | [phase 10](phase-10-reliability.md) (load test, disaster recovery), [incident review](../incidents/2026-11-28-prod-unavailable-during-rollback.md) |
| G10 AI workflow | 4 | [AI summary](../ai/summary.md), [AI log](../ai/log.md) |

## Mandatory conditions

| Condition | Evidence |
|---|---|
| Reproducible in a clean environment | `clean-room` workflow on every pull request touching the system, see [its runs](https://github.com/ISlothI/open-notebook/actions/workflows/clean-room.yml); clean clone in [phase 0](phase-00-foundation.md) |
| No real credential | gitleaks on the full history in every CI run; secrets generated per cluster ([phase 7](phase-07-kubernetes.md)) |
| A user flow verified automatically | browser tests F1–F4 and R3 in CI ([phase 3](phase-03-user-interface.md)) |

## State at hand-in

Prod runs release 0.1.10; staging receives every later release automatically (0.1.13 at hand-in, after dependency updates). Prod was promoted through [#33](https://github.com/ISlothI/open-notebook/pull/33); the [GitHub release v0.1.10](https://github.com/ISlothI/open-notebook/releases/tag/v0.1.10) was created by the `publish-release` workflow, and the data restored in the recovery exercise was still present after the upgrade.
