#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOOK="$SCRIPT_DIR/post-merge"
LOG_FILE="/tmp/graphify-hook.log"
TEST_REPO="/mnt/d/lab/test-graphify-hook-tmp"
GRAPH_DIR="/mnt/d/graph-hub/test-graphify-hook-tmp"
MOCK_BIN="/tmp/graphify-mock-bin"
PASS=0
FAIL=0

cleanup() {
    rm -rf "$TEST_REPO" "$GRAPH_DIR" "$MOCK_BIN"
    rm -f "/tmp/graphify-test-graphify-hook-tmp.lock"
}
trap cleanup EXIT

log_check() {
    local label="$1"
    local pattern="$2"
    if grep -q "$pattern" "$LOG_FILE" 2>/dev/null; then
        echo "  [PASS] $label"
        PASS=$((PASS + 1))
    else
        echo "  [FAIL] $label (pattern: $pattern)"
        FAIL=$((FAIL + 1))
    fi
}

# Mock claude
mkdir -p "$MOCK_BIN"
cat > "$MOCK_BIN/claude" <<'EOF'
#!/usr/bin/env bash
echo "[mock-claude] called with: $*"
EOF
chmod +x "$MOCK_BIN/claude"

# 初始化測試 repo
mkdir -p "$TEST_REPO"
git -C "$TEST_REPO" init -q

echo ""
echo "=== 情境 1：graphify-out/graph.json 不存在（未初始化）==="
> "$LOG_FILE"
(cd "$TEST_REPO" && bash "$HOOK")
log_check "log 顯示 SKIP (not initialized)" "SKIP (not initialized)"

echo ""
echo "=== 情境 2：lock 檔已存在（防重複觸發）==="
mkdir -p "$GRAPH_DIR/graphify-out"
echo '{}' > "$GRAPH_DIR/graphify-out/graph.json"
touch "/tmp/graphify-test-graphify-hook-tmp.lock"
> "$LOG_FILE"
(cd "$TEST_REPO" && bash "$HOOK")
log_check "log 顯示 SKIP (lock exists)" "SKIP (lock exists)"
rm -f "/tmp/graphify-test-graphify-hook-tmp.lock"

echo ""
echo "=== 情境 3：正常觸發（背景執行 mock claude）==="
> "$LOG_FILE"
(cd "$TEST_REPO" && PATH="$MOCK_BIN:$PATH" bash "$HOOK")
sleep 1  # 等背景 process 寫 log
log_check "log 顯示 START" "START:.*$TEST_REPO"
log_check "log 顯示 DONE"  "DONE:.*$TEST_REPO"

echo ""
echo "=== 結果：PASS=$PASS, FAIL=$FAIL ==="
[[ $FAIL -eq 0 ]] && exit 0 || exit 1
