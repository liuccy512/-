#!/usr/bin/env bash
# 刘超超简历 — GitHub Pages 一键部署脚本
# 用法：
#   1) 把 /workspace/resume.html 和 /workspace/avatar.jpg 放到一个新仓库
#   2) 改下面的 REPO 变量为你的 GitHub 仓库地址
#   3) bash deploy-gh-pages.sh
#
# 部署完成后：
#   - 打开 GitHub 仓库 Settings → Pages
#   - Source 选 "Deploy from a branch"，Branch 选 gh-pages / / (root)
#   - 拿到公开访问 URL，形如 https://liuccy512.github.io/<repo>/

set -euo pipefail

# ===== 改这里 =====
REPO="liuccy512/your-resume-repo"          # ← 改成你实际要创建的仓库，如 liuccy512/resume
SITE_SRC="/workspace/gh-pages-site"         # 要发布的文件目录（已包含 index.html + avatar.jpg）
# ==================

BRANCH="gh-pages"
UPSTREAM="https://github.com/${REPO}.git"

echo "========================================="
echo "  GitHub Pages 部署脚本"
echo "  仓库: ${REPO}"
echo "  分支: ${BRANCH}"
echo "  源目录: ${SITE_SRC}"
echo "========================================="

# 1. 检查源文件
if [ ! -f "${SITE_SRC}/index.html" ] || [ ! -f "${SITE_SRC}/avatar.jpg" ]; then
  echo "❌ 源文件缺失，请先准备 ${SITE_SRC}/ 下的 index.html 和 avatar.jpg"
  exit 1
fi

echo "✅ 源文件就绪"
ls -lh "${SITE_SRC}/"

# 2. 检查 / 创建 gh-pages 临时目录
WORK="$(mktemp -d)"
echo "📂 工作目录: ${WORK}"

# 3. 初始化独立 gh-pages 分支仓库（无历史，干净推送）
cd "${WORK}"
git init -q
git checkout -q --orphan "${BRANCH}"
cp -r "${SITE_SRC}/." .
# 可选 CNAME（如果你要自定义域名）
# echo "your-custom-domain.com" > CNAME
git add -A
git -c user.name="刘超超" -c user.email="735380055@qq.com" \
    commit -q -m "deploy: resume $(date +%Y-%m-%d_%H-%M-%S)"

echo "📦 本地提交完成，准备推送到 ${UPSTREAM}"

# 4. 推送 — 强推 gh-pages 分支（每次全量覆盖，适合纯静态站点）
if git remote get-url origin >/dev/null 2>&1; then
  git remote set-url origin "${UPSTREAM}"
else
  git remote add origin "${UPSTREAM}"
fi

if git push -f origin "${BRANCH}"; then
  echo ""
  echo "🎉 推送成功！"
  echo ""
  echo "👉 接下来去 GitHub 仓库 Settings → Pages 开启部署："
  echo "   https://github.com/${REPO}/settings/pages"
  echo ""
  echo "   Source: Deploy from a branch"
  echo "   Branch: ${BRANCH} / / (root)"
  echo ""
  echo "   几秒后访问：https://${REPO%%/*}.github.io/${REPO##*/}/"
else
  echo ""
  echo "❌ 推送失败。常见原因："
  echo "   1. 仓库 ${REPO} 还没创建 — 去 https://github.com/new 新建一个空仓库再跑"
  echo "   2. 没有 git 凭据 — 先 gh auth login 或 git config credential.helper store"
  echo "   3. 网络问题 — 检查代理/VPN"
  exit 1
fi

# 清理
rm -rf "${WORK}"
