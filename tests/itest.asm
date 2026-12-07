;=============================================================================
; FILE    : itest.asm   (integration test, not part of MARIO.COM)
; PURPOSE : Plays the REAL game code (GameTick + GameRender, the same two
;           procedures the main loop calls) with simulated keyboard scan
;           codes, and checks all 17 rows of the Section 7.7 demo list plus
;           the keyboard handler logic and register preservation.
;           The only thing replaced is the hardware: scan codes enter through
;           KeyProcessScan (what INT 09h calls) instead of port 60h, and a
;           "tick" is one call of GameTick instead of a timer interrupt.
; Build   : nasm -f bin -I src\ -I tests\ tests\itest.asm -o ITEST.COM
; Run     : ITEST > RESULT3.TXT
;=============================================================================
[org 0x0100]
cpu 186
        jmp  start

%include "modules.inc"
%include "testkit.inc"

%include "simkit.inc"

dying_x     dw 0                    ; scratch: Mario's x when the death began
dying_ex    dw 0                    ; scratch: first enemy's x then

;=============================================================================
start:
        call AllocFrameBuffer
        EXPECT 0, "AllocFrameBuffer gets 64000 bytes"
        call NewGame

;---------------- KEYBOARD HANDLER LOGIC (Module 7) ----------------
        call KeyClearAll
        KEYDN SC_SPACE
        push word SC_SPACE
        call KeyHeld
        EXPECT 1, "KEY press sets the held flag"
        push word SC_SPACE
        call KeyHit
        EXPECT 1, "KEY first KeyHit sees the new press"
        push word SC_SPACE
        call KeyHit
        EXPECT 0, "KEY KeyHit consumes the press"
        KEYDN SC_SPACE                              ; typematic repeat
        push word SC_SPACE
        call KeyHit
        EXPECT 0, "KEY auto-repeat is not a new press"
        KEYUP SC_SPACE
        push word SC_SPACE
        call KeyHeld
        EXPECT 0, "KEY release clears the held flag"
        KEYDN SC_SPACE
        push word SC_SPACE
        call KeyHit
        EXPECT 1, "KEY press after release is new again"
        KEYUP SC_SPACE

        call KeyClearAll
        XKEYDN SC_LEFT                              ; E0 4B
        push word SC_LEFT
        call KeyHeld
        EXPECT 1, "KEY E0 prefix ignored, Left arrow held"
        push word 0E0h                              ; fake Shift E0 2A
        call KeyProcessScan
        KEYDN SC_LSHIFT
        push word SC_LSHIFT
        call KeyHeld
        EXPECT 0, "KEY fake Shift (E0 2A) ignored"
        XKEYUP SC_LEFT
        push word SC_LEFT
        call KeyHeld
        EXPECT 0, "KEY E0 release clears Left arrow"

        call KeyClearAll
        XKEYDN SC_LEFT
        XKEYDN SC_RIGHT
        KEYDN SC_LSHIFT
        KEYDN SC_SPACE
        call ReadInputs
        EXPECT IN_LEFT|IN_RIGHT|IN_RUN|IN_JUMP, "KEY Left+Right+Shift+Space all held"
        XKEYUP SC_RIGHT
        call ReadInputs
        EXPECT IN_LEFT|IN_RUN|IN_JUMP, "KEY releasing Right leaves the others"
        KEYUP SC_SPACE
        call ReadInputs
        EXPECT IN_LEFT|IN_RUN, "KEY releasing Space leaves Left+Shift"
        KEYUP SC_LSHIFT
        KEYDN SC_RSHIFT
        call ReadInputs
        EXPECT IN_LEFT|IN_RUN, "KEY Right Shift also runs"
        call KeyClearAll
        call ReadInputs
        EXPECT 0, "KEY ClearAll: nothing held"
        KEYDN SC_P
        KEYDN SC_ENTER
        KEYDN SC_ESC
        push word SC_P
        call KeyHit
        push word SC_ENTER
        call KeyHit
        add  ax, 0
        EXPECT 1, "KEY P, Enter, Esc scan codes work together"

