#!/bin/bash
# SPDX-FileCopyrightText: 2026 Wataru Ono
# SPDX-License-Identifier: BSD-3-Clause

set -e

# TODOのテスト
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

export HOME="$tmp"

# タスクを追加
python3 todo.py add "test task"

# 一覧に表示されるか
python3 todo.py list | grep -q "test task"

# タスクを完了する
python3 todo.py done 1

# 完了後に一覧が空になるか
python3 todo.py list | grep -q "No tasks."

# タスクの削除
python3 todo.py add "test task"
python3 todo.py remove 1
python3 todo.py list | grep -q "No tasks."

echo "TODO test passed"

exit $res
