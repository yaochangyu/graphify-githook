# Git Graphify Hook 實作計畫

## 目標
在 `git pull` 成功後，自動於背景執行 `/graphify <repo路徑> --update`，
依照路徑對映規則將 graphify-out 放到 graph-hub 對應位置。

## 路徑對映規則
```
專案根目錄：  /mnt/d/lab/<rel-path>
graphify-out：/mnt/d/graph-hub/<rel-path>/graphify-out/
```

範例：
- 專案：`/mnt/d/lab/gitlab-work/recruitweb_api_new/recruitwebapi`
- 輸出：`/mnt/d/graph-hub/gitlab-work/recruitweb_api_new/recruitwebapi/graphify-out`

## 技術說明
- `git pull` = fetch + merge，`post-merge` hook 在 merge 完成後觸發
- 路徑轉換：去掉 `/mnt/d/lab/` 前綴，接在 `/mnt/d/graph-hub/` 後
- 存在判斷：`/mnt/d/graph-hub/<rel-path>/graphify-out/graph.json` 是否存在
- 執行方式：`cd /mnt/d/graph-hub/<rel-path> && claude -p "/graphify <repo-root> --update"`
- 非同步背景執行，log 寫到 `/tmp/graphify-hook.log`
- 安裝方式：逐 repo（複製到 `.git/hooks/post-merge`）

---

## 步驟

- [x] **步驟 1：建立 `post-merge` hook 腳本**
  - 在 `/mnt/d/lab/githook/` 建立 `post-merge` 腳本
  - 邏輯：
    1. 取得 repo 根目錄（`git rev-parse --show-toplevel`）
    2. 路徑轉換：去除 `/mnt/d/lab/` 前綴，組出 `GRAPH_DIR`
    3. 若 `GRAPH_DIR/graphify-out/graph.json` 不存在則 skip（未初始化）
    4. 加上 lock 檔（`/tmp/graphify-<repo-name>.lock`）防止重複觸發
    5. `mkdir -p GRAPH_DIR`
    6. 背景執行：`cd GRAPH_DIR && claude -p "/graphify <repo-root> --update"`
    7. log 輸出到 `/tmp/graphify-hook.log`，記錄 timestamp 與 repo 路徑

- [ ] **步驟 2：建立安裝腳本 `install.sh`**
  - 用法：`./install.sh <repo-path>`
  - 動作：
    1. 確認 `<repo-path>` 是有效的 git repo
    2. 複製 `post-merge` 到 `<repo-path>/.git/hooks/post-merge`
    3. `chmod +x` 設定可執行
    4. 若已存在則提示是否覆蓋

- [ ] **步驟 3：建立說明文件 README.md**
  - 記錄：前提條件、路徑規則、安裝與解除安裝、log 查看

- [ ] **步驟 4：測試驗證**
  - 建立測試用 git repo，模擬 merge，確認 graphify 被觸發並寫入 log
