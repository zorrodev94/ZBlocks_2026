; #REGION DIRECTIVAS
.MODEL SMALL
PUBLIC InitializeVideo, RestoreVideo, DrawPixel, FillRectangle
VIDEO_SEGMENT EQU 0A000h
SCREEN_WIDTH EQU 320
; #ENDREGION

; #REGION PROCEDIMIENTOS
.CODE
InitializeVideo PROC
    MOV AX, 0013h
    INT 10h
    RET
InitializeVideo ENDP

RestoreVideo PROC
    MOV AX, 0003h
    INT 10h
    RET
RestoreVideo ENDP

; Entrada: CX=x, DX=y, AL=color. Conserva registros.
DrawPixel PROC
    PUSH AX
    PUSH BX
    PUSH DX
    PUSH DI
    PUSH ES
    MOV BL, AL
    MOV AX, DX
    MOV DI, SCREEN_WIDTH
    MUL DI
    ADD AX, CX
    MOV DI, AX
    MOV AX, VIDEO_SEGMENT
    MOV ES, AX
    MOV ES:[DI], BL
    POP ES
    POP DI
    POP DX
    POP BX
    POP AX
    RET
DrawPixel ENDP

; Entrada: CX=x, DX=y, SI=ancho, BP=alto, AL=color.
; Requiere rectangulo dentro de pantalla. Conserva registros y flags.
FillRectangle PROC
    PUSHF
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI
    PUSH BP
    PUSH ES
    OR SI, SI
    JZ RectangleDone
    OR BP, BP
    JZ RectangleDone
    MOV BL, AL
    MOV AX, DX
    MOV DI, SCREEN_WIDTH
    MUL DI
    ADD AX, CX
    MOV DI, AX
    MOV AX, VIDEO_SEGMENT
    MOV ES, AX
    MOV AL, BL
    CLD
RectangleRow:
    MOV CX, SI
    REP STOSB
    ADD DI, SCREEN_WIDTH
    SUB DI, SI
    DEC BP
    JNZ RectangleRow
RectangleDone:
    POP ES
    POP BP
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    POPF
    RET
FillRectangle ENDP
; #ENDREGION
END
