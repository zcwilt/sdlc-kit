#!/usr/bin/env bash
# Stop: send static analysis errors back to Claude.
# Each ANALYSE line in .ai/sdlc.conf is a command; all of them run, and every failure is reported.
source "$(dirname "$0")/lib.sh"
cd "$CLAUDE_PROJECT_DIR" || exit 0
# Opt in per project: do nothing unless the project has .ai/sdlc.conf.
[[ -f .ai/sdlc.conf ]] || exit 0
# Block only once per turn, so an unfixable error cannot loop.
[[ $(jq -r '.stop_hook_active') == true ]] && exit 0
mapfile -t commands < <(conf_all ANALYSE)
[[ ${#commands[@]} -gt 0 ]] || exit 0

check=$(conf ENV_CHECK_CMD)
if [[ -n $check ]]; then
    read -ra check_argv <<<"$check"
    if ! "${check_argv[@]}" >/dev/null 2>&1; then
        echo "Static analysis skipped: the environment is not running." >&2
        exit 1
    fi
fi

failed=0
for command in "${commands[@]}"; do
    read -ra argv <<<"$command"
    if ! output=$("${argv[@]}" 2>&1); then
        failed=1
        printf '%s failed:\n%s\n' "$command" "$output" >&2
    fi
done
exit $((failed * 2))