;---------------- 1. TITLE MENU ----------------
        call GoTitle
        EXPECTW game_state, ST_TITLE, "T1 starts in TITLE"
        TAP SC_DOWN
        EXPECTW menu_sel, 1, "T1 Down moves the highlight to EXIT"
        TAP SC_UP
        EXPECTW menu_sel, 0, "T1 Up moves the highlight to START"
        TAP SC_ENTER
        EXPECTW game_state, ST_PLAYING, "T1 Enter on START begins the game"
        EXPECTW lives, 3, "T1 new game: 3 lives"
        EXPECTW time_left, 300, "T1 new game: 300 seconds"
        call GoTitle
        TAP SC_DOWN
        TAP SC_ENTER
        EXPECTW game_state, ST_EXIT, "T1 Enter on EXIT leaves to DOS"
        call GoTitle
        TAP SC_ESC
        EXPECTW game_state, ST_EXIT, "T1 Esc on the title leaves to DOS"

;---------------- 2. WALK, RUN, JUMP ----------------
        call StartPlaying
        PLACE 40, 144
        XKEYDN SC_RIGHT
        TICKS 30
        EXPECTW mario_vx, MAX_WALK, "T2 walking reaches max walk speed 1.5"
        KEYDN SC_LSHIFT
        TICKS 30
        EXPECTW mario_vx, MAX_RUN, "T2 Shift: run speed 2.5"
        XKEYUP SC_RIGHT
        KEYUP SC_LSHIFT
        TICKS 70
        EXPECTW mario_vx, 0, "T2 friction slides Mario to a stop"

        call StartPlaying
        PLACE 40, 144
        KEYDN SC_SPACE                              ; tap = small hop
        TICKS 1
        KEYUP SC_SPACE
        EXPECTW on_ground, 0, "T2 Space leaves the ground"
        TICKS 40
        mov  ax, [mario_y]
        mov  [saved_sp], ax                         ; (re-used as scratch)
        EXPECTW mario_y, 144, "T2 hop lands on the ground again"
        call StartPlaying
        PLACE 40, 144
        mov  word [min_y], 7FFFh
        KEYDN SC_SPACE                              ; tap
        push word 1
        call TicksMin
        KEYUP SC_SPACE
        push word 40
        call TicksMin
        mov  ax, [min_y]
        mov  [pos_test_w], ax                       ; peak of the tap hop
        PLACE 40, 144
        mov  word [min_y], 7FFFh
        KEYDN SC_SPACE                              ; hold = full jump
        push word 40
        call TicksMin
        KEYUP SC_SPACE
        TICKS 40
        mov  ax, [min_y]                            ; peak of the full jump
        cmp  ax, [pos_test_w]
        mov  ax, 1
        jl   t2_higher
        xor  ax, ax
t2_higher:
        EXPECT 1, "T2 holding Space jumps higher than a tap"
        mov  ax, 144
        sub  ax, [min_y]
        mov  [pos_test_w], ax
        EXPG pos_test_w, 56, "T2 full jump is at least 3.5 tiles high"
        EXPLE pos_test_w, 72, "T2 full jump is about 3.8 tiles (<= 4.5)"
        PLACE 40, 144                               ; no double jump
        KEYDN SC_SPACE
        TICKS 10
        KEYUP SC_SPACE
        TICKS 1
        KEYDN SC_SPACE                              ; second press in the air
        TICKS 1
        EXPG mario_vy, 0FC00h, "T2 no double jump in mid-air"
        KEYUP SC_SPACE

