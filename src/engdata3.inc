;=============================================================================
; FILE    : engdata3.inc
; PURPOSE : Part 3 data: keyboard tables, timer counters, state machine
;           variables and the two jump tables. Only included by the game
;           (mario.asm) and the integration tests, because the jump tables
;           refer to procedures of game.asm / screens.asm.
;=============================================================================

;----------------------------- keyboard (Module 7) ---------------------------
key_table       times 128 db 0      ; 1 = key held (index = scan code)
key_edge        times 128 db 0      ; 1 = newly pressed, not yet consumed
key_e0          dw 0                ; 1 = previous byte was an E0/E1 prefix
old_int09       dd 0                ; saved BIOS keyboard vector (off, seg)
kbd_installed   dw 0                ; 1 = our handler is hooked

;----------------------------- timer (Module 8) ------------------------------
old_int08       dd 0                ; saved BIOS timer vector (off, seg)
tick_count      dw 0                ; incremented by our INT 08h, 30 per second
last_tick       dw 0                ; tick_count value the game loop handled
chain_acc       dw 0                ; 16-bit accumulator: chain to BIOS 18.2x/s
tmr_installed   dw 0                ; 1 = our handler is hooked

;----------------------------- game state machine ----------------------------
game_state      dw ST_TITLE         ; one of ST_...
menu_sel        dw 0                ; title menu: 0 = START GAME, 1 = EXIT
state_timer     dw 0                ; frames spent in the current state
win_phase       dw 0                ; 0 = slide down the pole, 1 = walk away
win_flag_pts    dw 0                ; points given for touching the pole
win_bonus       dw 0                ; time bonus (seconds left x 50)
win_time        dw 0                ; seconds left when the pole was touched

;----------------------------- jump tables (one word per state) --------------
tick_table      dw TickTitle, TickPlaying, TickPaused, TickDying, TickLifeLost
                dw TickWin, TickComplete, TickGameOver, TickNothing
render_table    dw RenderTitle, RenderPlaying, RenderPaused, RenderPlaying
                dw RenderLifeLost, RenderWin, RenderComplete, RenderGameOver
                dw RenderNothing
