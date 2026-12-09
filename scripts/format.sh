#!/usr/bin/env bash
# PostToolUse (Edit|Write): format the file that was just edited.
# Each FORMAT line in .ai/sdlc.conf is `extensions:command`, for example
#   FORMAT=php:ddev exec --raw vendor/bin/pint -q
#   FORMAT=js,ts,vue:ddev exec --raw npx vp fmt
# The command is split on spaces and the file path is added as a separate argument,
# so a file name is never read by a shell. Blade templates (*.blade.php) are skipped.
source "$(dirname "$0")/lib.sh"
cd "$CLAUDE_PROJECT_DIR" || exit 0
# Opt in per project: do nothing unless the project has .ai/sdlc.conf.
[[ -f .ai/sdlc.conf ]] || exit 0
file=$(jq -r '.tool_input.file_path // empty')
[[ $file == "$PWD"/*.* && $file != *.blade.php ]] || exit 0
extension=${file##*.}
extension=${extension,,}
relative="./${file#"$PWD"/}"

status=0
while IFS= read -r rule; do
    [[ $rule == *:* ]] || continue
    [[ ",${rule%%:*}," == *",$extension,"* ]] || continue
    read -ra argv <<<"${rule#*:}"
    "${argv[@]}" "$relative" >&2 || status=1
done < <(conf_all FORMAT)
exit $status
