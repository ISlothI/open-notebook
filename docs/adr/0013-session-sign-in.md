# 0013 – Sign-in with sessions and ownership

- **Status:** Accepted
- **Date:** 2026-11-22

## Context

Notes are private. The specification did not mention accounts, but a note-taking product without them would expose every note to everybody who can reach it. The author approved a minimal sign-in.

## Decision

- Accounts with e-mail and password; passwords hashed with Argon2id using OWASP parameters.
- A random session token in a `__Host-` cookie (`Secure`, `HttpOnly`, `SameSite=Lax`); only its SHA-256 hash is stored, with an expiry of 30 days.
- State-changing requests from another origin are refused.
- Failed sign-ins are limited per address and client.
- Every query is filtered by owner; another user's item answers `404`, exactly like a missing one.

## Alternatives

| Alternative | Why not |
|---|---|
| External identity provider (OIDC) | Needs a provider and its secrets; disproportionate for one environment on one machine |
| JSON Web Tokens in the browser | Cannot be revoked without server state; easier to steal from scripts |
| No accounts | Private notes would be public |

## Consequences

- Sessions live in PostgreSQL, so every api replica sees them and sign-out is immediate.
- No e-mail is sent: no address verification and no password reset.
- Ownership is tested for every operation (`test_other_users_items_do_not_exist`).
