#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOOK_SRC="$SCRIPT_DIR/post-merge"

usage() {
    echo "用法: $0 <repo-path>"
    exit 1
}

[[ $# -lt 1 ]] && usage

REPO_PATH="$(realpath "$1")"

if [[ ! -d "$REPO_PATH/.git" ]]; then
    echo "錯誤：$REPO_PATH 不是有效的 git repo"
    exit 1
fi

HOOK_DEST="$REPO_PATH/.git/hooks/post-merge"

if [[ -f "$HOOK_DEST" ]]; then
    read -r -p "post-merge hook 已存在，是否覆蓋？[y/N] " ans
    [[ "$ans" =~ ^[Yy]$ ]] || { echo "取消安裝"; exit 0; }
fi

cp "$HOOK_SRC" "$HOOK_DEST"
chmod +x "$HOOK_DEST"

echo "已安裝 post-merge hook 到 $HOOK_DEST"
