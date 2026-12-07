// Generates docs/Super_Mario_Engine_Report.docx (run: node docs/tools/build_report.js)
const fs = require('fs'); const path = require('path');
const D = require('docx');
const { Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell, ImageRun, Header, Footer,
  AlignmentType, HeadingLevel, WidthType, ShadingType, BorderStyle, PageNumber, TableOfContents,
  PageBreak, LevelFormat } = D;
const ROOT = path.resolve(__dirname, '..', '..');
const REPO_URL = 'https://github.com/hariskhan0111/COAL_Project_BAI_3A_25F-0101_25F-0095_25F-0071..git';
const SHOTS = path.join(ROOT, 'docs', 'screenshots');
const TNR = 'Times New Roman', MONO = 'Courier New';
const CONTENT_W = 9026;               // A4 with 1 inch margins, in DXA

// ---------- small helpers ----------
const P = (text, opts = {}) => new Paragraph({ alignment: opts.align || AlignmentType.JUSTIFIED,
  spacing: { after: opts.after ?? 120, before: opts.before ?? 0 }, keepNext: opts.keepNext,
  children: Array.isArray(text) ? text : [new TextRun({ text, bold: opts.bold, italics: opts.italics, size: opts.size })] });
const B = (label, text) => new Paragraph({ alignment: AlignmentType.JUSTIFIED, spacing: { after: 80 },
  children: [new TextRun({ text: label + ' ', bold: true }), new TextRun({ text })] });
const H1 = t => new Paragraph({ heading: HeadingLevel.HEADING_1, children: [new TextRun(t)] });
const H2 = t => new Paragraph({ heading: HeadingLevel.HEADING_2, children: [new TextRun(t)] });
const H3 = t => new Paragraph({ heading: HeadingLevel.HEADING_3, children: [new TextRun(t)] });
const PH = t => new TextRun({ text: t, italics: true, color: '000000', highlight: 'yellow' }); // placeholder
const border = { style: BorderStyle.SINGLE, size: 4, color: '000000' };
const borders = { top: border, bottom: border, left: border, right: border };
function cell(children, w, shade) {
  const kids = (Array.isArray(children) ? children : [children]).map(c =>
    typeof c === 'string' ? new Paragraph({ alignment: AlignmentType.LEFT, spacing: { after: 40 }, children: [new TextRun({ text: c, size: 22 })] }) : c);
  return new TableCell({ borders, width: { size: w, type: WidthType.DXA }, margins: { top: 60, bottom: 60, left: 100, right: 100 },
    shading: shade ? { fill: shade, type: ShadingType.CLEAR, color: 'auto' } : undefined, children: kids });
}
function table(widths, header, rows) {
  const total = widths.reduce((a, b) => a + b, 0);
  const hr = new TableRow({ tableHeader: true, cantSplit: true, children: header.map((h, i) =>
    cell(new Paragraph({ alignment: AlignmentType.LEFT, spacing: { after: 40 }, children: [new TextRun({ text: h, bold: true, size: 22 })] }), widths[i], 'D9D9D9')) });
  const rs = rows.map(r => new TableRow({ cantSplit: true, children: r.map((c, i) => cell(c, widths[i])) }));
  return new Table({ width: { size: total, type: WidthType.DXA }, columnWidths: widths, rows: [hr, ...rs] });
}
let figNo = 0;
function figure(file, caption) {
  figNo++;
  const out = [];
  const full = file ? path.join(SHOTS, file) : null;
  if (full && fs.existsSync(full)) {
    out.push(new Paragraph({ alignment: AlignmentType.CENTER, keepNext: true, spacing: { before: 120, after: 60 },
      children: [new ImageRun({ type: 'png', data: fs.readFileSync(full), transformation: { width: 440, height: 275 },
        altText: { title: 'Figure ' + figNo, description: caption, name: 'fig' + figNo } })] }));
  } else {
    out.push(new Paragraph({ alignment: AlignmentType.CENTER, keepNext: true, spacing: { before: 120, after: 60 },
      border: { top: border, bottom: border, left: border, right: border },
      children: [new TextRun({ text: '[Screenshot file is missing from docs/screenshots]', italics: true, highlight: 'yellow' })] }));
  }
  out.push(new Paragraph({ style: 'Caption', alignment: AlignmentType.CENTER, spacing: { after: 200 },
    children: [new TextRun({ text: `Figure ${figNo}: `, bold: true, size: 22 }), new TextRun({ text: caption, size: 22 })] }));
  return out;
}

