#!/bin/bash
# helpers for driving DOSBox under Xvfb with real key events.
# Everything (Xvfb, DOSBox, keys, screenshots) lives inside ONE script run.
export DISPLAY=:99
RT=/tmp/rt
start_game() {   # start_game [exe]  -> fresh Xvfb + DOSBox running the program
  local exe=${1:-MARIO}
  pkill dosbox 2>/dev/null; pkill Xvfb 2>/dev/null; sleep 0.5
  Xvfb :99 -screen 0 800x600x24 >/dev/null 2>&1 &
  sleep 1.5
  sed "s/^MARIO\$/$exe/" $RT/dosbox.conf > $RT/_run.conf
  SDL_AUDIODRIVER=dummy dosbox -conf $RT/_run.conf -noconsole >$RT/dosbox.log 2>&1 &
  sleep 3.5
}
stop_all() { pkill dosbox 2>/dev/null; pkill Xvfb 2>/dev/null; }
shot() {  # shot name  -> crops the DOSBox 640x400 client area
  import -window root $RT/_full.png
  python3 - "$1" <<'PY'
import sys
from PIL import Image
im=Image.open('/tmp/rt/_full.png').convert('RGB')
im.crop((80,100,720,500)).save('/tmp/rt/shots/%s.png'%sys.argv[1])
PY
}
tap()  { xdotool key --delay 80 "$@"; }
hold() { local k=$1 s=$2; xdotool keydown $k; sleep $s; xdotool keyup $k; }