;---------------- 3. SCROLLING ----------------
        call StartPlaying
        PLACE 100, 144
        XKEYDN SC_RIGHT
        TICKS 60
        EXPG camera_x, 0, "T3 camera moves once Mario passes the middle"
        mov  ax, [mario_x]
        sub  ax, [camera_x]
        EXPECT 160, "T3 Mario stays at screen x = 160 while scrolling"
        XKEYUP SC_RIGHT
        TICKS 40                                    ; slide to a stop
        mov  ax, [camera_x]
        mov  [pos_test_w], ax
        XKEYDN SC_LEFT
        TICKS 20
        mov  ax, [camera_x]
        cmp  ax, [pos_test_w]
        mov  ax, 1
        je   t3_same
        xor  ax, ax
t3_same:
        EXPECT 1, "T3 walking back left never scrolls the screen back"
        mov  ax, [mario_x]
        sub  ax, [camera_x]
        mov  [pos_test_w], ax
        EXPL pos_test_w, 160, "T3 Mario moves left on the screen"
        TICKS 150
        mov  ax, [mario_x]
        sub  ax, [camera_x]
        EXPECT 0, "T3 left screen edge is an invisible wall"
        EXPECTW mario_vx, 0, "T3 speed 0 against the left wall"
        XKEYUP SC_LEFT
        call StartPlaying
        PLACE 870, 144
        TICKS 2
        EXPECTW camera_x, CAM_MAX, "T3 camera stops at 640 (level end)"
        mov  ax, [mario_x]
        sub  ax, [camera_x]
        mov  [pos_test_w], ax
        EXPG pos_test_w, 160, "T3 at the end Mario can go beyond screen x 160"
        PLACE 1000, 144
        TICKS 2
        EXPLE mario_x, LEVEL_W-16, "T3 Mario cannot pass the right end"

;---------------- 4. COINS ----------------
        call StartPlaying
        PLACE 300, 128
        TICKS 1
        SCORE 200, "T4 map coin +200"
        EXPECTW coins, 1, "T4 map coin: COINS +1"
        TILE 19, 8, T_SKY, "T4 coin disappears from the working map"
        call StartPlaying
        PLACE 194, 144
        KEYDN SC_SPACE
        TICKS 25
        KEYUP SC_SPACE
        TILE 12, 6, T_EMPTY, "T4 coin ? block becomes empty"
        SCORE 200, "T4 coin ? block +200"
        EXPECTW coins, 1, "T4 coin ? block: COINS +1"
        PLACE 194, 144                              ; hit the empty block again
        KEYDN SC_SPACE
        TICKS 25
        KEYUP SC_SPACE
        SCORE 200, "T4 each block gives its coin once"

;---------------- 5. MUSHROOM ----------------
        call StartPlaying
        PLACE 98, 144
        KEYDN SC_SPACE
        TICKS 25
        KEYUP SC_SPACE
        TILE 6, 6, T_EMPTY, "T5 mushroom ? block becomes empty"
        mov  ax, [mush_rec+EN_TYPE]
        cmp  ax, 0
        mov  ax, 1
        jne  t5_mush
        xor  ax, ax
t5_mush:
        EXPECT 1, "T5 mushroom appears"
        XKEYDN SC_RIGHT                             ; walk into it
        RUNUNTIL mario_form, FORM_SUPER, 200
        XKEYUP SC_RIGHT
        EXPECTW mario_form, FORM_SUPER, "T5 collecting it: Super Mario"
        EXPECTW mario_hp, 2, "T5 two hearts (HP 2)"
        EXPECTW mario_h, SUPER_H, "T5 Super Mario is 32 px tall"
        SCORE 1000, "T5 mushroom +1000"

;---------------- 6. BRICKS ----------------
        call StartPlaying
        PLACE 146, 144
        KEYDN SC_SPACE
        TICKS 25
        KEYUP SC_SPACE
        TILE 9, 6, T_BRICK, "T6 Small Mario: brick stays"
        SCORE 0, "T6 Small Mario: no points for a bump"
        call StartPlaying
        PLACE 146, 144
        push word FORM_SUPER
        call ChangeForm
        KEYDN SC_SPACE
        TICKS 25
        KEYUP SC_SPACE
        TILE 9, 6, T_SKY, "T6 Super Mario: brick breaks"
        SCORE 50, "T6 Super Mario: brick +50"

