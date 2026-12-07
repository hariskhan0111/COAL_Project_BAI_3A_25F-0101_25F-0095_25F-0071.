;=============================================================================
; FILE    : screens.asm      (Module 14: every screen)
; PURPOSE : RENDER procedures for the jump table of game.asm, plus helpers
;           that draw the 8x8 font enlarged for titles and framed boxes.
;           Everything is drawn into the off-screen frame buffer; the main
;           loop copies it to video memory once per timer tick.
;=============================================================================

;-----------------------------------------------------------------------------
; DrawTextBig
; Purpose : a 0-terminated string with the 8x8 font enlarged 'scale' times
;           (each set font bit becomes a scale x scale FillRect)
; Inputs  : push x      -> [bp+12]
;           push y      -> [bp+10]
;           push strPtr -> [bp+8]
;           push colour -> [bp+6]
;           push scale  -> [bp+4]    (1..8)
; Outputs : frame buffer
; Changes : nothing
; Locals  : [bp-2] font row   [bp-4] font column   [bp-6] shifting row bits
;-----------------------------------------------------------------------------
DrawTextBig:
        push bp
        mov  bp, sp
        sub  sp, 6
        push ax
        push bx
        push cx
        push dx
        push si
        push di

        mov  si, [bp+8]             ; si -> current character
        mov  di, [bp+12]            ; di = screen x of the current character
dtb_next:
        xor  ah, ah
        mov  al, [si]
        cmp  al, 0
        je   dtb_done
        cmp  al, 'a'                ; lower case -> upper case (font is caps)
        jb   dtb_case
        cmp  al, 'z'
        ja   dtb_case
        sub  al, 'a'-'A'
dtb_case:
        cmp  al, 32
        jb   dtb_advance
        cmp  al, 95
        ja   dtb_advance
        sub  ax, 32
        shl  ax, 3                  ; 8 bytes per glyph
        add  ax, font_8x8
        mov  bx, ax                 ; bx -> glyph rows
        mov  word [bp-2], 0         ; row = 0
dtb_row:
        mov  al, [bx]
        xor  ah, ah
        mov  [bp-6], ax             ; the 8 pixels of this row, bit 7 = left
        mov  word [bp-4], 0         ; column = 0
dtb_col:
        test byte [bp-6], 80h
        jz   dtb_blank
        mov  ax, [bp-4]
        mul  word [bp+4]            ; ax = column * scale
        add  ax, di
        push ax                     ; x
        mov  ax, [bp-2]
        mul  word [bp+4]            ; ax = row * scale
        add  ax, [bp+10]
        push ax                     ; y
        push word [bp+4]            ; w = scale
        push word [bp+4]            ; h = scale
        push word [bp+6]            ; colour
        call FillRect
dtb_blank:
        shl  byte [bp-6], 1         ; next pixel of the row
        inc  word [bp-4]
        cmp  word [bp-4], 8
        jb   dtb_col
        inc  bx                     ; next font row
        inc  word [bp-2]
        cmp  word [bp-2], 8
        jb   dtb_row
dtb_advance:
        mov  ax, [bp+4]
        shl  ax, 3                  ; one character = 8 * scale pixels
        add  di, ax
        inc  si
        jmp  dtb_next
dtb_done:
        pop  di
        pop  si
        pop  dx
        pop  cx
        pop  bx
        pop  ax
        mov  sp, bp
        pop  bp
        ret  10