// ---------- title page ----------
const title = [];
title.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 600, after: 60 }, children: [new TextRun({ text: 'National University', bold: true, size: 32 })] }));
title.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 60 }, children: [new TextRun({ text: 'OF COMPUTER & EMERGING SCIENCES | CHINIOT-FAISALABAD CAMPUS', size: 24 })] }));
title.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 360, after: 60 }, children: [new TextRun({ text: 'EL2003 - Computer Organization and Assembly Language', bold: true, size: 28 })] }));
title.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 360 }, children: [new TextRun({ text: 'Semester Project - Fall 2026', size: 24 })] }));
title.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 60 }, children: [new TextRun({ text: 'SUPER MARIO ENGINE', bold: true, size: 56 })] }));
title.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 400 }, children: [new TextRun({ text: 'A 16-bit platform game written in x86 Assembly (NASM + DOSBox)', italics: true, size: 24 })] }));
title.push(table([2400, 6626], ['Item', 'Details'], [
  ['Group', [new Paragraph({ children: [new TextRun({ text: '10' })] })]],
  ['Section', [new Paragraph({ children: [new TextRun({ text: 'BAI3A (AI 3rd Semester)' })] })]],
  ['Lab Instructor', [new Paragraph({ children: [new TextRun({ text: 'Muhammad Hassan Sami' })] })]],
  ['Repo Link', [new Paragraph({ children: [new TextRun({ text: REPO_URL })] })]],
]));
title.push(new Paragraph({ spacing: { after: 200 }, children: [] }));
title.push(table([2600, 1800, 4626], ['Name', 'Roll Number', 'Work Description (modules designed)'], [
  [[new Paragraph({ children: [new TextRun({ text: 'Haris Ahmed Khan' })] })], [new Paragraph({ children: [new TextRun({ text: '25F-0101' })] })], [new Paragraph({ children: [new TextRun({ text: 'Modules 1-5: program setup, video, map, sprites and frame buffer' })] })]],
  [[new Paragraph({ children: [new TextRun({ text: 'Musa Shahbaz' })] })], [new Paragraph({ children: [new TextRun({ text: '25F-0095' })] })], [new Paragraph({ children: [new TextRun({ text: 'Modules 6-10: camera, keyboard, timer, movement and collision' })] })]],
  [[new Paragraph({ children: [new TextRun({ text: 'Katif Noman Qureshi' })] })], [new Paragraph({ children: [new TextRun({ text: '25F-0071' })] })], [new Paragraph({ children: [new TextRun({ text: 'Modules 11-15: enemies, items, score/HUD, game states, restart and exit' })] })]],
]));

title.push(new Paragraph({ children: [new PageBreak()] }));

// ---------- declaration + TOC ----------
const front = [];
front.push(H1('Declaration'));
front.push(P('The project was prepared for EL2003 Computer Organization and Assembly Language by the three members named on the title page. The game is written in 16-bit x86 assembly and does not use a third-party library, game engine or ready-made game source.'));
front.push(P('AI-based assistance was used during development. The team reviewed and tested the final implementation and is responsible for understanding and presenting the submitted work.'));
front.push(P([new TextRun({ text: 'Typed names of all members: ', bold: true }), new TextRun({ text: 'Haris Ahmed Khan, Musa Shahbaz and Katif Noman Qureshi' })]));
front.push(new Paragraph({ spacing: { before: 200, after: 120 }, children: [new TextRun({ text: 'Table of Contents', bold: true, size: 32 })] }));
front.push(new TableOfContents('Table of Contents', { hyperlink: true, headingStyleRange: '1-2' }));

front.push(new Paragraph({ children: [new PageBreak()] }));

// ---------- 1 introduction ----------
const intro = [];
intro.push(H1('1. Introduction'));
intro.push(P('Super Mario Engine is a single-player platform game for a machine with no graphics library and no game engine. The player controls a plumber-style hero who runs, jumps and stomps across a scrolling 60 x 12 tile level, collects coins and mushrooms, and touches the flag pole before running out of lives or time. Everything the player sees and touches (screen, keyboard, clock, every sprite and every rule) is written in 16-bit x86 assembly language.'));
intro.push(P('Goals: follow the project manual exactly (scoring, health, failure and winning rules), keep the program a single .COM file (MARIO.COM, 17.7 KB), draw through an off-screen frame buffer into VGA Mode 13h, use our own keyboard (INT 09h) and timer (INT 08h) interrupt handlers, and restore the machine completely on exit.'));
intro.push(P('Tools: NASM (assembled with -f bin and -w+all, no warnings) and DOSBox 0.74-3. The program is started with MARIO in DOSBox.'));
intro.push(B('Controls:', 'Left / Right arrows move, Left Shift (Right Shift also) runs, Space jumps (hold for a higher jump), Up / Down move the menu highlight, Enter selects or continues, P pauses, Esc returns to the title (and leaves the game from the title). Left, Right, Shift and Space can be held together.'));
intro.push(B('Debug keys (listed here as the manual requires):', 'F1 sets the time to 5 seconds, F2 sets coins to 99, F3 makes Mario Super, F4 jumps to x = 790 just before the stairs. They work only while playing.'));

