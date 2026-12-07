;=============================================================================
; FILE    : mario.asm        (Module 1 + Module 15: program entry and exit)
; PURPOSE : SUPER MARIO ENGINE - a 16-bit real-mode .COM program.
;           Build : nasm -f bin -I src\ src\mario.asm -o MARIO.COM
;           Run   : in DOSBox, type MARIO
;
; PROGRAM FLOW
;   1. allocate the 64,000-byte frame buffer (second segment, INT 21h 48h)
;   2. hook the keyboard (INT 09h) and the timer (INT 08h, PIT = 30 Hz)
;   3. switch to VGA mode 13h, start in the TITLE state
;   4. main loop, once per timer tick: run the logic of the current state,
;      draw it into the frame buffer, copy the buffer to video memory
;   5. ShutDown: restore timer rate and vector, keyboard vector, text mode,
;      free the buffer, return to DOS (INT 21h AH=4Ch)
;=============================================================================
[org 0x0100]
cpu 186
        jmp  start

%include "modules.inc"

;-----------------------------------------------------------------------------
; ShutDown
; Purpose : give everything back to DOS. Every way out of the game goes
;           through here: timer first (so the PIT is back at 18.2 Hz), then
;           the keyboard vector, then text mode, then the frame buffer.
;           Each step is safe to repeat.
; Inputs  : none     Outputs: DOS state restored     Changes: nothing
;-----------------------------------------------------------------------------
ShutDown:
        call TimerRemove
        call KeyboardRemove
        push word MODE_TEXT
        call SetVideoMode
        cmp  word [fb_seg], 0
        je   sd_nofb
        call FreeFrameBuffer
sd_nofb:
        ret

;=============================================================================
start:
        cld
        call AllocFrameBuffer       ; AX = 0 ok
        cmp  ax, 0
        je   mem_ok
        mov  dx, msg_no_memory      ; nothing hooked yet: just say so and quit
        mov  ah, 9
        int  21h
        mov  ax, 4C01h
        int  21h
mem_ok:
        call NewGame                ; level, score, lives: a clean first game
        call KeyboardInstall
        call TimerInstall
        push word MODE_13H
        call SetVideoMode
        push word ST_TITLE
        call SetState
        mov  ax, [tick_count]
        mov  [last_tick], ax

;------------------------------- main loop -----------------------------------
main_loop:
        cmp  word [game_state], ST_EXIT
        je   leave

wait_tick:                          ; no delay loop: sleep until our timer
        mov  ax, [tick_count]       ; handler has counted a new tick
        cmp  ax, [last_tick]
        jne  have_tick
        hlt                         ; wakes up at the next interrupt
        jmp  wait_tick
have_tick:
        mov  cx, ax
        sub  cx, [last_tick]        ; ticks since the last frame (>= 1)
        mov  [last_tick], ax
        cmp  cx, MAX_CATCHUP        ; a very slow PC: do not spiral
        jbe  logic_loop
        mov  cx, MAX_CATCHUP
logic_loop:
        call GameTick               ; one logic step per timer tick, so game
        cmp  word [game_state], ST_EXIT ; time follows real time
        je   leave
        loop logic_loop
        call GameRender             ; draw into the frame buffer ...
        call CopyBufferToVGA        ; ... and show it, once per frame
        jmp  main_loop

leave:
        call ShutDown
        mov  ax, 4C00h              ; back to DOS
        int  21h

%include "data_all.inc"