;-----------------------------------------------------------------------------
; DrawTextBigCentered
; Purpose : DrawTextBig centred across the screen, with a black drop shadow
; Inputs  : push y      -> [bp+10]
;           push strPtr -> [bp+8]
;           push colour -> [bp+6]
;           push scale  -> [bp+4]
; Outputs : frame buffer
; Changes : nothing
;-----------------------------------------------------------------------------
DrawTextBigCentered:
        push bp
        mov  bp, sp
        push ax
        push dx

        push word [bp+8]
        call StrLen                 ; AX = number of characters
        mul  word [bp+4]            ; * scale
        shl  ax, 3                  ; * 8 pixels per character
        mov  dx, SCREEN_W
        sub  dx, ax
        shr  dx, 1                  ; dx = x = (320 - width) / 2

        mov  ax, dx                 ; shadow: 'scale' pixels right and down
        add  ax, [bp+4]
        push ax
        mov  ax, [bp+10]
        add  ax, [bp+4]
        push ax
        push word [bp+8]
        push word COL_BLACK
        push word [bp+4]
        call DrawTextBig

        push dx                     ; the text itself
        push word [bp+10]
        push word [bp+8]
        push word [bp+6]
        push word [bp+4]
        call DrawTextBig

        pop  dx
        pop  ax
        pop  bp
        ret  8

;-----------------------------------------------------------------------------
; DrawBox
; Purpose : filled rectangle with a 2 px frame (menus, pause box)
; Inputs  : push x -> [bp+14]   push h     -> [bp+8]
;           push y -> [bp+12]   push fill  -> [bp+6]
;           push w -> [bp+10]   push frame -> [bp+4]
; Outputs : frame buffer
; Changes : nothing
;-----------------------------------------------------------------------------
DrawBox:
        push bp
        mov  bp, sp
        push word [bp+14]
        push word [bp+12]
        push word [bp+10]
        push word [bp+8]
        push word [bp+6]
        call FillRect
        push word [bp+14]
        push word [bp+12]
        push word [bp+10]
        push word [bp+8]
        push word 2
        push word [bp+4]
        call DrawFrame
        pop  bp
        ret  12

;-----------------------------------------------------------------------------
; RenderNothing (EXIT state)
; Purpose : the EXIT state draws nothing; the main loop is about to leave
; Inputs  : none     Outputs: none     Changes: nothing
;-----------------------------------------------------------------------------
RenderNothing:
        ret

;-----------------------------------------------------------------------------
; RenderPlaying
; Purpose : the playing picture: world, then the HUD strip on top. Also used
;           while DYING (the frozen world with the falling Mario).
; Inputs  : none     Outputs: frame buffer     Changes: nothing
;-----------------------------------------------------------------------------
RenderPlaying:
        call DrawWorld
        call DrawHUD
        ret

;-----------------------------------------------------------------------------
; RenderWin
; Purpose : the playing picture plus the flag points above the pole
; Inputs  : none     Outputs: frame buffer     Changes: nothing
;-----------------------------------------------------------------------------
RenderWin:
        push ax
        call RenderPlaying
        mov  ax, FLAG_COL*TILE_SIZE-32
        sub  ax, [camera_x]
        push word [win_flag_pts]
        push word 0
        push word 4                 ; 4 digits, e.g. 5000 or 0100
        push ax
        push word 24
        push word COL_WHITE
        call DrawNumber
        pop  ax
        ret

;-----------------------------------------------------------------------------
; RenderPaused
; Purpose : the frozen playing picture with a PAUSED box over it
; Inputs  : none     Outputs: frame buffer     Changes: nothing
;-----------------------------------------------------------------------------
RenderPaused:
        call RenderPlaying
        push word 96
        push word 74
        push word 128
        push word 52
        push word COL_BLACK
        push word COL_WHITE
        call DrawBox
        push word 84
        push word str_paused
        push word COL_YELLOW
        call DrawTextCentered
        push word 100
        push word str_p_resume
        push word COL_WHITE
        call DrawTextCentered
        push word 112
        push word str_esc_title
        push word COL_WHITE
        call DrawTextCentered
        ret

;-----------------------------------------------------------------------------
; RenderTitle
; Purpose : title screen: brick border, SUPER MARIO ENGINE, START GAME / EXIT
;           menu with the highlight, team line, Mario and a Goomba
; Inputs  : none (menu_sel = highlighted item)
; Outputs : frame buffer     Changes: nothing
;-----------------------------------------------------------------------------
RenderTitle:
        push ax
        push cx
        push word COL_SKY
        call ClearBuffer

        xor  cx, cx                 ; top bricks and two rows of ground
