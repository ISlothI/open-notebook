# Compatible with GNU Make 3.81, the version shipped with macOS.
.DEFAULT_GOAL := help
SHELL := /bin/sh

TOOLBOX_IMAGE := open-notebook-toolbox:local
TOOLBOX_BUILD_FLAGS ?= --quiet
TOOLBOX_RUN = docker run --rm --network none --cap-drop ALL \
	--security-opt no-new-privileges --user "$$(id -u):$$(id -g)" \
	--volume "$(CURDIR):/workspace" $(TOOLBOX_IMAGE)

COMPOSE = docker compose --env-file .env --file compose/compose.yaml
COMPOSE_DEV = $(COMPOSE) --file compose/compose.dev.yaml
COMPOSE_TEST = docker compose --file compose/compose.test.yaml
RUN_OFFLINE = docker run --rm --network none --cap-drop ALL --security-opt no-new-privileges

IMAGES := backend web database
APP_VERSION ?= dev
ENV ?= staging
# Backups concern prod unless an environment is named: make backup ENV=staging
BACKUP_ENV = $(if $(filter command line,$(origin ENV)),$(ENV),prod)
SCAN = docker run --rm --interactive --cap-drop ALL --security-opt no-new-privileges \
	--user "$$(id -u):$$(id -g)" --volume "$(CURDIR):/workspace" \
	--volume "$(CURDIR)/.local/trivy:/cache" open-notebook-toolbox:ops tools/checks/scan-image.sh

OPS = tools/dev/ops.sh
TOFU = $(OPS) tofu -chdir=infra/tofu
ANSIBLE = $(OPS) sh -c 'cd infra/ansible && ansible-playbook "$$@"' ansible-playbook

.PHONY: help
help: ## Show the available targets
	@grep -hE '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F ':.*## ' '{printf "  %-12s %s\n", $$1, $$2}'

.PHONY: toolbox
toolbox: ## Build the toolbox image with the pinned tools
	@docker build $(TOOLBOX_BUILD_FLAGS) --target lint --tag $(TOOLBOX_IMAGE) tools/toolbox > /dev/null

.PHONY: toolbox-ops
toolbox-ops: ## Build the toolbox image with the release and deployment tools
	@docker build --quiet --target ops --tag open-notebook-toolbox:ops tools/toolbox > /dev/null

.PHONY: check
check: secrets commits lint test-gates check-backend check-web check-api-types check-observability ## Run every check that needs no running service

.PHONY: secrets
secrets: toolbox ## Scan the history and pending changes for secrets
	@$(TOOLBOX_RUN) tools/checks/secrets.sh

.PHONY: commits
commits: toolbox ## Validate the commit messages of the whole history
	@$(TOOLBOX_RUN) tools/checks/commit-history.sh

.PHONY: lint
lint: toolbox ## Lint shell scripts, Dockerfiles and workflows
	@$(TOOLBOX_RUN) tools/checks/lint.sh

.PHONY: test-gates
test-gates: toolbox ## Prove that the gates reject bad input
	@$(TOOLBOX_RUN) tools/tests/run.sh

.PHONY: hooks
hooks: ## Enable the git hooks for this clone
	@git config --local core.hooksPath .githooks
	@echo "git hooks enabled"

.PHONY: check-backend
check-backend: ## Format, lint, type check and unit test the backend
	@docker build --quiet --target dev --tag open-notebook-backend:dev backend
	@$(RUN_OFFLINE) --env RUFF_NO_CACHE=true --env MYPY_CACHE_DIR=/tmp/mypy open-notebook-backend:dev \
		sh -c "ruff format --check . && ruff check . && mypy && pytest -q -p no:cacheprovider tests/unit"

.PHONY: check-observability
check-observability: ## Validate the alerting rules and run their unit tests
	@tools/checks/observability.sh

.PHONY: grafana-password
grafana-password: toolbox-ops ## Print the generated Grafana password (user: admin)
	@$(OPS) kubectl -n monitoring get secret grafana-admin -o jsonpath='{.data.admin-password}' | base64 -d; echo

.PHONY: check-chart
check-chart: toolbox-ops ## Validate the Helm chart
	@docker run --rm --cap-drop ALL --security-opt no-new-privileges --user "$$(id -u):$$(id -g)" \
		--volume "$(CURDIR):/workspace:ro" open-notebook-toolbox:ops tools/checks/chart.sh

.PHONY: scan
scan: toolbox-ops ## Build the production images and scan them for vulnerabilities
	@mkdir -p .local/trivy .local/reports
	@for name in $(IMAGES); do \
		docker build --quiet --build-arg "VERSION=$(APP_VERSION)" --tag "open-notebook-$$name:local" "$$name" && \
		docker save "open-notebook-$$name:local" | $(SCAN) "$$name" .local/reports || exit 1; \
	done

.PHONY: check-web
check-web: ## Format, lint, type check and unit test the web application
	@docker build --quiet --target dev --tag open-notebook-web:dev web
	@$(RUN_OFFLINE) --env NO_COLOR=1 open-notebook-web:dev \
		sh -c "npm run -s lint && npm run -s typecheck && npm run -s test"