// ---------- 2 implementation ----------
const impl = [];
impl.push(H1('2. Implementation'));
impl.push(P('The program is split into code modules (one .asm file per area) and data files. Parameters are passed on the stack (the caller pushes them, the procedure removes them with RET n and addresses them through BP). Every procedure saves and restores every register it does not return; 26 explicit register-preservation checks were added to the integration test on top of those of Part 1 and Part 2.'));
const mods = [
 ['Module 1: Program skeleton and build setup', 'src/mario.asm, src/const.inc, src/modules.inc, src/data_all.inc, build.bat',
  'The entry point is [org 0x0100] with a jump over the code to start. start allocates the frame buffer, hooks the interrupts, enters the main loop and leaves through one exit path, ShutDown, then INT 21h AH=4Ch. All screen sizes, colours, scan codes, physics values and game limits are EQU constants in const.inc, grouped by purpose; variables are grouped by purpose in the data files.',
  'A .COM program has one 64 KB segment, yet one frame needs 64,000 bytes. AllocFrameBuffer first shrinks the program block to 64 KB (INT 21h AH=4Ah) and then asks DOS for 4000 paragraphs (AH=48h). If that fails the program prints a message and quits before hooking anything.'],
 ['Module 2: Video mode and colours', 'src/video.asm',
  'SetVideoMode(mode) switches between Mode 13h and text mode with INT 10h. PixelOffset computes y*320+x as (y<<8)+(y<<6)+x. PutPixel(x,y,colour), FillRect(x,y,w,h,colour) and DrawFrame(x,y,w,h,thickness,colour) all clip against the screen, so no write can leave the buffer.',
  'Colours are indexes of the default VGA palette (COL_* constants). Clipping every rectangle at all four edges once, in FillRect, means the sprite, text and HUD code can pass off-screen coordinates safely.'],
 ['Module 3: Level map and tile drawing', 'src/tilemap.asm, src/level.inc, src/draw.asm (DrawTile, DrawMap)',
  'The level is 60 x 12 bytes. level_orig never changes; work_map is the copy the game modifies. GetTile(px,py) converts a pixel position to a tile code; SetTile writes the working map; IsSolid and IsSolidAt answer collision questions; ResetMap restores the working map with REP MOVSB. DrawMap draws the visible columns starting at camera_x>>4 with the pixel offset camera_x&15.',
  'Positions outside the level must behave sensibly: x<0 and x>=960 count as wall, y<0 and row 12 as sky, and a bad tile code counts as solid. Each case has its own test.'],
 ['Module 4: Sprites', 'src/draw.asm, src/gfx.inc',
  'DrawSprite(x,y,address,flags) draws a 16-pixel-wide bitmap with colour 0 transparent, optional mirroring (facing left) and optional half-drawing (blinking). It clips at all four edges. DrawMario, DrawEnemies, DrawItems, DrawFlag, DrawClouds and DrawWorld use it. All artwork (Small and Super Mario stand/run/jump, Goomba, flat Goomba, Koopa, shell, mushroom, coin, tiles, flag, pole, clouds) is original pixel data in gfx.inc.',
  'Drawing a sprite that is partly off-screen must not corrupt memory: the tests check that a sprite at x=-15 shows exactly its last column and that clipped drawing never writes past the buffer.'],
 ['Module 5: Frame buffer and block operations', 'src/video.asm',
  'ClearBuffer(colour) fills the buffer with REP STOSW; CopyBufferToVGA copies it to segment A000h with one REP MOVSW. FreeFrameBuffer returns the memory (INT 21h AH=49h). The main loop clears, draws and copies once per timer tick.',
  'The buffer lives in a separate segment, so every string instruction sets the direction flag (CLD) and loads ES explicitly.'],
 ['Module 6: Camera and scrolling', 'src/camera.asm, src/draw.asm',
  'UpdateCamera applies the five rules of Section 5.3 once per frame: follow Mario at screen x=160, clamp to 640, never decrease, and push Mario back (speed 0) if he is left of the camera. WorldToScreenX and IsVisibleX convert and test positions; entities are drawn only when -16 < screen x < 320.',
  'Mario moves in world coordinates and only the whole-pixel part is used for the camera, which avoids jitter. The worked example of Section 5.3 (100, 160, 200, 500, 340, 800) is a test.'],
 ['Module 7: Keyboard interrupt handler', 'src/input.asm',
  'Int09Handler reads port 60h and calls KeyProcessScan(scan), which maintains two 128-byte tables: key_table (1 = held, so several keys work at once) and key_edge (1 = newly pressed, consumed by KeyHit). Bit 7 means release. The E0h prefix is ignored. The handler acknowledges the keyboard and sends EOI (OUT 20h,20h) and ends with IRET. KeyboardInstall saves the old vector (INT 21h AH=35h) and hooks ours (AH=25h); KeyboardRemove restores it. ReadInputs packs Left/Right/Run/Jump into the word the physics uses.',
  'Three details: typematic auto-repeat must not count as a new press (edge only when the key was up); the fake Shift (E0 2Ah) that NumLock adds around arrow keys must not look like "run"; and because the BIOS handler is not chained, the BIOS Shift flags and key buffer are cleaned on exit so DOS does not see a stuck Shift.'],
 ['Module 8: Timer and game clock', 'src/timer.asm',
  'Int08Handler increments tick_count. TimerInstall hooks INT 08h and sets the PIT to 30 Hz (SetTimerRate(divisor), divisor 39773), so one tick is one game frame. The main loop waits (HLT) until tick_count changes and runs one logic step per tick. CountClock takes one second off every 30 steps, so the 300-second clock follows real time. TimerRemove sets the PIT back to 18.2 Hz first, then restores the vector.',
  'The DOS clock must keep running at 18.2 ticks per second although our interrupts come at 30 per second. The handler adds 39773 to a 16-bit accumulator on every tick and chains to the BIOS handler only when the addition carries; 39773/65536 of the ticks are chained, exactly the BIOS rate. The test TTIMER measures 90 of our ticks and 54 BIOS ticks in 3 real seconds and 55 after removal.'],
 ['Module 9: Player movement and physics', 'src/player.asm, src/math.asm',
  'Position and velocity are 8.8 fixed point (whole pixels in the high byte). UpdateMario runs the speed update (acceleration, friction, braking, walk and run limits), MarioJump (ground only, variable height by cutting the upward speed when Space is released), gravity (ApplyGravity), MoveMarioX and MoveMarioY, and UpdatePose. ChangeForm / GrowMario / HurtMario implement Small and Super with the feet fixed; UpdateInvuln and MarioVisible implement the 2-second blink.',
  'Signed 8.8 arithmetic across the fraction/whole boundary (AddVelocity adds the fraction and carries into the whole part). All constants are the manual\'s Appendix A.5 values: acceleration 0020h, friction 0010h, walk 0180h, run 0280h, gravity 0040h, jump FA80h, cut-off FE00h, fall 0400h.'],
 ['Module 10: Collision detection', 'src/collide.asm, src/player.asm',
  'Mario moves one axis at a time (X then Y). ProbeColumn / ProbeRow test the tiles at his feet, head and sides with GetTile. RectOverlap tests two rectangles; IsStomp decides stomp or hurt (moving down and the feet were above the upper half of the enemy in the previous frame). FindTileInHitbox, CollectMapCoins, TouchingFlag and MarioFeetRow handle coins and the flag pole. A fall of PIT_Y (192) or more is the pit.',
  'At maximum fall speed (4 px/frame) Mario must never pass through the floor; moving one axis at a time and never more than a tile per frame guarantees this and is tested.'],
 ['Module 11: Enemies and shells', 'src/enemy.asm',
  'Enemies are fixed-size records (type, state, x, y, speed, direction, timer) in enemy_table, updated by UpdateEnemies -> UpdateOneEnemy with indexed addressing. Goomba and Koopa walk, turn at walls, other enemies and (Koopa) ledges; waiting enemies activate within a tile of the screen; far-left enemies are removed. A stomped Koopa becomes a shell; a stationary shell is kicked (+400) after an 8-frame grace; a sliding shell moves 3 px/frame, bounces, and kills every enemy it touches (+500 each). MarioVsEnemies / EnemyVsMario apply stomp, damage and the stomp chain (AwardStomp).',
  'The kick must not hurt Mario: the grace timer and the kick direction (away from Mario) solve it. The stomp test uses the previous frame\'s feet position so a fast fall cannot be misread as a side hit.'],
 ['Module 12: Blocks, coins and power-ups', 'src/items.asm, src/collide.asm',
  'ProcessHeadHit / HitBlock trigger the tile under the horizontal centre of Mario\'s head: bricks (broken only by Super Mario, +50), "?" coin blocks (+200, empty afterwards), "?" mushroom blocks (SpawnMushroom). UpdateMushroom moves the mushroom right at 1 px/frame, applies gravity, turns at walls and removes it in a pit; MushroomVsMario grows Small Mario with the feet fixed (+1000). CollectMapCoins gives +200 per coin and CollectCoin gives the extra life at 100 coins.',
  'All changes go to the working map only; the original stays intact, so ResetMap restores used blocks after a death (tested: a used "?" block is a "?" block again in the next life).'],
 ['Module 13: Score, health, lives and HUD', 'src/score.asm, src/hud.asm, src/math.asm',
  'The score is 32 bits in two words, added with ADD/ADC by the single procedure AddScore(points), clamped to 999,999; AddLife caps lives at 99. NumToDigits converts a number to decimal by repeated division by 10, pushing remainders on the stack and popping them in reverse. FlagPoints, TimeBonusPoints and CountClock implement the flag table, the 50-points-per-second bonus and the clock. DrawHUD draws SCORE, COINS, WORLD 1-1, TIME, LIVES and two hearts with the 8x8 font (DrawChar, DrawText, DrawNumber).',
  'Every scoring rule goes through AddScore so the clamp and the 1-up rules exist in one place. The digits shown on screen were compared with the expected values (000050, 000300, 001000, 014350).'],
 ['Module 14: Game states, screens and menus', 'src/game.asm, src/screens.asm, src/engdata3.inc',
  'game_state indexes two jump tables: tick_table (TickTitle, TickPlaying, TickPaused, TickDying, TickLifeLost, TickWin, TickComplete, TickGameOver, TickNothing) and render_table. GameTick and GameRender dispatch through them. SetState enters a state, restarts its frame counter and discards pending key presses. PlayFrame performs steps 3-8 of the frame order of Section 5.13; the main loop supplies steps 1, 9 and 10. The screens (title, pause box, life lost, level complete, game over) use DrawTextBig, DrawTextBigCentered and DrawBox, which enlarge the 8x8 font.',
  'Menus and pause need "pressed once" while movement needs "held": that is why the keyboard keeps both key_table and key_edge. Clearing the edges in SetState stops one key press from acting in two screens.'],
 ['Module 15: Win, lose, restart and clean exit', 'src/game.asm, src/mario.asm',
  'StartDeath, TickDying and TickLifeLost implement Section 5.8: freeze, a 1.5 s animation (hop of about 50 px, none for a pit, then gravity without collisions), lives - 1, then Life lost or Game over. StartWin and TickWin implement Section 5.11: flag points, snap to the pole, slide down with the flag, walk away for about 1 s, then the time bonus (seconds x 50) and Level Complete. ResetLevel restores map, enemies, items, clock, Mario and camera (score, coins and lives are kept); NewGame also resets score, coins and lives. ShutDown restores the timer rate and vector, the keyboard vector, text mode and frees the buffer.',
  'Restart must leave nothing behind: tests check that after a death the map, enemies, clock, form, position and camera are reset while score and coins are kept, and after Game Over a new game starts with score 0 and 3 lives.'],
];
for (const [name, files, what, hard] of mods) {
  impl.push(H2(name));
  impl.push(B('Files:', files));
  impl.push(B('What it does and main procedures:', what));
  impl.push(B('Main difficulty solved:', hard));
}

