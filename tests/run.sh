#!/usr/bin/env bash
# Tests for the hook scripts. Needs bash, git and jq. Run: tests/run.sh
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
pass=0; fail=0

check() { # check NAME EXPECTED_EXIT ACTUAL_EXIT
    if [[ $2 == "$3" ]]; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL: $1 (expected exit $2, got $3)"; fi
}
check_true() { # check_true NAME CONDITION_EXIT
    if [[ $2 == 0 ]]; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL: $1"; fi
}

new_project() { # new_project NAME: create a git repo with config
    local dir="$work/$1"
    mkdir -p "$dir/.ai" && git -C "$dir" init -q -b master
    git -C "$dir" config user.email t@example.com && git -C "$dir" config user.name t
    printf 'PLANNING_DIR=../plans\nPROTECTED_BRANCH=master\n' >"$dir/.ai/sdlc.conf"
    echo "$dir"
}
run_hook() { # run_hook SCRIPT DIR JSON
    CLAUDE_PROJECT_DIR=$2 "$here/scripts/$1" <<<"$3" >/dev/null 2>&1
}
bash_json() { jq -cn --arg c "$1" '{tool_input: {command: $c}}'; }

# --- projects without .ai/sdlc.conf are left alone
o=$(new_project optout); rm "$o/.ai/sdlc.conf"; git -C "$o" commit -q --allow-empty -m first
run_hook protect-master.sh "$o" "$(bash_json 'git commit -m x')"; check "no config: master commits are not blocked" 0 $?

# --- protect-master
p=$(new_project guard)
run_hook protect-master.sh "$p" "$(bash_json 'git commit -m x')"; check "first commit is allowed" 0 $?
git -C "$p" commit -q --allow-empty -m first
run_hook protect-master.sh "$p" "$(bash_json 'git commit -m x')"; check "commit on master is blocked" 2 $?
run_hook protect-master.sh "$p" "$(bash_json 'git status')"; check "other commands pass" 0 $?
run_hook protect-master.sh "$p" "$(bash_json 'git -C ../plans commit -m "docs: plan"')"; check "plain planning commit is allowed" 0 $?
run_hook protect-master.sh "$p" "$(bash_json $'git -C ../plans commit -m x\ngit commit -m y')"; check "second commit on a new line is blocked" 2 $?
run_hook protect-master.sh "$p" "$(bash_json 'git -C ../plans commit -m "$(git commit -m y)"')"; check "command substitution is blocked" 2 $?
run_hook protect-master.sh "$p" "$(bash_json 'git -C ../plans commit -m x && git commit -m y')"; check "chained commit is blocked" 2 $?
git -C "$p" switch -q -c feature
run_hook protect-master.sh "$p" "$(bash_json 'git commit -m x')"; check "commit on a feature branch is allowed" 0 $?

# --- format
f=$(new_project format)
for name in php-fmt web-fmt; do
    cat >"$work/$name" <<EOS
#!/usr/bin/env bash
printf '%s\\n' "$name" "\$@" >>"$work/format.log"
EOS
    chmod +x "$work/$name"
done
file_json() { jq -cn --arg f "$1" '{tool_input: {file_path: $f}}'; }
formatted() { [[ -e $work/format.log ]] && cat "$work/format.log"; rm -f "$work/format.log"; }
run_hook format.sh "$f" "$(file_json "$f/app/A.php")"; check "no rules configured: does nothing" 0 $?
[[ ! -e $work/format.log ]]; check_true "no rules configured: nothing ran" $?
printf 'PLANNING_DIR=../plans\nFORMAT=php:%s -q\nFORMAT=js,ts,vue:%s\n' "$work/php-fmt" "$work/web-fmt" >"$f/.ai/sdlc.conf"
run_hook format.sh "$f" "$(file_json "$f/app/A.php")"; check "formats a php file" 0 $?
[[ $(formatted) == $'php-fmt\n-q\n./app/A.php' ]]; check_true "php file uses the php rule, as one argument" $?
run_hook format.sh "$f" "$(file_json "$f/resources/js/pages/Home.vue")"
[[ $(formatted) == $'web-fmt\n./resources/js/pages/Home.vue' ]]; check_true "vue file uses the web rule" $?
run_hook format.sh "$f" "$(file_json "$f/resources/js/app.TS")"
[[ $(formatted) == $'web-fmt\n./resources/js/app.TS' ]]; check_true "extensions match regardless of case" $?
run_hook format.sh "$f" "$(file_json "$f/README.md")"; check "unlisted extension" 0 $?
[[ -z $(formatted) ]]; check_true "unlisted extensions are skipped" $?
run_hook format.sh "$f" "$(file_json "$f/resources/views/a.blade.php")"
[[ -z $(formatted) ]]; check_true "blade templates are skipped" $?
run_hook format.sh "$f" "$(file_json "/elsewhere/A.php")"
[[ -z $(formatted) ]]; check_true "files outside the project are skipped" $?
run_hook format.sh "$f" "$(file_json "$f/app/\$(touch $work/pwned).php")"; check "odd file name" 0 $?
[[ ! -e $work/pwned ]]; check_true "a file name is never run as a command" $?
[[ $(formatted | tail -n 1) == "./app/\$(touch $work/pwned).php" ]]; check_true "odd file name arrives unchanged" $?
printf 'FORMAT=php:false\nFORMAT=no-colon-here\n' >"$f/.ai/sdlc.conf"
run_hook format.sh "$f" "$(file_json "$f/app/A.php")"; check "a failing formatter is reported" 1 $?
run_hook format.sh "$f" "$(file_json "$f/app/A.txt")"; check "a rule without a colon is ignored" 0 $?

# --- analyse
a=$(new_project analyse)
stop='{"stop_hook_active": false}'
run_hook analyse.sh "$a" "$stop"; check "nothing configured" 0 $?
printf 'ANALYSE=false\n' >"$a/.ai/sdlc.conf"
run_hook analyse.sh "$a" "$stop"; check "failing analysis blocks" 2 $?
run_hook analyse.sh "$a" '{"stop_hook_active": true}'; check "blocks only once per turn" 0 $?
printf 'ANALYSE=true\n' >"$a/.ai/sdlc.conf"
run_hook analyse.sh "$a" "$stop"; check "passing analysis" 0 $?
cat >"$work/tool" <<EOS
#!/usr/bin/env bash
echo "\$1 ran" >>"$work/analyse.log"
[[ \$1 != fail* ]]
EOS
chmod +x "$work/tool"
printf 'ANALYSE=%s fail-one\nANALYSE=%s pass\nANALYSE=%s fail-two\n' "$work/tool" "$work/tool" "$work/tool" >"$a/.ai/sdlc.conf"
out=$(CLAUDE_PROJECT_DIR=$a "$here/scripts/analyse.sh" <<<"$stop" 2>&1); code=$?
check "any failing command blocks" 2 $code
[[ $(wc -l <"$work/analyse.log") == 3 ]]; check_true "every command runs" $?
[[ $out == *"fail-one failed"* && $out == *"fail-two failed"* && $out != *"pass failed"* ]]; check_true "every failure is reported" $?
printf 'ANALYSE=false\nENV_CHECK_CMD=false\n' >"$a/.ai/sdlc.conf"
run_hook analyse.sh "$a" "$stop"; check "environment down: skipped with a message" 1 $?

echo "$pass passed, $fail failed"
[[ $fail == 0 ]]
