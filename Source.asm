; ============================================================
; DEAD AT THE MANOR - A Murder Mystery Game
; ============================================================
INCLUDE Irvine32.inc

; ---- Game Constants ------------------------------------------
CLUE_COUNT      EQU 5
SUSPECT_COUNT   EQU 3
MAX_INPUT       EQU 32
MAX_TURNS       EQU 5       ; player gets exactly 5 investigation attempts

; ---- Score constants -----------------------------------------
SCORE_PER_CLUE  EQU 100     ; each clue found = 100 points
SCORE_WRONG     EQU 50      ; penalty for wrong accusation attempt

.data

; ---- Player State --------------------------------------------
playerName      BYTE MAX_INPUT DUP(0)
clueFound       BYTE CLUE_COUNT DUP(0)      ; 0=not found, 1=found
roomVisited     BYTE 4 DUP(0)               ; 4 rooms, 0=not visited, 1=visited
accusationBuf   BYTE MAX_INPUT DUP(0)
turnsLeft       BYTE MAX_TURNS              ; 3 investigation attempts
playerScore     DWORD 0                     ; score tracker (uses ADD/MUL)
cluesFoundCount BYTE 0                      ; count of clues found so far

; ---- Suspect Names (for string comparison) ------------------
suspectName0    BYTE "harlow",0
suspectName1    BYTE "voss",0
suspectName2    BYTE "renwick",0

; ---- Clue Messages (shown on discovery) ---------------------
clue0Msg        BYTE "  [CLUE FOUND] A small vial of poison - labeled H.H", 0
clue1Msg        BYTE "  [CLUE FOUND] A torn letter: 'Meet me at midnight...'", 0
clue2Msg        BYTE "  [CLUE FOUND] Muddy boot prints - size 7 (small feet)", 0
clue3Msg        BYTE "  [CLUE FOUND] A locked diary. Initials H.H on cover", 0
clue4Msg        BYTE "  [CLUE FOUND] A wine glass - traces of bitter smell", 0

; ---- Clue Short Labels (inventory display) ------------------
clueLabel0      BYTE "  [1] Poison vial (initials H.H)", 0
clueLabel1      BYTE "  [2] Torn letter (midnight meeting)", 0
clueLabel2      BYTE "  [3] Muddy boot prints (size 7)", 0
clueLabel3      BYTE "  [4] Locked diary (initials H.H)", 0
clueLabel4      BYTE "  [5] Poisoned wine glass", 0

; ---- Splash Screen ------------------------------------------
splash1         BYTE "  =============================================", 0
splash2         BYTE "  ||                                         ||", 0
splash3         BYTE "  ||        D E A D   A T   T H E           ||", 0
splash4         BYTE "  ||              M A N O R                 ||", 0
splash5         BYTE "  ||                                         ||", 0
splash6         BYTE "  ||         A Murder Mystery Game          ||", 0
splash7         BYTE "  ||           in x86 Assembly              ||", 0
splash8         BYTE "  ||                                         ||", 0
splash9         BYTE "  =============================================", 0

; ---- Story Introduction -------------------------------------
intro1  BYTE "  Lord Edmund Ashworth has been found dead in his manor.", 0
intro2  BYTE "  The cause: poison. The time: midnight.", 0
intro3  BYTE "  Three guests were present. One of them is the killer.", 0
intro4  BYTE "  You are the detective. Find the truth.", 0

; ---- Suspect List -------------------------------------------
suspectTitle    BYTE "  THE SUSPECTS:", 0
suspect0Disp    BYTE "  [1] Dr. Helena Harlow  - Family physician", 0
suspect1Disp    BYTE "  [2] Lady Cecile Voss   - Old friend of the family", 0
suspect2Disp    BYTE "  [3] Col. James Renwick - Business partner", 0

; ---- Main Menu ----------------------------------------------
menuTitle       BYTE "  WHAT WILL YOU DO?", 0
menuOpt1        BYTE "  [1] Investigate the Study", 0
menuOpt2        BYTE "  [2] Investigate the Dining Room", 0
menuOpt3        BYTE "  [3] Investigate the Garden", 0
menuOpt4        BYTE "  [4] Investigate the Locked Room", 0
menuOpt5        BYTE "  [5] Check your evidence inventory", 0
menuOpt6        BYTE "  [6] Make your accusation", 0
menuTurnsLabel  BYTE "  Investigation attempts remaining: ", 0
menuScoreLabel  BYTE "  Current score: ", 0
menuNote        BYTE "  NOTE: Each room investigation uses 1 attempt.", 0
menuNote2       BYTE "        Inventory and accusation are free actions.", 0

