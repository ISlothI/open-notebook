# Security notes

## Secret inventory

| Secret | Where it is created | Where it is stored | Rotation |
|---|---|---|---|
| Local database password | `make env` (random) | gitignored `.env`, mode 600 | delete `.env` and the project's `db-data` volume |
| Database password per cluster environment | OpenTofu, ephemeral `random_password` | Kubernetes Secret only (write-only attribute: not in plan or state) | [runbook](runbooks/rotate-database-password.md) |
| Local certificate authority and server key | Ansible, `openssl` | gitignored `.local/tls`, mode 600; server key also in the TLS Secrets | delete `.local/tls`, run `make cluster` |

Every new secret is recorded here in the change that introduces it.

## Controls in place

| Control | Implementation | Verified by |
|---|---|---|
| Secrets do not enter Git | gitleaks on the full history, staged and unstaged changes; also in the pre-commit hook | `make test-gates` |
| Tools are authentic | SHA-256 verified downloads, base image pinned by digest | [phase 0 evidence](evidence/phase-00-foundation.md) |
| Checks have minimal rights | no network, no capabilities, no new privileges, calling user's ID, no Docker socket | `Makefile` |

| Containers have minimal rights | non-root, read-only root filesystem, no capabilities (api, worker, web) | `compose/compose.yaml` |
| The database is not reachable from outside | internal network, no published port | `compose/compose.yaml` |
| Images have no fixable HIGH or CRITICAL vulnerability | Trivy gate in CI and before every push to the registry; exceptions in `.trivyignore.yaml` need a reason and an expiry date | `make scan` |
| Code is analysed | CodeQL for Python, TypeScript and workflows | CI |
| Releases are authentic | keyless cosign signatures, SBOM and provenance attestations | `tools/release/verify.sh` |
| Workloads are isolated | `restricted` Pod Security level, default-deny NetworkPolicy, quota per environment | [phase 7 evidence](evidence/phase-07-kubernetes.md) |
| Metrics are not public | the proxy routes only `/api` to the api | smoke test |

## Known limitations

- Git hooks are optional per clone and can be bypassed; the same gates run in CI.
- gitleaks finds known patterns and high-entropy strings; it does not prove that no secret exists.
- Files that git does not track are scanned only when staged.
- The ops toolbox gets the Docker socket, which equals administrator rights on the Docker host.
- Both environments share one node and one control plane; a fault there affects both.
- `main` has no branch protection; merging only green pull requests is a working rule, not a technical control. The release workflow pushes the staging version to `main` with its own token.
- Flux reads the desired state from the public repository without credentials; a private repository would need a read-only token.
