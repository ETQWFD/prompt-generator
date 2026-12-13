#!/usr/bin/env bash
# 提示语生成器 · GitHub 仓库初始化与上传脚本
#
# 用法：
#   chmod +x scripts/setup_github.sh
#   GITHUB_OWNER=ETQWFD REPO_NAME=prompt-generator ./scripts/setup_github.sh
#
# 依赖：git、GitHub CLI（gh）并已登录（gh auth login）

set -euo pipefail

OWNER="${GITHUB_OWNER:-ETQWFD}"
REPO="${REPO_NAME:-prompt-generator}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "==> 仓库：$OWNER/$REPO"
echo "==> 目录：$ROOT"

if ! command -v git >/dev/null 2>&1; then
  echo "错误：未安装 git" >&2
  exit 1
fi

if ! command -v gh >/dev/null 2>&1; then
  echo "提示：未安装 GitHub CLI，可手动执行下方命令。"
fi

# 1. 初始化本地仓库
git init -b main

# 本地提交身份（仅在缺失时设置，不影响全局配置）
if ! git config user.name >/dev/null 2>&1; then
  git config user.name "Prompt Generator"
fi
if ! git config user.email >/dev/null 2>&1; then
  git config user.email "et2416444244@outlook.com"
fi

# 2. 提交全部代码
git add .
if ! git diff --cached --quiet; then
  git commit -m "feat: 提示语生成器 v1.0.0（SwiftUI + MVVM）"
else
  echo "==> 没有新的变更需要提交"
fi

# 3. 创建仓库并推送（已存在则直接推送）
if command -v gh >/dev/null 2>&1; then
  if gh repo view "$OWNER/$REPO" >/dev/null 2>&1; then
    echo "==> 仓库已存在，更新 remote 并推送"
    git remote remove origin 2>/dev/null || true
    git remote add origin "https://github.com/$OWNER/$REPO.git"
    git push -u origin main
  else
    echo "==> 创建公开仓库并推送"
    gh repo create "$OWNER/$REPO" \
      --public \
      --description "提示语生成器 · 原生 SwiftUI 的 AI 提示词创作、优化与翻译工具（iOS / macOS）" \
      --source=. \
      --remote=origin \
      --push
  fi
else
  cat <<'EOF'

请手动完成以下步骤：

  # 在 GitHub 网页创建仓库 prompt-generator（不要勾选初始化 README）
  git remote add origin https://github.com/ETQWFD/prompt-generator.git
  git branch -M main
  git push -u origin main

EOF
fi

echo "==> 完成：https://github.com/$OWNER/$REPO"

cat <<'EOF'

后续发布新版本：

  git tag v1.1.0
  git push origin v1.1.0
  gh release create v1.1.0 ./build/PromptGenerator.ipa \
    --title "v1.1.0" --notes-file CHANGELOG.md

EOF