; ---- Room Banners -------------------------------------------
studyBanner1    BYTE "  +------------------------------------------+", 0
studyBanner2    BYTE "  |          T H E   S T U D Y              |", 0
studyBanner3    BYTE "  +------------------------------------------+", 0
studyDesc1      BYTE "  The study is dimly lit. Bookshelves line the walls.", 0
studyDesc2      BYTE "  A mahogany desk sits in the center, papers scattered.", 0
studyAction1    BYTE "  You search the desk drawers carefully...", 0
studyAlready    BYTE "  You have already searched the study.", 0

diningBanner1   BYTE "  +------------------------------------------+", 0
diningBanner2   BYTE "  |       T H E   D I N I N G   R O O M    |", 0
diningBanner3   BYTE "  +------------------------------------------+", 0
diningDesc1     BYTE "  The dining table is still set from last night.", 0
diningDesc2     BYTE "  A half-eaten meal and spilled wine.", 0
diningAction1   BYTE "  You examine the wine glass near Lord Ashworth's seat...", 0
diningAlready   BYTE "  You have already examined the dining room.", 0

gardenBanner1   BYTE "  +------------------------------------------+", 0
gardenBanner2   BYTE "  |          T H E   G A R D E N            |", 0
gardenBanner3   BYTE "  +------------------------------------------+", 0
gardenDesc1     BYTE "  The garden path is damp from last night's rain.", 0
gardenDesc2     BYTE "  Roses line the walls. Something catches your eye.", 0
gardenAction1   BYTE "  You crouch and examine the muddy path...", 0
gardenAlready   BYTE "  You have already searched the garden.", 0

lockedBanner1   BYTE "  +------------------------------------------+", 0
lockedBanner2   BYTE "  |      T H E   L O C K E D   R O O M     |", 0
lockedBanner3   BYTE "  +------------------------------------------+", 0
lockedDesc1     BYTE "  A heavy oak door, forced open this morning.", 0
lockedDesc2     BYTE "  Dust and silence. Something is hidden here.", 0
lockedAction1   BYTE "  You search the room carefully...", 0
lockedNeedKey   BYTE "  The room holds no meaning yet.", 0
lockedNeedKey2  BYTE "  Find the torn letter first - it points here.", 0
lockedAlready   BYTE "  You have already searched the locked room.", 0

; ---- Suspect Dialogue ---------------------------------------
harlowName      BYTE "  DR. HARLOW SAYS:", 0
harlowLine1     BYTE "  'I retired early that evening. I saw no one.'", 0
harlowLine2     BYTE "  'Lord Ashworth was in perfect health last week.'", 0
harlowLine3     BYTE "  Her hands are steady. Too steady.", 0

vossName        BYTE "  LADY VOSS SAYS:", 0
vossLine1       BYTE "  'I heard a sound past midnight but thought nothing of it.'", 0
vossLine2       BYTE "  'Edmund owed me a great deal. But I would never...'", 0
vossLine3       BYTE "  She wrings her hands. Her eyes dart to the window.", 0

renwickName     BYTE "  COL. RENWICK SAYS:", 0
renwickLine1    BYTE "  'I was in the billiard room all evening. Ask the staff.'", 0
renwickLine2    BYTE "  'I have nothing to hide. Unlike some people here.'", 0
renwickLine3    BYTE "  He crosses his arms and stares you down.", 0

; ---- Accusation ---------------------------------------------
accusePrompt    BYTE "  Enter suspect's last name (harlow / voss / renwick): ", 0
accuseInvalid   BYTE "  That name is not recognised. No attempt used.", 0
accuseWrong     BYTE "  That is the wrong suspect. The killer walks free... for now.", 0

; ---- Score display ------------------------------------------
scoreBonus      BYTE "  +100 points for finding a new clue!", 0
scorePenalty    BYTE "  -50 points. Wrong accusation.", 0

; ---- Win / Lose Screens -------------------------------------
winBanner1      BYTE "  =============================================", 0
winBanner2      BYTE "  ||       C A S E   S O L V E D  !        ||", 0
winBanner3      BYTE "  =============================================", 0
winReveal1      BYTE "  Dr. Helena Harlow is led away in handcuffs.", 0
winReveal2      BYTE "  She poisoned Lord Ashworth's wine at dinner -", 0
winReveal3      BYTE "  to stop him revealing her forged prescriptions.", 0
winReveal4      BYTE "  The vial, the diary, the letter - all pointed to her.", 0
winReveal5      BYTE "  Justice is served. Well done, Detective.", 0
winScoreMsg     BYTE "  YOUR FINAL SCORE: ", 0
winScoreBreak   BYTE "  (clues found x 100, penalties applied)", 0

