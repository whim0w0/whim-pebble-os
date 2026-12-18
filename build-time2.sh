#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
./scripts/setup.sh
source scripts/features.sh
image=ghcr.io/coredevices/pebbleos-docker:v22
podman info >/dev/null
podman image exists "$image" || podman pull "$image"
args=(--rm -v "$PWD/PebbleOS:/workspace:Z" -w /workspace -v whim-pebble-venv-v22:/opt/venv -e CMAKE_BUILD_PARALLEL_LEVEL=2 -e CARGO_BUILD_JOBS=2)
# 安装依赖时使用宿主机代理，编译时恢复默认网络
podman run "${args[@]}" --network host -e https_proxy "$image" pip install -r requirements.txt
# 只构建普通固件，不写手表，不修改恢复分区或模拟器目录。
out=$(mktemp -d PebbleOS/build-time2-pvt-XXXXXXXX)
d=${out##*/}
echo "输出目录：$out"
podman run "${args[@]}" --http-proxy=false "$image" bash -ec '
  pbl -b "$1" configure --board obelix@pvt
  pbl -b "$1" build
  for key in "${@:2}"; do
    if grep -qx "CONFIG_${key}=y" "$1/.config"; then echo "仍启用：$key"; exit 1; fi
  done
  pbl -b "$1" bundle
' bash "$d" "${removed_keys[@]}"
python3 - "$out" <<'PY'
from pathlib import Path
import sys,zipfile
files=list(Path(sys.argv[1]).glob('normal_*obelix*.pbz'))
if not files: sys.exit('未找到 Time 2 普通固件包')
for f in files:
 with zipfile.ZipFile(f) as z:
  if not z.namelist() or z.testzip(): sys.exit('固件压缩包校验失败')
 print(f, f.stat().st_size, '字节')
PY
sha256sum "$out"/*.pbz | tee "$out/SHA256SUMS"
