# 0010 – Secrets generated per cluster

- **Status:** Accepted
- **Date:** 2026-11-28

## Context

The cluster needs a database password per environment and a TLS key. The repository is public, must contain no credential, and anybody must be able to reproduce the environment from it without knowing a key of the author.

## Decision

OpenTofu generates each password with an ephemeral `random_password` and writes it into a Kubernetes Secret through a write-only attribute: the value appears neither in the plan nor in the state. Ansible creates a local certificate authority and a server certificate with `openssl`; OpenTofu copies them into the namespaces the same way. Nothing is stored in Git or in GitHub secrets.

## Alternatives

| Alternative | Why not |
|---|---|
| SOPS or Sealed Secrets in Git | The evaluator cannot decrypt them without the author's key, so the environment would not be reproducible |
| Secrets as normal OpenTofu resources | The values would be stored in the state file |
| A secret manager (Vault, cloud service) | One more stateful service; paid or heavy for one person |
| cert-manager | One more controller for one certificate |

## Consequences

- A new cluster gets new passwords, which is harmless because a restored database dump contains no role passwords.
- Rotation means raising a revision number and running a runbook.
- The certificates are trusted only by those who import the local authority; tests use it explicitly.
