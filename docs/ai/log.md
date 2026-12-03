# AI usage log

Assistant: Claude Code (Claude Opus 5.5). Human reviews are recorded only if they took place.

## 2026-11-22 – Planning

| | |
|---|---|
| Task | Working guide and project plan from the assignment |
| AI proposal | Architecture, 12 phases, decisions; minimal sign-in raised as an addition to the specification |
| Human decision | Sign-in accepted; English everywhere instead of the proposed Hungarian UI; toolbox container accepted; no attribution lines; no installation without agreement |
| Verification | Script check of anchors and point totals; the student merged PR #1 (no written remarks) |
| AI mistakes found | Technology versions and some provider capabilities were assumed without checking; the plan marks them as risks to verify at the start of each phase. The AI noticed before the first push that commits would have published a private e-mail address; the unpushed commits were rewritten with a noreply address |

## 2026-11-22 – Phase 0, foundation

| | |
|---|---|
| Task | Toolbox image, gates, git hooks, documentation skeleton |
| AI proposal | Split the toolbox into `lint` and `ops` targets instead of one large image |
| Human decision | The student merged PR #2 (no written remarks), then delegated later merges to the assistant and asked for the simplest implementation that meets the requirements |
| Verification | Versions and checksums taken from official releases (GitHub asset digests; for gitleaks, actionlint and hadolint also compared with the published checksum files); clean-clone run; negative tests ([evidence](../evidence/phase-00-foundation.md)) |
| AI mistakes found | The first hadolint checksum URL was guessed and did not exist; the correct file was then found in the release's asset list. shellcheck publishes no checksum file, so its value rests on the GitHub digest only |

## 2026-11-22 – Plan simplification

| | |
|---|---|
| Task | Reduce the plan after the student judged that it must not be overcomplicated |
| AI proposal | One backend image instead of three, one chart instead of two, direct staging commit instead of a self-approving PR, no OpenTofu module for GitHub, fewer workflows, test tools and SLOs |
| Human decision | The priority was set by the student; the individual cuts were chosen by the assistant |
| Verification | Every grading area still has a section and evidence in the traceability table |
| AI mistakes found | The first plan was oversized: it contained tools that no requirement needed |

## 2026-11-22 – Phase 1, walking skeleton and CI

| | |
|---|---|
| Task | Backend and web skeleton, Compose environments, CI |
| AI proposal | Synchronous database access, Caddy for both TLS proxy and static files, Biome instead of several linters |
| Human decision | None needed; merging was delegated beforehand |
| Verification | Unit, integration and smoke tests; CI on amd64; a deliberately broken PR turned red ([evidence](../evidence/phase-01-walking-skeleton.md)) |
| AI mistakes found | The migration lock was session-scoped and stayed on the pooled connection, so a second migration waited forever; the integration test hung and revealed it. The first test dependency choice (httpx) was deprecated by the framework; the replacement's origin was checked before adopting it. Several type errors were caught by mypy |

## 2026-11-22 – Phase 2, note-taking API

| | |
|---|---|
| Task | Accounts, hierarchy, versions, trash |
| AI proposal | SQLAlchemy Core instead of an ORM; hierarchy rules also enforced by database constraints |
| Human decision | The student asked for phases 2–6 without stops and stated that PR comments are pointless in a one-person project |
| Verification | 92 tests, coverage thresholds in CI, strict typing ([evidence](../evidence/phase-02-note-taking.md)) |
| AI mistakes found | A first draft made a dependency optional only to simplify tests; it was replaced by a required dependency with a lazily connecting engine |

## 2026-11-22 – Phase 3, user interface

| | |
|---|---|
| Task | Visual identity, editor, library, versions, trash |
| AI proposal | Milkdown after a fidelity spike; a framework-independent `PageSession` holding the autosave and conflict logic |
| Human decision | None needed |
| Verification | 34 unit and 20 browser tests, axe, screenshots inspected by the AI ([evidence](../evidence/phase-03-user-interface.md)) |
| AI mistakes found | TypeScript 7 was chosen although the type generator supports only 5.x. axe found a missing main heading. Screenshots showed an overlapping button on narrow screens that no test covered. One browser test wrongly expected a draft after a save that had in fact succeeded |

## 2026-11-22 – Phase 4, search

| | |
|---|---|
| Task | Job queue, indexing, embedder, hybrid search |
| AI proposal | e5-small as embedding model, `tokenizers` library |
| Human decision | None needed |
| Verification | Quality thresholds fixed before measuring; 144 backend and 23 browser tests; live outage exercise ([evidence](../evidence/phase-04-search.md)) |
| AI mistakes found | The planned model failed the quality thresholds and was replaced after a measured comparison. The tokenizer library took 285 MiB, found by measuring memory. A first fake embedding made all unrelated texts identical, so a test passed and failed for the wrong reasons. One commit was made without waiting for the result of `make check`; CI rejected it |

