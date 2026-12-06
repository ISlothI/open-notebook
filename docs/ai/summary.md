# AI-assisted workflow

The project was built with Claude Code (Claude Opus 5.5) as an implementation assistant under the continuous supervision of the author. The author defined the task, the rules and the plan, made every decision of substance, followed the work as it progressed and corrected its direction; the assistant implemented, tested and documented. The phase-by-phase record is in the [AI log](log.md).

## Supervision

| Stage | Author's role |
|---|---|
| Task definition | Broke the assignment down in detail: requirements, grading areas, features, quality expectations of the user interface, engineering rules (SOLID, clean code, Conventional Commits) and constraints (no paid services, no installation without consent) |
| Working instructions | Defined the instructions and rules the assistant had to follow ([CLAUDE.md](../../CLAUDE.md)): definition of done, evidence rules, privacy, language, resource limits |
| Planning | Reviewed the proposed plan and decided its open questions: sign-in, language, toolbox container, repository permissions, commit conventions, merge policy and the priority of the simplest sufficient implementation ([plan, section 19](../project-plan.md#19-decisions-and-manual-steps)) |
| Implementation | Followed the work continuously, approved or refused actions, performed the steps that need a user interface (Docker resources, restarts) and redirected the scope when the work went beyond the requirements |
| Assessment | Requested a review of the result against every requirement and decided which gaps to close before hand-in |

## Independent verification

Every change, regardless of who wrote it, had to pass the same automated gates before it was merged: secret scan, commit format, linters, strict typing, unit, integration, browser and accessibility tests, vulnerability scan, chart and infrastructure checks, and a rebuild of the whole system on an empty runner. Each phase ended with executed commands and their output in [docs/evidence](../evidence/README.md).

## Assessment of the assistant

**Useful for:** turning the assignment into a traceable plan, writing large amounts of consistent code and configuration, writing tests that found real defects, and measuring before deciding (embedding model, tokenizer, resource limits).

**Mistakes, and what caught them:**

| Mistake | Caught by |
|---|---|
| Versions and capabilities assumed instead of checked | verification against official releases at the start of each phase |
| Defects in its own code (migration lock, queue metrics, dashboard queries) | integration tests, promtool tests, live data |
| An embedding model weaker than assumed | search quality thresholds fixed in advance |
| Deployment defects visible only with real releases (labels, rollout strategy, rollback setting, quota) | Flux and the cluster; one caused an outage during a rollback exercise, analysed in the [incident review](../incidents/2026-11-28-prod-unavailable-during-rollback.md) |
| Tests that passed or failed for the wrong reason | reading the failure context instead of repeating the run |
| A tendency to extend scope and repeat exercises | the author's review; the remaining phases were limited to what the requirements need |

## Lessons

- Explicit priorities and rules, written down before the work starts, keep an assistant aligned; scope still needs active human control.
- Gates must exist before the code they check; checks added after a defect (chart labels, upgrade path) came too late for that defect.
- Statements in documentation must come from command output, and estimates must be labelled until they are measured.