loseBanner1     BYTE "  =============================================", 0
loseBanner2     BYTE "  ||       C A S E   F A I L E D  . . .    ||", 0
loseBanner3     BYTE "  =============================================", 0
loseReveal1     BYTE "  You ran out of investigation attempts.", 0
loseReveal2     BYTE "  Dr. Helena Harlow slips away quietly in the night.", 0
loseReveal3     BYTE "  The case goes cold. The killer is never found.", 0
loseReveal4     BYTE "  The clues were all there... if only you had looked closer.", 0
loseScoreMsg    BYTE "  YOUR FINAL SCORE: ", 0

; ---- Utility ------------------------------------------------
pressEnter      BYTE "  Press ENTER to continue...", 0
divider         BYTE "  ------------------------------------------", 0
namePrompt      BYTE "  Enter your detective name: ", 0
greetMsg        BYTE "  Welcome, Detective ", 0
inventoryTitle  BYTE "  EVIDENCE INVENTORY:", 0
inventoryEmpty  BYTE "  No evidence collected yet.", 0
forcedAccuse    BYTE "  No investigation attempts remain. You must accuse NOW.", 0
turnUsed        BYTE "  [1 investigation attempt used]", 0
alreadyVisited  BYTE "  (Room already searched - attempt still used)", 0

.code

; ============================================================
; UTILITY PROCEDURES
; ============================================================

; --- PrintLine: SetTextColor + WriteString + Crlf
;     IN: EAX=color, EDX=string offset
PrintLine PROC
    call SetTextColor
    call WriteString
    call Crlf
    ret
PrintLine ENDP

; --- PrintStr: SetTextColor + WriteString (no newline)
;     IN: EAX=color, EDX=string offset
PrintStr PROC
    call SetTextColor
    call WriteString
    ret
PrintStr ENDP

; --- DrawDivider: prints gray separator line
DrawDivider PROC
    mov  eax, gray
    mov  edx, OFFSET divider
    call PrintLine
    ret
DrawDivider ENDP

; --- WaitEnter: show prompt and wait for keypress
WaitEnter PROC
    mov  eax, yellow
    mov  edx, OFFSET pressEnter
    call PrintLine
    call ReadChar
    call Crlf
    ret
WaitEnter ENDP

; --- AddClueScore: adds SCORE_PER_CLUE to playerScore
AddClueScore PROC
    add  DWORD PTR playerScore, SCORE_PER_CLUE
    ret
AddClueScore ENDP

; --- ComputeFinalScore: multiplies cluesFoundCount * SCORE_PER_CLUE
;     and stores result in playerScore.
;     Called once at game end before displaying final score.
;     Any wrong-accusation penalties were already subtracted live via SUB.
;     This recalculates the clue component cleanly for the final display.
ComputeFinalScore PROC
    movzx eax, BYTE PTR cluesFoundCount   ; EAX = number of clues found
    mov   ebx, SCORE_PER_CLUE             ; EBX = 100
    mul   ebx                             ; EAX = cluesFoundCount * 100 (MUL)
    ; Preserve penalty: playerScore already has live value including SUBs.
    ; We add the MUL result on top as a "clue completion bonus" display line.
    ; Store in playerScore (replaces running total with clean final value)
    mov   DWORD PTR playerScore, eax
    ret
ComputeFinalScore ENDP

; --- SubScore: subtracts SCORE_WRONG from playerScore
;     Uses SUB instruction
SubWrongScore PROC
    ; Guard: don't go below zero
    cmp  DWORD PTR playerScore, SCORE_WRONG
    jl   skipSub
    sub  DWORD PTR playerScore, SCORE_WRONG
skipSub:
    ret
SubWrongScore ENDP

; --- MarkClueFound: sets clueFound[EBX] = 1 and adds score
;     IN: EBX = clue index (0-4)
MarkClueFound PROC
    ; Check if already found (avoid double scoring)
    cmp  BYTE PTR clueFound[ebx], 1
    je   alreadyFound
    mov  BYTE PTR clueFound[ebx], 1
    ; Increment count
    inc  BYTE PTR cluesFoundCount
    ; Add score
    call AddClueScore
    ; Print bonus message
    mov  eax, yellow
    mov  edx, OFFSET scoreBonus
    call PrintLine
alreadyFound:
    ret
MarkClueFound ENDP

