---
name: plan-feature
description: Use before building a new feature or making any non-trivial change, to write the plan that needs approval.
---
# Plan a feature

The planning directory is `PLANNING_DIR` in `.ai/sdlc.conf`. If it is not set, ask where plans live.

1. Read the relevant code and the project's rules (for example `.ai/rules` and the guidelines in CLAUDE.md). Do not edit application code.
2. Ask about anything that changes the design.
3. Write `<PLANNING_DIR>/YYYY-MM-DD-<slug>.md` using `<PLANNING_DIR>/_template.md`. Todo lists, notes and other planning documents also go in the planning directory.
4. Stop and ask for approval. Record the status in the plan and keep it current.
