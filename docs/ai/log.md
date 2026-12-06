# AI log

Per phase: what the assistant contributed, how the author directed it, how the result was verified, and which problems were found and corrected. Evidence for each phase is linked in the last column.

| Phase | Assistant | Author's direction and decisions | Verification | Problems found and corrected | Evidence |
|---|---|---|---|---|---|
| Planning | Working guide and project plan from the author's task breakdown | Defined the task, rules and instructions; decided sign-in, English, toolbox container, permissions, commit conventions; reviewed and merged the plan | Requirements traced to plan sections | Versions initially assumed; moved to per-phase verification | [plan](../project-plan.md) |
| 0 Foundation | Toolbox, gates, hooks | Approved the structure | Clean clone with only Docker, git and make; negative tests of the gates | Toolbox split into a small and a deployment image | [phase 0](../evidence/phase-00-foundation.md) |
| Simplification | Reduced plan | Set the priority of the simplest sufficient implementation; delegated merging of green pull requests | Every grading area still covered | Plan was oversized | [plan](../project-plan.md) |
| 1 Skeleton, CI | Backend, web, Compose, CI | Followed the work | CI green, and red on a deliberate error | Migration lock held on a pooled connection | [phase 1](../evidence/phase-01-walking-skeleton.md) |
| 2 Note-taking | Accounts, hierarchy, versions, trash | Approved the data model | 92 tests, coverage thresholds | — | [phase 2](../evidence/phase-02-note-taking.md) |
| 3 Interface | Identity, editor, versions, trash | Set the quality expectation for the interface | Browser and accessibility tests, screenshots | Missing heading, layout on narrow screens, one unreliable test | [phase 3](../evidence/phase-03-user-interface.md) |
| 4 Search | Queue, indexing, embedder, hybrid search | Followed the work | Quality thresholds, outage exercise | Model replaced after failing the thresholds; tokenizer memory | [phase 4](../evidence/phase-04-search.md) |
| 5 PDF export | Export, cleanup | Followed the work | SSRF test verified by mutation, worker killed during an export | Indexing delayed exports; one thread per job kind | [phase 5](../evidence/phase-05-pdf-export.md) |
| 6 Supply chain | Gate, SBOM, signing, chart release | Followed the work | Independent signature verification, negative checks | Vulnerable base images replaced or updated | [phase 6](../evidence/phase-06-supply-chain.md) |
| 7 Kubernetes | Cluster, base, isolation | Raised Docker resources before the phase | Rebuild without changes, secrets absent from state | Limits and quotas adjusted after measurement | [phase 7](../evidence/phase-07-kubernetes.md) |
| 8 GitOps | Flux, releases, promotion, rollback | Reviewed progress and limited the depth of the exercises | Real releases, rollback, drift and signature checks | Chart labels, rollout strategy, rollback setting, quota; one outage analysed | [phase 8](../evidence/phase-08-gitops.md) |
| 9 Observability | SLO rules, alerts, dashboard | Approved dropping log aggregation | promtool tests, live dashboard, request traced through logs | Queries and limits corrected after the first live data | [phase 9](../evidence/phase-09-observability.md) |
| 10 Reliability | Backup, restore, recovery, load test | Restarted Docker Desktop when its file sharing failed; stopped repeated exercises | Load test against the objectives, data compared before and after recovery | Load script and recovery script corrected | [phase 10](../evidence/phase-10-reliability.md) |
| 11 Closing | README, evidence index, review against the requirements | Requested the review against every requirement and chose the corrections | Corrections merged through the normal gates | Inconsistent statements in the plan corrected; prod promoted | [index](../evidence/README.md) |
