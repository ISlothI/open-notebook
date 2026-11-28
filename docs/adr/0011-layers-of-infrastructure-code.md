# 0011 – Layers of infrastructure code

- **Status:** Accepted
- **Date:** 2026-11-28

## Context

Some things happen on the host (checking resources, creating files and the cluster), some inside the cluster before any application (namespaces, isolation, secrets), and the application itself changes with every release. Each needs a way to be repeated without side effects.

## Decision

| Layer | Tool | Why this tool |
|---|---|---|
| Host and cluster | Ansible | Procedural steps with checks (`creates`, existing cluster), idempotent, readable |
| Cluster base | OpenTofu | Declarative resources with a plan and a state; ephemeral values for secrets |
| Application | Flux and Helm (phase 8) | Continuously reconciles the cluster with Git |

The cluster is created by Ansible, not by OpenTofu: a Kubernetes provider cannot be configured reliably in the same plan that creates its cluster, and the k3d provider for OpenTofu is not maintained by the k3d project. The proof of reproducibility is a second run: Ansible must report `changed=0`, and `tofu plan -detailed-exitcode` must find no difference.

## Alternatives

| Alternative | Why not |
|---|---|
| Everything in OpenTofu | Provider configuration depends on a resource of the same plan |
| Everything in Ansible | No plan and no state; drift would go unnoticed |
| Shell scripts | No idempotence by design |

## Consequences

- Three tools with clearly separated responsibilities.
- The OpenTofu state is local, because the cluster is local and disposable.
- Changing the cluster description refuses to touch an existing cluster: it is recreated instead, which keeps backups outside the cluster.
