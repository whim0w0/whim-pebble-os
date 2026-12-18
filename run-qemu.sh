#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
fail() { echo "错误：$*" >&2; exit 1; }
if [[ ${1:-} == --help ]]; then
  echo '用法：./run-qemu.sh [--keep-flash-image] [--sunlight] [--decoration none]'
  echo '在本机桌面终端运行。默认重建模拟器数据；保留数据请加 --keep-flash-image。'
  exit 0
fi
# 仅启动已经配置好的模拟器目标
[[ -s PebbleOS/build/pebbleos.elf ]] || fail '请先执行 ./build-podman.sh'
grep -Eq '^BOARD:[^=]+=qemu_pebble/(m33|m4)$' PebbleOS/build/CMakeCache.txt || fail '当前构建不是 QEMU 目标'
[[ ${DISPLAY:-} =~ ^:([0-9]+)(\.[0-9]+)?$ ]] || fail '请在本机 X11 或 XWayland 桌面终端运行'
sock=/tmp/.X11-unix/X${BASH_REMATCH[1]}
[[ -S $sock ]] || fail "找不到显示套接字 $sock"
for cmd in xauth podman; do command -v "$cmd" >/dev/null || fail "未安装 $cmd"; done
# 只传递当前显示器的临时授权副本，不修改宿主机访问控制
cookie=$(mktemp)
trap 'rm -f -- "$cookie"' EXIT
xauth nlist "$DISPLAY" | sed 's/^..../ffff/' | xauth -f "$cookie" nmerge -
[[ -s $cookie ]] || fail '无法获取当前桌面的 X11 授权，请检查 XAUTHORITY'
echo '方向键操作手表，左返回、右确认；关闭窗口或在监视器输入 quit 退出。'
podman run --rm -it --name pebbleos-qemu --http-proxy=false \
  --security-opt label=disable \
  -e DISPLAY -e XAUTHORITY=/tmp/pebble.xauth \
  -e SDL_VIDEODRIVER=x11 -e SDL_AUDIODRIVER=dummy \
  -e CMAKE_BUILD_PARALLEL_LEVEL=2 \
  -v "$sock:$sock:ro" -v "$cookie:/tmp/pebble.xauth:ro" \
  -v "$PWD/PebbleOS:/workspace" -w /workspace \
  -v whim-pebble-venv-v22:/opt/venv \
  ghcr.io/coredevices/pebbleos-docker:v22 pbl run "$@"
