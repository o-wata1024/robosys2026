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
    local name = "$1"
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
run_test " 標準入力によるタスク追加" bash -c '
    echo "test task" | ./todo add 2>/dev/null
    ./todo list | grep -Fqx "1  test task"
'

# コマンドライン引数によるタスク追加
./todo add "second task" 2>/dev/null
./todo list | grep -Fqx "2  second task"

# タスクを完了する
# 標準入力によるタスク完了
echo 1 | ./todo done 2>/dev/null
./todo list | grep -Fqx "1  second task"

# コマンドライン引数によるタスク完了
./todo done 1 2>/dev/null
./todo list 2>&1 | grep -q "No tasks."

# 標準入力によるタスク削除
echo "third task" | ./todo add 2>/dev/null
echo 1 | ./todo remove 2>/dev/null
./todo list 2>&1 | grep -q "No tasks."

# コマンドライン引数によるタスク削除
./todo add "fourth task" 2>/dev/null
./todo remove 1 2>/dev/null
./todo list 2>&1 | grep -q "No tasks."

# 空のタスクを追加
echo "" | ./todo add 2>"$tmp/error"
grep -Fxq "Task is empty." "$tmp/error"

# 存在しないIDの指定
echo 99 | ./todo done 2>"$tmp/error"
grep -Fxq "Task not found." "$tmp/error"

# 空の一覧の確認
./todo list >"$tmp/output" 2>"$tmp/error"
test ! -s "$tmp/output"
grep -Fxq "No tasks." "$tmp/error"

echo "TODO test passed"
