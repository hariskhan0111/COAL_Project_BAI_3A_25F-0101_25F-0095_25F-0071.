;=============================================================================
; FILE    : input.asm        (Module 7: keyboard interrupt handler)
; PURPOSE : Our own INT 09h routine. It reads the scan code from port 60h
;           and keeps two 128-byte tables:
;             key_table[code] = 1 while the key is held   (several at once)
;             key_edge[code]  = 1 when the key was newly pressed; the game
;                               consumes it with KeyHit (menus, P, Esc...)
;           A scan code with bit 7 set is a key RELEASE. Arrow keys send an
;           extra E0h byte first: that byte is ignored and the code that
;           follows is processed. The BIOS keyboard handler is NOT chained,
;           so no characters reach the BIOS buffer while the game runs.
; CALLING : parameters on the stack, every register preserved except AX
;           when it is the result.
;=============================================================================

;-----------------------------------------------------------------------------
; KeyProcessScan
; Purpose : apply one raw scan-code byte to the key tables
; Inputs  : push scan -> [bp+4]   (low byte = byte read from port 60h)
; Outputs : key_table, key_edge, key_e0
; Changes : nothing
; Logic   : E0h / E1h      -> remember "prefix seen", nothing else
;           E0 2Ah / E0 36h (the fake Shift that NumLock adds around arrow
;                           keys) -> ignored so it cannot look like "run"
;           bit 7 = 0      -> press:  edge only if it was not already held
;                             (typematic repeat does not count as a press)
;           bit 7 = 1      -> release: clear the held flag
;-----------------------------------------------------------------------------
KeyProcessScan:
        push bp
        mov  bp, sp
        push ax
        push bx

        mov  ax, [bp+4]
        cmp  al, SC_PREFIX_E0
        je   kp_prefix
        cmp  al, SC_PREFIX_E1
        je   kp_prefix

        mov  bl, al
        and  bl, 7Fh                ; bl = key number without the release bit
        cmp  word [key_e0], 0
        je   kp_real
        mov  word [key_e0], 0       ; the prefix only applies to this one byte
        cmp  bl, SC_LSHIFT          ; E0 2A / E0 AA = fake Shift: ignore
        je   kp_done
        cmp  bl, SC_RSHIFT
        je   kp_done
kp_real:
        xor  bh, bh                 ; bx = key number 0..127
        test al, 80h
        jnz  kp_release
        cmp  byte [key_table+bx], 0
        jne  kp_held                ; already down: auto-repeat, not a new press
        mov  byte [key_edge+bx], 1  ; a genuine new press
kp_held:
        mov  byte [key_table+bx], 1
        jmp  kp_done
kp_release:
        mov  byte [key_table+bx], 0
        jmp  kp_done
kp_prefix:
        mov  word [key_e0], 1
kp_done:
        pop  bx
        pop  ax
        pop  bp
        ret  2

;-----------------------------------------------------------------------------
; Int09Handler   (hardware interrupt 9, runs asynchronously)
; Purpose : read port 60h, update the tables, acknowledge the keyboard and
;           the interrupt controller, return with IRET
; Inputs  : none (hardware interrupt; the scan code is read from port 60h)
; Outputs : key_table, key_edge, key_e0 (through KeyProcessScan)
; Changes : nothing (AX and DS saved and restored; flags restored by IRET)
; Note    : DS is set to CS (a .COM program has one segment)
;-----------------------------------------------------------------------------
Int09Handler:
        push ax
        push ds
        push cs
        pop  ds                     ; DS = our segment
        in   al, KBD_DATA_PORT      ; the scan code
        xor  ah, ah
        push ax
        call KeyProcessScan
        in   al, KBD_CTRL_PORT      ; acknowledge the keyboard (XT-style
        mov  ah, al                 ; pulse on bit 7 of port 61h, harmless
        or   al, 80h                ; on AT machines and DOSBox)
        out  KBD_CTRL_PORT, al
        xchg al, ah
        out  KBD_CTRL_PORT, al
        mov  al, PIC_EOI            ; end of interrupt to the 8259
        out  PIC_CMD_PORT, al
        pop  ds
        pop  ax
        iret

;-----------------------------------------------------------------------------
; KeyClearAll
; Purpose : forget every held key and every pending press
; Inputs  : none     Outputs: key_table, key_edge, key_e0     Changes: nothing
;-----------------------------------------------------------------------------
KeyClearAll:
        push ax
        push cx
        push di
        push es
        push ds
        pop  es                     ; ES = DS for STOSW
        cld
        mov  di, key_table          ; key_table and key_edge are adjacent
        mov  cx, 128                ; 256 bytes = 128 words
        xor  ax, ax
        rep  stosw
        mov  word [key_e0], 0
        pop  es
        pop  di
        pop  cx
        pop  ax
        ret