// ---------- 3 rules verification ----------
const rules = [
 ['Camera follows at screen x 160, never scrolls back, left wall, stops at 640', 'ITEST T3, TESTLOG worked example; screenshots', 'Pass', '4, 5'],
 ['Walk 1.5, run 2.5, friction, jump on ground only, tap < hold, no double jump', 'ITEST T2; real keys (Right+Shift+Space held together)', 'Pass', '28'],
 ['HUD: 6-digit score, coins, world, time, lives, hearts', 'Digits compared on screen, NumToDigits tests', 'Pass', '3, 6'],
 ['Map coin +200, COINS +1, coin removed', 'ITEST T4', 'Pass', '7'],
 ['"?" coin block +200, once per block', 'ITEST T4', 'Pass', '8'],
 ['Mushroom block releases a mushroom; collected: +1000, Super, 2 hearts', 'ITEST T5', 'Pass', '9, 10'],
 ['Small Mario bumps a brick: nothing; Super breaks it: +50', 'ITEST T6', 'Pass', '11, 12'],
 ['Goomba stomp +100; chain 100, 200, ...', 'ITEST T7, TESTLOG chain table (11th = 1-up)', 'Pass', '13, 14'],
 ['Koopa becomes a shell; kick +400', 'ITEST T12, TESTP2', 'Pass', '15, 16'],
 ['Sliding shell kills +500 each; moving shell hurts Mario', 'ITEST T12', 'Pass', '17'],
 ['Super Mario hit: Small, 2 s blink, no damage while blinking', 'ITEST T8', 'Pass', '18'],
 ['Small Mario hit: death animation (hop ~48 px, 1.5 s), lives - 1', 'ITEST T9', 'Pass', '19'],
 ['Pit kills at any health, no hop', 'ITEST T10', 'Pass', '20'],
 ['Life-lost screen ~2 s, then level reset (map, enemies, clock 300, Small, camera 0, score/coins kept)', 'ITEST T9', 'Pass', '21, 31'],
 ['Clock reaches 0: Mario dies; clock frozen when paused, dying, after pole', 'ITEST T9, T11, T14, T15; real clock', 'Pass', '29, 30, 31'],
 ['100 coins: +1 life, coins 0, no points; lives never above 99', 'ITEST T13, TESTLOG', 'Pass', '30'],
 ['Flag pole: 5000 / 2000 / 800 / 400 / 100 by height', 'ITEST T14, TESTLOG flag rows; real run (2000)', 'Pass', '22, 23, 35'],
 ['Win: slide, walk, Level Complete with seconds x 50 bonus, no extra life, Enter -> title', 'ITEST T14; real run', 'Pass', '24, 34-37'],
 ['Pause: P freezes everything, P resumes, Esc -> title', 'ITEST T15; real keys', 'Pass', '25, 29'],
 ['Game Over with final score; Enter -> title; new game: score 0, lives 3', 'ITEST T16; real clock, three lives lost', 'Pass', '26, 32, 33'],
 ['Title: Up/Down/Enter; EXIT and Esc leave', 'ITEST T1', 'Pass', '1, 2'],
 ['Exit: vectors, PIT and text mode restored; DOS keyboard works', 'ITEST T17, TTIMER; typed at the DOS prompt afterwards', 'Pass', '38, 39'],
 ['Score never above 999,999', 'TESTLOG clamp rows', 'Pass', '-'],
 ['Hurry blink (bonus): TIME blinks below 100', 'Visual', 'Pass', '27'],
 ['Level design minimums (Section 5.15)', 'Counted by script; bot reaches the flag', 'Pass', '4, 5, 22'],
];
const rv = [H1('3. Rules Verification')];
rv.push(P('Each row is one rule of Section 5. "ITEST Tn" is test group n of tests/itest.asm (185 checks, 0 failures), TESTLOG and TESTP2 are the Part 1 and Part 2 suites (181 and 119 checks, 0 failures), TTIMER measures the timer against the real-time clock (3 checks). The figure column refers to Section 4. Screenshots 1-27 come from scripted play of the real game code; screenshots 28-39 come from MARIO.COM driven by real key events (details in the text of Section 4).'));
rv.push(table([3300, 3126, 900, 1700], ['Rule', 'How tested', 'Result', 'Figure(s)'], rules.map(r => r)));

