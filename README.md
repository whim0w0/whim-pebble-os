# whim-pebble-os

基于 [PebbleOS](https://github.com/coredevices/PebbleOS) 的精简补丁仓库。上游版本固定在 `config/upstream.env`。源码、子模块和构建产物不入库。上游代码及补丁涉及的原有内容遵循上游许可。

## 构建

使用 Linux、Git、Bash、Podman、Python 3 和 binutils。首次运行会在本仓库内下载独立的 `PebbleOS/` 及其子模块，请预留数 GB 空间。按需自行设置 `https_proxy`。

```bash
./scripts/setup.sh       # 下载、校验并应用补丁；构建脚本也会自动执行
./build-podman.sh        # QEMU
./check-lite.sh          # 检查基础裁剪配置和符号
./run-qemu.sh            # 需要 X11 或 XWayland 和 xauth
./build-time2.sh         # 独立构建 obelix@pvt 普通固件，不刷机
```

`patches/series` 按顺序应用基础精简（音乐、AMS、天气、时间线入口及 Peek）、睡眠裁剪（智能闹钟按普通闹钟处理）和表盘裁剪（仅保留 TicToc 作为内置普通表盘，保留低电量表盘及第三方表盘支持）。如需保留睡眠，在首次构建前注释第二行。已有源码不一致时脚本会停止，不自动重置。切换版本或补丁组合时先备份并移走旧源码目录。

## 上游更新

`./scripts/setup.sh check` 在临时索引验证固定版本；`./scripts/setup.sh latest` 在临时目录验证上游默认分支。GitHub Actions 在推送和 PR 时检查固定版本，每周和手动触发时还检查最新版。检查不代表编译或真机测试通过。更新时在独立副本调整基准和补丁，重新构建、测试后再合并。
