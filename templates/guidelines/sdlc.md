## Development Process (mandatory)

Every non-trivial change follows these phases. Do not skip ahead.

1. **Understand**: restate the requirement and list open questions. Ask before assuming.
2. **Plan**: use the `plan-feature` skill to write a plan in the planning directory. STOP and wait for approval.
3. **Test first**: write failing tests for the agreed behaviour.
4. **Implement**: the smallest change that passes; follow the architecture guideline.
5. **Verify**: meet the definition of done.
6. **Review**: run both adversarial reviews, `review-changes` and `security-audit`, each in a fresh subagent. Then summarise the diff, risks and anything deferred. Commit only when asked, on a feature branch, using Conventional Commits. Never commit to the protected branch (the repository's first commit is the only exception).

Trivial changes (typos, copy, config values) may skip steps 2 and 3; say so explicitly. The security review is never skipped for changes to authentication, authorization, configuration or dependencies.

All plans, todo lists and planning notes live in the planning repository named in `.ai/sdlc.conf`. Commit there only when asked.

A plan is complete when it is implemented, meets the definition of done and its review findings are fixed or reported. Then set its status to `complete` and move it to `archive/` in the planning repository.