// ---------- 4 screenshots ----------
const shots = [H1('4. Output Screenshots')];
shots.push(P('All pictures are captures of the real DOSBox window. Figures 1-27 were produced by tests/shots.asm: it runs the real game procedures (GameTick and GameRender, the same ones the main loop calls) with scripted key presses into each situation, shows the result on the real VGA screen, and a script captures the window. Figures 28-39 were produced by MARIO.COM itself with its own interrupt handlers and genuine key events; debug keys F1-F4 were used there only to reach a situation quickly.'));
const figs = [
 ['scenes/S01_title.png', 'Title screen (START GAME highlighted)'],
 ['scenes/S02_title_exit_highlighted.png', 'Title screen after Down: EXIT highlighted'],
 ['scenes/S03_gameplay_hud.png', 'Gameplay with the full HUD: Small Mario, one heart, score 000000, time 299, lives 3'],
 ['scenes/S04_scroll_camera_a.png', 'Scrolling, camera position A: Mario is held at screen x = 160'],
 ['scenes/S05_scroll_camera_b.png', 'Scrolling, camera position B: the world has moved further left'],
 ['scenes/S06_super_mario_two_hearts.png', 'Super Mario (16 x 32) with two hearts'],
 ['scenes/S07_map_coin_collected.png', 'Map coin collected: score 000200, COINS 01, the coin is gone'],
 ['scenes/S08_coin_block_released.png', 'Coin released by a "?" block; the block is now empty'],
 ['scenes/S09_mushroom_released.png', 'Mushroom released by a "?" block'],
 ['scenes/S10_mushroom_collected_super.png', 'Mushroom collected: Super Mario, +1000, two hearts'],
 ['scenes/S11_small_mario_brick_bump.png', 'Small Mario bumps a brick: it stays and gives no points'],
 ['scenes/S12_super_mario_brick_break.png', 'Super Mario breaks a brick: score 000050'],
 ['scenes/S13_goomba_stomp_100.png', 'Goomba stomp: flat Goomba, score 000100, Mario bounces'],
 ['scenes/S14_stomp_chain_300.png', 'Second stomp in the same jump: 100 + 200, score 000300'],
 ['scenes/S15_koopa_shell.png', 'Stomped Koopa becomes a stationary shell'],
 ['scenes/S16_shell_kicked_sliding.png', 'Shell kicked (+400, score 000500) and sliding toward a Goomba'],
 ['scenes/S17_shell_kills_goomba.png', 'Sliding shell removed the Goomba (+500, score 001000)'],
 ['scenes/S18_super_hurt_small_blinking.png', 'Super Mario hurt: Small Mario, one heart, blinking for 2 s'],
 ['scenes/S19_death_by_enemy_hop.png', 'Death by enemy: Mario hops up (DYING state)'],
 ['scenes/S20_death_by_pit.png', 'Death by pit: Mario falls with no hop'],
 ['scenes/S21_life_lost_screen.png', 'Life-lost screen: WORLD 1-1, lives left 02'],
 ['scenes/S22_flag_high_5000.png', 'Flag pole touched high: 5000 points'],
 ['scenes/S23_flag_low_100.png', 'Flag pole touched low: 100 points'],
 ['scenes/S24_level_complete_time_bonus.png', 'Level Complete: 187 s x 50 = 9350 bonus, final score 014350'],
 ['scenes/S25_pause_screen.png', 'Pause screen: the picture stays visible with PAUSED on it'],
 ['scenes/S26_game_over_screen.png', 'Game Over screen with the final score'],
 ['scenes/S27_hurry_time_below_100.png', 'Bonus: TIME below 100 (the digits blink)'],
 ['real_keyboard/K02_right_shift_space_held_together.png', 'Real keyboard: Right, Shift and Space held together (running jump)'],
 ['real_keyboard/K04_paused_clock_frozen.png', 'Real keyboard: paused (time stays at 296 while paused)'],
 ['real_keyboard/K05_coins_99_time_counting_down.png', 'Real keyboard: F2 (coins x99) and F1 (time 5 s) counting down on the real clock'],
 ['real_keyboard/K06_life_lost_after_clock_death.png', 'Real clock reached 0: Life-lost screen, lives left 02'],
 ['real_keyboard/K12_game_over_final_score.png', 'Game Over after three lives lost on the real clock'],
 ['real_keyboard/K14_new_game_lives3_time300.png', 'New game after Game Over: lives 3, time 300, score 0'],
 ['real_keyboard/K15_win_climbing_stairs_to_pole.png', 'Real run: Mario climbs the four stairs toward the pole'],
 ['real_keyboard/K17_win_flag_points_popup_sliding.png', 'Real run: pole touched, 2000 points shown, Mario slides down with the flag'],
 ['real_keyboard/K18_win_walking_away.png', 'Real run: Mario walks away from the pole'],
 ['real_keyboard/K19_level_complete_real_run.png', 'Real run: Level Complete with the time bonus'],
 ['real_keyboard/K09_exit_to_dos_prompt.png', 'Clean exit: back at the DOS prompt'],
 ['real_keyboard/K10_dos_keyboard_works_after_exit.png', 'The DOS keyboard works after exit (typed "echo keyboard works")'],
];
for (const [f, c] of figs) shots.push(...figure(f, c));

