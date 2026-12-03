# AI-assisted workflow: summary

Claude Code (Claude Opus 5.5) wrote the plan, the code, the configuration and the documentation. The student set the goals and the constraints, took the decisions and did the steps that need a user interface. The detailed record is the [AI log](log.md).

## How the work was controlled

- **Written instructions:** [CLAUDE.md](../../CLAUDE.md) holds the requirements, the rules and the definition of done; it changed with the student's decisions (language, merging, simplicity).
- **Independent gates:** every change passed the same checks regardless of its author: secret scan, commit format, linters, strict typing, unit, integration, browser and accessibility tests, vulnerability gate, chart and infrastructure checks, and a rebuild from scratch.
- **Evidence instead of claims:** each phase ended with commands that were run and their output, including failures.
- **Pull requests:** one per change, merged only when green. Because the project has one person, the student delegated merging; no review comments exist.

## What the AI did well

- Turned the assignment into a plan where every grading area has a place, and kept plan and code consistent.
- Wrote tests that found real defects: a migration lock that never released, label values Flux could not apply, a rollout that deadlocked on the quota.
- Measured before deciding: the embedding model was replaced after it failed thresholds set beforehand, and a tokenizer was replaced after measuring its memory.

## Where it was wrong, and what caught it

| Mistake | Caught by |
|---|---|
| Versions and capabilities assumed from memory | checks against official releases at the start of each phase |
| A migration lock held on a pooled connection | integration test that hung |
| An embedding model weaker than expected | quality thresholds fixed in advance |
| Chart labels invalid for Flux; a rollback setting that did nothing; a strategy change refused by the API | the first real releases in the cluster |
| A rollback that took prod down for three minutes | the rollback exercise; reviewed in the [incident review](../incidents/2026-11-28-prod-unavailable-during-rollback.md) |
| Commits made after a failing check; one attempt to bypass the hooks | CI, and the permission system of the assistant |
| Tests that passed or failed for the wrong reason (fake embeddings, offline test, load script) | reading the failure context instead of re-running |
| Plan and exercises far larger than needed | the student, twice; the scope was reduced and repeated exercises were stopped |

## Lessons

- An AI assistant tends to add tools and repeat exercises; an explicit priority ("the simplest implementation that meets the requirements") and a human who enforces it are needed.
- Gates must be in place before the code they check. The checks written early caught most mistakes; the ones added late (chart label check, upgrade test) were added after the defect.
- Statements in documentation must come from command output; estimates have to be marked as such until they are measured.
