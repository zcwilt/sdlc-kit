# sdlc-kit

A plan-first development process for Claude Code, packaged as a plugin.

**Skills**

| Skill | Use |
|---|---|
| `plan-feature` | Write a plan in the planning directory and stop for approval |
| `implement-feature` | Build an approved plan test first, then archive it |
| `fix-bug` | Reproduce with a failing test, find the cause, fix minimally |
| `review-changes` | Independent adversarial code review in a fresh subagent |
| `security-audit` | Independent adversarial security review in a fresh subagent |

**Hooks**

| Hook | What it does |
|---|---|
| `protect-master` | Blocks `git commit` on the protected branch once it has a first commit. It guards against accidents, not against a determined user. |
| `format` | Runs a formatter on each file Claude edits, chosen by file extension |
| `analyse` | Runs static analysis commands when Claude finishes and sends errors back, once per turn |

The hooks need `bash`, `git` and `jq`.

## Opt in per project

Installed for your user account, the plugin applies everywhere, but the hooks do nothing in a project without `.ai/sdlc.conf`. The skills are available in every project.

## What stays in each project

The kit holds only what is the same everywhere. Each project keeps its own:

- Architecture and definition-of-done guidelines, and path rules (`.ai/`).
- `.ai/sdlc.conf` (see `templates/sdlc.conf`).
- A planning repository, started from `templates/planning/`.

## Adding it to a project

1. Install the plugin: `claude plugin marketplace add <path or git URL of this repo>`, then `claude plugin install sdlc@sdlc-kit`. Use `--scope project` to record it in the project's `.claude/settings.json` for everyone. That only works for others if the marketplace is a git URL they can reach, not a local path.
2. Copy `templates/sdlc.conf` to `.ai/sdlc.conf` and edit it.
3. Copy `templates/guidelines/sdlc.md` into the project's guidelines, for example `.ai/guidelines/sdlc.md`.
4. Create the planning repository from `templates/planning/`.
5. Remove copies of the same skills or hooks from the project, so nothing runs twice.

## Configuration

`.ai/sdlc.conf`, one `KEY=value` per line. The file is read as text and never run as a script. Commands are split on spaces and run without a shell, so quoting and pipes do not work; put anything complicated in a script and point the setting at it.

| Key | Meaning |
|---|---|
| `PLANNING_DIR` | Plans directory, relative to the project |
| `PROTECTED_BRANCH` | Default `master` |
| `FORMAT` | Optional, repeatable: `extensions:command`, such as `php:vendor/bin/pint -q` or `js,ts,vue:npx prettier --write`. The edited file is added as the last argument. Extensions match any case. Blade templates are skipped. |
| `ANALYSE` | Optional, repeatable. Every command runs; any non-zero exit sends all the failures to Claude |
| `ENV_CHECK_CMD` | Optional. If it fails, analysis is skipped |

Under DDEV, use `ddev exec --raw` for the formatter so a file name is never read by a shell.

## Tests

`tests/run.sh` checks the hook scripts. Validate the plugin with `claude plugin validate .`.

## Known limits

- A formatter has to accept a file path as its last argument and format that file in place.
- The security audit text leans towards PHP and Laravel examples, such as `composer audit`.

## Licence

MIT. See `LICENSE`.
