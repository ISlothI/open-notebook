# Open Notebook

A structured, Markdown-based note-taking application with page versions, trash, hybrid search and PDF export, built together with a reproducible development and operations process.

> **Status:** complete. Every phase of the [project plan](docs/project-plan.md) is verified; the [evidence index](docs/evidence/README.md) maps the grading areas to their proof.

Features: accounts, folders, notebooks, sections and Markdown pages, a version for every save with restore, trash, hybrid search by words and meaning, PDF export with table of contents.

## Prerequisites

| Tool | Needed for |
|---|---|
| Docker (running, with BuildKit) | every tool runs in a container |
| git | source control |
| GNU Make 3.81 or newer | entry point of all tasks |

Nothing else has to be installed. Building the toolbox image for the first time needs internet access.

## Quick start

```sh
git clone https://github.com/ISlothI/open-notebook.git
cd open-notebook
make dev     # development environment with hot reload
make smoke   # verify it from outside, through TLS
```

Then open <https://localhost:9443>. The certificate is issued by a local CA created on the first start, so the browser shows a warning; `make smoke` verifies the certificate against that CA. `make up` starts the same stack with production images, `make down` stops it and keeps the data.

## Checks

`make test` runs the unit and integration tests against a throw-away PostgreSQL and enforces the coverage thresholds. `make e2e` runs the browser tests against the running application (`make up`). Reports are written to `.local/reports/`.

`make check` runs every gate in containers, without network access and as a non-root user. The tools come from the checksum-verified [toolbox](tools/toolbox/Dockerfile) and the development images:

| Target | What it checks |
|---|---|
| `make secrets` | no secret in the git history, staged or unstaged changes (gitleaks) |
| `make commits` | every commit message follows Conventional Commits |
| `make lint` | shell scripts, Dockerfiles and GitHub workflows |
| `make test-gates` | the gates above really reject bad input |
| `make check-backend` | format, lint, types, unit tests of the Python code |
| `make check-web` | format, lint, types, unit tests of the web application |

`make help` lists all targets. Contributors enable the git hooks once per clone with `make hooks`.

## Local cluster and GitOps

Needs about 4.5 GiB of memory for Docker. Flux reads the desired state from this repository on GitHub, which therefore has to be public.

```sh
make cluster        # cluster, namespaces, secrets, Flux; then Flux deploys staging and prod from Git
make status         # what Flux deploys and whether it is ready
make smoke-cluster ENV=staging
```

Staging is at <https://staging.open-notebook.localhost:8443>, prod at <https://open-notebook.localhost:8443>. The certificates come from a local authority in `.local/tls/ca.crt`, which browsers do not trust by default. `make cluster-check` proves that the cluster matches its code, `make promote` proposes the version of staging for prod, and `make cluster-down` deletes the cluster.

| Command | Purpose |
|---|---|
| `make grafana-password` | password of the dashboard at <https://grafana.open-notebook.localhost:8443> (user `admin`) |
| `make backup` / `make restore` | back up prod to `.local/backups`, restore the newest backup |
| `make drill` | disaster recovery exercise: delete the cluster, rebuild it, restore prod |
| `make load ENV=staging` | load test with the service level objectives as thresholds |
| `make check-observability` | alert rules and their unit tests |

On an 8 GB machine run the full browser tests only against Compose (`make e2e`); against the cluster they run in the `clean-room` workflow.

## Repository

| Path | Content |
|---|---|
| [backend/](backend/) | Python package of the api, worker and embedder, migrations, tests |
| [web/](web/) | React application |
| [compose/](compose/) | local environments and reverse proxy |
| [.github/workflows/](.github/workflows/) | continuous integration |
| [CLAUDE.md](CLAUDE.md) | requirements and working rules, also the instructions of the AI assistant |
| [deploy/](deploy/) | Helm chart and the desired state of staging and prod |
| [infra/](infra/) | Ansible (host, cluster, backup) and OpenTofu (cluster base, Flux, monitoring) |
| [observability/](observability/) | SLO rules, alerts and their tests, dashboard |
| [load/](load/) | load test |
| [docs/](docs/) | [plan](docs/project-plan.md), [decisions](docs/adr/README.md), [SLOs](docs/slo.md), [security](docs/security.md), [runbooks](docs/runbooks/), [incident review](docs/incidents/), [evidence](docs/evidence/README.md), [AI usage](docs/ai/summary.md) |
| [tools/](tools/) | toolbox image, checks and their tests |
