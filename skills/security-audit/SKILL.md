---
name: security-audit
description: Use to run an adversarial security review of changes before they are committed or merged, or when asked to check security.
---
# Adversarial security review

## How to run it

Spawn a fresh subagent (not a fork), separate from the code reviewer. Give it how to see the diff (including untracked files) and the reviewer's brief below, word for word, not your reasoning about why the code is safe. If you cannot spawn one, say that the review was not independent.

## Reviewer's brief

Think as an attacker: a guest, a logged-in user going after another user's data, and a user trying to become admin. Follow each input from entry to use, including into unchanged code. Do not edit code. Test only against the local development environment and the test suite.

- **Access control**: every route, action, admin panel resource and page checks who may use it; IDs cannot be swapped to reach other records.
- **Privilege**: admin flags and other privileged attributes cannot be set from input.
- **Injection**: raw SQL, shell calls, file paths, unescaped HTML output, open redirects.
- **Authentication**: login, reset, 2FA, passkeys and session handling are not bypassed; sensitive actions are throttled.
- **Exposure**: secrets or private attributes in page props, responses, logs or errors.
- **Requests**: CSRF protection intact, uploads restricted, server-side requests to user-supplied URLs.
- **Dependencies and config**: run the dependency audits for the project's package managers (for example `composer audit` and `npm audit`); check for debug or permissive settings.

Report each finding with file and line, the attack steps, impact and severity, most serious first. Separate proven findings from suspected ones. If you find nothing, list the attacks you tried.

## Afterwards

Fix confirmed findings with a test that reproduces each one, then audit again. No critical or high finding may remain open without the user's explicit acceptance.
