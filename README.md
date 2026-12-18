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

## 选择精简项

默认全部启用。首次构建前编辑 `patches/series`，在对应行开头加 `#` 即可保留该功能。例如保留天气：`#0002-no-weather.patch`。保持原有顺序。

| 补丁 | 启用后效果 |
|---|---|
| `0001-no-music-ams.patch` | 移除音乐控制、音乐服务和 AMS，保留 ANCS |
| `0002-no-weather.patch` | 关闭天气服务 |
| `0003-no-timeline-peek.patch` | 移除时间线入口、设置和 Peek，保留共享后台 |
| `0004-no-sleep.patch` | 关闭睡眠检测，智能闹钟按普通闹钟处理 |
| `0005-tictoc-only.patch` | 移除 Kickstart，保留 TicToc、低电量表盘及第三方表盘支持 |

从旧版三补丁布局升级或更改组合时，先备份并移走仓库内已有的 `PebbleOS/`，再重新构建。脚本不会自动覆盖有冲突的源码。补丁可重放不代表每种组合都经过编译测试。

## 上游更新

`./scripts/setup.sh check` 在临时索引验证固定版本；`./scripts/setup.sh latest` 在临时目录验证上游默认分支。GitHub Actions 在推送和 PR 时检查固定版本，每周和手动触发时还检查最新版。检查不代表编译或真机测试通过。更新时在独立副本调整基准和补丁，重新构建、测试后再合并。
