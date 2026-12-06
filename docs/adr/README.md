# Architecture decision records

One file per decision, named `NNNN-title.md` and based on the [template](0000-template.md). An accepted record is not rewritten; a new record supersedes it.

Planned decisions are listed in the [project plan](../project-plan.md#41-main-decisions-to-be-written-as-adrs), which also reserves their numbers.

| # | Decision | Status |
|---|---|---|
| [0001](0001-monorepo.md) | Monorepo | Accepted |
| [0002](0002-single-backend-image.md) | One backend codebase and image, several processes | Accepted |
| [0003](0003-postgresql-job-queue.md) | Job queue in PostgreSQL | Accepted |
| [0004](0004-hybrid-search-in-postgresql.md) | Hybrid search in PostgreSQL | Accepted |
| [0005](0005-separate-embedder.md) | Separate embedder process | Accepted |
| [0006](0006-pdf-with-weasyprint.md) | PDF with WeasyPrint | Accepted |
| [0007](0007-export-files-in-postgresql.md) | Export files in PostgreSQL | Accepted |
| [0008](0008-flux-for-gitops.md) | Flux for GitOps | Accepted |
| [0009](0009-signed-chart-as-release-unit.md) | Signed chart as the unit of release | Accepted |
| [0010](0010-secrets-generated-per-cluster.md) | Secrets generated per cluster | Accepted |
| [0011](0011-layers-of-infrastructure-code.md) | Layers of infrastructure code | Accepted |
| [0012](0012-toolbox-container.md) | Toolbox container | Accepted |
| [0013](0013-session-sign-in.md) | Sign-in with sessions and ownership | Accepted |
| [0014](0014-metrics-without-log-aggregation.md) | Metrics with Prometheus and Grafana, logs without aggregation | Accepted |
