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
tap Return; sleep 0.5
for i in 1 2; do tap F1; sleep 9.3; done
shot2 g1_two_lives_used_lives_1
tap F1; sleep 7.4; shot2 g2_game_over_real_clock
tap Return; sleep 0.5; shot2 g3_title_after_game_over
tap Return; sleep 0.8; shot2 g4_new_game_score0_lives3
stop_all