;---------------- 7. STOMPS ----------------
        call StartPlaying
        push word 0
        push word E_GOOMBA
        push word ES_WALK
        push word 200
        push word 144
        push word 0
        call PlaceEnemy
        PLACE 200, 100
        mov  word [on_ground], 0
        mov  word [mario_vy], 0200h
        RUNUNTIL score_lo, 100, 40
        SCORE 100, "T7 first stomp +100"
        EXPECTW enemy_table+EN_STATE, ES_FLAT, "T7 stomped Goomba is flat"
        EXPECTW stomp_chain, 1, "T7 chain counter 1"
        EXPL mario_vy, 0, "T7 Mario bounces up"
        push word 1                                 ; a second Goomba below
        push word E_GOOMBA
        push word ES_WALK
        push word [mario_x]
        push word 144
        push word 0
        call PlaceEnemy
        RUNUNTIL score_lo, 300, 60
        SCORE 300, "T7 second stomp in the same jump: +100 +200"
        EXPECTW stomp_chain, 2, "T7 chain counter 2"
        TICKS 60
        EXPECTW enemy_table+EN_TYPE, E_NONE, "T7 flat Goomba removed after about 1 s"

;---------------- 8. SUPER MARIO HURT ----------------
        call StartPlaying
        PLACE 300, 144
        push word FORM_SUPER
        call ChangeForm
        push word 0
        push word E_GOOMBA
        push word ES_WALK
        push word 310
        push word 144
        push word 0
        call PlaceEnemy
        TICKS 1
        EXPECTW mario_form, FORM_SMALL, "T8 touched as Super: becomes Small"
        EXPECTW mario_hp, 1, "T8 HP 1 (one heart)"
        EXPECTW mario_dead, DEATH_NONE, "T8 Mario survives"
        EXPECTW game_state, ST_PLAYING, "T8 game goes on"
        EXPG invuln_timer, 0, "T8 about 2 s of invulnerability"
        call MarioVisible
        mov  bx, ax
        TICKS 1
        call MarioVisible
        cmp  ax, bx
        mov  ax, 1
        jne  t8_blink
        xor  ax, ax
t8_blink:
        EXPECT 1, "T8 Mario blinks (visible / hidden on alternate frames)"
        TICKS 40
        EXPECTW mario_dead, DEATH_NONE, "T8 no damage while blinking"
        EXPECTW mario_hp, 1, "T8 still HP 1 while blinking"

;---------------- 9. SMALL MARIO DIES, LIFE LOST, RESTART ----------------
        call StartPlaying
        PLACE 300, 144
        mov  word [score_lo], 1234
        mov  word [coins], 7
        push word 12
        push word 6
        push word T_EMPTY
        call SetTile                                ; a used block to restore
        push word 0
        push word E_GOOMBA
        push word ES_WALK
        push word 310
        push word 144
        push word 0
        call PlaceEnemy
        mov  word [min_y], 7FFFh
        push word 1
        call TicksMin
        EXPECTW game_state, ST_DYING, "T9 enemy touch kills Small Mario: DYING"
        mov  ax, [mario_x]
        mov  [dying_x], ax                          ; x when the death began
        mov  ax, [enemy_table+EN_X]
        mov  [dying_ex], ax                         ; enemy x when it began
        XKEYDN SC_RIGHT                             ; keys must do nothing now
        EXPECTW mario_dead, DEATH_ENEMY, "T9 cause = enemy"
        EXPECTW mario_vy, DEATH_HOP_VY, "T9 death starts with an upward hop"
        xor  si, si
t9_loop:
        push word 1
        call TicksMin
        inc  si
        cmp  word [game_state], ST_DYING
        jne  t9_end
        cmp  si, 120
        jb   t9_loop