// ---------- 5 team / 6 learning ----------
const team = [H1('5. Team Contribution')];
team.push(P('The work was divided into three groups of five modules. Integration and testing were shared so that the modules worked together as one game.'));
const contributions = [
  ['Haris Ahmed Khan', [
    'Worked on the program entry point, shared constants and the build setup for the .COM program.',
    'Handled the video-mode setup and the basic pixel, rectangle and frame drawing routines.',
    'Worked on the 60 x 12 level map, tile lookup and the separate working copy used during play.',
    'Built and adjusted sprite and tile drawing, including mirroring and clipping at screen edges.',
    'Set up the off-screen frame buffer and the block operations used to clear and display each frame.',
    'Checked the graphics and map work with the logic and integration test programs.',
    'Helped compare the gameplay captures with the required level objects and screen layout.',
    'Prepared project notes for program setup, graphics, map, sprite and buffer work.'
  ]],
  ['Musa Shahbaz', [
    'Worked on the camera system and the conversion between Mario\'s world position and screen position.',
    'Implemented the keyboard interrupt handling and the key-state tables used for simultaneous input.',
    'Worked on the timer interrupt, the 30 Hz game tick and the in-game countdown clock.',
    'Handled Mario\'s movement routines, including acceleration, friction, running, jumping and gravity.',
    'Worked on tile and entity collision checks, including landing, head hits, stomps and pit detection.',
    'Tested the camera rules, movement limits and jump behaviour against the required cases.',
    'Checked keyboard combinations, pause input and timer restoration during integration testing.',
    'Prepared report notes for camera, input, timing, movement and collision modules.'
  ]],
  ['Katif Noman Qureshi', [
    'Worked on the enemy table and the movement rules for Goombas and Koopa Troopas.',
    'Implemented the stationary and sliding shell behaviour, including kicks and shell collisions.',
    'Worked on coin collection, question blocks, bricks and the mushroom power-up.',
    'Handled score updates, stomp chains, extra lives, health values and the HUD display.',
    'Worked on the title, pause, life-lost, level-complete and game-over screens.',
    'Implemented the win and death sequences, level reset, new-game reset and clean exit flow.',
    'Tested item interactions, enemy outcomes, scoring and game-state transitions with the team.',
    'Prepared report notes for enemies, items, score, HUD, game states and restart behaviour.'
  ]]
];
for (const [name, lines] of contributions) {
  team.push(H3(name));
  for (const line of lines) team.push(P('• ' + line));
}
const learn = [H1('6. Learning Outcomes')];
const outcomes = [
  ['Haris Ahmed Khan', [
    'I learned how a .COM program is laid out and how DOS memory allocation works in real mode.',
    'I practised writing to VGA memory and using a separate frame buffer for drawing.',
    'I learned to work with tile maps, bitmap sprites, clipping and string instructions such as REP MOVS and REP STOS.',
    'I gained experience testing low-level graphics and memory code with small assembly test programs.'
  ]],
  ['Musa Shahbaz', [
    'I learned how to keep world coordinates separate from screen coordinates when implementing a scrolling camera.',
    'I practised handling keyboard scan codes and keeping track of more than one pressed key.',
    'I learned how timer interrupts and the PIT can control the speed of a real-mode program.',
    'I improved my understanding of fixed-point arithmetic, movement physics and collision handling.'
  ]],
  ['Katif Noman Qureshi', [
    'I learned how to store game objects in records and update them using indexed addressing.',
    'I practised implementing game rules through state flags, collision results and conditional branches.',
    'I learned how to maintain score, health, lives and time, including 32-bit score arithmetic.',
    'I gained experience connecting separate modules into complete win, loss, restart and exit sequences.'
  ]]
];
for (const [name, lines] of outcomes) {
  learn.push(H3(name));
  for (const line of lines) learn.push(P('• ' + line));
}

