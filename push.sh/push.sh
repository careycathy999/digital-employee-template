#!/usr/bin/env bash
# 把本地已提交的入职改动推上 GitHub 并开 PR。
# 本机 git 走代理时报 CONNECT 502，所以默认用 API 方式；没有 token 就用 git 方式。
#
# 用法一（有 token，推荐）：
#   GITHUB_TOKEN=ghp_xxx bash push.sh
# 用法二（本地 git 能连上 github 时）：
#   bash push.sh --git

set -e
REPO="careycathy999/digital-employee-template"
BRANCH="onboard/media-dev"
cd "$(dirname "$0")"

if [ "$1" = "--git" ]; then
  git checkout -b "$BRANCH" 2>/dev/null || git checkout "$BRANCH"
  git push -u origin "$BRANCH"
  echo "已推送分支 $BRANCH，去 GitHub 页面点 Compare & pull request"
  exit 0
fi

: "${GITHUB_TOKEN:?请先设置 GITHUB_TOKEN 环境变量，或在 GitHub 上手动开 PR}"

# 1. 取 main 的 HEAD sha 作为父提交
BASE_SHA=$(curl -s -H "Authorization: Bearer $GITHUB_TOKEN" \
  "https://api.github.com/repos/$REPO/git/ref/heads/main" | python -c "import sys,json;print(json.load(sys.stdin)['object']['sha'])")
echo "base: $BASE_SHA"

# 2. 逐个文件建 blob，再建 tree
python - "$BASE_SHA" <<'PY' > /tmp/tree.json
import base64, json, os, sys, urllib.request
base = sys.argv[1]
token = os.environ["GITHUB_TOKEN"]
api = "https://api.github.com"
repo = "careycathy999/digital-employee-template"

def call(method, path, payload):
    req = urllib.request.Request(api + path, method=method,
        data=json.dumps(payload).encode(),
        headers={"Authorization": f"Bearer {token}", "Accept": "application/vnd.github+json",
                 "Content-Type": "application/json"})
    return json.load(urllib.request.urlopen(req))

entries = []
for root, _, files in os.walk("."):
    if ".git" in root.split(os.sep):
        continue
    for f in files:
        p = os.path.join(root, f).replace("\\", "/")[2:]
        if p.startswith(".github/"):
            continue
        data = open(p, "rb").read()
        blob = call("POST", f"/repos/{repo}/git/blobs",
                    {"content": base64.b64encode(data).decode(), "encoding": "base64"})
        entries.append({"path": p, "mode": "100644", "type": "blob", "sha": blob["sha"]})
tree = call("POST", f"/repos/{repo}/git/trees", {"base_tree": base, "tree": entries})
print(json.dumps({"tree": tree["sha"]}))
PY

TREE_SHA=$(python -c "import json;print(json.load(open('/tmp/tree.json'))['tree'])")
echo "tree: $TREE_SHA"

# 3. 建 commit
COMMIT_SHA=$(curl -s -X POST -H "Authorization: Bearer $GITHUB_TOKEN" \
  -H "Accept: application/vnd.github+json" \
  "https://api.github.com/repos/$REPO/git/commits" \
  -d "{\"message\":\"入职：新增「自媒体开发」岗位\",\"tree\":\"$TREE_SHA\",\"parents\":[\"$BASE_SHA\"]}" \
  | python -c "import sys,json;print(json.load(sys.stdin)['sha'])")
echo "commit: $COMMIT_SHA"

# 4. 建分支
curl -s -X POST -H "Authorization: Bearer $GITHUB_TOKEN" \
  -H "Accept: application/vnd.github+json" \
  "https://api.github.com/repos/$REPO/git/refs" \
  -d "{\"ref\":\"refs/heads/$BRANCH\",\"sha\":\"$COMMIT_SHA\"}" > /dev/null

# 5. 开 PR
BODY=$(python -c "import json;print(json.dumps(open('.github/PULL_REQUEST_BODY.md',encoding='utf-8').read()))")
curl -s -X POST -H "Authorization: Bearer $GITHUB_TOKEN" \
  -H "Accept: application/vnd.github+json" \
  "https://api.github.com/repos/$REPO/pulls" \
  -d "{\"title\":\"入职：新增「自媒体开发」岗位\",\"head\":\"$BRANCH\",\"base\":\"main\",\"body\":$BODY}" \
  | python -c "import sys,json;d=json.load(sys.stdin);print('PR:', d.get('html_url') or d)"
