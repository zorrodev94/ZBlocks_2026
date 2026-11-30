
; #REGION DIRECTIVAS
.MODEL SMALL
PUBLIC Mode, Dirty, Selection, MusicEnabled, Board, Score, PieceX, PieceY, PieceKind, Rotation, NextKind
PUBLIC GameKey, GameTick, PieceColors
EXTRN GetShape:NEAR


; #REGION DATOS
.DATA
Mode DB 0
Dirty DB 1
Selection DB 0
MusicEnabled DB 1
Board DB 40 DUP(0)
Score DW 0
PieceX DB 1
PieceY DB 0
PieceKind DB 0
Rotation DB 0
NextKind DB 1
PieceColors DB 13,14,9,10,11,12,6
Gravity DB 0
OverTicks DB 0
Seed DW 12345
OldX DB 0
OldY DB 0
OldRot DB 0
CellX DB 0
CellY DB 0
; #REGION PROCEDIMIENTOS
.CODE
; CF=1 si algun bloque queda fuera o sobre una celda ocupada.
CanPlace PROC
    CALL GetShape
    MOV CX,4
CheckCell:
    MOV AL,[SI]
    ADD AL,PieceX
    CMP AL,5
    JAE InvalidCell
    MOV BL,AL
    MOV AL,[SI+1]
    ADD AL,PieceY
    CMP AL,8
    JAE InvalidCell
    MOV AH,5
    MUL AH
    ADD AL,BL
    XOR AH,AH
    MOV BX,AX
    CMP Board[BX],0
    JNE InvalidCell
    ADD SI,2
    LOOP CheckCell
    CLC
    RET
InvalidCell:
    STC
    RET
CanPlace ENDP

RandomKind PROC
    MOV AX,Seed
    MOV BX,25173
    MUL BX
    ADD AX,13849
    MOV Seed,AX
    XOR DX,DX
    MOV BX,7
    DIV BX
    MOV AL,DL
    RET
RandomKind ENDP
Spawn PROC
    MOV AL,NextKind
    MOV PieceKind,AL
    CALL RandomKind
    MOV NextKind,AL
    MOV PieceX,1
    MOV PieceY,0
    MOV Rotation,0
    MOV Gravity,0
    CALL CanPlace
    JNC SpawnDone
    CALL EndGame
SpawnDone:
    RET
Spawn ENDP
NewGame PROC
    MOV BX,0
ClearBoard:
    MOV Board[BX],0
    INC BX
    CMP BX,40
    JB ClearBoard
    MOV Score,0
    MOV Mode,1
    CALL RandomKind
    MOV NextKind,AL
    CALL Spawn
    RET
NewGame ENDP
EndGame PROC
    MOV Mode,4
    MOV OverTicks,91
    MOV Dirty,1
    RET
EndGame ENDP

; Compactacion: examina de abajo hacia arriba y repite fila borrada.
ClearRows PROC
    MOV DI,35
CheckRow:
    MOV BX,DI
    MOV CX,5
CheckFull:
    CMP Board[BX],0
    JE NotFull
    INC BX
    LOOP CheckFull
    INC Score
    MOV BX,DI
    ADD BX,4
ShiftCells:
    CMP BX,5
    JB ClearTop
    MOV AL,Board[BX-5]
    MOV Board[BX],AL
    DEC BX
    JMP ShiftCells
ClearTop:
    MOV BX,0
ZeroTop:
    MOV Board[BX],0
    INC BX
    CMP BX,5
    JB ZeroTop
    JMP CheckRow
NotFull:
    SUB DI,5
    JNS CheckRow
    RET
ClearRows ENDP

; Regla propia: una columna completa despues de limpiar filas pierde.
CheckColumns PROC
    XOR DI,DI
ColumnLoop:
    MOV BX,DI
    MOV CX,8
ColumnCell:
    CMP Board[BX],0
    JE NextColumn
    ADD BX,5
    LOOP ColumnCell
    CALL EndGame
    RET
NextColumn:
    INC DI
    CMP DI,5
    JB ColumnLoop
    RET
CheckColumns ENDP
LockPiece PROC
    CALL GetShape
    MOV CX,4
LockCell:
    MOV AL,[SI]
    ADD AL,PieceX
    MOV BL,AL
    MOV AL,[SI+1]
    ADD AL,PieceY
    MOV AH,5
    MUL AH
    ADD AL,BL
    XOR AH,AH
    MOV BX,AX
    XOR AX,AX
    MOV AL,PieceKind
    MOV DI,AX
    MOV AL,PieceColors[DI]
    MOV Board[BX],AL
    ADD SI,2
    LOOP LockCell
    CALL ClearRows
    CALL CheckColumns
    CMP Mode,4
    JE LockDone
    CALL Spawn
