; #REGION DIRECTIVAS
.MODEL SMALL
PUBLIC AudioTick, AudioSync, AudioStop
EXTRN MusicEnabled:BYTE
; #REGION DATOS
.DATA
; LA4, SI4, DO5. Divisores PIT (1193182 Hz).
; #REGION DATOS MUSICALES

; DO4, RE4, SOL4, SI4, DO5, RE5, MI5, FA5, SOL5, LA5, SI5, DO6
Divisors DW 4561,4063,3044,2416,2280,2032,1810,1708,1522,1356,1208,1140
Melody DB 9,6,7,8,7,6,5,5,7,8,10,9,8,6,6,6
       DB 9,7,10,9,6,7,8,7,6,5,5,7,9,10,11,0
       DB 1,2,2,3,4,6,8,9,10
MelodyEnd LABEL BYTE
MelodyEnd LABEL BYTE
NoteIndex DW 0
Remaining DB 0
; #REGION PROCEDIMIENTOS
.CODE
AudioStop PROC
    IN AL,61h
    AND AL,0FCh
    OUT 61h,AL
    RET
AudioStop ENDP
AudioSync PROC
    CMP MusicEnabled,0
    JNE SyncDone
    CALL AudioStop
    MOV Remaining,0
SyncDone:
    RET
AudioSync ENDP
AudioTick PROC
    CMP MusicEnabled,0
    JE AudioDone
    CMP Remaining,0
    JE NewNote
    DEC Remaining
    JZ NewNote
    CMP Remaining,1
    JNE AudioDone
    CALL AudioStop
    RET
NewNote:
    MOV BX,NoteIndex
    XOR AX,AX
    MOV AL,Melody[BX]
    SHL AX,1
    MOV SI,AX
    MOV AL,0B6h
    OUT 43h,AL
    MOV AX,Divisors[SI]
    OUT 42h,AL
    MOV AL,AH
    OUT 42h,AL
    IN AL,61h
    OR AL,3
    OUT 61h,AL
    MOV Remaining,7
    INC NoteIndex
    CMP NoteIndex,MelodyEnd-Melody
    JB AudioDone
    MOV NoteIndex,0
AudioDone:
    RET
AudioTick ENDP
END