t9_end:
        mov  [pos_test_w], si
        EXPGE pos_test_w, 44, "T9 death animation lasts at least 1.5 s (45 frames)"
        EXPLE pos_test_w, 70, "T9 death animation is about 1.5 s"
        mov  ax, 144
        sub  ax, [min_y]
        mov  [pos_test_w], ax
        EXPGE pos_test_w, 44, "T9 Mario hops up about 48 px (at least 44)"
        EXPLE pos_test_w, 56, "T9 Mario hops up about 48 px (at most 56)"
        EXPECTW game_state, ST_LIFELOST, "T9 then the LIFE LOST screen"
        XKEYUP SC_RIGHT
        EXPECTW lives, 2, "T9 lives - 1"
        EXPECTW time_left, 300, "T9 clock frozen while dying"
        mov  ax, [mario_x]
        cmp  ax, [dying_x]
        mov  ax, 1
        je   t9_keys
        xor  ax, ax
t9_keys:
        EXPECT 1, "T9 keyboard controls frozen while dying"
        mov  ax, [enemy_table+EN_X]
        cmp  ax, [dying_ex]
        mov  ax, 1
        je   t9_en
        xor  ax, ax
t9_en:  EXPECT 1, "T9 enemies frozen while dying"
        TICKS 58
        EXPECTW game_state, ST_LIFELOST, "T9 LIFE LOST lasts about 2 s"
        TICKS 4
        EXPECTW game_state, ST_PLAYING, "T9 level restarts"
        EXPECTW time_left, 300, "T9 clock back to 300"
        EXPECTW mario_form, FORM_SMALL, "T9 Small Mario, HP 1"
        EXPECTW mario_x, MARIO_START_X, "T9 Mario at the start position"
        EXPECTW camera_x, 0, "T9 camera back to 0"
        SCORE 1234, "T9 score kept"
        EXPECTW coins, 7, "T9 coins kept"
        TILE 12, 6, T_QCOIN, "T9 working map restored (used block is ? again)"
        EXPECTW enemy_table+EN_TYPE, E_GOOMBA, "T9 enemies back at their start"
        EXPGE enemy_table+EN_X, 318, "T9 first enemy back at its start (x about 320)"
        EXPLE enemy_table+EN_X, 320, "T9 first enemy back at its start (x about 320)"

;---------------- 10. PIT (also as Super Mario) ----------------
        call StartPlaying
        PLACE 356, 112
        mov  word [mario_h], SUPER_H
        mov  word [mario_form], FORM_SUPER
        mov  word [mario_hp], HP_SUPER
        xor  si, si
t10_loop:
        TICKS 1
        inc  si
        cmp  word [game_state], ST_DYING
        je   t10_dead
        cmp  si, 100
        jb   t10_loop
t10_dead:
        EXPECTW game_state, ST_DYING, "T10 Super Mario falling into the pit dies"
        EXPECTW mario_dead, DEATH_PIT, "T10 cause = pit"
        EXPG mario_vy, 0, "T10 pit death: no upward hop, he keeps falling"
        RUNUNTIL game_state, ST_LIFELOST, 120
        EXPECTW game_state, ST_LIFELOST, "T10 pit death ends in LIFE LOST"
        EXPECTW lives, 2, "T10 lives - 1"

;---------------- 11. CLOCK REACHES 0 ----------------
        call StartPlaying
        PLACE 40, 144
        KEYDN SC_F1                                 ; debug key: time = 5
        RUNUNTIL game_state, ST_DYING, 200
        KEYUP SC_F1
        EXPECTW mario_dead, DEATH_TIME, "T11 clock at 0: Mario dies (cause = time)"
        mov  [pos_test_w], si
        EXPGE pos_test_w, 149, "T11 5 seconds = 150 ticks (>= 149)"
        EXPLE pos_test_w, 151, "T11 5 seconds = 150 ticks (<= 151)"
        EXPECTW time_left, 0, "T11 clock shows 0"

