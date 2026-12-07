;=============================================================================
; FILE    : ttimer.asm   (test program, not part of MARIO.COM)
; PURPOSE : Module 8 against real time. The RTC seconds (INT 1Ah) are the
;           reference clock. Over 3 real seconds it counts
;             - our timer ticks            (expect about 90 = 30 per second)
;             - BIOS ticks while we hook   (expect about 55 = 18.2 per second,
;                                           proves the chaining to the BIOS)
;             - BIOS ticks after TimerRemove (expect about 55: rate restored)
; Build   : nasm -f bin -I src\ -I tests\ tests\ttimer.asm -o TTIMER.COM
;=============================================================================
[org 0x0100]
cpu 186
        jmp  start

%include "modules.inc"
%include "testkit.inc"

sec_prev    dw 0
t0          dw 0
b0          dw 0
span        dw 0

; WaitSecond - returns when the RTC seconds value changes (aligned start)
WaitSecond:
        push ax
        push dx
        mov  ah, 2
        int  1Ah
        mov  [sec_prev], dx
        and  word [sec_prev], 0FF00h
ws_l:   hlt
        mov  ah, 2
        int  1Ah
        and  dx, 0FF00h
        cmp  dx, [sec_prev]
        je   ws_l
        pop  dx
        pop  ax
        ret

; BiosTicks - AX = low word of the BIOS tick counter (0040:006C)
BiosTicks:
        push es
        mov  ax, 40h
        mov  es, ax
        mov  ax, [es:6Ch]
        pop  es
        ret

start:
        call TimerInstall
        call WaitSecond
        mov  ax, [tick_count]
        mov  [t0], ax
        call BiosTicks
        mov  [b0], ax
        call WaitSecond
        call WaitSecond
        call WaitSecond
        mov  ax, [tick_count]
        sub  ax, [t0]
        mov  [span], ax
        call BiosTicks
        sub  ax, [b0]
        mov  [saved_sp], ax                     ; BIOS ticks while hooked
        call TimerRemove

        mov  ax, [span]
        mov  dx, msg_t
        mov  ah, 9
        int  21h
        push word [span]
        call PrintHex
        mov  dx, msg_crlf
        mov  ah, 9
        int  21h
        mov  dx, msg_b
        mov  ah, 9
        int  21h
        push word [saved_sp]
        call PrintHex
        mov  dx, msg_crlf
        mov  ah, 9
        int  21h

        mov  ax, [span]
        cmp  ax, 87
        jl   bad1
        cmp  ax, 93
        jg   bad1
        mov  ax, 1
        jmp  ok1
bad1:   xor  ax, ax
ok1:    EXPECT 1, "TIMER ours: 3 real seconds = about 90 ticks (30 per second)"
        mov  ax, [saved_sp]
        cmp  ax, 52
        jl   bad2
        cmp  ax, 58
        jg   bad2
        mov  ax, 1
        jmp  ok2
bad2:   xor  ax, ax
ok2:    EXPECT 1, "TIMER BIOS chained at 18.2 per second while hooked"

        call WaitSecond                         ; after removal
        call BiosTicks
        mov  [b0], ax
        call WaitSecond
        call WaitSecond
        call WaitSecond
        call BiosTicks
        sub  ax, [b0]
        mov  [saved_sp], ax
        mov  dx, msg_r
        mov  ah, 9
        int  21h
        push word [saved_sp]
        call PrintHex
        mov  dx, msg_crlf
        mov  ah, 9
        int  21h
        mov  ax, [saved_sp]
        cmp  ax, 52
        jl   bad3
        cmp  ax, 58
        jg   bad3
        mov  ax, 1
        jmp  ok3
bad3:   xor  ax, ax
ok3:    EXPECT 1, "TIMER after TimerRemove the PIT is back at 18.2 per second"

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
        mov  ax, 4C00h
        int  21h

msg_t   db 'our ticks in 3 s   = $'
msg_b   db 'BIOS ticks (hook)  = $'
msg_r   db 'BIOS ticks (after) = $'
%include "data_all.inc"
