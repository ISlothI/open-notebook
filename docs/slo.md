# Service level objectives

Measured by Prometheus from the metrics of the api and the worker, separately for each environment. Rules: [`observability/rules`](../observability/rules/); dashboard: "Open Notebook – overview" in Grafana (`https://grafana.open-notebook.localhost:8443`, user `admin`, password from `make grafana-password`).

| SLI | Good event | Objective (28 days) | Recording rule |
|---|---|---|---|
| Availability | api request not answered with 5xx | 99.5 % | `sli:api_errors:ratio_rate{5m,30m,1h,6h}` (error ratio) |
| Search latency | search answered within 500 ms | 95 % | `sli:search_fast:ratio_rate5m` |
| Freshness | saved page searchable within 30 s | 95 % | `sli:index_fresh:ratio_rate1h` |
| Export | export finished successfully within 60 s | 98 % | `sli:export_good:ratio_rate1h` |

The objectives were chosen for a personal notebook: an occasional failed request is retried by the editor and costs no text, while slow searches and stale results are what a user notices. They were reviewed against the load test in phase 10.

## Error budget policy

The availability objective allows 0.5 % failed requests, about 3.4 hours of full outage in 28 days.

| Alert | Condition | Meaning |
|---|---|---|
| `ApiErrorBudgetBurningFast` (page) | error ratio above 14.4 × 0.5 % over 1 h and 5 min | the budget would be gone in about two days |
| `ApiErrorBudgetBurningSlowly` (ticket) | above 6 × 0.5 % over 6 h and 30 min | the budget would be gone in about five days |

While more than half of the budget of an environment is used, only fixes are promoted to prod. Both windows of a pair must agree, so a short spike does not page and a recovered service stops alerting quickly. All alerts and their handling: [runbook](runbooks/alerts.md).

## Limits

- The local cluster is short-lived, so 28 days of data never exist; the dashboard shows compliance for the selected range.
- Requests that never reach the api (ingress down) are not counted; the smoke tests cover that path.
- Logs are not aggregated: every process writes JSON with a `request_id` to stdout, read with `kubectl logs` ([ADR 0014](adr/0014-metrics-without-log-aggregation.md)).
