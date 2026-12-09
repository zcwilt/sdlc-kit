#!/usr/bin/env bash
# Stop: send static analysis errors back to Claude.
source "$(dirname "$0")/lib.sh"
cd "$CLAUDE_PROJECT_DIR" || exit 0
# Block only once per turn, so an unfixable error cannot loop.
[[ $(jq -r '.stop_hook_active') == true ]] && exit 0
cmd=$(conf ANALYSE_CMD)
[[ -n $cmd ]] || exit 0
check=$(conf ENV_CHECK_CMD)
if [[ -n $check ]]; then
    read -ra check_argv <<<"$check"
    if ! "${check_argv[@]}" >/dev/null 2>&1; then
        echo "Static analysis skipped: the environment is not running." >&2
        exit 1
    fi
fi
read -ra argv <<<"$cmd"
output=$("${argv[@]}" 2>&1) && exit 0
echo "$output" >&2
exit 2