## 2026-11-22 – Phase 5, PDF export

| | |
|---|---|
| Task | PDF export, status, download, cleanup |
| AI proposal | Session-protected download instead of the planned signed link, to avoid another secret |
| Human decision | None needed |
| Verification | 164 backend and 25 browser tests, mutation check of the SSRF test, live `SIGKILL` exercise, pages inspected visually ([evidence](../evidence/phase-05-pdf-export.md)) |
| AI mistakes found | All worker threads took any kind of job, so a flood of indexing delayed exports by 31 s; only the live exercise showed it. A retry kept the job in the wrong state. `clip-path` is not supported by the renderer. A duration was first written into an ADR as an estimate and then replaced by a measurement |

## 2026-11-22 – Phase 6, supply chain

| | |
|---|---|
| Task | Vulnerability gate, SBOM, signing, provenance, chart release, dependency updates |
| AI proposal | Own minimal database image instead of 27 exceptions; one expiring exception for Caddy |
| Human decision | None needed. The planned manual step for package visibility turned out to be unnecessary |
| Verification | Signatures and attestations verified in CI and independently on the local machine, negative checks with an unsigned artifact and a wrong signer ([evidence](../evidence/phase-06-supply-chain.md)) |
| AI mistakes found | The first images contained 34 fixable findings that nobody had looked for before this phase. Dependabot was first configured without limits and proposed two incompatible upgrades, which CI rejected |

## 2026-11-28 – Phase 7, Kubernetes

| | |
|---|---|
| Task | Local cluster, cluster base, deployment of the chart, clean room |
| AI proposal | Ansible for host and cluster, OpenTofu with write-only secrets for the base, a clean-room workflow that rebuilds everything on an empty runner |
| Human decision | The student raised the memory of Docker Desktop to 5 GB |
| Verification | Second run without changes, secrets absent from the state, network paths probed, browser tests in the cluster, rotation runbook exercised ([evidence](../evidence/phase-07-kubernetes.md)) |
| AI mistakes found | The first resource limits did not fit the quota; the quota did not allow a rolling update. Twice, commands were chained so that commits ran after a failed check; the unpushed commits were undone and redone. A browser test relied on an interception that is not reliable during page unload |

## 2026-11-28 – Phase 8, GitOps

| | |
|---|---|
| Task | Flux, automated staging release, promotion, rollback |
| AI proposal | Flux from the community chart, signature verification in the cluster, promotion started locally because only the local machine sees staging |
| Human decision | After several hours the student questioned the depth of the exercises; the remaining phases were reduced to what the requirements need, with one pull request per phase |
| Verification | Real releases, promotion, rollback, drift and signature experiments ([evidence](../evidence/phase-08-gitops.md)) |
| AI mistakes found | Four defects of the deployment configuration surfaced only with real releases (label, quota deadlock, rollback setting, strategy change); one of them caused a three-minute prod outage during the rollback exercise. The AI first tried to push a work-in-progress commit with `--no-verify`; the permission system refused it, and the commit was made properly |

## 2026-11-29 – Phase 9, observability

| | |
|---|---|
| Task | Metrics, SLOs, alerts, dashboard |
| AI proposal | Prometheus and Grafana only, logs without aggregation; promtool tests for every alert |
| Human decision | The student had asked to reduce the scope; Loki was dropped |
| Verification | promtool tests, live traffic, screenshot of the dashboard inspected, one request followed through the logs ([evidence](../evidence/phase-09-observability.md)) |
| AI mistakes found | The first dashboard showed "No data": the error ratio was missing without errors, bucket bounds were written as `le="30"` instead of `le="30.0"`, and empty queues produced no metric. The first Grafana memory limit was too low. Heavy browser tests overloaded the local machine |

## 2026-11-29 – Phase 10, reliability

| | |
|---|---|
| Task | Load test, backup, restore, disaster recovery, incident review |
| AI proposal | Backups streamed out of the cluster by Ansible; one drill script measuring recovery |
| Human decision | The student restarted Docker Desktop twice and objected again to the length and complexity of the work; the AI stopped repeating exercises |
| Verification | k6 with the objectives as thresholds, row counts and page content before and after the drill ([evidence](../evidence/phase-10-reliability.md)) |
| AI mistakes found | Two broken load scripts before a valid run; a drill script that did not wait for Flux; an unnecessary second drill; a Grafana timeout first blamed on memory in phase 9 |