;-----------------------------------------------------------------------------
; KeyClearEdges
; Purpose : discard pending key presses (called when the state changes so a
;           key pressed in one screen is not also read by the next one)
; Inputs  : none     Outputs: key_edge     Changes: nothing
;-----------------------------------------------------------------------------
KeyClearEdges:
        push ax
        push cx
        push di
        push es
        push ds
        pop  es
        cld
        mov  di, key_edge
        mov  cx, 64                 ; 128 bytes = 64 words
        xor  ax, ax
        rep  stosw
        pop  es
        pop  di
        pop  cx
        pop  ax
        ret

;-----------------------------------------------------------------------------
; KeyHeld
; Purpose : is a key held right now?
; Inputs  : push scan -> [bp+4]
; Outputs : AX = 1 held, 0 not held
; Changes : AX
;-----------------------------------------------------------------------------
KeyHeld:
        push bp
        mov  bp, sp
        push bx
        mov  bx, [bp+4]
        and  bx, 7Fh
        xor  ax, ax
        cmp  byte [key_table+bx], 0
        je   kh_done
        mov  ax, 1
kh_done:
        pop  bx
        pop  bp
        ret  2

;-----------------------------------------------------------------------------
; KeyHit
; Purpose : was a key newly pressed since the last call? Reading consumes it.
; Inputs  : push scan -> [bp+4]
; Outputs : AX = 1 new press (and the flag is cleared), 0 otherwise
; Changes : AX
;-----------------------------------------------------------------------------
KeyHit:
        push bp
        mov  bp, sp
        push bx
        mov  bx, [bp+4]
        and  bx, 7Fh
        xor  ax, ax
        cmp  byte [key_edge+bx], 0
        je   kht_done
        mov  byte [key_edge+bx], 0
        mov  ax, 1
kht_done:
        pop  bx
        pop  bp
        ret  2

;-----------------------------------------------------------------------------
; ReadInputs
; Purpose : pack the held keys into the input word the physics expects:
;           Left, Right, Shift (run) and Space (jump) can all be held at once
; Inputs  : none
; Outputs : AX = IN_LEFT / IN_RIGHT / IN_RUN / IN_JUMP bits
; Changes : AX
;-----------------------------------------------------------------------------
ReadInputs:
        push bx
        xor  bx, bx                 ; bx collects the bits
        cmp  byte [key_table+SC_LEFT], 0
        je   ri_right
        or   bx, IN_LEFT
ri_right:
        cmp  byte [key_table+SC_RIGHT], 0
        je   ri_run
        or   bx, IN_RIGHT
ri_run:
        cmp  byte [key_table+SC_LSHIFT], 0
        jne  ri_run_on
        cmp  byte [key_table+SC_RSHIFT], 0
        je   ri_jump
ri_run_on:
        or   bx, IN_RUN
ri_jump:
        cmp  byte [key_table+SC_SPACE], 0
        je   ri_done
        or   bx, IN_JUMP
ri_done:
        mov  ax, bx
        pop  bx
        ret

;-----------------------------------------------------------------------------
; KeyboardInstall
; Purpose : save the BIOS INT 09h vector (INT 21h AH=35h) and hook ours
;           (AH=25h)
; Inputs  : none     Outputs: old_int09, kbd_installed     Changes: nothing
;-----------------------------------------------------------------------------
KeyboardInstall:
        push ax
        push bx
        push dx
        push es
        call KeyClearAll
        mov  ax, 3509h              ; get vector 09h -> ES:BX
        int  21h
        mov  [old_int09], bx
        mov  [old_int09+2], es
        mov  dx, Int09Handler       ; DS:DX = our handler
        mov  ax, 2509h              ; set vector 09h
        int  21h
        mov  word [kbd_installed], 1
        pop  es
        pop  dx
        pop  bx
        pop  ax
        ret

;-----------------------------------------------------------------------------
; KeyboardRemove
; Purpose : put the BIOS keyboard handler back. Safe to call twice.
;           Also clears the BIOS Shift/Ctrl/Alt flags (their release codes
;           went to our handler, not the BIOS) and empties the BIOS key
;           buffer, so DOS does not see a "stuck" Shift or stray keys.
; Inputs  : none     Outputs: vector restored     Changes: nothing
;-----------------------------------------------------------------------------
KeyboardRemove:
        push ax
        push dx
        push es
        cmp  word [kbd_installed], 0
        je   kr_done
        push ds
        lds  dx, [old_int09]        ; DS:DX = saved BIOS handler
        mov  ax, 2509h
        int  21h
        pop  ds
        mov  word [kbd_installed], 0

        mov  ax, 40h                ; BIOS data area
        mov  es, ax
        and  byte [es:17h], 0F0h    ; clear Shift/Ctrl/Alt "pressed" bits
        mov  ax, [es:1Ah]           ; buffer head
        mov  [es:1Ch], ax           ; tail = head -> buffer empty
kr_done:
        pop  es
        pop  dx
        pop  ax
        ret