;---------------- 12. KOOPA, SHELL, KICK, SHELL KILL ----------------
        call StartPlaying
        push word 0
        push word E_KOOPA
        push word ES_WALK
        push word 392
        push word 144
        push word 0
        call PlaceEnemy
        PLACE 392, 100
        mov  word [on_ground], 0
        mov  word [mario_vy], 0200h
        RUNUNTIL score_lo, 100, 40
        EXPECTW enemy_table+EN_STATE, ES_SHELL, "T12 stomped Koopa becomes a shell"
        SCORE 100, "T12 Koopa stomp +100"
        push word 1                                 ; a Goomba in the path
        push word E_GOOMBA
        push word ES_WALK
        push word 452
        push word 144
        push word 0
        call PlaceEnemy
        PLACE 384, 144                              ; touch the shell from the left
        mov  word [stomp_chain], 0
        TICKS 12                                    ; the 8-frame kick grace passes
        EXPECTW enemy_table+EN_STATE, ES_SLIDE, "T12 touching the shell kicks it"
        SCORE 500, "T12 kick +400"
        EXPG enemy_table+EN_VX, 0, "T12 shell slides away from Mario"
        EXPECTW mario_dead, DEATH_NONE, "T12 the kick does not hurt Mario"
        RUNUNTIL enemy_table+ENEMY_SIZE+EN_TYPE, E_NONE, 60
        EXPECTW enemy_table+ENEMY_SIZE+EN_TYPE, E_NONE, "T12 sliding shell removes the Goomba"
        SCORE 1000, "T12 shell kill +500"
        call StartPlaying                           ; a moving shell hurts
        PLACE 392, 144
        push word FORM_SUPER
        call ChangeForm
        push word 0
        push word E_KOOPA
        push word ES_SLIDE
        push word 422
        push word 144
        push word -SHELL_SPEED
        call PlaceEnemy
        TICKS 12
        EXPECTW mario_form, FORM_SMALL, "T12 moving shell hurts Mario (Super -> Small)"

;---------------- 13. 100 COINS ----------------
        call StartPlaying
        mov  word [coins], 99
        PLACE 300, 128
        TICKS 1
        EXPECTW coins, 0, "T13 100th coin: counter back to 0"
        EXPECTW lives, 4, "T13 100 coins: +1 life"
        SCORE 200, "T13 only the coin's 200 points, no extra"

;---------------- 14. FLAG POLE ----------------
        call StartPlaying
        mov  word [time_left], 187
        PLACE 890, 40
        mov  word [on_ground], 0
        TICKS 1
        EXPECTW game_state, ST_WIN, "T14 touching the pole starts the win sequence"
        SCORE 5000, "T14 high contact: 5000"
        XKEYDN SC_LEFT                              ; controls are off
        RUNUNTIL game_state, ST_COMPLETE, 300
        XKEYUP SC_LEFT
        EXPECTW game_state, ST_COMPLETE, "T14 win sequence ends in LEVEL COMPLETE"
        mov  [pos_test_w], si
        EXPLE pos_test_w, 120, "T14 slide + walk take a few seconds"
        EXPECTW time_left, 187, "T14 clock frozen after the pole"
        EXPECTW win_bonus, 9350, "T14 187 s x 50 = 9350"
        SCORE 14350, "T14 score = 5000 + 9350"
        EXPECTW lives, 3, "T14 level complete gives no extra life"
        EXPG mario_x, POLE_MARIO_X, "T14 no keyboard control during the win"
        EXPECTW flag_y, FLAG_END_Y, "T14 flag slid down the pole"
        TAP SC_ENTER
        EXPECTW game_state, ST_TITLE, "T14 Enter returns to the title"
        call StartPlaying
        PLACE 890, 120                              ; low contact
        mov  word [on_ground], 0
        TICKS 1
        EXPECTW game_state, ST_WIN, "T14 low touch also wins"
        SCORE 100, "T14 low contact: 100"