.PHONY: test
test: ## Run unit and integration tests with coverage thresholds
	@mkdir -p .local/reports
	@TEST_USER="$$(id -u):$$(id -g)" $(COMPOSE_TEST) run --build --rm backend; result=$$?; \
		$(COMPOSE_TEST) down --volumes --remove-orphans; exit $$result

.PHONY: env
env: ## Create .env with random local credentials if missing
	@tools/dev/create-env.sh .env

.PHONY: dev
dev: env ## Start the development environment with hot reload
	@$(COMPOSE_DEV) up --build --detach --wait --remove-orphans
	@echo "Open Notebook (development): https://localhost:9443"

.PHONY: up
up: env ## Start the application with production images
	@$(COMPOSE) up --build --detach --wait --remove-orphans
	@echo "Open Notebook: https://localhost:9443"

.PHONY: smoke
smoke: env ## Check the running application through the proxy
	@$(COMPOSE) run --build --rm --no-deps smoke

.PHONY: e2e
e2e: env ## Run the browser tests against the running application
	@mkdir -p .local/reports/e2e
	@E2E_USER="$$(id -u):$$(id -g)" $(COMPOSE) run --build --rm --no-deps e2e

.PHONY: logs
logs: env ## Follow the logs of the running application
	@$(COMPOSE) logs --follow --tail 100

.PHONY: down
down: env ## Stop the application; the data is kept
	@$(COMPOSE) down --remove-orphans

.PHONY: api-types
api-types: check-backend ## Generate the web client's types from the api
	@docker build --quiet --target dev --tag open-notebook-web:dev web
	@tools/dev/api-types.sh

.PHONY: check-api-types
check-api-types: check-backend check-web ## Verify that the generated types are up to date
	@tools/dev/api-types.sh --check

.PHONY: lock-backend
lock-backend: ## Update the Python lockfile after changing the dependencies
	@tools/dev/uv-lock.sh

.PHONY: check-infra
check-infra: toolbox-ops ## Validate the OpenTofu and Ansible code without a cluster
	@mkdir -p .local/tofu/plugins
	@$(OPS) tools/checks/infra.sh

.PHONY: cluster
cluster: toolbox-ops ## Create or update the local Kubernetes cluster and its base
	@$(ANSIBLE) cluster.yml
	@mkdir -p .local/tofu/plugins
	@$(TOFU) init -input=false -lockfile=readonly > /dev/null
	@$(TOFU) apply -input=false -auto-approve

.PHONY: cluster-check
cluster-check: toolbox-ops ## Prove that the cluster matches its code: nothing left to change
	@tools/checks/idempotence.sh

.PHONY: cluster-down
cluster-down: toolbox-ops ## Delete the local cluster; backups and certificates are kept
	@$(ANSIBLE) teardown.yml
	@rm -f .local/tofu/terraform.tfstate .local/tofu/terraform.tfstate.backup

.PHONY: kubectl
kubectl: toolbox-ops ## Run kubectl against the local cluster, e.g. make kubectl ARGS="get pods -A"
	@$(OPS) kubectl $(ARGS)

.PHONY: backup
backup: toolbox-ops ## Back up the prod database to .local/backups (ENV=staging for staging)
	@$(ANSIBLE) backup.yml --extra-vars environment_name=$(BACKUP_ENV)

.PHONY: restore
restore: toolbox-ops ## Restore the newest backup into prod (ENV=staging for staging)
	@$(ANSIBLE) restore.yml --extra-vars environment_name=$(BACKUP_ENV)

.PHONY: drill
drill: toolbox-ops ## Disaster recovery exercise: lose the cluster, rebuild it, restore prod
	@tools/dev/drill.sh

.PHONY: load
load: ## Load test with the objectives as thresholds, e.g. make load ENV=staging
	@tools/dev/load.sh $(ENV)

.PHONY: promote
promote: toolbox-ops ## Propose the version running on staging for prod, as a pull request
	@tools/release/promote.sh

.PHONY: reconcile
reconcile: toolbox-ops ## Make Flux apply the latest commit of main now instead of within a minute
	@$(OPS) flux reconcile kustomization flux-sync --namespace flux-system --with-source

.PHONY: status
status: toolbox-ops ## Show what Flux deploys and how the environments are doing
	@$(OPS) flux get all --all-namespaces

.PHONY: deploy-local
deploy-local: toolbox-ops ## Deploy the locally built images to the preview environment
	@tools/dev/deploy-local.sh preview

.PHONY: smoke-cluster
smoke-cluster: ## Check an environment of the cluster from outside, e.g. make smoke-cluster ENV=staging
	@tools/dev/smoke-cluster.sh $(ENV)

.PHONY: e2e-cluster
e2e-cluster: ## Run the browser tests against an environment of the cluster, e.g. ENV=staging
	@tools/dev/e2e-cluster.sh $(ENV)
