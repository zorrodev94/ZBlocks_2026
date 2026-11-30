; #REGION DIRECTIVAS
.MODEL SMALL
PUBLIC DrawMenu, DrawCredits, MenuItem
EXTRN FillRectangle:NEAR, DrawText:NEAR
EXTRN Selection:BYTE, MusicEnabled:BYTE
; #REGION DATOS
.DATA
GameSubtitle DB '100% ASSEMBLY EDITION',0
Footer DB 'ZORRODEV / 2026',0
Nav DB 'FLECHAS / ENTER',0
Jugar DB 'JUGAR',0
Creditos DB 'CREDITOS',0
MusicOn DB 'MUSICA: ON',0
MusicOff DB 'MUSICA: OFF',0
Salir DB 'SALIR',0
CreditsTitle DB 'CREDITOS',0
Credits1 DB 'DISENO Y DESARROLLO: ZORRODEV',0
Credits2 DB 'MUSICA ORIGINAL: ZORRODEV',0
Credits3 DB 'MASM / JWLINK / VGA 13H',0
Credits4 DB 'DESAFIO SAI NANAMI',0
Credits5 DB 'ENTER / ESC: REGRESAR',0
; #REGION MACROS DE PRESENTACION
; Coordenadas absolutas, colores de paleta VGA.
RECT MACRO px,py,pw,ph,pc
    MOV CX,px
    MOV DX,py
    MOV SI,pw
    MOV BP,ph
    MOV AL,pc
    CALL FillRectangle
ENDM
TEXTAT MACRO px,py,pc,pt
    MOV CX,px
    MOV DX,py
    MOV AL,pc
    MOV SI,OFFSET pt
    CALL DrawText
ENDM
; #REGION PROCEDIMIENTOS
.CODE
DrawMenu PROC
    CALL DrawLogo
    TEXTAT 100,62,8,GameSubtitle
    ; Decoraciones originales de bloques.
    RECT 16,91,12,12,10
    RECT 29,91,12,12,10
    RECT 29,104,12,12,10
    RECT 42,104,12,12,10
    RECT 274,135,12,12,13
    RECT 261,148,12,12,13
    RECT 274,148,12,12,13
    RECT 287,148,12,12,13
    MOV AL,Selection
    XOR AH,AH
    MOV BX,20
    MUL BX
    ADD AX,80
    MOV DX,AX
    MOV CX,99
    MOV SI,122
    MOV BP,17
    MOV AL,1
    CALL FillRectangle
    MOV CX,145
    MOV DX,85
    MOV SI,OFFSET Jugar
    MOV BL,0
    CALL MenuItem
    MOV CX,136
    MOV DX,105
    MOV SI,OFFSET Creditos
    MOV BL,1
    CALL MenuItem
    MOV CX,127
    MOV DX,125
    MOV SI,OFFSET MusicOn
    CMP MusicEnabled,0
    JNE MenuMusicText
    MOV SI,OFFSET MusicOff
MenuMusicText:
    MOV BL,2
    CALL MenuItem
    MOV CX,145
    MOV DX,145
    MOV SI,OFFSET Salir
    MOV BL,3
    CALL MenuItem
    TEXTAT 112,170,8,Nav
    TEXTAT 115,187,8,Footer
    RET
DrawMenu ENDP
MenuItem PROC
    MOV AL,0
    CMP BL,Selection
    JNE ItemColor
    MOV AL,15
ItemColor:
    CALL DrawText
    RET
MenuItem ENDP
DrawLogo PROC
    RECT 78,31,15,3,12
    RECT 90,34,3,3,12
    RECT 87,37,3,3,12
    RECT 84,40,3,3,12
    RECT 81,43,3,3,12
    RECT 78,46,3,3,12
    RECT 78,49,15,3,12
    RECT 102,31,12,3,6
    RECT 102,34,3,3,6
    RECT 114,34,3,3,6
    RECT 102,37,3,3,6
    RECT 114,37,3,3,6
    RECT 102,40,12,3,6
    RECT 102,43,3,3,6
    RECT 114,43,3,3,6
    RECT 102,46,3,3,6
    RECT 114,46,3,3,6
    RECT 102,49,12,3,6
    RECT 126,31,3,3,10
    RECT 126,34,3,3,10
    RECT 126,37,3,3,10
    RECT 126,40,3,3,10
    RECT 126,43,3,3,10
    RECT 126,46,3,3,10
    RECT 126,49,15,3,10
    RECT 153,31,9,3,11
    RECT 150,34,3,3,11
    RECT 162,34,3,3,11
    RECT 150,37,3,3,11
    RECT 162,37,3,3,11
    RECT 150,40,3,3,11
    RECT 162,40,3,3,11
    RECT 150,43,3,3,11
    RECT 162,43,3,3,11
    RECT 150,46,3,3,11
    RECT 162,46,3,3,11
    RECT 153,49,9,3,11
    RECT 177,31,9,3,9
    RECT 174,34,3,3,9
    RECT 186,34,3,3,9
    RECT 174,37,3,3,9
    RECT 174,40,3,3,9
    RECT 174,43,3,3,9
    RECT 174,46,3,3,9
    RECT 186,46,3,3,9
    RECT 177,49,9,3,9
    RECT 198,31,3,3,13
    RECT 210,31,3,3,13
    RECT 198,34,3,3,13
    RECT 207,34,3,3,13
    RECT 198,37,3,3,13
    RECT 204,37,3,3,13
    RECT 198,40,6,3,13
    RECT 198,43,3,3,13
    RECT 204,43,3,3,13
    RECT 198,46,3,3,13
    RECT 207,46,3,3,13
    RECT 198,49,3,3,13
    RECT 210,49,3,3,13
    RECT 225,31,12,3,4
    RECT 222,34,3,3,4
    RECT 222,37,3,3,4
    RECT 225,40,9,3,4
    RECT 234,43,3,3,4
    RECT 234,46,3,3,4
    RECT 222,49,12,3,4
    RET
DrawLogo ENDP
DrawCredits PROC
    TEXTAT 136,36,1,CreditsTitle
    RECT 25,50,270,1,1
    TEXTAT 68,65,0,Credits1
    TEXTAT 80,85,0,Credits2
    TEXTAT 88,105,0,Credits3
    TEXTAT 106,125,0,Credits4
    TEXTAT 94,170,1,Credits5
    RET
DrawCredits ENDP

END
