---
name: implement-feature
description: Use when implementing an approved plan from the planning directory.
---
# Implement an approved plan

The planning directory and protected branch are `PLANNING_DIR` and `PROTECTED_BRANCH` (default `master`) in `.ai/sdlc.conf`.

1. Read the plan. If it has not been approved, stop and ask.
2. If on the protected branch, create a feature branch (skip if the repository has no commits yet).
3. Write the planned tests and show that they fail for the expected reason.
4. Make the smallest change that passes them.
5. If the plan turns out to be wrong, stop, update it and ask again.
6. Meet the project's definition of done, then run the `review-changes` and `security-audit` skills.
7. Set the plan's status to `complete` and move it to `<PLANNING_DIR>/archive/`.