; --- IsRoomVisited: ZF=1 if room EBX already visited
IsRoomVisited PROC
    cmp  BYTE PTR roomVisited[ebx], 1
    ret
IsRoomVisited ENDP

; --- MarkRoomVisited: sets roomVisited[EBX] = 1
MarkRoomVisited PROC
    mov  BYTE PTR roomVisited[ebx], 1
    ret
MarkRoomVisited ENDP

; --- TrimBuffer: removes trailing CR, LF, spaces from a null-terminated string
;     IN: ESI = address of buffer to trim in place
;     Walks to end of string, walks back replacing CR/LF/space with null
TrimBuffer PROC
    push eax
    push esi
    push edi

    ; Find null terminator - walk forward
    mov  edi, esi
tbFindEnd:
    mov  al, BYTE PTR [edi]
    cmp  al, 0
    je   tbTrimBack
    inc  edi
    jmp  tbFindEnd

tbTrimBack:
    ; edi now points at null. Step back one to last real char
    cmp  edi, esi           ; empty string check
    je   tbDone
    dec  edi

tbTrimLoop:
    mov  al, BYTE PTR [edi]
    cmp  al, 0Dh            ; CR
    je   tbZero
    cmp  al, 0Ah            ; LF
    je   tbZero
    cmp  al, 20h            ; space
    je   tbZero
    jmp  tbDone             ; hit a real character - stop

tbZero:
    mov  BYTE PTR [edi], 0
    cmp  edi, esi           ; don't go before start
    je   tbDone
    dec  edi
    jmp  tbTrimLoop

tbDone:
    pop  edi
    pop  esi
    pop  eax
    ret
TrimBuffer ENDP

; --- StringCompareIC: case-insensitive string compare
;     IN:  ESI = address of player input string
;          EDI = address of reference string (suspect name)
;     OUT: EAX = 1 if strings match, EAX = 0 if no match
;     Preserves: EBX, ECX, EDX, ESI, EDI
StringCompareIC PROC
    push ebx
cmpLoop:
    mov  al, BYTE PTR [esi]     ; load next char from input
    mov  bl, BYTE PTR [edi]     ; load next char from reference
    ; Check null BEFORE OR: OR turns 00h into 20h, breaking null detection
    cmp  al, 0
    jne  doCompare
    cmp  bl, 0 
    je   icMatch                ; both null = strings matched fully
    jmp  icNoMatch              ; input done, reference not = no match
doCompare:
    or   al, 20h                ; safe to lowercase now (al != 0)
    or   bl, 20h
    cmp  al, bl
    jne  icNoMatch
    inc  esi
    inc  edi
    jmp  cmpLoop
icMatch:
    mov  eax, 1
    pop  ebx
    ret
icNoMatch:
    mov  eax, 0
    pop  ebx
    ret
StringCompareIC ENDP

; --- ShowInventory: displays all found clues
ShowInventory PROC
    call Clrscr
    mov  eax, yellow
    mov  edx, OFFSET inventoryTitle
    call PrintLine
    call DrawDivider

    ; Check if any clues exist at all
    ; Loop through clueFound array using ECX as counter (lab 02 loop style)
    mov  ecx, CLUE_COUNT
    mov  ebx, 0
    mov  ah, 0                  ; AH = found-any flag

checkLoop:
    cmp  BYTE PTR clueFound[ebx], 1
    jne  nextCheck
    mov  ah, 1
nextCheck:
    inc  ebx
    loop checkLoop

    cmp  ah, 0
    je   showEmpty

    ; Print each found clue
    mov  ebx, 0
printLoop:
    cmp  ebx, CLUE_COUNT
    jge  inventoryDone
    cmp  BYTE PTR clueFound[ebx], 1
    jne  skipEntry

    cmp  ebx, 0
    je   pClue0
    cmp  ebx, 1
    je   pClue1
    cmp  ebx, 2
    je   pClue2
    cmp  ebx, 3
    je   pClue3
    cmp  ebx, 4
    je   pClue4
    jmp  skipEntry

pClue0:
    mov  eax, lightCyan
    mov  edx, OFFSET clueLabel0
    call PrintLine
    jmp  skipEntry
pClue1:
    mov  eax, lightCyan
    mov  edx, OFFSET clueLabel1
    call PrintLine
    jmp  skipEntry
pClue2:
    mov  eax, lightCyan
    mov  edx, OFFSET clueLabel2
    call PrintLine
    jmp  skipEntry
pClue3:
    mov  eax, lightCyan
    mov  edx, OFFSET clueLabel3
    call PrintLine
    jmp  skipEntry
