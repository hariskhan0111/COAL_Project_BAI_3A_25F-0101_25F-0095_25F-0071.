# Super Mario Engine

A small side-scrolling platform game written in 16-bit x86 Assembly. It was built for EL2003 - Computer Organization and Assembly Language and runs as `MARIO.COM` in DOSBox.

The level is 60 tiles wide and 12 tiles high. The game uses VGA Mode 13h, its own keyboard and timer handlers, an off-screen frame buffer, and 8.8 fixed-point movement. The source code is in `src/`; test programs and the report are in `tests/` and `docs/`.

## Team

| Name | Roll number | Assigned modules |
|---|---|---|
| Haris Ahmed Khan | 25F-0101 | 1-5: program setup, video, map, sprites and frame buffer |
| Musa Shahbaz | 25F-0095 | 6-10: camera, keyboard, timer, movement and collision |
| Katif Noman Qureshi | 25F-0071 | 11-15: enemies, items, score/HUD, game states, restart and exit |

**Group:** 10  
**Section:** BAI3A  
**Lab instructor:** Muhammad Hassan Sami  
**GitHub repository:** [https://github.com/hariskhan0111/COAL_Project_BAI_3A_25F-0101_25F-0095_25F-0071..git](https://github.com/hariskhan0111/COAL_Project_BAI_3A_25F-0101_25F-0095_25F-0071..git)

The module groups are balanced across the three members. Integration and testing were shared across the team.

## Requirements and tools

- 16-bit x86 real mode, assembled with NASM as a `.COM` program.
- VGA Mode 13h (320 x 200, 256 colours).
- DOSBox 0.74-3 or later.
- No graphics library, game engine or high-level language is used by the game.

## Build

From the project folder, run:

```bat
build.bat
```

Or assemble directly:

```bat
nasm -f bin -I src/ src/mario.asm -o MARIO.COM
```

The build script creates `MARIO.COM` in the project folder.

## Run in DOSBox

Mount the project folder as drive C, switch to it and start the game:

```text
mount c C:\path\to\project
c:
MARIO
```

## Controls

| Key | Action |
|---|---|
| Left / Right arrows | Move left or right |
| Left Shift / Right Shift | Run |
| Space | Jump; holding it gives a higher jump |
| Up / Down arrows | Move the title-menu selection |
| Enter | Select an option or continue |
| P | Pause or resume |
| Esc | Return to the title; at the title screen, exit to DOS |

Left, Right, Shift and Space can be held together.

### Debug keys

These keys work only while the game is playing and are included to help reach specific demo situations:

| Key | Effect |
|---|---|
| F1 | Set the remaining time to 5 seconds |
| F2 | Set the coin counter to 99 |
| F3 | Change Mario to Super Mario |
| F4 | Move Mario to x = 790, near the stairs |

## Memory and display

A `.COM` program uses one 64 KB segment for its code, data and stack. Since the 320 x 200 frame buffer needs 64,000 bytes, `AllocFrameBuffer` first reduces the program memory block to 64 KB with DOS `INT 21h/AH=4Ah`, then requests 4,000 paragraphs with `INT 21h/AH=48h`. DOS returns a separate segment, stored in `fb_seg`.

Each frame is drawn into this buffer. `REP STOSW` clears it and `REP MOVSW` copies it to VGA memory at segment `A000h`. The allocated block is released on exit. The level is also kept in two copies: `level_orig` is unchanged, while `work_map` records collected coins and used blocks. A level reset copies the original map back with `REP MOVSB`.

## Timer

The timer interrupt is set to 30 Hz (PIT divisor 39773), which matches the game's frame-based movement values. The main loop waits for a timer tick rather than using a delay loop. The handler keeps the BIOS clock running at its normal rate, and the original timer rate and interrupt vector are restored when the game exits.

## Game states

- **Title:** Up and Down move between Start Game and Exit. Enter selects the highlighted option.
- **Playing:** Mario moves through the level, collects items and interacts with enemies and blocks. P pauses the game; Esc returns to the title.
- **Paused:** Game movement, enemies and the clock are frozen. P resumes play.
- **Dying:** Controls and the game clock are frozen while the death animation is shown.
- **Life Lost:** The life counter decreases, then the level is reset with 300 seconds and Small Mario. Score and coins are kept.
- **Win sequence:** Mario touches the flag, receives the flag points, slides down and walks away from the pole.
- **Level Complete:** The remaining time is converted to bonus points. Enter returns to the title.
- **Game Over:** Shown when the last life is lost. Enter returns to the title; starting again resets the score and lives.
- **Exit:** The program restores the keyboard and timer vectors, returns to text mode, frees the frame buffer and exits to DOS.

## Tests

Run `test.bat` to assemble the test programs, then run them inside DOSBox. The latest saved results are in `docs/test_results/`.

| Program | Checks | Result |
|---|---|---|
| `TESTLOG` | Physics, map, camera, collision and score logic | 181 passed, 0 failed |
| `TESTP2` | Enemies, items, sprites, frame buffer and HUD | 119 passed, 0 failed |
| `ITEST` | Integrated game rules, keyboard handling, state changes and register preservation | 185 passed, 0 failed |
| `TTIMER` | Timer rate and restoration against real time | 3 passed, 0 failed |
| `DEMO2` | Automated run through the level | Reached the flag in 468 frames, with no deaths |

The screenshots in `docs/screenshots/` include scripted game situations and captures made while `MARIO.COM` was running with real key events. See `docs/screenshots/INDEX.md` for the file list and how each set was produced.

## Differences from the manual

- Right Shift also activates running; the manual lists Left Shift.
- F1-F4 are debug keys for the live demonstration. Their effects are listed above.
- The PIT is set to 30 Hz so one timer tick corresponds to one game frame. The original rate is restored on exit.
- The castle is not drawn. After sliding down the pole, Mario walks away before the Level Complete screen appears.
- The second brick group contains four adjacent bricks (columns 41-44), so it meets the requirement for a group of at least three.

## Extra features

Implemented: walking animation, a blinking time display below 100 seconds, a score pop-up at the flag, and clouds that move at half the camera speed.

Not implemented: sound effects, a second level, a saved high score and the Fire Flower.

## Known limitations

- The game has one active mushroom record and one coin pop-up record at a time.
- The keyboard handler does not chain to the BIOS while the game is running, so Ctrl+C, Ctrl+Break and Alt combinations are not handled. The BIOS keyboard state is cleaned up on exit.
- On a slow computer, the main loop can process up to four logic steps for one drawn frame. If it cannot keep up, the game slows down rather than skipping the update limit.
- The game has been tested in DOSBox 0.74-3; it has not been tested on physical DOS hardware.
- The jump tests and the automated and real-key runs cover the level, but they are not an exhaustive search of every possible movement.
- The built-in font contains capital letters, digits and limited punctuation. There is no castle graphic.