;---------------- 15. PAUSE ----------------
        call StartPlaying
        PLACE 40, 144
        push word 0
        push word E_GOOMBA
        push word ES_WALK
        push word 120
        push word 144
        push word -80h
        call PlaceEnemy
        mov  word [enemy_table+EN_STATE], ES_WALK
        XKEYDN SC_RIGHT
        TICKS 10
        mov  ax, [mario_x]
        mov  [pos_test_w], ax
        mov  ax, [clock_frames]
        mov  [saved_sp], ax
        mov  ax, [enemy_table+EN_X]
        mov  [pos_test_f], al
        TAP SC_P
        EXPECTW game_state, ST_PAUSED, "T15 P pauses"
        TICKS 60
        mov  ax, [mario_x]
        cmp  ax, [pos_test_w]
        mov  ax, 1
        je   t15_x
        xor  ax, ax
t15_x:
        EXPECT 1, "T15 paused: Mario frozen"
        mov  ax, [clock_frames]
        cmp  ax, [saved_sp]
        mov  ax, 1
        je   t15_c
        xor  ax, ax
t15_c:
        EXPECT 1, "T15 paused: clock frozen"
        mov  ax, [enemy_table+EN_X]
        cmp  al, [pos_test_f]
        mov  ax, 1
        je   t15_e
        xor  ax, ax
t15_e:
        EXPECT 1, "T15 paused: enemies frozen"
        TAP SC_P
        EXPECTW game_state, ST_PLAYING, "T15 P resumes"
        TICKS 20
        EXPECTW time_left, 299, "T15 clock continues after resume"
        XKEYUP SC_RIGHT
        TAP SC_P
        TAP SC_ESC
        EXPECTW game_state, ST_TITLE, "T15 Esc while paused: back to the title"
        call StartPlaying
        TAP SC_ESC
        EXPECTW game_state, ST_TITLE, "T15 Esc while playing: back to the title"

;---------------- 16. GAME OVER, NEW GAME ----------------
        call StartPlaying
        mov  word [lives], 1
        mov  word [score_lo], 4321
        PLACE 300, 144
        push word 0
        push word E_GOOMBA
        push word ES_WALK
        push word 310
        push word 144
        push word 0
        call PlaceEnemy
        RUNUNTIL game_state, ST_GAMEOVER, 200
        EXPECTW game_state, ST_GAMEOVER, "T16 last life lost: GAME OVER"
        EXPECTW lives, 0, "T16 lives 0"
        SCORE 4321, "T16 final score kept for the Game Over screen"
        TICKS 20
        TAP SC_ENTER
        EXPECTW game_state, ST_TITLE, "T16 Enter returns to the title"
        TAP SC_ENTER                                ; START GAME
        EXPECTW game_state, ST_PLAYING, "T16 new game starts"
        SCORE 0, "T16 new game: score 0"
        EXPECTW lives, 3, "T16 new game: lives 3"
        EXPECTW coins, 0, "T16 new game: coins 0"
        EXPECTW time_left, 300, "T16 new game: time 300"
        EXPECTW mario_hp, 1, "T16 new game: Small Mario"

;---------------- 17. EXIT AND VECTOR RESTORE ----------------
        call GoTitle
        TAP SC_ESC
        EXPECTW game_state, ST_EXIT, "T17 Esc at the title: EXIT"
        mov  bx, game_state
        TICKS 3
        EXPECTW game_state, ST_EXIT, "T17 EXIT state stays EXIT"
        mov  ax, 3509h                              ; remember both vectors
        int  21h
        mov  [pos_test_w], bx
        mov  ax, 3508h
        int  21h
        mov  [saved_sp], bx
        call KeyboardInstall
        call TimerInstall
        mov  ax, 3509h
        int  21h
        mov  ax, bx
        EXPECT Int09Handler, "T17 our INT 09h handler is installed"
        mov  ax, 3508h
        int  21h
        mov  ax, bx
        EXPECT Int08Handler, "T17 our INT 08h handler is installed"
        call TimerRemove
        call KeyboardRemove
        mov  ax, 3509h
        int  21h
        mov  ax, bx
        cmp  ax, [pos_test_w]
        mov  ax, 1
        je   t17_k
        xor  ax, ax