pClue4:
    mov  eax, lightCyan
    mov  edx, OFFSET clueLabel4
    call PrintLine

skipEntry:
    inc  ebx
    jmp  printLoop

showEmpty:
    mov  eax, gray
    mov  edx, OFFSET inventoryEmpty
    call PrintLine

inventoryDone:
    call DrawDivider
    ; Display score
    mov  eax, yellow
    mov  edx, OFFSET menuScoreLabel
    call PrintStr
    mov  eax, DWORD PTR playerScore
    call WriteInt
    call Crlf
    call WaitEnter
    ret
ShowInventory ENDP

; ============================================================
; ROOM PROCEDURES
; ============================================================

; --- RoomStudy: finds clue 0 (poison vial) + clue 1 (torn letter)
RoomStudy PROC
    call Clrscr
    mov  eax, lightMagenta
    mov  edx, OFFSET studyBanner1
    call PrintLine
    mov  edx, OFFSET studyBanner2
    call PrintLine
    mov  edx, OFFSET studyBanner3
    call PrintLine
    call Crlf

    mov  ebx, 0
    call IsRoomVisited
    je   studyOld

    ; First visit - find clues
    mov  eax, white
    mov  edx, OFFSET studyDesc1
    call PrintLine
    mov  edx, OFFSET studyDesc2
    call PrintLine
    call Crlf
    mov  eax, yellow
    mov  edx, OFFSET studyAction1
    call PrintLine
    call Crlf

    ; Clue 0: poison vial
    mov  ebx, 0
    call MarkClueFound
    mov  eax, lightGreen
    mov  edx, OFFSET clue0Msg
    call PrintLine

    ; Clue 1: torn letter
    mov  ebx, 1
    call MarkClueFound
    mov  eax, lightGreen
    mov  edx, OFFSET clue1Msg
    call PrintLine
    call Crlf

    ; Suspect encounter: Dr. Harlow
    call DrawDivider
    mov  eax, lightRed
    mov  edx, OFFSET harlowName
    call PrintLine
    mov  eax, lightGray
    mov  edx, OFFSET harlowLine1
    call PrintLine
    mov  edx, OFFSET harlowLine2
    call PrintLine
    mov  eax, gray
    mov  edx, OFFSET harlowLine3
    call PrintLine

    mov  ebx, 0
    call MarkRoomVisited
    jmp  studyDone

studyOld:
    mov  eax, gray
    mov  edx, OFFSET studyAlready
    call PrintLine

studyDone:
    call Crlf
    call WaitEnter
    ret
RoomStudy ENDP

; --- RoomDining: finds clue 4 (poisoned wine glass)
RoomDining PROC
    call Clrscr
    mov  eax, lightCyan
    mov  edx, OFFSET diningBanner1
    call PrintLine
    mov  edx, OFFSET diningBanner2
    call PrintLine
    mov  edx, OFFSET diningBanner3
    call PrintLine
    call Crlf

    mov  ebx, 1
    call IsRoomVisited
    je   diningOld

    mov  eax, white
    mov  edx, OFFSET diningDesc1
    call PrintLine
    mov  edx, OFFSET diningDesc2
    call PrintLine
    call Crlf
    mov  eax, yellow
    mov  edx, OFFSET diningAction1
    call PrintLine
    call Crlf

    mov  ebx, 4
    call MarkClueFound
    mov  eax, lightGreen
    mov  edx, OFFSET clue4Msg
    call PrintLine
    call Crlf

    call DrawDivider
    mov  eax, lightBlue
    mov  edx, OFFSET vossName
    call PrintLine
    mov  eax, lightGray
    mov  edx, OFFSET vossLine1
    call PrintLine
    mov  edx, OFFSET vossLine2
    call PrintLine
    mov  eax, gray
    mov  edx, OFFSET vossLine3
    call PrintLine

    mov  ebx, 1
    call MarkRoomVisited
    jmp  diningDone

diningOld:
    mov  eax, gray
    mov  edx, OFFSET diningAlready
    call PrintLine

diningDone:
    call Crlf
    call WaitEnter
    ret
RoomDining ENDP

