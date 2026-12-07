;=============================================================================
; FILE    : game.asm         (Modules 14 and 15: states, death, win, restart)
; PURPOSE : The game state machine of Section 5.12. game_state selects one
;           TICK procedure (logic, called once per timer tick) and one RENDER
;           procedure (screens.asm) through two jump tables (engdata.inc).
;
;   TITLE      menu: Up/Down, Enter, Esc                -> PLAYING / EXIT
;   PLAYING    Section 5.13 frame order                 -> PAUSED, DYING,
;                                                          WIN, TITLE (Esc)
;   PAUSED     everything frozen, P resumes             -> PLAYING / TITLE
;   DYING      death animation (1.5 s)                  -> LIFELOST / GAMEOVER
;   LIFELOST   "WORLD 1-1 x lives" for 2 s, level reset -> PLAYING
;   WIN        slide down the pole, walk away           -> COMPLETE
;   COMPLETE   score + time bonus, Enter                -> TITLE
;   GAMEOVER   final score, Enter                       -> TITLE
;   EXIT       the main loop leaves and restores DOS
;
; CALLING : parameters on the stack, registers preserved (AX = result).
;=============================================================================

;-----------------------------------------------------------------------------
; GameTick
; Purpose : one logic step of the current state (jump table indexed by state)
; Inputs  : none     Outputs: game variables     Changes: nothing
;-----------------------------------------------------------------------------
GameTick:
        push bx
        mov  bx, [game_state]
        shl  bx, 1                  ; word table
        call [tick_table+bx]
        pop  bx
        ret

;-----------------------------------------------------------------------------
; GameRender
; Purpose : draw the current state into the frame buffer (jump table)
; Inputs  : none     Outputs: frame buffer     Changes: nothing
;-----------------------------------------------------------------------------
GameRender:
        push bx
        mov  bx, [game_state]
        shl  bx, 1
        call [render_table+bx]
        pop  bx
        ret

;-----------------------------------------------------------------------------
; SetState
; Purpose : enter a new state: restart its frame counter and throw away key
;           presses made in the old state
; Inputs  : push newState -> [bp+4]
; Outputs : game_state, state_timer     Changes: nothing
;-----------------------------------------------------------------------------
SetState:
        push bp
        mov  bp, sp
        push ax
        mov  ax, [bp+4]
        mov  [game_state], ax
        mov  word [state_timer], 0
        call KeyClearEdges
        pop  ax
        pop  bp
        ret  2

;-----------------------------------------------------------------------------
; ResetLevel
; Purpose : everything a NEW LIFE needs (Section 5.8): working map from the
;           original, enemies, mushroom, clock 300, Small Mario at the start,
;           camera 0. Score, coins and lives are NOT touched.
; Inputs  : none     Outputs: level state     Changes: nothing
;-----------------------------------------------------------------------------
ResetLevel:
        call ResetMap               ; REP MOVSB original -> working copy
        call ResetMario             ; Small, HP 1, start position, camera 0
        call ResetEnemies           ; enemy_start table -> enemy_table
        call ResetItems             ; no mushroom, no coin pop, flag at top
        mov  word [time_left], START_TIME
        mov  word [clock_frames], 0
        mov  word [win_phase], 0
        ret

;-----------------------------------------------------------------------------
; NewGame
; Purpose : ResetLevel plus score 0, coins 0, lives 3 (Section 5.8 table)
; Inputs  : none     Outputs: all game variables     Changes: nothing
;-----------------------------------------------------------------------------
NewGame:
        mov  word [score_lo], 0
        mov  word [score_hi], 0
        mov  word [coins], 0
        mov  word [lives], START_LIVES
        call ResetLevel
        ret

;-----------------------------------------------------------------------------
; TickNothing  (EXIT state: the main loop is about to leave)
;-----------------------------------------------------------------------------
TickNothing:
        ret

