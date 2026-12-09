#!/usr/bin/env bash
# PostToolUse (Edit|Write): format the PHP file that was just edited.
# FORMAT_PHP_CMD is split on spaces and the file path is added as a separate argument,
# so a file name is never read by a shell. Use `ddev exec --raw ...` under DDEV.
source "$(dirname "$0")/lib.sh"
cd "$CLAUDE_PROJECT_DIR" || exit 0
cmd=$(conf FORMAT_PHP_CMD)
[[ -n $cmd ]] || exit 0
file=$(jq -r '.tool_input.file_path // empty')
[[ $file == "$PWD"/*.php && $file != *.blade.php ]] || exit 0
read -ra argv <<<"$cmd"
"${argv[@]}" "./${file#"$PWD"/}" >&2 || exit 1