LockDone:
    RET
LockPiece ENDP
Fall PROC
    INC PieceY
    CALL CanPlace
    JNC FallDone
    DEC PieceY
    CALL LockPiece
FallDone:
    MOV Dirty,1
    RET
Fall ENDP
GameTick PROC
    CMP Mode,4
    JNE TickPlaying
    DEC OverTicks
    JNZ TickDone
    MOV Mode,0
    MOV Selection,0
    MOV Dirty,1
    JMP TickDone
TickPlaying:
    CMP Mode,1
    JNE TickDone
    INC Gravity
    CMP Gravity,18
    JB TickDone
    MOV Gravity,0
    CALL Fall
TickDone:
    RET
GameTick ENDP

; Entrada AX: ASCII en AL, scan code en AH (BIOS INT 16h).
GameKey PROC
    CMP AL,'m'
    JE ToggleMusic
    CMP AL,'M'
    JE ToggleMusic
    CMP Mode,0
    JNE KeyNotMenu
    JMP MenuKey
KeyNotMenu:
    CMP Mode,1
    JNE KeyNotPlaying
    JMP PlayKey
KeyNotPlaying:
    CMP Mode,2
    JNE KeyNotPause
    JMP PauseKey
KeyNotPause:
    CMP Mode,3
    JNE KeyDone
    CMP AL,27
    JE ReturnMenu
    CMP AL,13
    JE ReturnMenu
KeyDone:
    RET
ToggleMusic:
    XOR MusicEnabled,1
    JMP Changed
ReturnMenu:
    MOV Mode,0
    MOV Selection,0
    JMP Changed
MenuKey:
    CMP AH,48h
    JE MenuUp
    CMP AH,50h
    JE MenuDown
    CMP AL,27
    JE Quit
    CMP AL,13
    JNE KeyDone
    CMP Selection,0
    JE StartNew
    CMP Selection,1
    JE Credits
    CMP Selection,2
    JE ToggleMusic
Quit:
    MOV Mode,5
    RET
StartNew:
    CALL NewGame
    JMP Changed
Credits:
    MOV Mode,3
    JMP Changed
MenuUp:
    ADD Selection,3
    AND Selection,3
    JMP Changed
MenuDown:
    INC Selection
    AND Selection,3
    JMP Changed
PlayKey:
    CMP AL,27
    JE EnterPause
    CMP AL,'p'
    JE EnterPause
    CMP AL,'P'
    JE EnterPause
    CMP AH,50h
    JE ManualFall
    MOV AL,PieceX
    MOV OldX,AL
    MOV AL,Rotation
    MOV OldRot,AL
    CMP AH,4Bh
    JE MoveLeft
    CMP AH,4Dh
    JE MoveRight
    CMP AH,48h
    JE RotatePiece
    RET
MoveLeft:
    DEC PieceX
    JMP ValidateMove
MoveRight:
    INC PieceX
    JMP ValidateMove
RotatePiece:
    INC Rotation
    AND Rotation,3
ValidateMove:
    CALL CanPlace
    JNC Changed
    MOV AL,OldX
    MOV PieceX,AL
    MOV AL,OldRot
    MOV Rotation,AL
    RET
ManualFall:
    MOV Gravity,0
    CALL Fall
    RET
EnterPause:
    MOV Mode,2
    MOV Selection,0
    JMP Changed
PauseKey:
    CMP AL,27
    JE ResumeGame
    CMP AL,'p'
    JE ResumeGame
    CMP AL,'P'
    JE ResumeGame
    CMP AH,48h
    JE PauseUp
    CMP AH,50h
    JE PauseDown
    CMP AL,13
    JNE PauseDone
    CMP Selection,0
    JE ResumeGame
    CMP Selection,1
    JE PauseMusic
    JMP ReturnMenu
PauseMusic:
    JMP ToggleMusic
PauseUp:
    CMP Selection,0
    JNE PauseDec
    MOV Selection,3
PauseDec:
    DEC Selection
    JMP Changed
PauseDown:
    INC Selection
    CMP Selection,3
    JB Changed
    MOV Selection,0
    JMP Changed
ResumeGame:
    MOV Mode,1
Changed:
    MOV Dirty,1
PauseDone:
    RET
GameKey ENDP
END