;-----------------------------------------------------------------------------
; TickTitle
; Purpose : Up/Down move the highlight, Enter selects, Esc leaves
; Inputs  : none     Outputs: menu_sel, game_state     Changes: nothing
;-----------------------------------------------------------------------------
TickTitle:
        push ax
        push word SC_ESC
        call KeyHit
        cmp  ax, 0
        jne  tt_exit
        push word SC_UP
        call KeyHit
        cmp  ax, 0
        jne  tt_move
        push word SC_DOWN
        call KeyHit
        cmp  ax, 0
        jne  tt_move
        push word SC_ENTER
        call KeyHit
        cmp  ax, 0
        je   tt_done
        cmp  word [menu_sel], 0
        jne  tt_exit                ; EXIT chosen
        call NewGame                ; START GAME
        push word ST_PLAYING
        call SetState
        jmp  tt_done
tt_move:
        xor  word [menu_sel], 1     ; two items: either key moves the highlight
        jmp  tt_done
tt_exit:
        push word ST_EXIT
        call SetState
tt_done:
        pop  ax
        ret

;-----------------------------------------------------------------------------
; PlayFrame
; Purpose : Section 5.13 steps 3-8 for one frame of the PLAYING state:
;           Mario, blocks, enemies, mushroom, collisions, coins, clock,
;           invulnerability, camera
; Inputs  : push inputs -> [bp+4]
; Outputs : all game variables     Changes: nothing
;-----------------------------------------------------------------------------
PlayFrame:
        push bp
        mov  bp, sp
        push word [bp+4]
        call UpdateMario            ; step 3: speed, gravity, jump, collision
        call ProcessHeadHit         ;         head hit -> block logic
        call UpdateEnemies          ; step 4: enemies and shells
        call UpdateMushroom         ;         mushroom (collected inside)
        call UpdateCoinPop
        push word [bp+4]
        call MarioVsEnemies         ; step 5: stomp, damage, kick, shell kills
        call CollectMapCoins        ;         free coins
        call CountClock             ; step 6: level clock, 30 steps = 1 s
        call UpdateInvuln           ;         blinking timer
        call UpdateCamera           ; step 8: camera
        pop  bp
        ret  2

;-----------------------------------------------------------------------------
; DebugKeys
; Purpose : testing aids (listed in the README):
;           F1 time = 5 s   F2 coins = 99   F3 become Super   F4 jump to x=790
; Inputs  : none     Outputs: game variables     Changes: nothing
;-----------------------------------------------------------------------------
DebugKeys:
        push ax
        push word SC_F1
        call KeyHit
        cmp  ax, 0
        je   dk_f2
        mov  word [time_left], 5
        mov  word [clock_frames], 0
dk_f2:
        push word SC_F2
        call KeyHit
        cmp  ax, 0
        je   dk_f3
        mov  word [coins], 99
dk_f3:
        push word SC_F3
        call KeyHit
        cmp  ax, 0
        je   dk_f4
        push word FORM_SUPER
        call ChangeForm
dk_f4:
        push word SC_F4
        call KeyHit
        cmp  ax, 0
        je   dk_done
        mov  word [mario_x], 790         ; just before the stairs
        mov  byte [mario_xf], 0
dk_done:
        pop  ax
        ret

;-----------------------------------------------------------------------------
; TickPlaying
; Purpose : P pauses, Esc returns to the title, otherwise one game frame
;           followed by the death and flag-pole checks (Section 5.13 step 7)
; Inputs  : none     Outputs: game state     Changes: nothing
;-----------------------------------------------------------------------------
TickPlaying:
        push ax
        push word SC_P
        call KeyHit
        cmp  ax, 0
        jne  tp_pause
        push word SC_ESC
        call KeyHit
        cmp  ax, 0
        jne  tp_title

        call DebugKeys
        call ReadInputs             ; AX = Left/Right/Run/Jump bits
        push ax
        call PlayFrame

        cmp  word [mario_dead], DEATH_NONE
        jne  tp_die                 ; enemy, pit or clock: death comes first
        call TouchingFlag
        cmp  ax, 0
        jne  tp_win
        jmp  tp_done
tp_pause:
        push word ST_PAUSED
        call SetState
        jmp  tp_done
tp_title:
        push word ST_TITLE
        call SetState
        jmp  tp_done
tp_die:
        call StartDeath
        jmp  tp_done
tp_win:
        call StartWin
tp_done:
        pop  ax
        ret

