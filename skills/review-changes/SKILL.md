---
name: review-changes
description: Use to run an adversarial code review of uncommitted or branch changes before they are committed or merged.
---
# Adversarial code review

## How to run it

Spawn a fresh subagent (not a fork) to do the review, so the author is not marking their own work. Give it the plan path, how to see the diff (including untracked files) and the reviewer's brief below, word for word. Do not give it your reasoning or a summary of why the code is correct. If you cannot spawn one, say that the review was not independent.

## Reviewer's brief

Assume the change is broken and try to prove it. Do not praise it, and do not trust comments, test names or the plan's claims without checking. Do not edit code.

- **Requirement**: what does the plan ask for that is missing, and what was added that it did not ask for?
- **Breakage**: empty, null, huge, duplicate and concurrent input; partial failure; existing callers.
- **Queries**: N+1s, missing eager loads, unbounded result sets.
- **Migrations**: reversible, and safe to run on existing data.
- **Tests**: would they fail if the code were wrong? Are failure paths covered, not only success? Was any test weakened?
- **Rules**: breaches of the project's rules and architecture guidelines.

Report each finding with file and line, a concrete failure scenario and severity, most serious first. Mark anything you could not verify. If you find nothing, list what you tried.

## Afterwards

Fix confirmed findings, then review again. Show the user every finding you reject, with the reason.
