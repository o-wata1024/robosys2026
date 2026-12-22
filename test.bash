#!/bin/bash
# SPDX-FileCopyrightText: 2026 Wataru Ono
# SPDX-License-Identifier: BSD-3-Clause

set -euo pipefail

# TODOのテスト
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp"

echo "TODO test start"

run_test(){
    local name="$1"
    shift

    echo -n "[TEST] $name ... "

    if "$@"; then
        echo "OK"
    else
        echo "FAILED"
        echo "エラー:$name" >&2
        exit 1
    fi
}

# タスクを追加
run_test "標準入力によるタスク追加" env tmp="$tmp" bash -euo pipefail -c '
    echo "test task" | ./todo add 2>"$tmp/error"
    grep -Fqx "Task added: test task" "$tmp/error"
    ./todo list | grep -Fqx "1  test task"
'

run_test "コマンドライン引数によるタスク追加" env tmp="$tmp" bash -euo pipefail -c '
    ./todo add "second task" 2>"$tmp/error"
    grep -Fqx "Task added: second task" "$tmp/error"
    ./todo list | grep -Fqx "2  second task"
'

# タスクを完了する
run_test "標準入力によるタスク完了" env tmp="$tmp" bash -euo pipefail -c '
    echo 1 | ./todo done 2>"$tmp/error"
    grep -Fqx "Task completed: test task" "$tmp/error"
    ./todo list | grep -Fqx "1  second task"
'

run_test "コマンドライン引数によるタスク完了" env tmp="$tmp" bash -euo pipefail -c '
    ./todo done 1 2>"$tmp/error"
    grep -Fqx "Task completed: second task" "$tmp/error"
    ./todo list 2>&1 | grep -Fqx "No tasks."
'

# タスクを削除する
run_test "標準入力によるタスク削除" env tmp="$tmp" bash -euo pipefail -c '
    echo "third task" | ./todo add 2>/dev/null
    echo 1 | ./todo remove 2>"$tmp/error"
    grep -Fqx "Task removed: third task" "$tmp/error"
    ./todo list 2>&1 | grep -Fqx "No tasks."
'

run_test "コマンドライン引数によるタスク削除" env tmp="$tmp" bash -euo pipefail -c '
    ./todo add "fourth task" 2>/dev/null
    ./todo remove 1 2>"$tmp/error"
    grep -Fqx "Task removed: fourth task" "$tmp/error"
    ./todo list 2>&1 | grep -Fqx "No tasks."
'
# エラーの処理
run_test "空のタスクを追加" env tmp="$tmp" bash -euo pipefail -c '
    echo "" | ./todo add 2>"$tmp/error"
    grep -Fqx "Task is empty." "$tmp/error"
'

run_test "存在しないIDの指定" env tmp="$tmp" bash -euo pipefail -c '
    echo 99 | ./todo done 2>"$tmp/error"
    grep -Fqx "Task not found." "$tmp/error"
'
# 空の一覧の確認
run_test "空のタスク一覧の表示" env tmp="$tmp" bash -euo pipefail -c '
    ./todo list >"$tmp/output" 2>"$tmp/error"
    test ! -s "$tmp/output"
    grep -Fqx "No tasks." "$tmp/error"
'

echo "TODO test passed"
