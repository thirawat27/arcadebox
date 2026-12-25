' Texts, saved games in slots, the table of the best and the keys of the player in the
' file of the game, and chance that can be repeated.
'$IMPORT:'arcadebox'
$CONSOLE
Game "arcadebox kept", 160, 100
odd$ = "a=b" + CHR$(1) + "S1" + CHR$(1) + CHR$(10) + "ไทย" + CHR$(13) + "="
GameSaveText "name", odd$: GameSaveText "none", ""
_ECHO "text" + STR$(GameLoadText("name") = odd$) + " [" + GameLoadText("none", "x") + "] " + GameLoadText("lost", "x") + STR$(GameLoad("name"))

' slots do not see each other, nor the values without a slot
GameSave "level", 1
GameSlot 1: GameSave "level", 5: GameSave "gold", 70
GameSlot 12: GameSave "level", 9
r$ = r$ + "slots" + STR$(GameLoad("level")) + STR$(GameLoad("gold", -1))
GameSlot 1: r$ = r$ + STR$(GameLoad("level")) + STR$(GameLoad("gold"))
GameSlot 0: _ECHO r$ + STR$(GameLoad("level")) + STR$(GameLoad("gold", -1)): r$ = ""
_ECHO "used" + STR$(GameSlotUsed(0)) + STR$(GameSlotUsed(1)) + STR$(GameSlotUsed(2)) + STR$(GameSlotUsed(12)) + STR$(GameSlotUsed(-3))
GameSlotClear 1: _ECHO "cleared" + STR$(GameSlotUsed(1)) + STR$(GameSlotUsed(12)) + STR$(GameLoad("level"))
GameSlotClear 0: _ECHO "all stays" + STR$(GameLoad("level"))

' the table: ten places, an equal score is behind, a name of any signs
FOR i = 1 TO 12: place = HighScoreAdd(i * 10, "p" + _TOSTR$(i)): NEXT
_ECHO "places" + STR$(place) + STR$(HighScorePlace(120)) + STR$(HighScorePlace(25)) + STR$(HighScorePlace(35)) + STR$(HighScorePlace(30))
_ECHO "row" + STR$(HighScoreValue(1)) + " " + HighScoreName(1) + STR$(HighScoreValue(10)) + " " + HighScoreName(10) + STR$(HighScoreValue(11)) + " [" + HighScoreName(0) + "]"
n = HighScoreAdd(99.5, "สม" + CHR$(9) + "ชาย" + CHR$(10) + "=", "easy")
n = HighScoreAdd(-3, STRING$(200, "x"), "easy")
arcgTableKnown = 0 ' as the next time the game is played
_ECHO "easy" + STR$(n) + STR$(HighScoreValue(1, "easy")) + " " + HighScoreName(1, "easy") + STR$(HighScoreValue(2, "easy")) + STR$(LEN(HighScoreName(2, "easy")))
FOR i = 1 TO 40: long$ = long$ + "ก": NEXT
n = HighScoreAdd(1000, long$, "easy"): _ECHO "whole letters" + STR$(LEN(HighScoreName(1, "easy")) MOD 3)
IF GameOpen THEN HighScoreDraw 4, 2: _SOURCE _DEST: gold~& = GameColor("yellow")
HighScoreClear: _ECHO "empty" + STR$(HighScoreValue(1)) + STR$(HighScorePlace(-9)) + STR$(HighScoreValue(1, "easy"))

' keys
SetKeys "jump", "space": SetKeys "hop", "h, pad a": KeysSave
SetKeys "jump", "x": SetKeys "hop", "y": _ECHO "keys" + STR$(KeysLoad) + " " + KeysOf("jump") + " | " + KeysOf("hop") + " | " + KeysOf("left")
KILL arcSaveFile$(0): _ECHO "no file" + STR$(KeysLoad) + STR$(HighScorePlace(1)) + STR$(GameSlotUsed(1)) + GameLoadText("name")

' a file that is broken is no more than empty
OPEN arcSaveFile$(-1) FOR OUTPUT AS #1
PRINT #1, "=": PRINT #1, CHR$(1): PRINT #1, CHR$(1) + "K=abc": PRINT #1, CHR$(1) + "H=x" + CHR$(1): PRINT #1, "level": CLOSE #1
arcgTableKnown = 0
_ECHO "broken" + STR$(KeysLoad) + STR$(HighScoreValue(1)) + STR$(GameLoad("level", 4)) + STR$(GameSlotUsed(1))
KILL arcSaveFile$(0)

' chance: 48271 times the number before, the rest of 2147483647
RandomSeed 5: FOR i = 1 TO 6: a$ = a$ + STR$(RandomFrom(1, 100)): NEXT
RandomSeed 5: FOR i = 1 TO 6: b$ = b$ + STR$(RandomFrom(1, 100)): NEXT
RandomSeed 6: FOR i = 1 TO 6: c$ = c$ + STR$(RandomFrom(1, 100)): NEXT
_ECHO "seed" + a$ + STR$(a$ = b$) + STR$(a$ = c$)
FOR i = 1 TO 10000
    IF RandomChance(20) THEN n = n + 1
    w$ = RandomPick("left|right|up"): IF w$ = "up" THEN ups = ups + 1
    IF w$ <> "left" AND w$ <> "right" AND w$ <> "up" THEN _ECHO "wrong " + w$
NEXT
_ECHO "chance" + STR$(ABS(n - 2000) < 200) + STR$(ABS(ups - 3333) < 250) + STR$(RandomChance(0)) + STR$(RandomChance(100)) + " [" + RandomPick("") + "]"
RandomSeed -2147483648: x = RandomFrom(1, 9): RandomSeed 2147483647: y = RandomFrom(1, 9): _ECHO "edges" + STR$(x > 0 AND x < 10) + STR$(y > 0 AND y < 10)
RandomSeed 0

low = 1
FOR i = 0 TO 2000
    v = GameNoise(i / 20, 3.3, 3)
    IF v < low THEN low = v
    IF v > high THEN high = v
    IF i > 0 AND ABS(v - was) > jump THEN jump = ABS(v - was)
    was = v
NEXT
_ECHO "noise" + STR$(low >= 0) + STR$(high <= 1) + STR$(high - low > .5) + STR$(jump < .15) + STR$(GameNoise(1.5, 2) = GameNoise(1.5, 2)) + STR$(GameNoise(1.5, 2) = GameNoise(1.5, 2, 1, 7)) + STR$(GameNoise(1E+30, -1E+30))
SYSTEM
