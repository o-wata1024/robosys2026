#!/bin/bash
# SPDX-FileCopyrightText: 2026 Wataru Ono
# SPDX-License-Identifier: BSD-3-Clause

set -e

# TODOのテスト
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp"

echo "TODO test start"

# タスクを追加
# 標準入力によるタスク追加
echo "test task" | ./todo add 2>/dev/null
./todo list | grep -Fqx "1  test task"

# コマンドライン引数によるタスク追加
./todo add "second task" 2>/dev/null
./todo list | grep -Fqx "2  second task"

# タスクを完了する
echo 1 | ./todo done 2>/dev/null

# 完了後に一覧が空になるか
./todo list 2>&1 | grep -q "No tasks."

# タスクの削除
echo "test task" | ./todo add
echo 1 | ./todo remove
./todo list 2>&1 | grep -q "No tasks."

echo "TODO test passed"
