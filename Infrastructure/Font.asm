; #REGION DIRECTIVAS
.MODEL SMALL
PUBLIC DrawText
EXTRN DrawPixel:NEAR
; #REGION DATOS
.DATA
; Fuente 5x7: siete bytes por caracter ASCII 32..90.
FontData LABEL BYTE
    DB 0,0,0,0,0,0,0 ; 32
    DB 4,4,4,4,4,0,4 ; 33
    DB 0,0,0,0,0,0,0 ; 34
    DB 0,0,0,0,0,0,0 ; 35
    DB 0,0,0,0,0,0,0 ; 36
    DB 0,0,0,0,0,0,0 ; 37
    DB 0,0,0,0,0,0,0 ; 38
    DB 0,0,0,0,0,0,0 ; 39
    DB 0,0,0,0,0,0,0 ; 40
    DB 0,0,0,0,0,0,0 ; 41
    DB 0,0,0,0,0,0,0 ; 42
    DB 0,4,4,31,4,4,0 ; 43
    DB 0,0,0,0,0,0,0 ; 44
    DB 0,0,0,31,0,0,0 ; 45
    DB 0,0,0,0,0,12,12 ; 46
    DB 1,1,2,4,8,16,16 ; 47
    DB 14,17,19,21,25,17,14 ; 48
    DB 4,12,4,4,4,4,14 ; 49
    DB 14,17,1,2,4,8,31 ; 50
    DB 30,1,1,6,1,1,30 ; 51
    DB 2,6,10,18,31,2,2 ; 52
    DB 31,16,30,1,1,17,14 ; 53
    DB 6,8,16,30,17,17,14 ; 54
    DB 31,1,2,4,8,8,8 ; 55
    DB 14,17,17,14,17,17,14 ; 56
    DB 14,17,17,15,1,2,12 ; 57
    DB 0,4,4,0,4,4,0 ; 58
    DB 0,0,0,0,0,0,0 ; 59
    DB 1,2,4,8,4,2,1 ; 60
    DB 0,0,31,0,31,0,0 ; 61
    DB 16,8,4,2,4,8,16 ; 62
    DB 14,17,2,4,4,0,4 ; 63
    DB 4,4,4,4,4,4,4 ; 64 (glifo de barra vertical)
    DB 14,17,17,31,17,17,17 ; 65
    DB 30,17,17,30,17,17,30 ; 66
    DB 14,17,16,16,16,17,14 ; 67
    DB 30,17,17,17,17,17,30 ; 68
    DB 31,16,16,30,16,16,31 ; 69
    DB 31,16,16,30,16,16,16 ; 70
    DB 14,17,16,23,17,17,15 ; 71
    DB 17,17,17,31,17,17,17 ; 72
    DB 14,4,4,4,4,4,14 ; 73
    DB 7,2,2,2,18,18,12 ; 74
    DB 17,18,20,24,20,18,17 ; 75
    DB 16,16,16,16,16,16,31 ; 76
    DB 17,27,21,21,17,17,17 ; 77
    DB 17,25,25,21,19,19,17 ; 78
    DB 14,17,17,17,17,17,14 ; 79
    DB 30,17,17,30,16,16,16 ; 80
    DB 14,17,17,17,21,18,13 ; 81
    DB 30,17,17,30,20,18,17 ; 82
    DB 15,16,16,14,1,1,30 ; 83
    DB 31,4,4,4,4,4,4 ; 84
    DB 17,17,17,17,17,17,14 ; 85
    DB 17,17,17,17,17,10,4 ; 86
    DB 17,17,17,21,21,27,17 ; 87
    DB 17,17,10,4,10,17,17 ; 88
    DB 17,17,10,4,4,4,4 ; 89
    DB 31,1,2,4,8,16,31 ; 90
; #REGION PROCEDIMIENTOS
.CODE
; Entrada: DS:SI cadena terminada en 0, CX=x, DX=y, AL=color.
; Texto de 5x7, avance horizontal de 6 pixeles. Conserva registros.
DrawText PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSHF
    CLD
    MOV BL,AL
TextLoop:
    LODSB
    OR AL,AL
    JZ TextDone
    CALL DrawChar
    ADD CX,6
    JMP TextLoop
TextDone:
    POPF
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
DrawText ENDP
; AL=ASCII, BL=color, CX=x, DX=y. Preserva todos los registros.
DrawChar PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI
    PUSH BP
    CMP AL,124
    JNE CharCase
    MOV AL,64
CharCase:
    CMP AL,'a'
    JB CharUpper
    CMP AL,'z'
    JA CharUpper
    SUB AL,32
CharUpper:
    CMP AL,32
    JB CharDone
    CMP AL,90
    JA CharDone
    SUB AL,32
    MOV AH,7
    MUL AH
    MOV SI,AX
    ADD SI,OFFSET FontData
    MOV BP,7
CharRow:
    PUSH CX
    MOV BH,[SI]
    MOV DI,5
CharColumn:
    TEST BH,10h
    JZ CharSkip
    CMP CX,320
    JAE CharSkip
    CMP DX,200
    JAE CharSkip
    MOV AL,BL
    CALL DrawPixel
CharSkip:
    SHL BH,1
    INC CX
    DEC DI
    JNZ CharColumn
    POP CX
    INC DX
    INC SI
    DEC BP
    JNZ CharRow
CharDone:
    POP BP
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
DrawChar ENDP
END
