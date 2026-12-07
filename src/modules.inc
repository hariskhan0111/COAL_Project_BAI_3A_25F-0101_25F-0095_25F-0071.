;=============================================================================
; FILE    : modules.inc
; PURPOSE : every CODE module of the game, in dependency order. Included by
;           mario.asm (the game) and by the test programs.
;=============================================================================
%include "const.inc"
%include "math.asm"
%include "tilemap.asm"
%include "camera.asm"
%include "player.asm"
%include "collide.asm"
%include "score.asm"
%include "enemy.asm"
%include "items.asm"
%include "video.asm"
%include "draw.asm"
%include "hud.asm"
%include "input.asm"
%include "timer.asm"
%include "screens.asm"
%include "game.asm"
