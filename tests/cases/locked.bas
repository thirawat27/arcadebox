' Files that another program has open: nothing is read, and the game goes on
$CONSOLE
'$IMPORT:'arcadebox'
DIM file$, save$, ok AS LONG

file$ = "locked-arcadebox.txt"
OPEN file$ FOR OUTPUT AS #1: PRINT #1, "##": CLOSE #1
Game "Locked", 40, 30
save$ = arcSaveFile$(-1)
IF _FILEEXISTS(save$) THEN KILL save$
GameSave "best", 7
MapTile "#", "none", "solid"
MapRow "#"
_ECHO "before" + STR$(MapLoad(file$)) + STR$(MapCount("#")) + STR$(GameLoad("best", 1))

OPEN file$ FOR BINARY LOCK READ WRITE AS #1
OPEN save$ FOR BINARY LOCK READ WRITE AS #2
' (macOS lets others open a locked file, so there they lose the right to)
both$ = CHR$(34) + file$ + CHR$(34) + " " + CHR$(34) + save$ + CHR$(34)
IF INSTR(_OS$, "MACOSX") THEN SHELL "chmod 000 " + both$
ok = MapLoad(file$): _ECHO "map" + STR$(ok) + STR$(MapCount("#"))
ok = TuneFile("t", file$): _ECHO "tune" + STR$(ok)
PictureFile "p", file$: PictureSheet "q", file$, 8, 8, 1: _ECHO "picture" + STR$(PictureWidth("p"))
GameFont file$: GameText 1, 1, "ok": ok = GameOpen: _ECHO "font" + STR$(ok)
GameSound file$: GameMusic file$: _ECHO "sound"
_ECHO "save" + STR$(GameLoad("best", 1)) + " [" + GameLoadText$("name", "none") + "]" + STR$(GameSlotUsed(1)) + STR$(HighScoreValue(1))
GameSave "best", 9
CLOSE #1: CLOSE #2
IF INSTR(_OS$, "MACOSX") THEN SHELL "chmod 600 " + both$
_ECHO "after" + STR$(MapLoad(file$)) + STR$(MapCount("#")) + STR$(GameLoad("best", 1))
KILL file$: KILL save$
SYSTEM
