# Automation scripts (Linux, optional)

These scripts produced the real DOSBox screenshots in `docs/screenshots/`.
They are **not needed to build or play the game**. They need `dosbox`,
`xvfb`, `xdotool` and `imagemagick` (`apt-get install dosbox xvfb xdotool imagemagick`).

| Script | What it does |
|---|---|
| `rt.sh` | helpers: start Xvfb + DOSBox, send real key events (`xdotool`), crop a window screenshot |
| `t_shots.sh` | runs `SHOTS.COM` and captures its 27 scenes (`docs/screenshots/scenes`) |
| `t_e2e1.sh` | real keyboard session: title, run, Super (F3), pause, clock death, restart, exit to DOS, typing at the DOS prompt |
| `t_e2e2.sh` | real keyboard session: lose all three lives with the real clock, Game Over, new game |
| `t_e2e3.sh` | real keyboard session: climb the stairs, touch the pole, win |

Paths inside the scripts point to `/tmp/rt` and `/home/claude/proj` (where they were
run); edit them for your machine. On Windows just run `MARIO` in DOSBox.
