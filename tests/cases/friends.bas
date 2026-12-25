' arcadebox in one program with other packages: a song sung by lyricvox is the music of
' the game, siamtext writes the date, and tuplewood keeps the scores of all games.
' It needs: qbit install siamtext lyricvox tuplewood
'$IMPORT:'arcadebox'
'$IMPORT:'arcadebox_thai'
'$IMPORT:'siamtext'
'$IMPORT:'lyricvox'
'$IMPORT:'db'
$CONSOLE
Game "friends", 160, 100
file$ = "arcadebox_friends.wav"

' both packages have songs, each its own
SongNew: SongSetSeed 1: SongScript "t120 l8 o4 A B | ลา ลา"
_ECHO "sung" + STR$(SongNoteCount) + STR$(SingToWav(file$)) + " " + SongError$
SongTrack "tune", "square", "a4 b4": SongSave "tune", "arcadebox_friends2.wav"
_ECHO "saved" + STR$(_FILEEXISTS("arcadebox_friends2.wav"))
GameMusic file$, .5: ok = GameOpen
_ECHO "plays" + STR$(arcgMusic > 0) + STR$(_SNDLEN(arcgMusic) > .4)
GameSong "tune", 120, .5: ok = GameOpen: _ECHO "then" + STR$(arcgSong)
GameMusicFade file$, 5: FOR i = 1 TO 8: ok = GameOpen: NEXT: _ECHO "fades back" + STR$(arcgMusicFile = file$)
GameMusicOff

' Thai text of siamtext in the box and in the lines of arcadebox
GameSay "วันนี้" + ThaiDate("2026-12-14", "full") + " รางวัล " + BahtText(100), "กรรมการ"
FOR i = 1 TO 3: ok = GameOpen: NEXT
_ECHO "says" + STR$(GameSaying) + STR$(arcgSayPages) + STR$(GameTextLines(ThaiDate("2026-12-14", "full"), 100) > 1)
GameSayOff
' lines end between words, and nothing else changes
s$ = "โคมไฟสามดวงของข้าหายไปในถ้ำมืดแห่งนี้": words$ = GameWords(s$)
FOR w = 20 TO 150 STEP 5
    t$ = arcWrap$(words$, w, 1) + CHR$(10): p = 1: bare$ = ""
    DO WHILE p <= LEN(t$)
        q = INSTR(p, t$, CHR$(10)): bare$ = bare$ + MID$(t$, p, q - p): p = q + 1
        ' the byte where the line ends is one of the places of siamtext
        IF w > 45 THEN IF INSTR(words$ + CHR$(226) + CHR$(128) + CHR$(139), MID$(t$, q - 3, 3) + CHR$(226) + CHR$(128) + CHR$(139)) = 0 THEN wrong = wrong + 1
    LOOP
    IF bare$ <> s$ THEN wrong = wrong + 1
NEXT
_ECHO "words" + STR$(wrong) + STR$(GameWords(s$) = words$) + STR$(LEN(GameWords(""))) + " " + GameWords("abc")
arcSteps "แห่งนี้ ช่วย", 1: x = arcgStepX(arcgStepN): arcSteps GameWords("แห่งนี้ ช่วย"), 1
_ECHO "no wider" + STR$(x = arcgStepX(arcgStepN))
' a space at the end of a line takes no room, with the marks too
arcSteps "แห่งนี้", 1: x = arcgStepX(arcgStepN) + 1
_ECHO "same line" + STR$(arcWrap$("แห่งนี้ ช่วย", x, 1) = "แห่งนี้" + CHR$(10) + "ช่วย") + STR$(arcWrap$(GameWords("แห่งนี้ ช่วย"), x, 1) = "แห่งนี้" + CHR$(10) + "ช่วย")
ThaiAddWord "ฟ้าใสใจดี": _ECHO "taught" + STR$(INSTR(GameWords("พบฟ้าใสใจดีที่นี่"), "ฟ้าใสใจดี") > 0)

' the best of all players from a database
DIM book AS Db, best AS DbQuery
book.Open ":memory:"
book.Exec "CREATE TABLE best (name TEXT, points REAL)"
best.Prepare book, "INSERT INTO best VALUES (:name, :points)"
FOR i = 1 TO 3
    best.SetStr "name", "ผู้เล่น" + STR$(i): best.SetNum "points", i * 10: best.Exec
NEXT
n = HighScoreAdd(book.Num("SELECT max(points) FROM best"), book.Str("SELECT name FROM best ORDER BY points DESC"), "all")
_ECHO "best" + STR$(n) + STR$(HighScoreValue(1, "all")) + " " + HighScoreName(1, "all")
best.Free: book.Close
KILL arcSaveFile$(0): KILL file$: KILL "arcadebox_friends2.wav"
SYSTEM
