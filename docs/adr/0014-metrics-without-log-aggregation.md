# 0014 – Metrics with Prometheus and Grafana, logs without aggregation

- **Status:** Accepted
- **Date:** 2026-11-29

## Context

The system needs metrics, an SLO dashboard and alerts, and diagnosable logs. The development machine has 8 GB of memory, of which Docker gets 4.8 GiB; with both environments, Flux, Prometheus and Grafana the node uses about 3 GiB, and parallel browser tests already starved it of CPU (phase 9 evidence).

## Decision

- Prometheus (server only, 7 days) scrapes the pods by annotation; recording and alerting rules are files in `observability/rules`, unit tested with promtool.
- Grafana shows one dashboard and one data source, both provisioned from code; nothing is stored in Grafana.
- Logs stay in the pods: every process writes JSON with service, environment, version and `request_id`, which also travels with background jobs. They are read with `kubectl logs` and `jq`.
- Alerts are visible in Prometheus; there is no Alertmanager, because there is nobody to notify.

The plan had Loki and Alloy as well. They were dropped in line with the priority of the simplest sufficient implementation, after measurements showed the memory limit.

## Alternatives

| Alternative | Why not |
|---|---|
| Loki and Alloy | about 250 MiB more; searching JSON logs of a few pods works without them |
| kube-prometheus-stack | operator, exporters and Alertmanager: several times the memory |
| Metrics of nodes and Kubernetes objects | not needed for the SLOs of the application |

## Consequences

- Logs of a pod are lost when the pod is deleted; incident timelines rely on metrics and Kubernetes events.
- Following a request across processes needs two `kubectl logs` commands instead of one query.
