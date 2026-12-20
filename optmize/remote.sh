#!/usr/bin/env bash
set -euo pipefail

# 上游脚本固定到 littlezo/scripts@be210e27；更新时同步更新提交号与 sha256
PIN="be210e27da5cc02ad48045a4d7299195ea6d99df"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

run_pinned() {
  local name="$1" expected="$2"
  local file="$TMP_DIR/$name.sh"
  curl -fsSL "https://raw.githubusercontent.com/littlezo/scripts/$PIN/optmize/$name.sh" -o "$file"
  printf '%s  %s\n' "$expected" "$file" | sha256sum -c -
  bash "$file"
}

run_pinned ssh 6cad56018cf640685fc1beda3740a1c05c6f071906e826f8102273683f48ec9a
run_pinned disableSeAndFir 635e60884ad4568cc4fa55c197f3837ab6a03946bbd6bd6d769d4ff5c436acca
run_pinned ulimit e66c7dfe241b57201da81d62b345e49192f098a3415132ca45501a4d704fc193
run_pinned core cfa324bdc6be1d5e721d7350ab47709a2e6128942922d69b797d91d8870650f3
