#!/bin/bash
. /tmp/rt/rt.sh
names=(01_title 02_title_exit_highlighted 03_gameplay_hud 04_scroll_camera_a 05_scroll_camera_b 06_super_mario_two_hearts 07_map_coin_collected 08_coin_block_released 09_mushroom_released 10_mushroom_collected_super 11_small_mario_brick_bump 12_super_mario_brick_break 13_goomba_stomp_100 14_stomp_chain_300 15_koopa_shell 16_shell_kicked_sliding 17_shell_kills_goomba 18_super_hurt_small_blinking 19_death_by_enemy_hop 20_death_by_pit 21_life_lost_screen 22_flag_high_5000 23_flag_low_100 24_level_complete_time_bonus 25_pause_screen 26_game_over_screen 27_hurry_time_below_100)
mkdir -p /tmp/rt/final
pkill dosbox; pkill Xvfb; sleep 0.5
Xvfb :99 -screen 0 800x600x24 >/dev/null 2>&1 &
sleep 1.5
SDL_AUDIODRIVER=dummy dosbox -conf /tmp/rt/shots.conf -noconsole >/tmp/rt/dosbox_s.log 2>&1 &
sleep 4
for n in "${names[@]}"; do
  sleep 0.7
  import -window root /tmp/rt/_full.png
  python3 - "$n" <<'PY'
import sys
from PIL import Image
Image.open('/tmp/rt/_full.png').convert('RGB').crop((80,100,720,500)).save('/tmp/rt/final/%s.png'%sys.argv[1])
PY
  xdotool key space
done
sleep 1; pkill dosbox; pkill Xvfb
ls /tmp/rt/final | wc -l