rtt_row:
        mov  ax, cx
        shl  ax, TILE_SHIFT         ; x = column * 16
        push ax
        push word 0
        push word T_BRICK
        call DrawTile
        push ax
        push word 160
        push word T_GROUND
        call DrawTile
        push ax
        push word 176
        push word T_GROUND
        call DrawTile
        inc  cx
        cmp  cx, 20
        jb   rtt_row

        mov  cx, 1                  ; brick walls left and right
rtt_wall:
        mov  ax, cx
        shl  ax, TILE_SHIFT         ; y = row * 16
        push word 0
        push ax
        push word T_BRICK
        call DrawTile
        push word SCREEN_W-TILE_SIZE
        push ax
        push word T_BRICK
        call DrawTile
        inc  cx
        cmp  cx, 10
        jb   rtt_wall

        push word 20                ; SUPER MARIO
        push word str_title
        push word COL_RED
        push word 3
        call DrawTextBigCentered
        push word 52                ; E N G I N E
        push word str_engine
        push word COL_WHITE
        push word 2
        call DrawTextBigCentered

        push word 88                ; menu box
        push word 74
        push word 144
        push word 54
        push word COL_BLACK
        push word COL_WHITE
        call DrawBox

        mov  ax, COL_WHITE          ; START GAME (yellow when highlighted)
        cmp  word [menu_sel], 0
        jne  rtt_start
        mov  ax, COL_YELLOW
rtt_start:
        push word 112
        push word 84
        push word str_start
        push ax
        call DrawText
        mov  ax, COL_WHITE          ; EXIT
        cmp  word [menu_sel], 1
        jne  rtt_exit
        mov  ax, COL_YELLOW
rtt_exit:
        push word 112
        push word 100
        push word str_exit
        push ax
        call DrawText

        mov  ax, [menu_sel]         ; the '>' marker beside the highlight
        shl  ax, 4                  ; * 16
        add  ax, 84
        push word 98
        push ax
        push word '>'
        push word COL_YELLOW
        call DrawChar

        push word 114
        push word str_hint
        push word COL_WHITE
        call DrawTextCentered

        push word 136               ; team line (edit team.inc)
        push word team_line
        push word COL_BLACK
        call DrawTextCentered

        push word 0                 ; black strip under the map (as in play)
        push word MAP_ROWS*TILE_SIZE
        push word SCREEN_W
        push word SCREEN_H-MAP_ROWS*TILE_SIZE
        push word COL_BLACK
        call FillRect

        push word 24                ; Mario and a Goomba on the ground
        push word 144
        push word gfx_ms_stand
        push word 0
        call DrawSprite
        push word 280
        push word 144
        push word gfx_goomba
        push word 0
        call DrawSprite

        pop  cx
        pop  ax
        ret

;-----------------------------------------------------------------------------
; RenderLifeLost
; Purpose : "WORLD 1-1", a Mario icon and the lives left
; Inputs  : none     Outputs: frame buffer     Changes: nothing
;-----------------------------------------------------------------------------
RenderLifeLost:
        push word COL_BLACK
        call ClearBuffer
        push word 56
        push word str_world11
        push word COL_WHITE
        call DrawTextCentered
        push word 136               ; Mario icon
        push word 84
        push word gfx_ms_stand
        push word 0
        call DrawSprite
        push word 160               ; "X" and lives left, two digits
        push word 92
        push word str_times
        push word COL_WHITE
        call DrawText
        push word [lives]
        push word 0
        push word 2
        push word 176
        push word 92
        push word COL_WHITE
        call DrawNumber
        push word 128
        push word str_get_ready
        push word COL_YELLOW
        call DrawTextCentered
        ret

