;=============================================================================
; FILE    : const.inc
; PURPOSE : Named constants (EQU) for the whole game. No code, no memory.
;           Values come from Appendix A of the project manual.
;=============================================================================

;----------------------------- screen and tiles ------------------------------
SCREEN_W        equ 320             ; pixels across
SCREEN_H        equ 200             ; pixels down
TILE_SIZE       equ 16              ; every tile is 16 x 16 pixels
TILE_SHIFT      equ 4               ; pixel >> 4 = tile number (divide by 16)
MAP_COLS        equ 60              ; level width in tiles
MAP_ROWS        equ 12              ; level height in tiles (row 0 = HUD)
MAP_SIZE        equ MAP_COLS*MAP_ROWS ; 720 bytes per map copy
LEVEL_W         equ MAP_COLS*TILE_SIZE ; 960 pixels
PIT_Y           equ 192             ; top of Mario >= 192 means he fell in a pit

;----------------------------- camera ----------------------------------------
CAM_FOLLOW_X    equ 160             ; Mario is kept at this screen x
CAM_MAX         equ LEVEL_W-SCREEN_W ; 640, last camera position
MARIO_START_X   equ 32              ; world x at level start
MARIO_START_Y   equ 144             ; small Mario standing on row 9

;----------------------------- tile codes (Appendix A.2) ---------------------
T_SKY           equ 0
T_GROUND        equ 1
T_BRICK         equ 2
T_QCOIN         equ 3               ; "?" block holding a coin
T_QMUSH         equ 4               ; "?" block holding a mushroom
T_EMPTY         equ 5               ; used-up block
T_PIPE_TL       equ 6
T_PIPE_TR       equ 7
T_PIPE_BL       equ 8
T_PIPE_BR       equ 9
T_STAIR         equ 10
T_COIN          equ 11              ; free coin (not solid)
T_FLAG          equ 12              ; flag pole (not solid)
T_LAST          equ 12              ; highest valid code

;----------------------------- hero ------------------------------------------
FORM_SMALL      equ 0
FORM_SUPER      equ 1
SMALL_H         equ 16              ; sprite heights
SUPER_H         equ 32
MARIO_W         equ 16              ; sprite width
HITBOX_OFF      equ 2               ; hitbox starts 2 px inside the sprite
HITBOX_W        equ 12              ; hitbox is 12 px wide (centred)
HP_SMALL        equ 1
HP_SUPER        equ 2

FACE_RIGHT      equ 0
FACE_LEFT       equ 1

POSE_STAND      equ 0
POSE_RUN        equ 1
POSE_JUMP       equ 2

;--- input bits: the game loop packs the key table into one word of flags ---
IN_LEFT         equ 1
IN_RIGHT        equ 2
IN_RUN          equ 4
IN_JUMP         equ 8

;--- how Mario died (mario_dead variable) ---
DEATH_NONE      equ 0
DEATH_ENEMY     equ 1
DEATH_PIT       equ 2
DEATH_TIME      equ 3

;----------------------------- physics, 8.8 fixed point (Appendix A.5) -------
ACCEL           equ 0020h           ; 0.125 px/frame per frame
FRICTION        equ 0010h           ; 0.0625
BRAKE           equ 0040h           ; opposite key: brakes faster than friction
MAX_WALK        equ 0180h           ; 1.5
MAX_RUN         equ 0280h           ; 2.5
GRAVITY         equ 0040h           ; 0.25
JUMP_SPEED      equ 0FA80h          ; -5.5
JUMP_CUT        equ 0FE00h          ; -2.0
MAX_FALL        equ 0400h           ; 4.0
STOMP_BOUNCE    equ 0FD00h          ; -3.0
STOMP_BOUNCE_HI equ 0FB00h          ; -5.0 (jump key held while stomping)
GOOMBA_SPEED    equ 0080h           ; 0.5
KOOPA_SPEED     equ 00C0h           ; 0.75
SHELL_SPEED     equ 0300h           ; 3.0
MUSH_SPEED      equ 0100h           ; 1.0

;----------------------------- timing (game runs at 30 frames per second) ----
FPS             equ 30
INVULN_FRAMES   equ 60              ; about 2 seconds of blinking

;----------------------------- game limits (Appendix A.4) --------------------
START_LIVES     equ 3
MAX_LIVES       equ 99
START_TIME      equ 300
COINS_FOR_LIFE  equ 100
SCORE_MAX_HI    equ 000Fh           ; 999,999 = 000F423Fh
SCORE_MAX_LO    equ 423Fh
STOMP_TABLE_LEN equ 10              ; 11th stomp onwards = 1-UP
TIME_BONUS      equ 50              ; points per second left

;----------------------------- colours (default VGA palette indexes) ---------
COL_SKY         equ 78              ; light blue background
COL_BLACK       equ 16              ; real black (index 0 is "transparent")
COL_WHITE       equ 15
COL_YELLOW      equ 44
COL_RED         equ 40
COL_HUD_BG      equ 104             ; dark blue HUD strip
COL_HEART       equ 40              ; red full heart
COL_HEART_EMPTY equ 27              ; grey empty heart

;----------------------------- video and frame buffer -------------------------
VIDEO_SEG       equ 0A000h          ; VGA mode 13h memory
MODE_13H        equ 13h             ; 320x200, 256 colours
MODE_TEXT       equ 03h             ; 80x25 text
FB_PARAS        equ 4000            ; 64000 bytes / 16 = paragraphs to allocate
PROG_PARAS      equ 1000h           ; keep 64 KB for the .COM program itself
HUD_H           equ 16              ; HUD strip height (map row 0)

;--- DrawSprite flags ---
SPR_MIRROR      equ 1               ; draw facing left (flip columns)
SPR_TALL        equ 2               ; 16 x 32 instead of 16 x 16
SPR_HALF        equ 4               ; checkerboard: half transparent