// ---------- 7 limitations ----------
const lim = [H1('7. Limitations')];
const limits = [
 ['Bonus features not done.', 'Sound effects, a second level, a saved high score and the Fire flower are not implemented. Each would need new code (PC speaker or sound card output, a second level table and a level index, file access through INT 21h, a new entity type).'],
 ['One mushroom and one coin pop-up at a time.', 'The item code keeps a single record for each, which is enough for this level. Several simultaneous mushrooms would need a small item table like the enemy table.'],
 ['Keyboard handler does not chain to the BIOS.', 'Ctrl+C, Ctrl+Break and Alt combinations do nothing while the game runs. The BIOS Shift flags and key buffer are cleaned on exit. Chaining only for non-game keys would remove this.'],
 ['Tested only in DOSBox 0.74-3.', 'It was not run on real DOS hardware or other emulators. The PIT is reprogrammed to 30 Hz and restored, which should work on real hardware but is unproven here.'],
 ['Evidence limits.', 'Flicker-free drawing is verified by construction (off-screen buffer, one copy per tick), not measured. Reachability of every block and coin was argued from the jump rules and exercised by the bot and real-key runs, not exhaustively searched. Figures 1-27 are scripted play; a human playing for a long time may find cases not covered.'],
 ['Font and castle.', 'The 8x8 font has capitals, digits and some punctuation only (no # or |). There is no castle picture: after the slide Mario walks right for about one second, which the manual allows.'],
];
limits.forEach(([a, b], i) => lim.push(B(`${i + 1}. ${a}`, b)));

