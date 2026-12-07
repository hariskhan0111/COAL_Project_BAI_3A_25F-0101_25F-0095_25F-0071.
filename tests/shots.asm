;=============================================================================
; FILE    : shots.asm   (evidence program, not part of MARIO.COM)
; PURPOSE : Produces the screenshot situations of Section 7.6. Every scene is
;           reached by running the REAL game code (GameTick / GameRender, the
;           same procedures the main loop uses) with scripted key presses,
;           then shown on the real VGA screen. The program then waits for a
;           key (INT 16h); an outside script captures the DOSBox window and
;           sends that key. So each picture is a real DOSBox screenshot of
;           the real game, reached by scripted instead of human input.
; Build   : nasm -f bin -I src\ -I tests\ tests\shots.asm -o SHOTS.COM
;=============================================================================
[org 0x0100]
cpu 186
        jmp  start

%include "modules.inc"
%include "testkit.inc"
%include "simkit.inc"

; Show - draw the current state and wait for a key (the capture script's cue)
Show:
        push ax
        call GameRender
        call CopyBufferToVGA
        xor  ah, ah
        int  16h
        pop  ax
        ret

; Goomba / Koopa helpers: slot, type, x
%macro ENEMY 4                      ; slot, type, x, vx   (standing on the ground)
        push word %1
        push word %2
        push word ES_WALK
        push word %3
        push word 144
        push word %4
        call PlaceEnemy
%endmacro

start:
        call AllocFrameBuffer
        call NewGame
        push word MODE_13H
        call SetVideoMode

;---- 01/02 title ----
        call GoTitle
        call Show
        TAP SC_DOWN
        call Show

;---- 03 gameplay with the full HUD (started from the title with Enter) ----
        call GoTitle
        TAP SC_ENTER
        TICKS 45
        call Show

;---- 04/05 scrolling at two camera positions ----
        call StartPlaying
        PLACE 100, 144
        XKEYDN SC_RIGHT
        TICKS 45
        call Show
        TICKS 40
        call Show
        XKEYUP SC_RIGHT

;---- 06 Super Mario (two hearts) ----
        call StartPlaying
        PLACE 100, 144
        push word FORM_SUPER
        call ChangeForm
        TICKS 5
        call Show

;---- 07 map coin collected ----
        call StartPlaying
        PLACE 300, 120
        TICKS 1
        call Show

;---- 08 coin released by a ? block ----
        call StartPlaying
        PLACE 194, 144
        KEYDN SC_SPACE
        RUNUNTIL score_lo, 200, 40
        TICKS 4
        call Show
        KEYUP SC_SPACE

;---- 09/10 mushroom released, then collected ----
        call StartPlaying
        PLACE 98, 144
        KEYDN SC_SPACE
        TICKS 25
        KEYUP SC_SPACE
        call Show
        XKEYDN SC_RIGHT
        RUNUNTIL mario_form, FORM_SUPER, 200
        XKEYUP SC_RIGHT
        TICKS 3
        call Show

;---- 11 Small Mario bumps a brick (nothing happens) ----
        call StartPlaying
        PLACE 146, 144
        KEYDN SC_SPACE
        TICKS 16
        call Show
        KEYUP SC_SPACE

;---- 12 Super Mario breaks a brick (+50) ----
        call StartPlaying
        PLACE 146, 144
        push word FORM_SUPER
        call ChangeForm
        KEYDN SC_SPACE
        RUNUNTIL score_lo, 50, 40
        TICKS 2
        call Show
        KEYUP SC_SPACE

;---- 13/14 Goomba stomp and the stomp chain ----
        call StartPlaying
        ENEMY 0, E_GOOMBA, 392, 0
        PLACE 392, 100
        mov  word [on_ground], 0
        mov  word [mario_vy], 0200h
        RUNUNTIL score_lo, 100, 40
        call Show
        push word 1
        push word E_GOOMBA
        push word ES_WALK
        push word [mario_x]
        push word 144
        push word 0
        call PlaceEnemy
        RUNUNTIL score_lo, 300, 60
        call Show

;---- 15/16/17 Koopa shell, kicked shell, shell kills a Goomba ----
        call StartPlaying
        ENEMY 0, E_KOOPA, 392, 0
        PLACE 392, 100
        mov  word [on_ground], 0
        mov  word [mario_vy], 0200h
        RUNUNTIL score_lo, 100, 40
        TICKS 2
        call Show
        ENEMY 1, E_GOOMBA, 452, 0
        PLACE 384, 144
        mov  word [stomp_chain], 0
        TICKS 14
        call Show
        RUNUNTIL enemy_table+ENEMY_SIZE+EN_TYPE, E_NONE, 60
        call Show

;---- 18 Super Mario hurt: Small, blinking ----
        call StartPlaying
        PLACE 392, 144
        push word FORM_SUPER
        call ChangeForm
        ENEMY 0, E_GOOMBA, 402, 0
        TICKS 1
h_wait: TICKS 1
        call MarioVisible
        cmp  ax, 0
        je   h_wait
        call Show

;---- 19 dying by an enemy (hop) ----
        call StartPlaying
        PLACE 392, 144
        ENEMY 0, E_GOOMBA, 402, 0
        TICKS 13
        call Show

;---- 20/21 dying by a pit, then the life-lost screen ----
        call StartPlaying
        PLACE 356, 144
        TICKS 14
        call Show
        RUNUNTIL game_state, ST_LIFELOST, 150
        TICKS 5
        call Show

;---- 22/23 flag pole touched high and low ----
        call StartPlaying
        mov  word [time_left], 187
        PLACE 890, 40
        mov  word [on_ground], 0
        TICKS 3
        call Show
        call StartPlaying
        mov  word [time_left], 187
        PLACE 890, 120
        mov  word [on_ground], 0
        TICKS 3
        call Show

;---- 24 level complete with the time bonus ----
        call StartPlaying
        mov  word [time_left], 187
        PLACE 890, 40
        mov  word [on_ground], 0
        RUNUNTIL game_state, ST_COMPLETE, 300
        TICKS 3
        call Show

;---- 25 pause ----
        call StartPlaying
        PLACE 100, 144
        XKEYDN SC_RIGHT
        TICKS 20
        TAP SC_P
        TICKS 2
        call Show
        XKEYUP SC_RIGHT

;---- 26 game over ----
        call StartPlaying
        mov  word [lives], 1
        mov  word [score_lo], 12340
        PLACE 392, 144
        ENEMY 0, E_GOOMBA, 402, 0
        RUNUNTIL game_state, ST_GAMEOVER, 200
        TICKS 4
        call Show

;---- 27 hurry: time below 100 ----
        call StartPlaying
        mov  word [time_left], 95
        PLACE 100, 144
        TICKS 3
        call Show

        push word MODE_TEXT
        call SetVideoMode
        call FreeFrameBuffer
        mov  ax, 4C00h
        int  21h

%include "data_all.inc"
