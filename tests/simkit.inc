;=============================================================================
; FILE    : simkit.inc  (test programs only, not part of MARIO.COM)
; PURPOSE : helpers for driving the real game code without hardware:
;           macros that feed scan codes to KeyProcessScan (what INT 09h
;           calls), run game ticks (what the timer loop does) and assert
;           values. Used by itest.asm and shots.asm. Needs testkit.inc first.
;=============================================================================
;------------------------------ macros ---------------------------------------
%macro KEYDN 1                      ; scan code arrives: key pressed
        push word %1
        call KeyProcessScan
%endmacro
%macro KEYUP 1                      ; scan code with bit 7: key released
        push word (%1)|80h
        call KeyProcessScan
%endmacro
%macro XKEYDN 1                     ; extended key: E0 prefix, then the code
        push word 0E0h
        call KeyProcessScan
        KEYDN %1
%endmacro
%macro XKEYUP 1
        push word 0E0h
        call KeyProcessScan
        KEYUP %1
%endmacro
%macro TICKS 1                      ; n game ticks (logic + render)
        push word %1
        call Ticks
%endmacro
%macro TAP 1                        ; press, one tick, release
        KEYDN %1
        TICKS 1
        KEYUP %1
%endmacro
%macro PLACE 2                      ; Mario standing at x,y, camera 0
        mov  word [mario_x], %1
        mov  byte [mario_xf], 0
        mov  word [mario_y], %2
        mov  byte [mario_yf], 0
        mov  word [mario_vx], 0
        mov  word [mario_vy], 0
        mov  word [on_ground], 1
        mov  word [jump_prev], 0
        mov  word [camera_x], 0
%endmacro
%macro EXPG 3                       ; signed word [var] > value
        mov  ax, 1
        cmp  word [%1], %2
        jg   %%ok
        xor  ax, ax
%%ok:   EXPECT 1, %3
%endmacro
%macro EXPL 3                       ; signed word [var] < value
        mov  ax, 1
        cmp  word [%1], %2
        jl   %%ok
        xor  ax, ax
%%ok:   EXPECT 1, %3
%endmacro
%macro EXPGE 3
        mov  ax, 1
        cmp  word [%1], %2
        jge  %%ok
        xor  ax, ax
%%ok:   EXPECT 1, %3
%endmacro
%macro EXPLE 3
        mov  ax, 1
        cmp  word [%1], %2
        jle  %%ok
        xor  ax, ax
%%ok:   EXPECT 1, %3
%endmacro
%macro TILE 4                       ; tile (col,row) of the working map == code
        push word %1*TILE_SIZE
        push word %2*TILE_SIZE
        call GetTile
        EXPECT %3, %4
%endmacro
%macro SCORE 2
        EXPECTW score_lo, %1, %2
%endmacro
%macro RUNUNTIL 3                   ; tick until [var] == value (max ticks)
        xor  si, si                 ; SI = ticks used afterwards
%%l:    TICKS 1
        inc  si
        cmp  word [%1], %2
        je   %%d
        cmp  si, %3
        jb   %%l
%%d:
%endmacro

;------------------------------ helpers --------------------------------------
; Ticks(n) - n x (GameTick + GameRender), like the main loop
Ticks:
        push bp
        mov  bp, sp
        push cx
        mov  cx, [bp+4]
tk_l:   call GameTick
        call GameRender
        loop tk_l
        pop  cx
        pop  bp
        ret  2

; TicksMin(n) - like Ticks, and min_y = highest point reached by Mario
TicksMin:
        push bp
        mov  bp, sp
        push cx
        mov  cx, [bp+4]
tm_l:   call GameTick
        call GameRender
        mov  ax, [mario_y]
        cmp  ax, [min_y]
        jge  tm_n
        mov  [min_y], ax
tm_n:   loop tm_l
        pop  cx
        pop  bp
        ret  2

; StartPlaying - a clean new game in the PLAYING state, empty enemy table
StartPlaying:
        call KeyClearAll
        call NewGame
        call ClearEnemies
        push word ST_PLAYING
        call SetState
        mov  word [min_y], 7FFFh
        ret

; GoTitle - back to the title screen with nothing pressed
GoTitle:
        call KeyClearAll
        push word ST_TITLE
        call SetState
        mov  word [menu_sel], 0
        ret

;=============================================================================
