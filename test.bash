#!/bin/bash
# SPDX-FileCopyrightText: 2026 Wataru Ono
# SPDX-License-Identifier: BSD-3-Clause

set -e

# TODOのテスト
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

export HOME="$tmp"

# タスクを追加
echo "test task" | ./todo add 2>/dev/null

# 一覧に表示されるか
./todo list | grep -q "test task"

# タスクを完了する
echo 1 | ./todo done 2>/dev/null

# 完了後に一覧が空になるか
./todo list 2>&1 | grep -q "No tasks."

# タスクの削除
echo "test task" | ./todo add
echo 1 | ./todo remove
./todo list 2>&1 | grep -q "No tasks."

echo "TODO test passed"

exit $res
