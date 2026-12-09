#!/usr/bin/env bash
# PreToolUse (Bash): block commits on the protected branch once it has its first commit.
# This guards against accidents; it is not a security boundary.
source "$(dirname "$0")/lib.sh"
cd "$CLAUDE_PROJECT_DIR" || exit 0
# Opt in per project: do nothing unless the project has .ai/sdlc.conf.
[[ -f .ai/sdlc.conf ]] || exit 0
command=$(jq -r '.tool_input.command // empty')
grep -qE '\bgit\b.*\bcommit\b' <<<"$command" || exit 0

# The planning repository may be committed to directly, but only as one plain command:
# no line breaks, command substitution, backticks, redirects or command separators.
planning=$(conf PLANNING_DIR)
if [[ -n $planning && $command == "git -C $planning commit "* \
    && $command != *$'\n'* && $command != *['&;|$`<>']* ]]; then
    exit 0
fi

git rev-parse -q --verify HEAD >/dev/null || exit 0
[[ $(git branch --show-current) == "$(conf PROTECTED_BRANCH master)" ]] || exit 0
echo "Do not commit to $(conf PROTECTED_BRANCH master). Create a feature branch first." >&2
exit 2
