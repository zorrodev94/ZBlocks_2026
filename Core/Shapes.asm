; #REGION DIRECTIVAS
.MODEL SMALL
PUBLIC GetShape, GetShapeByIndex
EXTRN PieceKind:BYTE, Rotation:BYTE
; #REGION DATOS
.DATA
; Shapes: 4 pares x,y por orientacion, normalizados al origen.
Shapes LABEL BYTE
    DB 1,0,0,1,1,1,2,1
    DB 1,1,0,0,0,1,0,2
    DB 1,1,2,0,1,0,0,0
    DB 0,1,1,2,1,1,1,0
    DB 0,0,1,0,0,1,1,1
    DB 1,0,1,1,0,0,0,1
    DB 1,1,0,1,1,0,0,0
    DB 0,1,0,0,1,1,1,0
    DB 0,0,0,1,0,2,1,2
    DB 2,0,1,0,0,0,0,1
    DB 1,2,1,1,1,0,0,0
    DB 0,1,1,1,2,1,2,0
    DB 1,0,2,0,0,1,1,1
    DB 1,1,1,2,0,0,0,1
    DB 1,1,0,1,2,0,1,0
    DB 0,1,0,0,1,2,1,1
    DB 0,0,1,0,2,0,3,0
    DB 0,0,0,1,0,2,0,3
    DB 3,0,2,0,1,0,0,0
    DB 0,3,0,2,0,1,0,0
    DB 0,0,1,0,1,1,2,1
    DB 1,0,1,1,0,1,0,2
    DB 2,1,1,1,1,0,0,0
    DB 0,2,0,1,1,1,1,0
    DB 1,0,1,1,1,2,0,2
    DB 2,1,1,1,0,1,0,0
    DB 0,2,0,1,0,0,1,0
    DB 0,0,1,0,2,0,2,1
; #REGION PROCEDIMIENTOS
.CODE
; DS:SI apunta a los cuatro pares de la pieza actual.
GetShape PROC
    MOV AL,PieceKind
    MOV AH,Rotation
    CALL GetShapeByIndex
    RET
GetShape ENDP

; AL=tipo, AH=rotacion. Devuelve DS:SI.
GetShapeByIndex PROC
    XOR BX,BX
    MOV BL,AH
    XOR AH,AH
    MOV CL,5
    SHL AX,CL
    MOV CL,3
    SHL BX,CL
    ADD AX,BX
    MOV SI,OFFSET Shapes
    ADD SI,AX
    RET
GetShapeByIndex ENDP

END
