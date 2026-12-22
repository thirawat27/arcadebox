' Saved numbers: keys and titles of any characters, and files of 0.3.0 and before.
'$IMPORT:'arcadebox'
$CONSOLE
Game "arcadebox saves", 40, 30
GameSave "best", 10: GameSave "100% time", 1.5: GameSave "best=easy", 20
GameSave "a" + CHR$(13) + CHR$(10) + "b", 5: GameSave CHR$(1) + "E", 6: GameSave "=", 7
GameSave "best", 11
_ECHO "keys" + STR$(GameLoad("best")) + STR$(GameLoad("100% time")) + STR$(GameLoad("best=easy")) + STR$(GameLoad("a" + CHR$(13) + CHR$(10) + "b")) + STR$(GameLoad(CHR$(1) + "E")) + STR$(GameLoad("="))
file$ = arcSaveFile$(0): _ECHO "file " + MID$(file$, _INSTRREV(file$, "/") + 1)
Show file$
KILL file$

' a file as 0.3.0 wrote it, with a key that has = in it
OPEN file$ FOR OUTPUT AS #1: PRINT #1, "best=1": PRINT #1, "best=easy=2": PRINT #1, "50%= 3": CLOSE #1
_ECHO "old" + STR$(GameLoad("best")) + STR$(GameLoad("best=easy")) + STR$(GameLoad("50%"))
GameSave "best=easy", 4: GameSave "best", 5
_ECHO "saved again" + STR$(GameLoad("best")) + STR$(GameLoad("best=easy")) + STR$(GameLoad("50%"))
Show file$
KILL file$

' titles that a file name cannot hold keep their own files; the old file is still read
arcgTitle = "arcadebox: saves": first$ = arcSaveFile$(0)
old$ = LEFT$(first$, _INSTRREV(first$, "/")) + "arcadebox_ saves.save"
OPEN old$ FOR OUTPUT AS #1: PRINT #1, "best=9": PRINT #1, "level=3": CLOSE #1
_ECHO "old file" + STR$(GameLoad("best"))
GameSave "best", 1
arcgTitle = "arcadebox? saves": second$ = arcSaveFile$(0): GameSave "best", 2
_ECHO "second" + STR$(GameLoad("best")) + STR$(GameLoad("level"))
arcgTitle = "arcadebox: saves"
_ECHO "first" + STR$(GameLoad("best")) + STR$(GameLoad("level"))
_ECHO "files" + STR$(first$ <> second$) + STR$(_FILEEXISTS(first$)) + STR$(_FILEEXISTS(second$))
KILL old$
IF _FILEEXISTS(first$) THEN KILL first$
IF _FILEEXISTS(second$) THEN KILL second$
arcgTitle = "arcadebox " + STRING$(100, "a") + "1": first$ = arcSaveFile$(0)
arcgTitle = "arcadebox " + STRING$(100, "a") + "2": _ECHO "long titles" + STR$(first$ <> arcSaveFile$(0))
SYSTEM

SUB Show (file$)
    DIM row AS STRING, i AS LONG
    OPEN file$ FOR INPUT AS #1
    DO UNTIL EOF(1)
        LINE INPUT #1, row
        FOR i = 1 TO LEN(row)
            IF ASC(row, i) < 32 THEN MID$(row, i, 1) = "~"
        NEXT
        _ECHO "  " + row
    LOOP
    CLOSE #1
END SUB
