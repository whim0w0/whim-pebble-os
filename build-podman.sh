#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
./scripts/setup.sh
image=ghcr.io/coredevices/pebbleos-docker:v22
podman info >/dev/null
podman image exists "$image" || podman pull "$image"
args=(--rm -v "$PWD/PebbleOS:/workspace:Z" -w /workspace -v whim-pebble-venv-v22:/opt/venv -e CMAKE_BUILD_PARALLEL_LEVEL=2 -e CARGO_BUILD_JOBS=2)
# 安装依赖时使用宿主机代理，编译时恢复默认网络
podman run "${args[@]}" --network host -e https_proxy "$image" pip install -r requirements.txt
podman run "${args[@]}" --http-proxy=false "$image" bash -ec 'pbl configure --board qemu_pebble/m33 && pbl build'
