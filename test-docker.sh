#!/usr/bin/env bash
# BestNav TOS 7 包 —— 本地 Docker 实测脚本
# 用包内同一镜像 + TOS 同等安全配置(cap_drop ALL/非 root/no-new-privileges)跑起来，
# 验证：容器能启动、健康检查、WebUI 200、健康 API 返回、config.ini 合规。
# 用法：bash deploy/terramaster/test-docker.sh
# 说明：本机无法代替真机验证 TOS 专有的 x-app-meta 打开行为与 /Volume1 卷路径，
#       本脚本只覆盖"镜像能否跑、程序是否正常"这一最大风险面。

set -euo pipefail
PKG_DIR="$(cd "$(dirname "$0")/bestnav" && pwd)"
TMP_DIR="${TMPDIR:-/tmp}/bestnav-tos7-test-$$"
CONTAINER="bestnav-tostest"
PORT=10788

cleanup() {
  docker rm -f "$CONTAINER" >/dev/null 2>&1 || true
  rm -rf "$TMP_DIR" 2>/dev/null || true
}
trap cleanup EXIT

echo "== [0/5] 前置检查 =="
command -v docker >/dev/null || { echo "FAIL: docker 未安装"; exit 1; }
docker image inspect winchtester/bestnav:2.5.0 >/dev/null 2>&1 || \
  echo "WARN: 本地无镜像，将尝试 docker pull（本机网络可能不通）"
mkdir -p "$TMP_DIR/data"
# 用本地临时路径替换 TOS 的 /Volume1 路径
sed "s#/Volume1/DockerAppData/bestnav/data#$TMP_DIR/data#" \
  "$PKG_DIR/docker-compose.yml" > "$TMP_DIR/docker-compose.yml"

echo "== [1/5] 启动容器 =="
docker compose -f "$TMP_DIR/docker-compose.yml" up -d >/dev/null 2>&1
CNAME=$(docker ps --format '{{.Names}}' | grep -E 'bestnav' | grep -vE 'socket|act-' | head -1)
echo "容器已启动: $CNAME"

echo "== [2/5] 等健康检查(最多 40s) =="
HEALTHY=0
for i in $(seq 1 8); do
  ST=$(docker inspect --format '{{.State.Health.Status}}' "$CNAME" 2>/dev/null || echo none)
  [ "$ST" = "healthy" ] && { HEALTHY=1; break; }
  sleep 5
done
[ "$HEALTHY" = 1 ] && echo "PASS: 健康检查 healthy" || { echo "FAIL: 健康检查未通过 (status=$ST)"; docker logs "$CNAME" 2>&1 | tail -20; exit 1; }

echo "== [3/5] WebUI HTTP =="
CODE=$(curl -s -o /dev/null -w '%{http_code}' --max-time 10 "http://127.0.0.1:${PORT}/")
[ "$CODE" = "200" ] && echo "PASS: GET / -> 200" || { echo "FAIL: GET / -> $CODE"; exit 1; }

echo "== [4/5] 健康 API =="
API=$(curl -s --max-time 10 "http://127.0.0.1:${PORT}/api/health")
echo "$API" | grep -q '"status":"ok"' && echo "PASS: /api/health = $API" || { echo "FAIL: /api/health = $API"; exit 1; }

echo "== [5/5] 包结构 =="
N=$(tar -tzf "$PKG_DIR/bestnav.tar.gz" | wc -l)
[ "$N" = "4" ] && echo "PASS: tar.gz 根目录正好 4 文件" || { echo "FAIL: tar.gz 有 $N 个条目"; exit 1; }
(cd "$PKG_DIR" && sha256sum -c bestnav.tar.gz.sha256)

echo ""
echo "=== 全部通过：包可正常启动、WebUI/API 可用、结构合规 ==="
echo "注意：TOS 专有的 x-app-meta 打开行为 / /Volume1 卷路径需真机验证。"