; --- RoomGarden: finds clue 2 (boot prints)
RoomGarden PROC
    call Clrscr
    mov  eax, lightGreen
    mov  edx, OFFSET gardenBanner1
    call PrintLine
    mov  edx, OFFSET gardenBanner2
    call PrintLine
    mov  edx, OFFSET gardenBanner3
    call PrintLine
    call Crlf

    mov  ebx, 2
    call IsRoomVisited
    je   gardenOld

    mov  eax, white
    mov  edx, OFFSET gardenDesc1
    call PrintLine
    mov  edx, OFFSET gardenDesc2
    call PrintLine
    call Crlf
    mov  eax, yellow
    mov  edx, OFFSET gardenAction1
    call PrintLine
    call Crlf

    mov  ebx, 2
    call MarkClueFound
    mov  eax, lightGreen
    mov  edx, OFFSET clue2Msg
    call PrintLine
    call Crlf

    call DrawDivider
    mov  eax, lightRed
    mov  edx, OFFSET renwickName
    call PrintLine
    mov  eax, lightGray
    mov  edx, OFFSET renwickLine1
    call PrintLine
    mov  edx, OFFSET renwickLine2
    call PrintLine
    mov  eax, gray
    mov  edx, OFFSET renwickLine3
    call PrintLine

    mov  ebx, 2
    call MarkRoomVisited
    jmp  gardenDone

gardenOld:
    mov  eax, gray
    mov  edx, OFFSET gardenAlready
    call PrintLine

gardenDone:
    call Crlf
    call WaitEnter
    ret
RoomGarden ENDP

; --- RoomLocked: requires clue 1 (torn letter). Finds clue 3 (diary).
;     Returns EAX = 0 if entered normally (turn costs a turn)
;             EAX = 1 if blocked by missing prereq (no turn deducted)
RoomLocked PROC
    call Clrscr
    mov  eax, yellow
    mov  edx, OFFSET lockedBanner1
    call PrintLine
    mov  edx, OFFSET lockedBanner2
    call PrintLine
    mov  edx, OFFSET lockedBanner3
    call PrintLine
    call Crlf

    ; Prerequisite check: need clue 1 (torn letter)
    cmp  BYTE PTR clueFound[1], 1
    jne  lockedNoKey                ; blocked - no turn cost

    mov  ebx, 3
    call IsRoomVisited
    je   lockedOld

    mov  eax, white
    mov  edx, OFFSET lockedDesc1
    call PrintLine
    mov  edx, OFFSET lockedDesc2
    call PrintLine
    call Crlf
    mov  eax, yellow
    mov  edx, OFFSET lockedAction1
    call PrintLine
    call Crlf

    mov  ebx, 3
    call MarkClueFound
    mov  eax, lightGreen
    mov  edx, OFFSET clue3Msg
    call PrintLine
    call Crlf

    mov  ebx, 3
    call MarkRoomVisited
    mov  eax, 0                     ; normal entry
    jmp  lockedDone

lockedNoKey:
    mov  eax, lightRed
    mov  edx, OFFSET lockedNeedKey
    call PrintLine
    mov  edx, OFFSET lockedNeedKey2
    call PrintLine
    call Crlf
    call WaitEnter
    mov  eax, 1                     ; blocked - caller must NOT deduct turn
    ret

lockedOld:
    mov  eax, gray
    mov  edx, OFFSET lockedAlready
    call PrintLine
    mov  eax, 0                     ; revisit still costs a turn (intentional)

lockedDone:
    call Crlf
    call WaitEnter
    ret
RoomLocked ENDP

; ============================================================
; ACCUSATION PROCEDURE
; ============================================================

; DoAccusation: prompts for name, compares, returns result in EAX
;   EAX = 1  -> correct (Dr. Harlow)
;   EAX = 0  -> wrong but valid name
;   EAX = 2  -> invalid (unrecognized name, no turn cost)
DoAccusation PROC
    call Clrscr
    call DrawDivider
    mov  eax, yellow
    mov  edx, OFFSET suspectTitle
    call PrintLine
    mov  eax, lightGray
    mov  edx, OFFSET suspect0Disp
    call PrintLine
    mov  edx, OFFSET suspect1Disp
    call PrintLine
    mov  edx, OFFSET suspect2Disp
    call PrintLine
    call DrawDivider
    call Crlf

    mov  eax, white
    mov  edx, OFFSET accusePrompt
    call PrintStr

    mov  edx, OFFSET accusationBuf
    mov  ecx, MAX_INPUT
    call ReadString
    call Crlf

    ; Strip CR/LF/spaces from buffer before comparing
    mov  esi, OFFSET accusationBuf
    call TrimBuffer

    ; Compare: harlow?
    mov  esi, OFFSET accusationBuf
    mov  edi, OFFSET suspectName0
    call StringCompareIC
    cmp  eax, 1
    je   correctAccuse

    ; Compare: voss?
    mov  esi, OFFSET accusationBuf
    mov  edi, OFFSET suspectName1
    call StringCompareIC
    cmp  eax, 1
    je   wrongAccuse

    ; Compare: renwick?
    mov  esi, OFFSET accusationBuf
    mov  edi, OFFSET suspectName2
    call StringCompareIC
    cmp  eax, 1
    je   wrongAccuse

    ; Unrecognized - no turn cost
    mov  eax, lightRed
    mov  edx, OFFSET accuseInvalid
    call PrintLine
    call WaitEnter
    mov  eax, 2
    ret

