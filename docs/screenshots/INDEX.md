# Screenshot index

All pictures are **640 x 400 captures of the real DOSBox 0.74-3 window**
(taken with `import -window root` on a virtual display), not mock-ups.

Two sets, produced differently (be honest about this in the report/viva):

* `scenes/` (S01-S27): made by `tests/shots.asm`. It runs the **real game code**
  (`GameTick` / `GameRender`, the same two procedures the main loop calls) with
  **scripted key presses** into a chosen situation, shows it on the real VGA
  screen, and waits. A script then captures the DOSBox window.
* `real_keyboard/` (K01-K19): `MARIO.COM` itself, with the **real INT 09h and
  INT 08h handlers**, driven by genuine key events (`xdotool`). Debug keys F1-F4
  were used only to reach situations quickly (time=5, coins=99, Super, jump to the stairs).

`part2_bot_frames_from_earlier_work/` are the frame captures that came with the Part 2 project.

## Section 7.6 checklist -> files

| Required screenshot | File(s) |
|---|---|
| Title screen | scenes/S01, S02; real_keyboard/K01 |
| Gameplay with full HUD | scenes/S03 |
| Scrolling, two camera positions | scenes/S04, S05 |
| Small and Super Mario (1 and 2 hearts) | scenes/S03 (Small), S06 (Super), real_keyboard/K03 |
| Coin collected, ? block hit, mushroom released | scenes/S07, S08, S09, S10 |
| Super breaking a brick; Small bumping a brick | scenes/S12, S11 |
| Goomba stomp with points; Koopa shell; shell kill | scenes/S13, S14, S15, S16, S17 |
| Mario hurt (Super -> Small, blinking) | scenes/S18 |
| Dying by enemy, by pit, Life-lost screen | scenes/S19, S20, S21; real_keyboard/K06 |
| Flag pole at a high and a low position | scenes/S22, S23; real_keyboard/K15-K18 |
| Level Complete with time bonus | scenes/S24; real_keyboard/K19 |
| Pause screen and Game Over screen | scenes/S25, S26; real_keyboard/K04, K12 |
| Clean exit to DOS with the keyboard working | real_keyboard/K09, K10 |
