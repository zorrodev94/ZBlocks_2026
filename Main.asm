; #REGION DIRECTIVAS
.MODEL SMALL
.STACK 400h
EXTRN InitializeVideo:NEAR, RestoreVideo:NEAR
EXTRN GameKey:NEAR, GameTick:NEAR, DrawScreen:NEAR
EXTRN AudioTick:NEAR, AudioSync:NEAR, AudioStop:NEAR
EXTRN Mode:BYTE, Dirty:BYTE
; #REGION DATOS
.DATA
LastTick DW 0
; #REGION PROGRAMA PRINCIPAL
.CODE
Main PROC
    MOV AX,@DATA
    MOV DS,AX
    CALL InitializeVideo
    XOR AH,AH
    INT 1Ah
    MOV LastTick,DX
MainLoop:
    MOV AH,01h
    INT 16h
    JZ NoKey
    XOR AH,AH
    INT 16h
    CALL GameKey
    CALL AudioSync
NoKey:
    CMP Mode,5
    JE ExitGame
    XOR AH,AH
    INT 1Ah
    CMP DX,LastTick
    JE RenderCheck
    MOV AX,DX
    SUB AX,LastTick
    CMP AX,100
    JBE AdvanceTick
    MOV LastTick,DX
    JMP ProcessTick
AdvanceTick:
    INC LastTick
ProcessTick:
    CALL AudioTick
    CALL GameTick
RenderCheck:
    CMP Dirty,0
    JE MainLoop
    MOV Dirty,0
    CALL DrawScreen
    JMP MainLoop
ExitGame:
    CALL AudioStop
    CALL RestoreVideo
    MOV AX,4C00h
    INT 21h
Main ENDP
END Main
