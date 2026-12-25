' New parts of arcadebox checked with the package qbtest: qbit install qbtest
'$IMPORT:'arcadebox'
'$IMPORT:'qbtest'
$CONSOLE
TestTiming 0
DIM a AS Sprite, b AS Sprite
Game "arcadebox checks", 100, 60
PictureArt "ten", STRING$(10, "r") + "|||||||||" + STRING$(10, "r")
_DEST _CONSOLE ' qbtest prints with PRINT, which would go into the window

TestGroup "time"
Test "GameEase starts at 0 and ends at 1"
FOR i = 1 TO 7
    how$ = _TRIM$(MID$("linear in     out    inout  back   bounce elastic", i * 7 - 6, 7))
    ExpectNear GameEase(0, how$), 0, .001, how$: ExpectNear GameEase(1, how$), 1, .001, how$
NEXT
Test "a tween is halfway after half its frames"
ok = GameOpen: TweenStart "x", 10, 30, 10
FOR i = 1 TO 5: ok = GameOpen: NEXT
ExpectNear TweenAt("x"), 20, .001: ExpectFalse TweenDone("x")
_DEST _CONSOLE

TestGroup "sprites"
Test "round sprites touch by their distance"
a.Place 20, 20, "ten": b.Place 27, 27, "ten": a.isRound = -1: b.isRound = -1
Expect a.Touches(b): b.x = 28: b.y = 28: ExpectFalse a.Touches(b)
Test "a bounce keeps the sum of the speeds"
b.x = 28: b.y = 20: a.vx = 3: b.vx = -1
Expect a.BounceOff(b, .5): ExpectNear a.vx + b.vx, 2, .001: ExpectBetween a.vx, -1, 1

TestGroup "saved things"
Test "a text comes back as it was"
text$ = "ก=ข" + CHR$(10) + CHR$(1) + "="
GameSaveText "t", text$: ExpectText GameLoadText("t"), text$
Test "a slot has values of its own"
GameSlot 2: ExpectText GameLoadText("t", "none"), "none": GameSlot 0
KILL arcSaveFile$(0)
Test "the same seed gives the same numbers"
RandomSeed 7: n = RandomFrom(1, 1000): m = RandomFrom(1, 1000): RandomSeed 7
ExpectEqual RandomFrom(1, 1000), n: ExpectEqual RandomFrom(1, 1000), m
TestDone
