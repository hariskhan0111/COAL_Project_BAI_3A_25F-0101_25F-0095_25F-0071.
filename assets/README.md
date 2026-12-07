# Assets

There are no separate image or sound files. As required by the project manual,
**all artwork is original and is stored as data in the source code**:

| What | Where |
|---|---|
| 16x16 tiles, sprites (Small/Super Mario stand/run/jump, Goomba, flat Goomba, Koopa, shell, mushroom, coin, flag, pole, clouds) | `src/gfx.inc` (palette-index bytes, 0 = transparent) |
| 8x8 text font (ASCII 32-95, capitals, digits, some punctuation) | `src/gfx.inc` (`font_8x8`) |
| Level map (60 x 12 tiles) and enemy start table | `src/level.inc` |
| Title-screen team line | `src/team.inc` (edit this) |

Colours are indexes into the default VGA palette (constants `COL_*` in `src/const.inc`).
