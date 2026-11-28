# Alerts

Every alert is defined in `observability/rules/alerts.yml` and tested in `observability/rules/tests.yml`. Alerts are visible in Prometheus (`make kubectl ARGS="-n monitoring port-forward svc/prometheus-server 9090:80"`, then <http://localhost:9090/alerts>); there is no external notification channel in this local setup.

## ApiErrorBudgetBurning

The share of failed api requests uses up the error budget of the availability objective (99.5 % in 28 days) 14.4 times (fast, page) or 6 times (slow, ticket) faster than allowed.

1. Dashboard "Responses by status": which routes fail, since when.
2. Logs of the api: `make kubectl ARGS="-n open-notebook-prod logs deploy/open-notebook-api"`; look for `request_failed` and the `request_id` of a failing request.
3. A recent release? `make status`. If yes, roll back by reverting the version commit (see ADR 0008).
4. Database unavailable? The readiness of the api answers 503; check the database pod.

## SearchSlow

Fewer than 95 % of searches answer within 500 ms for 15 minutes.

1. "Searches by mode": if most are full-text, the embedder is slow or down (its timeout is one second).
2. Check the embedder pod and its memory limit.
3. Many pages? Consider an approximate vector index (ADR 0004).

## IndexingBehind

A page has waited more than 5 minutes to be indexed: saved text is not yet searchable.

1. "Waiting and running jobs": is the worker processing at all? Check the worker pod.
2. Embedder down? Jobs are then postponed; pages remain searchable by words.

## JobsDead

A job was given up after three failures or three worker crashes.

1. Find it: `select kind, payload, error from jobs where state = 'dead'` in the database pod.
2. For an export, the user sees "Could not be prepared"; for indexing, re-queue with `open-notebook-reindex` after fixing the cause.

## ComponentDown

Prometheus cannot reach api, worker or embedder for five minutes.

1. `make kubectl ARGS="-n <namespace> get pods"`: crash loop, pending (quota), or image problem.
2. Events of the namespace usually tell why.