;-----------------------------------------------------------------------------
; RenderGameOver
; Purpose : GAME OVER, the final score and a blinking "PRESS ENTER"
; Inputs  : none     Outputs: frame buffer     Changes: nothing
;-----------------------------------------------------------------------------
RenderGameOver:
        push word COL_BLACK
        call ClearBuffer
        push word 16
        push word 16
        push word 288
        push word 168
        push word 2
        push word COL_WHITE
        call DrawFrame
        push word 48
        push word str_gameover
        push word COL_RED
        push word 3
        call DrawTextBigCentered
        push word 104
        push word str_final_score
        push word COL_YELLOW
        call DrawTextCentered
        push word [score_lo]
        push word [score_hi]
        push word 6
        push word 136
        push word 120
        push word COL_WHITE
        call DrawNumber
        test word [state_timer], 16 ; blink about twice a second
        jnz  rgo_done
        push word 152
        push word str_press_enter
        push word COL_WHITE
        call DrawTextCentered
rgo_done:
        ret

;-----------------------------------------------------------------------------
; RenderComplete
; Purpose : LEVEL COMPLETE with flag points, coins, time left, the time bonus
;           (seconds x 50) and the final score
; Inputs  : none     Outputs: frame buffer     Changes: nothing
;-----------------------------------------------------------------------------
RenderComplete:
        push word COL_HUD_BG
        call ClearBuffer
        push word 8
        push word 8
        push word 304
        push word 184
        push word 3
        push word COL_YELLOW
        call DrawFrame
        push word 24
        push word str_complete
        push word COL_YELLOW
        push word 2
        call DrawTextBigCentered

        push word 56               ; flag points
        push word 72
        push word str_l_flag
        push word COL_WHITE
        call DrawText
        push word [win_flag_pts]
        push word 0
        push word 4
        push word 208
        push word 72
        push word COL_WHITE
        call DrawNumber

        push word 56               ; coins
        push word 88
        push word str_l_coins
        push word COL_WHITE
        call DrawText
        push word [coins]
        push word 0
        push word 2
        push word 208
        push word 88
        push word COL_WHITE
        call DrawNumber

        push word 56               ; time left when the pole was touched
        push word 104
        push word str_l_time
        push word COL_WHITE
        call DrawText
        push word [win_time]
        push word 0
        push word 3
        push word 208
        push word 104
        push word COL_WHITE
        call DrawNumber

        push word 56               ; time bonus = seconds x 50
        push word 120
        push word str_l_bonus
        push word COL_WHITE
        call DrawText
        push word [win_bonus]
        push word 0
        push word 5
        push word 208
        push word 120
        push word COL_WHITE
        call DrawNumber

        push word 56               ; final score
        push word 148
        push word str_l_final
        push word COL_YELLOW
        call DrawText
        push word [score_lo]
        push word [score_hi]
        push word 6
        push word 208
        push word 148
        push word COL_YELLOW
        call DrawNumber

        test word [state_timer], 16
        jnz  rco_done
        push word 168
        push word str_press_enter
        push word COL_WHITE
        call DrawTextCentered
rco_done:
        ret

;------------------------------- screen texts --------------------------------
str_title       db 'SUPER MARIO', 0
str_engine      db 'E N G I N E', 0
str_start       db 'START GAME', 0
str_exit        db 'EXIT', 0
str_hint        db 'UP/DOWN  ENTER', 0
str_paused      db 'PAUSED', 0
str_p_resume    db 'P  : RESUME', 0
str_esc_title   db 'ESC: TITLE', 0
str_world11     db 'WORLD 1-1', 0
str_times       db 'X', 0
str_get_ready   db 'GET READY!', 0
str_gameover    db 'GAME OVER', 0
str_final_score db 'FINAL SCORE', 0
str_press_enter db 'PRESS ENTER', 0
str_complete    db 'LEVEL COMPLETE', 0
str_l_flag      db 'FLAG POINTS', 0
str_l_coins     db 'COINS', 0
str_l_time      db 'TIME LEFT', 0
str_l_bonus     db 'TIME BONUS X50', 0
str_l_final     db 'FINAL SCORE', 0
