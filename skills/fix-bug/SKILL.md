---
name: fix-bug
description: Use when fixing a reported bug or failing behaviour.
---
# Fix a bug

1. Reproduce: write a test that fails for the reported reason. Show the failure.
2. Find the root cause and explain it in one paragraph before changing code.
3. Fix it minimally. Do not refactor unrelated code.
4. Meet the project's definition of done, then run the `review-changes` and `security-audit` skills.
5. Report the cause, the fix, the test added and any related risk.
