# graphify-githook

在 `git pull` 成功後，自動於背景執行 `/graphify <repo> --update`，將知識圖譜輸出更新到 graph-hub。

## 前提條件

- 執行環境：WSL2（Linux）
- `claude` CLI 已安裝並可在 PATH 中執行
- repo 路徑必須在 `/mnt/d/lab/` 下
- graph-hub 已有對應的初始化輸出（`graphify-out/graph.json` 存在）

## 路徑規則

```
repo：   /mnt/d/lab/<rel-path>
輸出：   /mnt/d/graph-hub/<rel-path>/graphify-out/
```

範例：
- repo：`/mnt/d/lab/gitlab-work/myapp`
- 輸出：`/mnt/d/graph-hub/gitlab-work/myapp/graphify-out/`

## 安裝

```bash
./install.sh <repo-path>
```

範例：

```bash
./install.sh /mnt/d/lab/gitlab-work/myapp
```

## 解除安裝

```bash
rm <repo-path>/.git/hooks/post-merge
```

## Log 查看

```bash
tail -f /tmp/graphify-hook.log
```

Log 格式：

```
[2026-04-17T10:00:00] START: /mnt/d/lab/... -> /mnt/d/graph-hub/...
[2026-04-17T10:01:23] DONE: /mnt/d/lab/...
[2026-04-17T10:00:00] SKIP (not initialized): ...
[2026-04-17T10:00:00] SKIP (lock exists): ...
```
