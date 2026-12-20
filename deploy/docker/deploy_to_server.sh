#!/usr/bin/env bash
# SJAI 网站一键部署到 221/222 实验服务器
# 原则：本地构建 → 只传 dist/ 静态产物（staging 上传 + 原子切换）→ 服务器不装 Node、不留源码
# 红线：不触碰 GPU/CUDA/Python 环境，不修改宿主机全局配置；只写 /srv/sjai-web 并操作 sjai-web 容器
set -euo pipefail

# ===== 自动定位路径：无论从哪个目录执行都能正确工作 =====
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
cd "${PROJECT_ROOT}"

# ===== 配置区（均可由环境变量覆盖） =====
SERVER_USER="${SERVER_USER:-your_user}"
SERVER_HOST="${SERVER_HOST:-10.x.x.222}"
SSH_PORT="${SSH_PORT:-22}"
# SSH_HOST 可用 ~/.ssh/config 中的主机别名（如 myhost），以便复用 IdentityFile；
# 默认与 SERVER_HOST 相同（直接 IP）。
SSH_HOST="${SSH_HOST:-${SERVER_HOST}}"
SSH_IDENTITY="${SSH_IDENTITY:-}"                 # 可选：显式指定私钥路径
WEB_PORT="${WEB_PORT:-8080}"                     # 非标准端口；被占时可用 WEB_PORT=8088 覆盖
SJAI_BIND_IP="${SJAI_BIND_IP:-${SERVER_HOST}}"   # 只绑内网 IP，防止公网暴露
SITE_BASE="${SITE_BASE:-/}"
COMPOSE_DIR="/srv/sjai-web"
STAGING_DIR="${COMPOSE_DIR}/dist_staging"
PREV_DIR="${COMPOSE_DIR}/dist_prev"
DIST_DIR="${COMPOSE_DIR}/dist"
SSH_OPTS=(-p "${SSH_PORT}" -o ConnectTimeout=10 -o BatchMode=yes)
if [ -n "${SSH_IDENTITY}" ]; then
  SSH_OPTS+=(-i "${SSH_IDENTITY}")
fi
SSH_TARGET="${SERVER_USER}@${SSH_HOST}"

echo "==> [0/6] 项目根目录：${PROJECT_ROOT} -> ${SSH_TARGET}:${COMPOSE_DIR} (WEB_PORT=${WEB_PORT})"

echo "==> [1/6] 本地安装依赖（如已安装可跳过）"
npm install --no-audit --no-fund

echo "==> [2/6] 本地构建静态产物（含 Pagefind 索引，SITE_BASE=${SITE_BASE}）"
# MSYS_NO_PATHCONV 防止 Windows Git Bash 把 SITE_BASE=/ 转义成 C:/Program Files/Git/
MSYS_NO_PATHCONV=1 SITE_BASE="${SITE_BASE}" npm run build

echo "==> [3/6] 校验产物（禁止源码/隐私文件混入）"
test -f dist/index.html || { echo "构建失败：dist/index.html 不存在"; exit 1; }
test -d dist/pagefind || { echo "构建失败：dist/pagefind 索引不存在"; exit 1; }
test -f dist/pagefind/pagefind.js || { echo "构建失败：dist/pagefind/pagefind.js 不存在"; exit 1; }
test "$(ls dist/images/showcase/*.webp 2>/dev/null | wc -l)" -eq 10 || { echo "构建失败：dist/images/showcase 缺少 WebP"; exit 1; }
for bad in src node_modules .git .astro package.json package-lock.json deploy; do
  test ! -e "dist/${bad}" || { echo "构建失败：dist 中发现禁止项 ${bad}"; exit 1; }
done
if grep -rIl --include='*.html' -e 'mailto:' dist >/dev/null 2>&1; then
  echo "构建失败：dist HTML 中发现 mailto:"; exit 1
fi
du -sh dist

echo "==> [4/6] 上传静态产物到远端 staging 目录（仅 dist/，不传源码）"
ssh "${SSH_OPTS[@]}" "${SSH_TARGET}" "mkdir -p '${STAGING_DIR}' && rm -rf '${STAGING_DIR:?}'/* '${STAGING_DIR:?}'/.[!.]* 2>/dev/null || true"
if command -v rsync >/dev/null 2>&1; then
  echo "  使用 rsync 同步到 staging（--port 仅用于 rsync 守护进程，与 -e ssh 冲突，故使用 -e ssh -p）"
  rsync -az --delete -e "ssh -p ${SSH_PORT}" ./dist/ "${SSH_TARGET}:${STAGING_DIR}/"
else
  echo "  未检测到 rsync（Windows Git Bash 常见），降级为 tar + ssh 管道推送"
  tar -czf - -C dist . | ssh "${SSH_OPTS[@]}" "${SSH_TARGET}" "tar -xzf - -C '${STAGING_DIR}'"
fi

echo "==> [5/6] 远端权限修正 + 原子切换 dist（保留最近 1 份 dist_prev）"
# Windows 推送的文件权限可能过紧（容器内 UID 101 只读需读权限），统一 chmod -R a+rX
# 切换顺序：删除旧 prev → 当前 dist 改名为 prev → staging 改名为 dist；随后 force-recreate 重新绑定挂载
ssh "${SSH_OPTS[@]}" "${SSH_TARGET}" "set -e; cd '${COMPOSE_DIR}'; \
  chmod -R a+rX '${STAGING_DIR}'; \
  test -f '${STAGING_DIR}/index.html'; \
  rm -rf '${PREV_DIR}'; \
  if [ -d '${DIST_DIR}' ]; then mv '${DIST_DIR}' '${PREV_DIR}'; fi; \
  mv '${STAGING_DIR}' '${DIST_DIR}'; \
  chmod -R a+rX '${DIST_DIR}'; \
  ls -ld '${DIST_DIR}' '${PREV_DIR}' 2>/dev/null || true"

echo "==> [6/6] 同步 nginx.conf / docker-compose.yml 并重建容器"
scp -P "${SSH_PORT}" "${SCRIPT_DIR}/nginx.conf" "${SCRIPT_DIR}/docker-compose.yml" "${SSH_TARGET}:${COMPOSE_DIR}/"
ssh "${SSH_OPTS[@]}" "${SSH_TARGET}" "cd '${COMPOSE_DIR}' && SJAI_BIND_IP='${SJAI_BIND_IP}' WEB_PORT='${WEB_PORT}' docker compose up -d --force-recreate"

echo "完成。访问地址：http://${SERVER_HOST}:${WEB_PORT}/"
echo "回滚命令：ssh ${SSH_TARGET} \"cd ${COMPOSE_DIR} && rm -rf dist && mv dist_prev dist && docker compose up -d --force-recreate\""
echo "下线命令：ssh ${SSH_TARGET} \"cd ${COMPOSE_DIR} && docker compose down\""