;----------------------------- enemies (Section 5.5) --------------------------
MAX_ENEMIES     equ 8
ENEMY_SIZE      equ 16              ; bytes per enemy record
ENEMY_SHIFT     equ 4               ; index << 4 = record offset
E_NONE          equ 0               ; empty slot / removed
E_GOOMBA        equ 1
E_KOOPA         equ 2

ES_WAIT         equ 0               ; not activated yet (off screen right)
ES_WALK         equ 1               ; walking
ES_FLAT         equ 2               ; stomped Goomba, removed after a while
ES_SHELL        equ 3               ; stationary Koopa shell
ES_SLIDE        equ 4               ; kicked shell

;--- enemy record layout (byte offsets). Same layout for the mushroom. ---
EN_TYPE         equ 0               ; word
EN_STATE        equ 2               ; word
EN_XF           equ 4               ; byte  x fraction   } 3-byte position,
EN_X            equ 5               ; word  x whole px   } see gamedata.inc
EN_YF           equ 7               ; byte
EN_Y            equ 8               ; word
EN_VX           equ 10              ; word  speed, 8.8; its sign = direction
EN_VY           equ 12              ; word
EN_TIMER        equ 14              ; word  flat time / kick grace frames

ENEMY_W         equ 16
ENEMY_H         equ 16
FLAT_FRAMES     equ 30              ; flat Goomba shown about 1 s
KICK_GRACE      equ 8               ; shell ignores Mario for 8 frames
ACTIVATE_X      equ SCREEN_W+TILE_SIZE ; starts walking within 1 tile of screen
REMOVE_X        equ -48             ; removed when its right edge is 32 px
                                    ; left of the screen (screen x < -48)
SHELL_POINTS    equ 500
KICK_POINTS     equ 400

;----------------------------- blocks and items (Section 5.9) ----------------
BRICK_POINTS    equ 50
MUSH_POINTS     equ 1000
COIN_POP_FRAMES equ 16              ; coin rises out of a "?" block
HIT_NOTHING     equ 0               ; HitBlock results
HIT_BUMP        equ 1               ; Small Mario bumped a brick
HIT_BRICK       equ 2               ; brick broken
HIT_COIN        equ 3               ; coin released
HIT_MUSH        equ 4               ; mushroom released

;----------------------------- flag pole --------------------------------------
FLAG_COL        equ 56              ; column of the pole
FLAG_TOP_Y      equ 2*TILE_SIZE     ; flag cloth starts at the top (row 2)

;=============================================================================
; PART 3 CONSTANTS  (keyboard, timer, game states, sequences)
;=============================================================================

;----------------------------- scan codes (Appendix A.3) ---------------------
SC_ESC          equ 01h
SC_P            equ 19h
SC_ENTER        equ 1Ch
SC_LSHIFT       equ 2Ah             ; Left Shift = run
SC_RSHIFT       equ 36h             ; Right Shift also runs (extra, README)
SC_SPACE        equ 39h
SC_LEFT         equ 4Bh
SC_RIGHT        equ 4Dh
SC_UP           equ 48h
SC_DOWN         equ 50h
SC_F1           equ 3Bh             ; debug keys (listed in the README)
SC_F2           equ 3Ch
SC_F3           equ 3Dh
SC_F4           equ 3Eh
SC_PREFIX_E0    equ 0E0h            ; extended-key prefix byte
SC_PREFIX_E1    equ 0E1h            ; Pause key prefix byte
KBD_DATA_PORT   equ 60h
KBD_CTRL_PORT   equ 61h
PIC_CMD_PORT    equ 20h
PIC_EOI         equ 20h

;----------------------------- timer (Module 8) ------------------------------
; The PIT is reprogrammed from 18.2 Hz to 30 Hz so one timer tick = one game
; frame at the FPS used by the physics constants.  1,193,182 / 39,773 = 30 Hz
PIT_DIVISOR     equ 39773
PIT_CTRL_PORT   equ 43h
PIT_CH0_PORT    equ 40h
PIT_MODE_SQUARE equ 36h             ; channel 0, lobyte/hibyte, mode 3
MAX_CATCHUP     equ 4               ; at most 4 logic steps per drawn frame

;----------------------------- game states (Section 5.12) --------------------
ST_TITLE        equ 0
ST_PLAYING      equ 1
ST_PAUSED       equ 2
ST_DYING        equ 3
ST_LIFELOST     equ 4
ST_WIN          equ 5               ; flag slide + walk
ST_COMPLETE     equ 6               ; LEVEL COMPLETE screen
ST_GAMEOVER     equ 7
ST_EXIT         equ 8
NUM_STATES      equ 9

;----------------------------- sequences (Sections 5.8, 5.11) ----------------
DEATH_FRAMES    equ 45              ; death animation: about 1.5 s
DEATH_HOP_VY    equ 0FB00h          ; -5.0 px/frame: rises about 50 px
LIFELOST_FRAMES equ 60              ; life-lost screen: about 2 s
WIN_SLIDE_SPEED equ 3               ; px/frame down the pole
WIN_WALK_FRAMES equ 30              ; walk to the castle: about 1 s
POLE_MARIO_X    equ FLAG_COL*TILE_SIZE-8 ; Mario hangs on the pole here
BASE_FEET_Y     equ 9*TILE_SIZE     ; top of the pole's base block (row 9)
GROUND_FEET_Y   equ 10*TILE_SIZE    ; top of the ground (row 10)
FLAG_END_Y      equ 8*TILE_SIZE    ; flag cloth rests on the lowest pole row
WALK_STEP_X     equ (FLAG_COL+1)*TILE_SIZE ; walking past the base block
