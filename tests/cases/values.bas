' Saved numbers, colours, text widths and whole random numbers. Effects and sounds
' run for some frames.
'$IMPORT:'arcadebox'
$CONSOLE
Game "arcadebox: test?", 120, 60
_ECHO "before" + STR$(GameLoad("best", -1))
GameSave "best", 1250
GameSave "best level", 3.5
GameSave "best", 2000
_ECHO "saved" + STR$(GameLoad("best")) + STR$(GameLoad("best level")) + STR$(GameLoad("other", 7))
KILL arcSaveFile$(0)
_ECHO HEX$(GameColor("#FF8000")) + " " + HEX$(GameColor("dark grey")) + " " + HEX$(GameColor("White"))
_ECHO "width" + STR$(GameTextWidth("SCORE")) + STR$(GameTextWidth("SCORE", 2)) + STR$(GameTextWidth("สวัสดี") > 10)
low = 9
FOR i = 1 TO 2000
    n = RandomFrom(1, 6)
    IF n < low THEN low = n
    IF n > high THEN high = n
NEXT
_ECHO "die" + STR$(low) + STR$(high)
PictureArt "pop", "r/o/y", 20
DO WHILE GameOpen
    IF GameFrame = 1 THEN
        Burst 60, 30, GameColor("red"), 1000
        FOR i = 1 TO 60: PlayPicture "pop", i, 10: PopText i, 20, "x": NEXT
        GameSound "coin": GameSound "boom": GameSound "no-such-file.wav": GameMusic "no-such-file.ogg"
        CameraShake 5
    END IF
    IF GameEvery(20) THEN every = every + 1
    GameText 1, 1, "นี่ it's ผู้ใหญ่", GameColor("yellow")
    CenterText 30, "READY", GameColor("white"), 2
    GameBar 1, 50, 50, 5, 2, GameColor("green")
    GameBall 60, 30, GameFrame / 7, GameColor("blue")
    IF GameFrame = 60 THEN GameClose
LOOP
_ECHO "every" + STR$(every) + " left" + STR$(arcgDotN) + STR$(arcgShowN) + STR$(arcgPopN)
SYSTEM
