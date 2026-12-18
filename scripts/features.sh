# 根据实际启用的补丁选择需要排除的配置和符号。
removed_keys=()
removed_symbols=()
while read -r patch; do
  case "$patch" in
    0001-no-music-ams.patch)
      removed_keys+=(SERVICE_MUSIC BT_AMS_CLIENT)
      removed_symbols+=(music_init ams_create music_endpoint_handle_mobile_app_event music_app_get_info launcher_app_glance_music_create);;
    0002-no-weather.patch)
      removed_keys+=(SERVICE_WEATHER)
      removed_symbols+=(weather_app_get_info weather_service_init weather_db_init launcher_app_glance_weather_create);;
    0003-no-timeline-peek.patch)
      removed_symbols+=(timeline_get_app_info timeline_past_get_app_info timeline_full_get_app_info timeline_animate_back_from_card timeline_peek_init timeline_peek_get_event_service timeline_peek_chan);;
    0004-no-sleep.patch) removed_symbols+=(pbl_vanhees_analyze_samples health_sleep_summary_card_create);;
    0005-tictoc-only.patch) removed_symbols+=(kickstart_get_app_info);;
  esac
done < patches/series
