;=============================================================================
; FILE    : engdata.inc
; PURPOSE : Engine variables (video, frame buffer). In Part 3 this file also
;           gets the key-state table, saved interrupt vectors and tick
;           counter.
;=============================================================================

;----------------------------- frame buffer ----------------------------------
fb_seg          dw 0                ; segment of the 64,000-byte off-screen
                                    ; buffer (from DOS, INT 21h AH=48h)
                                    ; 0 = not allocated
msg_no_memory   db 'Not enough memory for the frame buffer.', 13, 10, '$'
