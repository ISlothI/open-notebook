# Phase 9 – Observability

- **Date:** 2026-11-29
- **Commit:** `3cf4277` (#25), dashboard corrections in this pull request
- **CI run:** [46201303608](https://github.com/ISlothI/open-notebook/actions/runs/46201303608) (includes the promtool tests)

## 1. Alert rules are tested

`make check-observability` (promtool from the pinned Prometheus image):

```text
Checking recording.yml
  SUCCESS: 7 rules found
Checking alerts.yml
  SUCCESS: 6 rules found
Processing test file: tests.yml
  SUCCESS
```

The tests check that a burst of 20 % errors pages within 30 minutes but not before it starts, that a healthy service raises neither burn-rate alert over three hours, that a dead job, an unreachable component, slow searches and old indexing jobs alert, and that the error ratio is zero rather than missing when there is no error. The last two tests were written after the first dashboard showed "No data": without failures there was no failure series, and Prometheus 3 stores bucket bounds as `le="30.0"`.

## 2. Dashboard with live data

Six minutes of single-threaded traffic on staging (279 rounds of saving, five searches, a missing page and every fifth an export), release 0.1.9:

![Dashboard](images/phase-09-dashboard.png)

All objectives were met in this window. The export ratio above 100 % in the picture was an artefact of extrapolating two counters separately; the panel and the rule are clamped since.

## 3. One request followed through the logs

A save in staging, found by its `request_id` in the logs of the api and the worker:

```text
{"ts":"2026-11-28T22:55:30.666870Z","service":"api","event":"page_saved"}
{"ts":"2026-11-28T22:55:30.708941Z","service":"api","event":"http_request","route":"/api/pages/{page_id}","status":200,"duration_ms":210.1}
{"ts":"2026-11-28T22:55:31.177674Z","service":"worker","event":"job_finished","job_kind":"index_page","outcome":"succeeded"}
```

```sh
{ kubectl logs deploy/open-notebook-api; kubectl logs deploy/open-notebook-worker; } | grep 998c549b-d48c-4f42-beef-893ff5d03845
```

## 4. A capacity limit found on the way

Browser tests with two parallel browsers against staging, while both environments, Flux, Prometheus and Grafana ran on the 8 GB machine, starved the node of CPU: liveness probes timed out, Traefik and some pods restarted, and 5 of 25 tests failed (18 of 25 in a second run). Without load both environments recovered and passed the smoke test. Grafana was also killed once at its first memory limit of 256 MiB. Consequences: the full browser suite against the cluster runs in the clean-room workflow on a 16 GB runner; locally only smoke tests run against the cluster ([ADR 0014](../adr/0014-metrics-without-log-aggregation.md)).