// ---------- 8 source code ----------
function codeParas(text) {
  const lines = text.replace(/\r/g, '').replace(/\t/g, '    ').split('\n');
  const wrapped = [];
  for (const l of lines) {
    let s = l;
    if (s.length <= 92) { wrapped.push(s); continue; }
    wrapped.push(s.slice(0, 92)); s = s.slice(92);
    while (s.length > 0) { wrapped.push('      ' + s.slice(0, 86)); s = s.slice(86); }
  }
  const paras = [];
  for (let i = 0; i < wrapped.length; i += 45) {
    const chunk = wrapped.slice(i, i + 45);
    paras.push(new Paragraph({ style: 'Code', children: chunk.map((l, k) => new TextRun({ text: l === '' ? ' ' : l, break: k === 0 ? 0 : 1 })) }));
  }
  return paras;
}
const src = [H1('8. Source Code')];
src.push(P('Complete code of every file, each under its own heading, in a monospace font. Lines longer than 92 characters are wrapped with a six-space indent (this affects only the report, not the files). The files are listed in build order: entry point, constants, code modules, data, then the test programs.'));
const fileList = ['build.bat', 'test.bat', 'src/mario.asm', 'src/modules.inc', 'src/data_all.inc', 'src/const.inc', 'src/math.asm', 'src/video.asm', 'src/tilemap.asm',
  'src/camera.asm', 'src/player.asm', 'src/collide.asm', 'src/score.asm', 'src/enemy.asm', 'src/items.asm', 'src/draw.asm', 'src/hud.asm', 'src/input.asm', 'src/timer.asm',
  'src/screens.asm', 'src/game.asm', 'src/engdata.inc', 'src/engdata3.inc', 'src/gamedata.inc', 'src/level.inc', 'src/gfx.inc', 'src/team.inc',
  'tests/testkit.inc', 'tests/simkit.inc', 'tests/testlog.asm', 'tests/testp2.asm', 'tests/itest.asm', 'tests/ttimer.asm', 'tests/shots.asm', 'tests/demo2.asm'];
for (const f of fileList) { src.push(H2(f)); src.push(...codeParas(fs.readFileSync(path.join(ROOT, f), 'utf8'))); }

// ---------- 9 references ----------
const refs = [H1('9. References')];

['EL2003 Semester Project manual "Super Mario Engine", NUCES Chiniot-Faisalabad, 2026.',
 'The Netwide Assembler (NASM) manual, nasm.us.',
 'Ralf Brown\'s Interrupt List (BIOS INT 10h, INT 16h, INT 1Ah, DOS INT 21h functions 25h, 35h, 48h, 49h, 4Ah, 4Ch; keyboard and PIT ports).',
 'Intel 8086/8088 family user\'s manual (instruction set and addressing modes).',
 'DOSBox documentation, dosbox.com (version 0.74-3).',
].forEach(t => refs.push(new Paragraph({ numbering: { reference: 'refs', level: 0 }, alignment: AlignmentType.JUSTIFIED, spacing: { after: 80 }, children: [new TextRun(t)] })));


// ---------- assemble ----------
const heading = (size) => ({ run: { font: TNR, size, bold: true, color: '000000' }, paragraph: { spacing: { before: 280, after: 120 }, keepNext: true, keepLines: true } });
const doc = new Document({
  creator: 'Project team', title: 'Super Mario Engine - COAL Semester Project Report',
  features: { updateFields: true },
  styles: {
    default: { document: { run: { font: TNR, size: 24, color: '000000' }, paragraph: { alignment: AlignmentType.JUSTIFIED } },
      heading1: heading(32), heading2: heading(28), heading3: heading(24) },
    paragraphStyles: [
      { id: 'Caption', name: 'Caption', basedOn: 'Normal', run: { font: TNR, size: 22, color: '000000' } },
      { id: 'Code', name: 'Code', basedOn: 'Normal', run: { font: MONO, size: 18, color: '000000' }, paragraph: { alignment: AlignmentType.LEFT, spacing: { after: 0, line: 228 } } },
    ],
  },
  numbering: { config: [{ reference: 'refs', levels: [{ level: 0, format: LevelFormat.DECIMAL, text: '[%1]', alignment: AlignmentType.LEFT, style: { paragraph: { indent: { left: 540, hanging: 540 } } } }] }] },
  sections: [{
    properties: { page: { size: { width: 11906, height: 16838 }, margin: { top: 1440, right: 1440, bottom: 1440, left: 1440 } } },
    headers: { default: new Header({ children: [new Paragraph({ alignment: AlignmentType.LEFT, border: { bottom: { style: BorderStyle.SINGLE, size: 4, color: '000000', space: 1 } },
      children: [new TextRun({ text: 'Group 10 | BAI3A', size: 20 }), new TextRun({ text: '     Super Mario Engine - EL2003 Semester Project', size: 20 })] })] }) },
    footers: { default: new Footer({ children: [new Paragraph({ alignment: AlignmentType.CENTER, children: [new TextRun({ children: ['Page ', PageNumber.CURRENT, ' of ', PageNumber.TOTAL_PAGES], size: 20 })] })] }) },
    children: [...title, ...front, ...intro, ...impl, ...rv, ...shots, ...team, ...learn, ...lim, ...src, ...refs],
  }],
});
Packer.toBuffer(doc).then(buf => { const out = path.join(ROOT, 'docs', 'Super_Mario_Engine_Report.docx'); fs.writeFileSync(out, buf); console.log('written', out, (buf.length / 1048576).toFixed(2) + ' MB', 'figures:', figNo); });