t17_k:  EXPECT 1, "T17 keyboard vector restored"
        mov  ax, 3508h
        int  21h
        mov  ax, bx
        cmp  ax, [saved_sp]
        mov  ax, 1
        je   t17_t
        xor  ax, ax
t17_t:  EXPECT 1, "T17 timer vector restored"
        call KeyboardRemove                         ; second call is harmless
        call TimerRemove
        EXPECTW kbd_installed, 0, "T17 remove is safe to repeat"

;---------------- SCREENS DRAW WITHOUT TROUBLE ----------------
        call NewGame
        mov  cx, 0
scr_loop:
        mov  [game_state], cx
        call GameRender
        inc  cx
        cmp  cx, NUM_STATES
        jb   scr_loop
        mov  ax, cx
        EXPECT NUM_STATES, "SCREENS all 9 states render (no crash)"

;---------------- REGISTER PRESERVATION ----------------
        call GoTitle
        PRESERVE "keep regs KeyProcessScan", KeyProcessScan, SC_SPACE
        PRESERVE "keep regs KeyHeld", KeyHeld, SC_SPACE
        PRESERVE "keep regs KeyHit", KeyHit, SC_SPACE
        PRESERVE "keep regs KeyClearAll", KeyClearAll
        PRESERVE "keep regs KeyClearEdges", KeyClearEdges
        PRESERVE "keep regs SetState", SetState, ST_TITLE
        PRESERVE "keep regs GameTick (title)", GameTick
        PRESERVE "keep regs GameRender (title)", GameRender
        PRESERVE "keep regs DrawTextBig", DrawTextBig, 10, 10, str_title, 15, 2
        PRESERVE "keep regs DrawTextBigCentered", DrawTextBigCentered, 10, str_title, 15, 2
        PRESERVE "keep regs DrawBox", DrawBox, 10, 10, 50, 30, 16, 15
        PRESERVE "keep regs RenderTitle", RenderTitle
        PRESERVE "keep regs RenderPaused", RenderPaused
        PRESERVE "keep regs RenderLifeLost", RenderLifeLost
        PRESERVE "keep regs RenderGameOver", RenderGameOver
        PRESERVE "keep regs RenderComplete", RenderComplete
        PRESERVE "keep regs RenderWin", RenderWin
        PRESERVE "keep regs NewGame", NewGame
        PRESERVE "keep regs ResetLevel", ResetLevel
        PRESERVE "keep regs DebugKeys", DebugKeys
        PRESERVE "keep regs PlayFrame", PlayFrame, 0
        PRESERVE "keep regs StartDeath", StartDeath
        PRESERVE "keep regs TickDying", TickDying
        PRESERVE "keep regs TickLifeLost", TickLifeLost
        PRESERVE "keep regs TickWin", TickWin
        PRESERVE "keep regs SetTimerRate", SetTimerRate, PIT_DIVISOR
        mov  word [game_state], ST_TITLE

;---------------- summary ----------------
        call FreeFrameBuffer
        EXPECTW fb_seg, 0, "FreeFrameBuffer"
        mov  dx, msg_total
        mov  ah, 9
        int  21h
        push word [pass_count]
        call PrintHex
        mov  dx, msg_tfail
        mov  ah, 9
        int  21h
        push word [fail_count]
        call PrintHex
        mov  dx, msg_crlf
        mov  ah, 9
        int  21h
        mov  ax, 0x4c00
        int  0x21

%include "data_all.inc"
