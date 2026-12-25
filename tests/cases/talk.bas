' Long texts in lines, Thai too, the box of a dialogue and menus, keys that the player
' chooses, and what is typed. A script presses the keys.
'$IMPORT:'arcadebox'
$CONSOLE
DIM SHARED said AS LONG
Game "talk", 200, 120
zero$ = CHR$(226) + CHR$(128) + CHR$(139) ' a zero width space
Lines "The quick brown fox jumps over the lazy dog", 100
Lines "one|two||four" + CHR$(13) + CHR$(10) + "five", 100
Lines "Donaudampfschifffahrt", 80
Lines "", 80
_ECHO "count" + STR$(GameTextLines("The quick brown fox", 80)) + STR$(GameTextLines("The quick brown fox", 80, 2)) + STR$(GameTextLines("", 9))
' Thai: no line starts with a mark or a vowel that belongs to the letter before it, none
' ends with one that belongs to the next, and nothing is lost
thai$ = "สวัสดีชาวโลก วันนี้เราจะไปผจญภัยในป่าใหญ่ เพื่อตามหาน้ำพุวิเศษที่ซ่อนอยู่หลังเขาเก้าลูก"
FOR w = 30 TO 190 STEP 10
    s$ = arcWrap$(thai$, w, 1)
    IF Bare$(s$) <> Bare$(thai$) THEN _ECHO "lost at" + STR$(w)
    p = 1
    DO WHILE p <= LEN(s$)
        q = INSTR(p, s$ + CHR$(10), CHR$(10)): row$ = MID$(s$, p, q - p): p = q + 1: n = n + 1
        IF GameTextWidth(row$) > w + 1 THEN _ECHO "wide" + STR$(w) + " " + row$
        i = 1: c = arcChar&(row$, i)
        IF c = &HE30 OR c = &HE32 OR c = &HE33 OR c = &HE45 OR c = &HE46 OR arcIsMark%(c) THEN _ECHO "starts wrong " + row$
        i = LEN(row$) - 2: c = arcChar&(row$, i)
        IF c >= &HE40 AND c <= &HE44 THEN _ECHO "ends wrong " + row$
    LOOP
NEXT
_ECHO "thai" + STR$(n > 40)
s$ = arcWrap$("กขค" + zero$ + "งจฉ", 25, 1): _ECHO "zero width " + Shown$(s$)
' the stop does not fit any more, whatever the font: it may not start a line
arcSteps "日本語。", 1: x = arcgStepX(arcgStepN) - 1
s$ = arcWrap$("日本語。日本語", x, 1): _ECHO "japanese" + STR$(INSTR(s$, CHR$(10) + "。")) + STR$(INSTR(s$, CHR$(10)) > 0)

' a dialogue of two texts, then a menu, then a key, then a name
GameSayLook GameColor("navy"), GameColor("white"), 60
GameSay "Hello there, traveller. The bridge is broken, and so you have to go round the lake.|Ask the miller|for the way|and do not|talk to the crow.", "Mira"
GameSay "ไปได้แล้ว"
SetKeys "jump", "space, k"
page = 1
DO WHILE GameOpen
    IF GameSaying THEN
        IF arcgSayN <> texts THEN texts = arcgSayN: Say "texts" + STR$(texts)
        IF arcgSayAt = 2 AND page = 1 THEN page = 2: Say "page" + STR$(arcgSayAt) + STR$(arcgSayPages)
        IF arcgSayFull AND full <> texts * 10 + arcgSayAt THEN full = texts * 10 + arcgSayAt: Say "all is there"
        IF KeyPressed("enter") THEN hidden = -1
    ELSEIF part = 0 THEN
        part = 1: Say "said" + STR$(hidden)
    END IF
    IF part = 1 THEN
        IF GameFrame > 0 THEN n = GameMenu("Start|Sound|End", 30)
        IF GameMenuAt <> at THEN at = GameMenuAt: Say "at" + STR$(at)
        IF GameMenuTurn THEN Say "turn" + STR$(GameMenuTurn)
        IF n THEN Say "takes" + STR$(n): part = 2: _CONTINUE
    END IF
    IF part = 2 THEN
        k$ = KeyAny$
        IF k$ <> "" THEN
            SetKeys "jump", k$: part = 3: Say "jump is " + KeysOf$("jump") + ", start is " + KeysOf$("start") + ", " + KeysOf$("dance") + "."
            _CONTINUE
        END IF
    END IF
    IF part = 3 THEN
        IF KeyPressed("jump") THEN Say "jumps": part = 4: _CONTINUE
    END IF
    IF part = 4 THEN
        IF LEFT$(KeyAny$, 3) = "pad" THEN Say KeyAny$ + STR$(GameControllers > 0)
        was$ = who$: GameType who$, 4
        IF who$ <> was$ THEN Say "name " + who$ + STR$(LEN(who$))
    END IF
LOOP
FOR i = 1 TO said: KILL "arcadebox_talk_" + _TOSTR$(i): NEXT
SYSTEM

SUB Lines (text$, w)
    _ECHO Shown$(arcWrap$(text$, w, 1))
END SUB

FUNCTION Shown$ (s$)
    FOR i = 1 TO LEN(s$)
        IF ASC(s$, i) = 10 THEN t$ = t$ + "/" ELSE t$ = t$ + MID$(s$, i, 1)
    NEXT
    Shown$ = "[" + t$ + "]"
END FUNCTION

FUNCTION Bare$ (s$)
    FOR i = 1 TO LEN(s$)
        IF ASC(s$, i) > 32 THEN t$ = t$ + MID$(s$, i, 1)
    NEXT
    Bare$ = t$
END FUNCTION

' The script waits for the file of every line that is printed.
SUB Say (s AS STRING)
    _ECHO s
    said = said + 1
    OPEN "arcadebox_talk_" + _TOSTR$(said) FOR OUTPUT AS #1: CLOSE #1
END SUB
