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
cat >"$work/fake-format" <<EOS
#!/usr/bin/env bash
printf '%s\n' "\$@" >>"$work/format.log"
EOS
chmod +x "$work/fake-format"
file_json() { jq -cn --arg f "$1" '{tool_input: {file_path: $f}}'; }
run_hook format.sh "$f" "$(file_json "$f/app/A.php")"; check "no command configured: does nothing" 0 $?
[[ ! -e $work/format.log ]]; check_true "no command configured: nothing ran" $?
printf 'PLANNING_DIR=../plans\nFORMAT_PHP_CMD=%s -q\n' "$work/fake-format" >"$f/.ai/sdlc.conf"
run_hook format.sh "$f" "$(file_json "$f/app/A.php")"; check "formats a php file" 0 $?
[[ $(cat "$work/format.log") == $'-q\n./app/A.php' ]]; check_true "php file is passed as one argument" $?
rm "$work/format.log"
run_hook format.sh "$f" "$(file_json "$f/app/\$(touch $work/pwned).php")"; check "odd file name" 0 $?
[[ ! -e $work/pwned ]]; check_true "a file name is never run as a command" $?
[[ $(tail -n 1 "$work/format.log") == "./app/\$(touch $work/pwned).php" ]]; check_true "odd file name arrives unchanged" $?
rm "$work/format.log"
run_hook format.sh "$f" "$(file_json "$f/resources/views/a.blade.php")"; run_hook format.sh "$f" "$(file_json "$f/app/a.js")"
[[ ! -e $work/format.log ]]; check_true "blade and non-php files are skipped" $?

# --- analyse
a=$(new_project analyse)
stop='{"stop_hook_active": false}'
run_hook analyse.sh "$a" "$stop"; check "no command configured" 0 $?
printf 'ANALYSE_CMD=false\n' >"$a/.ai/sdlc.conf"
run_hook analyse.sh "$a" "$stop"; check "failing analysis blocks" 2 $?
run_hook analyse.sh "$a" '{"stop_hook_active": true}'; check "blocks only once per turn" 0 $?
printf 'ANALYSE_CMD=true\n' >"$a/.ai/sdlc.conf"
run_hook analyse.sh "$a" "$stop"; check "passing analysis" 0 $?
printf 'ANALYSE_CMD=false\nENV_CHECK_CMD=false\n' >"$a/.ai/sdlc.conf"
run_hook analyse.sh "$a" "$stop"; check "environment down: skipped with a message" 1 $?

echo "$pass passed, $fail failed"
[[ $fail == 0 ]]
