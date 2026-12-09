#!/usr/bin/env bash
# Shared helpers. Settings come from .ai/sdlc.conf in the project, read as plain
# KEY=value lines. The file is never sourced, so nothing in it is run by a shell.

# conf KEY [DEFAULT]: print the value of KEY, or DEFAULT.
conf() {
    local file="$CLAUDE_PROJECT_DIR/.ai/sdlc.conf" value=""
    [[ -f $file ]] && value=$(grep -E "^$1=" "$file" | tail -n 1 | cut -d= -f2-)
    value=${value#\"}
    value=${value%\"}
    printf '%s' "${value:-${2:-}}"
}

# conf_all KEY: print the value of every KEY line, one per line, in file order.
conf_all() {
    local file="$CLAUDE_PROJECT_DIR/.ai/sdlc.conf" value
    [[ -f $file ]] || return 0
    while IFS= read -r value; do
        value=${value#\"}
        value=${value%\"}
        [[ -n $value ]] && printf '%s\n' "$value"
    done < <(grep -E "^$1=" "$file" | cut -d= -f2-)
    return 0
}
