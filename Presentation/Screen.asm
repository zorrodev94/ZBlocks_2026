
; #REGION DIRECTIVAS
.MODEL SMALL
PUBLIC DrawScreen
EXTRN DrawMenu:NEAR, DrawCredits:NEAR, MenuItem:NEAR
EXTRN FillRectangle:NEAR, DrawText:NEAR
EXTRN Mode:BYTE, Selection:BYTE, MusicEnabled:BYTE, Board:BYTE, Score:WORD
EXTRN PieceX:BYTE, PieceY:BYTE, PieceKind:BYTE, Rotation:BYTE, NextKind:BYTE
EXTRN PieceColors:BYTE, GetShape:NEAR, GetShapeByIndex:NEAR
; #REGION DATOS
.DATA
ScoreText DB '00000',0
Header DB 'MASM 320X200 | ZBLOCKS 2026',0
Footer DB 'ZORRODEV / 2026',0
MusicOn DB 'MUSICA: ON',0
MusicOff DB 'MUSICA: OFF',0
ResumeText DB 'REANUDAR',0
MenuText DB 'SALIR AL MENU',0
PauseTitle DB 'PAUSA',0
OverTitle DB 'GAME OVER',0
OverHint DB 'VOLVIENDO AL MENU',0
PointsText DB 'PUNTOS',0
GravityText DB 'GRAVEDAD',0
GravityValue DB '1 SEGUNDO',0
NextText DB 'SIGUIENTE',0
Controls1 DB 'IZQ / DER: MOVER',0
Controls2 DB 'ARRIBA: GIRAR',0
Controls3 DB 'ABAJO: BAJAR',0
Controls4 DB 'P / ESC: PAUSA',0
Controls5 DB 'M: MUSICA',0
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
DrawScreen PROC
    RECT 0,0,320,200,15
    RECT 0,0,320,14,1
    TEXTAT 6,4,15,Header
    CMP Mode,0
    JNE ScreenNotMenu
    CALL DrawMenu
    RET
ScreenNotMenu:
    CMP Mode,3
    JNE ScreenGame
    CALL DrawCredits
    RET
ScreenGame:
    CALL DrawGame
    CMP Mode,2
    JNE ScreenNotPause
    CALL DrawPause
ScreenNotPause:
    CMP Mode,4
    JNE ScreenDone
    CALL DrawOver
ScreenDone:
    RET
DrawScreen ENDP

; Convierte puntuacion WORD en cinco digitos decimales.
FormatScore PROC
    MOV AX,Score
    MOV BX,10
    MOV DI,OFFSET ScoreText+4
    MOV CX,5
ScoreDigit:
    XOR DX,DX
    DIV BX
    ADD DL,'0'
    MOV [DI],DL
    DEC DI
    LOOP ScoreDigit
    RET
FormatScore ENDP
DrawGame PROC
    TEXTAT 10,29,1,PointsText
    CALL FormatScore
    TEXTAT 10,42,0,ScoreText
    TEXTAT 222,29,1,GravityText
    TEXTAT 222,42,0,GravityValue
    TEXTAT 7,78,8,Controls1
    TEXTAT 7,92,8,Controls2
    TEXTAT 7,106,8,Controls3
    TEXTAT 222,132,8,Controls4
    TEXTAT 222,146,8,Controls5
    RECT 119,24,82,130,1
    XOR DI,DI
BoardLoop:
    MOV AX,DI
    MOV BL,5
    DIV BL
    XOR DX,DX
    MOV DL,AL
    XOR CX,CX
    MOV CL,AH
    MOV AL,Board[DI]
    CALL DrawCell
    INC DI
    CMP DI,40
    JB BoardLoop
    CMP Mode,4
    JE BoardDone
    CALL GetShape
    MOV DI,4
ActiveLoop:
    XOR CX,CX
    MOV CL,[SI]
    ADD CL,PieceX
    XOR DX,DX
    MOV DL,[SI+1]
    ADD DL,PieceY
    XOR BX,BX
    MOV BL,PieceKind
    MOV AL,PieceColors[BX]
    CALL DrawCell
    ADD SI,2
    DEC DI
    JNZ ActiveLoop
BoardDone:
    CALL DrawNext
    TEXTAT 115,183,8,Footer
    RET
DrawGame ENDP

DrawNext PROC
    TEXTAT 222,67,1,NextText
    MOV AL,NextKind
    XOR AH,AH
    CALL GetShapeByIndex
    MOV DI,4
PreviewLoop:
    XOR CX,CX
    MOV CL,[SI]
    MOV AX,CX
    SHL CX,1
    ADD CX,AX
    SHL CX,1
    SHL CX,1
    ADD CX,237
    XOR DX,DX
    MOV DL,[SI+1]
    MOV AX,DX
    SHL DX,1
    ADD DX,AX
    SHL DX,1
    SHL DX,1
    ADD DX,80
    XOR BX,BX
    MOV BL,NextKind
    MOV AL,PieceColors[BX]
    PUSH SI
    MOV SI,11
    MOV BP,11
    CALL FillRectangle
    POP SI
    ADD SI,2
    DEC DI
    JNZ PreviewLoop
    RET
DrawNext ENDP

; CX=columna, DX=fila, AL=color (0=libre). Preserva registros.
DrawCell PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH BP
    MOV BL,AL
    SHL CX,1
    SHL CX,1
    SHL CX,1
    SHL CX,1
    SHL DX,1
    SHL DX,1
    SHL DX,1
    SHL DX,1
    ADD CX,120
    ADD DX,25
    MOV SI,15
    MOV BP,15
    CMP BL,0
    JNE ColoredCell
    MOV AL,7
    CALL FillRectangle
    INC CX
    INC DX
    MOV SI,13
    MOV BP,13
    MOV AL,15
    CALL FillRectangle
    JMP CellDone
ColoredCell:
    MOV AL,8
    CALL FillRectangle
    INC CX
    INC DX
    MOV SI,13
    MOV BP,13
    MOV AL,BL
    CALL FillRectangle
    MOV SI,13
    MOV BP,1
    MOV AL,15
    CALL FillRectangle
    MOV SI,1
    MOV BP,13
    CALL FillRectangle
CellDone:
    POP BP
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
DrawCell ENDP

DrawPause PROC
    RECT 78,56,164,91,8
    RECT 80,58,160,87,15
    RECT 80,58,160,14,1
    TEXTAT 145,62,15,PauseTitle
    XOR AX,AX
    MOV AL,Selection
    MOV BX,19
    MUL BX
    ADD AX,77
    MOV DX,AX
    MOV CX,93
    MOV SI,134
    MOV BP,15
    MOV AL,1
    CALL FillRectangle
    MOV CX,136
    MOV DX,81
    MOV SI,OFFSET ResumeText
    MOV BL,0
    CALL MenuItem
    MOV CX,127
    MOV DX,100
    MOV SI,OFFSET MusicOn
    CMP MusicEnabled,0
    JNE PauseMusicText
    MOV SI,OFFSET MusicOff
PauseMusicText:
    MOV BL,1
    CALL MenuItem
    MOV CX,124
    MOV DX,119
    MOV SI,OFFSET MenuText
    MOV BL,2
    CALL MenuItem
    RET
DrawPause ENDP
DrawOver PROC
    RECT 79,74,162,54,8
    RECT 81,76,158,50,15
    RECT 81,76,158,16,4
    TEXTAT 133,81,15,OverTitle
    TEXTAT 109,105,0,OverHint
    RET
DrawOver ENDP
END