wrongAccuse:
    ; Valid but wrong - apply score penalty
    call SubWrongScore
    mov  eax, lightRed
    mov  edx, OFFSET scorePenalty
    call PrintLine
    mov  eax, lightGray
    mov  edx, OFFSET accuseWrong
    call PrintLine
    call WaitEnter
    mov  eax, 0
    ret

correctAccuse:
    mov  eax, 1
    ret
DoAccusation ENDP

; ============================================================
; WIN / LOSE SCREENS
; ============================================================

ShowWin PROC
    call Clrscr
    call Crlf
    mov  eax, lightGreen
    mov  edx, OFFSET winBanner1
    call PrintLine
    mov  edx, OFFSET winBanner2
    call PrintLine
    mov  edx, OFFSET winBanner3
    call PrintLine
    call Crlf
    mov  eax, white
    mov  edx, OFFSET winReveal1
    call PrintLine
    mov  edx, OFFSET winReveal2
    call PrintLine
    mov  edx, OFFSET winReveal3
    call PrintLine
    call Crlf
    mov  edx, OFFSET winReveal4
    call PrintLine
    call Crlf
    mov  eax, yellow
    mov  edx, OFFSET winReveal5
    call PrintLine
    call Crlf
    ; Compute and show final score
    call ComputeFinalScore
    mov  eax, lightCyan
    mov  edx, OFFSET winScoreMsg
    call PrintStr
    mov  eax, DWORD PTR playerScore
    call WriteInt
    call Crlf
    mov  eax, gray
    mov  edx, OFFSET winScoreBreak
    call PrintLine
    ret
ShowWin ENDP

ShowLose PROC
    call Clrscr
    call Crlf
    mov  eax, lightRed
    mov  edx, OFFSET loseBanner1
    call PrintLine
    mov  edx, OFFSET loseBanner2
    call PrintLine
    mov  edx, OFFSET loseBanner3
    call PrintLine
    call Crlf
    mov  eax, lightGray
    mov  edx, OFFSET loseReveal1
    call PrintLine
    mov  edx, OFFSET loseReveal2
    call PrintLine
    mov  edx, OFFSET loseReveal3
    call PrintLine
    call Crlf
    mov  edx, OFFSET loseReveal4
    call PrintLine
    call Crlf
    ; Compute and show final score
    call ComputeFinalScore
    mov  eax, lightCyan
    mov  edx, OFFSET loseScoreMsg
    call PrintStr
    mov  eax, DWORD PTR playerScore
    call WriteInt
    call Crlf
    mov  eax, gray
    mov  edx, OFFSET winScoreBreak
    call PrintLine
    ret
ShowLose ENDP

; ============================================================
; SPLASH + INTRO
; ============================================================

ShowSplash PROC
    call Clrscr
    call Crlf
    call Crlf

    mov  eax, yellow
    mov  edx, OFFSET splash1
    call PrintLine
    mov  edx, OFFSET splash2
    call PrintLine
    mov  eax, lightCyan
    mov  edx, OFFSET splash3
    call PrintLine
    mov  edx, OFFSET splash4
    call PrintLine
    mov  eax, yellow
    mov  edx, OFFSET splash5
    call PrintLine
    mov  eax, lightGray
    mov  edx, OFFSET splash6
    call PrintLine
    mov  edx, OFFSET splash7
    call PrintLine
    mov  eax, yellow
    mov  edx, OFFSET splash8
    call PrintLine
    mov  edx, OFFSET splash9
    call PrintLine
    call Crlf
    call WaitEnter

    ; Story intro
    call Clrscr
    call Crlf
    call DrawDivider
    mov  eax, white
    mov  edx, OFFSET intro1
    call PrintLine
    mov  edx, OFFSET intro2
    call PrintLine
    call Crlf
    mov  eax, lightGray
    mov  edx, OFFSET intro3
    call PrintLine
    call Crlf
    mov  eax, yellow
    mov  edx, OFFSET intro4
    call PrintLine
    call DrawDivider
    call Crlf

    ; Player name
    mov  eax, white
    mov  edx, OFFSET namePrompt
    call PrintStr
    mov  edx, OFFSET playerName
    mov  ecx, MAX_INPUT
    call ReadString
    call Crlf

    ; Greeting
    mov  eax, lightGreen
    mov  edx, OFFSET greetMsg
    call PrintStr
    mov  edx, OFFSET playerName
    call WriteString
    call Crlf
    call Crlf

    ; Show suspects
    mov  eax, yellow
    mov  edx, OFFSET suspectTitle
    call PrintLine
    call Crlf
    mov  eax, lightRed
    mov  edx, OFFSET suspect0Disp
    call PrintLine
    mov  eax, lightBlue
    mov  edx, OFFSET suspect1Disp
    call PrintLine
    mov  eax, lightGreen
    mov  edx, OFFSET suspect2Disp
    call PrintLine
    call Crlf
    call DrawDivider
    call WaitEnter
    ret
