#!/bin/bash
. /tmp/rt/rt.sh
mkdir -p /tmp/rt/e2e; rm -f /tmp/rt/e2e/w_*.png
shot2() { import -window root $RT/_full.png; python3 - "$1" <<'PY'
import sys
from PIL import Image
Image.open('/tmp/rt/_full.png').convert('RGB').crop((80,100,720,500)).save('/tmp/rt/e2e/%s.png'%sys.argv[1])
PY
}
start_game
tap Return; sleep 0.4
tap F4; sleep 0.3
xdotool keydown Right; xdotool keydown Shift_L
for i in $(seq 1 30); do
  hold space 0.35; sleep 0.45
  shot2 w_$(printf %02d $i)
done
xdotool keyup Shift_L; xdotool keyup Right
sleep 1; shot2 w_99_end
stop_all
