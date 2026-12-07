;=============================================================================
; FILE    : timer.asm        (Module 8: timer interrupt and game clock)
; PURPOSE : Hook INT 08h. The PIT is reprogrammed to 30 interrupts per
;           second, so one tick is one game frame, on every PC speed. Each
;           tick increments tick_count; the main loop waits for it to change
;           and never uses a delay loop.
;
;           The BIOS clock (DOS time of day) expects 18.2 ticks per second.
;           So the handler CHAINS to the original handler only on the ticks
;           where a 16-bit accumulator overflows:
;               chain_acc += PIT_DIVISOR   (39773)
;               carry out  -> JMP to the BIOS handler (it sends the EOI)
;           39773/65536 of our ticks are chained = exactly 18.2 per second.
;
;           The level clock is derived from these ticks: CountClock (score.asm)
;           takes one second off every FPS = 30 logic steps, and one logic
;           step runs per tick.
;=============================================================================

;-----------------------------------------------------------------------------
; Int08Handler   (hardware interrupt 8, runs asynchronously)
; Purpose : count the tick, chain to the BIOS timer handler 18.2 times a second
;           (it then sends the EOI and executes IRET); otherwise send our own
;           EOI and IRET
; Inputs  : none (hardware interrupt 8)
; Outputs : tick_count, chain_acc
; Changes : nothing (AX and DS saved/restored)
;-----------------------------------------------------------------------------
Int08Handler:
        push ax
        push ds
        push cs
        pop  ds
        inc  word [tick_count]
        mov  ax, [chain_acc]
        add  ax, PIT_DIVISOR        ; carry = time for one BIOS tick
        mov  [chain_acc], ax        ; MOV does not change the carry flag
        jc   t8_chain
        mov  al, PIC_EOI            ; not a BIOS tick: acknowledge it ourselves
        out  PIC_CMD_PORT, al
        pop  ds
        pop  ax
        iret
t8_chain:
        pop  ds
        pop  ax
        jmp  far [cs:old_int08]     ; BIOS handler finishes with its own IRET

;-----------------------------------------------------------------------------
; SetTimerRate
; Purpose : program PIT channel 0 (mode 3, square wave) with a divisor
; Inputs  : push divisor -> [bp+4]   (0 means 65536 = the 18.2 Hz default)
; Outputs : timer rate changed
; Changes : nothing
;-----------------------------------------------------------------------------
SetTimerRate:
        push bp
        mov  bp, sp
        push ax
        pushf
        cli
        mov  al, PIT_MODE_SQUARE
        out  PIT_CTRL_PORT, al
        mov  ax, [bp+4]
        out  PIT_CH0_PORT, al       ; low byte
        mov  al, ah
        out  PIT_CH0_PORT, al       ; high byte
        popf                        ; restores the caller's interrupt flag
        pop  ax
        pop  bp
        ret  2

;-----------------------------------------------------------------------------
; TimerInstall
; Purpose : save the BIOS INT 08h vector, hook ours, then speed the PIT up
; Inputs  : none     Outputs: old_int08, tmr_installed     Changes: nothing
;-----------------------------------------------------------------------------
TimerInstall:
        push ax
        push bx
        push dx
        push es
        mov  word [tick_count], 0
        mov  word [last_tick], 0
        mov  word [chain_acc], 0
        mov  ax, 3508h              ; get vector 08h -> ES:BX
        int  21h
        mov  [old_int08], bx
        mov  [old_int08+2], es
        mov  dx, Int08Handler
        mov  ax, 2508h              ; set vector 08h
        int  21h
        mov  word [tmr_installed], 1
        push word PIT_DIVISOR       ; 30 ticks per second
        call SetTimerRate
        pop  es
        pop  dx
        pop  bx
        pop  ax
        ret

;-----------------------------------------------------------------------------
; TimerRemove
; Purpose : restore the original 18.2 Hz rate FIRST, then the BIOS vector.
;           Safe to call twice.
; Inputs  : none     Outputs: timer back to normal     Changes: nothing
;-----------------------------------------------------------------------------
TimerRemove:
        push ax
        push dx
        cmp  word [tmr_installed], 0
        je   tr_done
        push word 0                 ; divisor 0 = 65536 = 18.2 Hz
        call SetTimerRate
        push ds
        lds  dx, [old_int08]        ; DS:DX = saved BIOS handler
        mov  ax, 2508h
        int  21h
        pop  ds
        mov  word [tmr_installed], 0
tr_done:
        pop  dx
        pop  ax
        ret