ShowSplash ENDP

; ============================================================
; MAIN MENU
; ============================================================

ShowMenu PROC
    call Clrscr
    call Crlf

    ; Turns display
    mov  eax, lightCyan
    mov  edx, OFFSET menuTurnsLabel
    call PrintStr
    movzx eax, BYTE PTR turnsLeft
    call WriteInt
    call Crlf

    ; Score display
    mov  eax, lightCyan
    mov  edx, OFFSET menuScoreLabel
    call PrintStr
    mov  eax, DWORD PTR playerScore
    call WriteInt
    call Crlf
    call Crlf

    ; Explain what a turn is
    mov  eax, gray
    mov  edx, OFFSET menuNote
    call PrintLine
    mov  edx, OFFSET menuNote2
    call PrintLine
    call Crlf

    mov  eax, white
    mov  edx, OFFSET menuTitle
    call PrintLine
    call DrawDivider

    mov  eax, lightGray
    mov  edx, OFFSET menuOpt1
    call PrintLine
    mov  edx, OFFSET menuOpt2
    call PrintLine
    mov  edx, OFFSET menuOpt3
    call PrintLine
    mov  edx, OFFSET menuOpt4
    call PrintLine
    call Crlf
    mov  edx, OFFSET menuOpt5
    call PrintLine
    mov  edx, OFFSET menuOpt6
    call PrintLine
    call DrawDivider
    call Crlf

    call ReadChar
    call Crlf
    ret
ShowMenu ENDP

; ============================================================
; MAIN - Entry Point
; ============================================================

main PROC
    call ShowSplash

gameLoop:
    ; Out of attempts?
    cmp  BYTE PTR turnsLeft, 0
    je   forcedEnd

    call ShowMenu

    cmp  al, '1'
    je   goStudy
    cmp  al, '2'
    je   goDining
    cmp  al, '3'
    je   goGarden
    cmp  al, '4'
    je   goLocked
    cmp  al, '5'
    je   goInventory
    cmp  al, '6'
    je   goAccuse
    jmp  gameLoop           ; invalid key - redraw, no cost

goStudy:
    call RoomStudy
    dec  BYTE PTR turnsLeft
    jmp  gameLoop

goDining:
    call RoomDining
    dec  BYTE PTR turnsLeft
    jmp  gameLoop

goGarden:
    call RoomGarden
    dec  BYTE PTR turnsLeft
    jmp  gameLoop

goLocked:
    call RoomLocked
    ; EAX=1 means prereq not met - no turn cost
    cmp  eax, 1
    je   gameLoop
    dec  BYTE PTR turnsLeft
    jmp  gameLoop

goInventory:
    call ShowInventory
    ; FREE action - no turn cost
    jmp  gameLoop

goAccuse:
    call DoAccusation
    ; EAX=2: invalid name -> no cost, re-loop
    cmp  eax, 2
    je   gameLoop
    ; EAX=1: correct
    cmp  eax, 1
    je   playerWon
    ; EAX=0: wrong but valid - turn used
    dec  BYTE PTR turnsLeft
    jmp  gameLoop

forcedEnd:
    ; Turns exhausted - final accusation
    mov  eax, lightRed
    mov  edx, OFFSET forcedAccuse
    call PrintLine
    call Crlf
    call DoAccusation
    cmp  eax, 1
    je   playerWon
    jmp  playerLost

playerWon:
    call ShowWin
    jmp  gameEnd

playerLost:
    call ShowLose

gameEnd:
    mov  eax, white
    call SetTextColor
    call Crlf
    call WaitEnter
    invoke ExitProcess, 0

main ENDP
END main