;-----------------------------------------------------------------------------
; TickPaused
; Purpose : the world and the clock stay frozen (nothing is updated).
;           P resumes, Esc returns to the title.
; Inputs  : none     Outputs: game_state     Changes: nothing
;-----------------------------------------------------------------------------
TickPaused:
        push ax
        push word SC_P
        call KeyHit
        cmp  ax, 0
        jne  tpa_resume
        push word SC_ESC
        call KeyHit
        cmp  ax, 0
        je   tpa_done
        push word ST_TITLE
        call SetState
        jmp  tpa_done
tpa_resume:
        push word ST_PLAYING
        call SetState
tpa_done:
        pop  ax
        ret

;-----------------------------------------------------------------------------
; StartDeath
; Purpose : Section 5.8 steps 1-2: freeze, switch to DYING. Enemy or clock
;           death: Mario hops up about 50 px first. Pit death: no hop, he just
;           keeps falling.
; Inputs  : none (mario_dead tells the cause)
; Outputs : game_state = DYING, Mario's speed and pose     Changes: nothing
;-----------------------------------------------------------------------------
StartDeath:
        mov  word [invuln_timer], 0 ; Mario must be visible while he dies
        mov  word [pose], POSE_JUMP
        mov  word [on_ground], 0
        mov  word [mario_vx], 0
        cmp  word [mario_dead], DEATH_PIT
        je   sd_state
        mov  word [mario_vy], DEATH_HOP_VY
        mov  byte [mario_yf], 0
sd_state:
        push word ST_DYING
        call SetState
        ret

;-----------------------------------------------------------------------------
; TickDying
; Purpose : death animation: gravity only, no collisions, no enemy updates,
;           no clock, no keys. When Mario is below the screen and at least
;           DEATH_FRAMES (1.5 s) have passed: lives - 1, then LIFE LOST or
;           GAME OVER.
; Inputs  : none     Outputs: Mario, lives, game_state     Changes: nothing
;-----------------------------------------------------------------------------
TickDying:
        push ax
        inc  word [state_timer]
        push word [mario_vy]
        call ApplyGravity           ; AX = new vy (limited to MAX_FALL)
        mov  [mario_vy], ax
        push word mario_yf          ; position pointer = fraction byte
        push word [mario_vy]
        call AddVelocity
        cmp  word [mario_y], SCREEN_H
        jl   td_done                ; still visible: keep animating
        cmp  word [state_timer], DEATH_FRAMES
        jb   td_done                ; below the screen but not 1.5 s yet
        dec  word [lives]           ; step 3: lives - 1
        cmp  word [lives], 0
        jg   td_life
        push word ST_GAMEOVER       ; step 5: no lives left
        call SetState
        jmp  td_done
td_life:
        push word ST_LIFELOST       ; step 4: show the life-lost screen
        call SetState
td_done:
        pop  ax
        ret

;-----------------------------------------------------------------------------
; TickLifeLost
; Purpose : wait about 2 seconds, then reset the level and play on
; Inputs  : none     Outputs: level reset, game_state     Changes: nothing
;-----------------------------------------------------------------------------
TickLifeLost:
        inc  word [state_timer]
        cmp  word [state_timer], LIFELOST_FRAMES
        jb   tl_done
        call ResetLevel
        push word ST_PLAYING
        call SetState
tl_done:
        ret

;-----------------------------------------------------------------------------
; StartWin
; Purpose : Section 5.11 step 1: Mario touched the pole. Add the flag points
;           for the height of his feet, freeze clock and keys, snap Mario to
;           the pole and start the slide.
; Inputs  : none
; Outputs : score, win_flag_pts, win_time, Mario, game_state = WIN
; Changes : nothing
;-----------------------------------------------------------------------------
StartWin:
        push ax
        call MarioFeetRow           ; AX = map row of Mario's feet
        push ax
        call FlagPoints             ; AX = 100 .. 5000
        mov  [win_flag_pts], ax
        push ax
        call AddScore
        mov  ax, [time_left]
        mov  [win_time], ax         ; the clock is frozen from now on
        mov  word [mario_x], POLE_MARIO_X
        mov  byte [mario_xf], 0
        mov  byte [mario_yf], 0
        mov  word [mario_vx], 0
        mov  word [mario_vy], 0
        mov  word [pose], POSE_JUMP ; hanging on the pole
        mov  word [facing], FACE_RIGHT
        mov  word [on_ground], 0
        mov  word [invuln_timer], 0
        mov  word [win_phase], 0
        push word ST_WIN
        call SetState
        pop  ax
        ret

