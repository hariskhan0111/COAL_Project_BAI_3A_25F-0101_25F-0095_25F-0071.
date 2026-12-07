#!/bin/bash
. /tmp/rt/rt.sh
mkdir -p /tmp/rt/e2e
shot2() { import -window root $RT/_full.png; python3 - "$1" <<'PY'
import sys
from PIL import Image
Image.open('/tmp/rt/_full.png').convert('RGB').crop((80,100,720,500)).save('/tmp/rt/e2e/%s.png'%sys.argv[1])
PY
}
start_game
shot2 e1_title
tap Return; sleep 0.5
xdotool keydown Right; xdotool keydown Shift_L
sleep 1.0; tap space; sleep 0.8
shot2 e2_running_jump_keys_held
xdotool keyup Shift_L; xdotool keyup Right
sleep 1.2
tap F3; sleep 0.4; shot2 e3_super_after_F3
tap p; sleep 0.6; shot2 e4_paused
sleep 2; tap p; sleep 0.4
tap F2; sleep 0.2
tap F1; sleep 3.0; shot2 e5_clock_counting_down
sleep 4.2; shot2 e6_dying_or_lifelost
sleep 1.0; shot2 e7_life_lost_screen
sleep 3.0; shot2 e8_restarted_small_time300
tap Escape; sleep 0.5; shot2 e9_back_to_title
tap Down; sleep 0.3; tap Return; sleep 1.5
shot2 e10_exited_to_dos
xdotool type --delay 80 "echo keyboard works"; tap Return; sleep 0.8
shot2 e11_dos_keyboard_after_exit
stop_all
