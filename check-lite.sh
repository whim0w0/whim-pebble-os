#!/usr/bin/env bash
# 检查实际链接的固件，不依赖可能残留的旧目标文件。
set -euo pipefail
cd "$(dirname "$0")/PebbleOS/build"
failed=0
for key in SERVICE_MUSIC SERVICE_WEATHER BT_AMS_CLIENT; do
  if grep -qx "CONFIG_${key}=y" .config; then echo "仍启用：$key"; failed=1; fi
done
for key in SHELL_NORMAL SERVICE_NOTIFICATIONS SERVICE_TIMELINE BT_ANCS_CLIENT; do
  if ! grep -qx "CONFIG_${key}=y" .config; then echo "缺少预期配置：$key"; failed=1; fi
done
symbols=$(nm -g --defined-only pebbleos.elf | awk '{print $NF}')
for sym in kickstart_get_app_info weather_app_get_info weather_service_init weather_db_init launcher_app_glance_weather_create music_init ams_create music_endpoint_handle_mobile_app_event music_app_get_info launcher_app_glance_music_create timeline_get_app_info timeline_past_get_app_info timeline_full_get_app_info timeline_animate_back_from_card timeline_peek_init timeline_peek_get_event_service timeline_peek_chan; do
  if grep -Fxq "$sym" <<< "$symbols"; then echo "固件仍包含：$sym"; failed=1; fi
done
for sym in tictoc_get_app_info low_power_face_get_app_info alarm_init notification_window_service_init timeline_event_init; do
  if ! grep -Fxq "$sym" <<< "$symbols"; then echo "缺少预期符号：$sym"; failed=1; fi
done
bytes=$(stat -c %s pebbleos.bin)
echo "固件 $bytes 字节，相对上一版减少 $((1864124 - bytes)) 字节"
if ((failed)); then echo '检查未通过，请确认已重新编译。'; exit 1; fi
echo '精简配置和固件符号检查通过。'