;-----------------------------------------------------------------------------
; TickWin
; Purpose : win sequence, no keyboard control.
;           phase 0: Mario slides down the pole (3 px/frame) and the flag
;                    cloth slides down with him, until both are at the bottom
;           phase 1: Mario walks right toward the castle for about 1 s
;           then: time bonus and the LEVEL COMPLETE screen
; Inputs  : none     Outputs: Mario, flag_y, score, game_state
; Changes : nothing
;-----------------------------------------------------------------------------
TickWin:
        push ax
        push bx
        inc  word [state_timer]
        cmp  word [win_phase], 0
        jne  tw_walk

        ; ---------- phase 0: slide down ----------
        mov  bx, BASE_FEET_Y
        sub  bx, [mario_h]          ; bx = y_top when standing on the base
        mov  ax, [mario_y]
        add  ax, WIN_SLIDE_SPEED
        cmp  ax, bx
        jle  tw_set_y
        mov  ax, bx                 ; do not slide below the base block
tw_set_y:
        mov  [mario_y], ax
        mov  ax, [flag_y]
        add  ax, WIN_SLIDE_SPEED
        cmp  ax, FLAG_END_Y
        jle  tw_set_flag
        mov  ax, FLAG_END_Y
tw_set_flag:
        mov  [flag_y], ax
        mov  ax, [mario_y]
        cmp  ax, bx
        jl   tw_done                ; Mario not down yet
        cmp  word [flag_y], FLAG_END_Y
        jl   tw_done                ; flag not down yet
        mov  word [win_phase], 1    ; both at the bottom: start walking
        mov  word [state_timer], 0
        mov  word [pose], POSE_RUN
        jmp  tw_done

        ; ---------- phase 1: walk right, then step off the base block ------
tw_walk:
        mov  ax, [state_timer]
        and  ax, 1
        inc  ax                     ; 1, 2, 1, 2 ... = 1.5 px per frame
        add  [mario_x], ax
        mov  bx, BASE_FEET_Y        ; target feet y: the base block top ...
        cmp  word [mario_x], WALK_STEP_X-HITBOX_OFF
        jl   tw_fall                ; hitbox (x+2) still over the base block
        mov  bx, GROUND_FEET_Y      ; ... or the ground once he has walked off
tw_fall:
        sub  bx, [mario_h]          ; bx = y_top that puts the feet on target
        mov  ax, [mario_y]
        cmp  ax, bx
        jge  tw_check_end
        add  ax, 4                  ; step down off the block, 4 px/frame
        cmp  ax, bx
        jle  tw_fall_set
        mov  ax, bx
tw_fall_set:
        mov  [mario_y], ax
tw_check_end:
        cmp  word [state_timer], WIN_WALK_FRAMES
        jb   tw_done
        ; ---------- sequence finished: time bonus -> LEVEL COMPLETE --------
        push word [win_time]
        call TimeBonusPoints        ; AX = seconds * 50
        mov  [win_bonus], ax
        push ax
        call AddScore               ; clamps at 999,999; no extra life
        push word ST_COMPLETE
        call SetState
tw_done:
        pop  bx
        pop  ax
        ret

;-----------------------------------------------------------------------------
; TickComplete / TickGameOver
; Purpose : Enter returns to the title screen (a new game starts from scratch
;           when START GAME is chosen). state_timer drives the blinking text.
; Inputs  : none     Outputs: game_state     Changes: nothing
;-----------------------------------------------------------------------------
TickComplete:
TickGameOver:
        push ax
        inc  word [state_timer]
        push word SC_ENTER
        call KeyHit
        cmp  ax, 0
        je   tc_done
        push word ST_TITLE
        call SetState
tc_done:
        pop  ax
        ret
