' GameWarnings: names that are not there, each once; nothing without it, and nothing
' about names that are right.
'$IMPORT:'arcadebox'
$CONSOLE
DIM s AS Sprite, i AS LONG
GameScale 4
Game "warnings", 100, 80
PictureArt "hero", "rr|rr"
FOR i = 1 TO 3
    IF i = 2 THEN GameWarnings
    IF i = 3 THEN GameWarnings 0
    IF GameOpen THEN
        s.Place 10, 10, "heor": s.Draw: s.Draw
        GamePicture "Hero", 1, 1
        MapTile "g", "gras"
        GameSound "coinn"
        IF KeyHeld("lefft") THEN _ECHO "never"
        IF KeyPressed("pad z") THEN _ECHO "never"
        ink~& = GameColor("redd")
        _ECHO "colour " + HEX$(ink~&)
        GameSong "sogn"
        TunePlay "tnue"
        PictureFile "lost", "no-such-file.png"
    END IF
    Tell "step" + STR$(i)
NEXT
GameWarnings
IF GameOpen THEN
    ' all of these are right
    s.Place 10, 10, "hero": s.Draw
    s.Place 10, 10, "": s.pic = "": s.Draw
    MapTile " ", ""
    GameSound "coin": GameSound "hit", 0
    IF KeyHeld("left") OR KeyPressed("fire2") OR KeyHeld("pad2 a") OR KeyHeld("f5") OR KeyHeld("x") THEN _ECHO "never"
    SetKeys "bomb", "b, shift, pad y"
    IF KeyHeld("bomb") THEN _ECHO "never"
    ink~& = GameColor("dark red") + GameColor("#102030") + GameColor(" Gray ")
    IF PictureWidth("none") THEN _ECHO "never"
    GameFont ""
END IF
Tell "right names"
IF GameOpen THEN
    GameMusic "no-such-song.ogg"
    GameFont "no-such-font.ttf"
    Backdrop "sky": PlayPicture "bang", 1, 1
    SynthNote 1, "H4": SynthNote 1, "C4", "piano"
    SongSave "none", "arcadebox_none.wav": TuneSave "none", "arcadebox_none.wav": SoundSave "none", "arcadebox_none.wav"
END IF
Tell "more than 8 are not kept"
' they are on the window: the strip of the last one is at its foot
_SOURCE 0
_ECHO "shown " + HEX$(POINT(1, 319)) + " " + HEX$(POINT(1, 161)) + " " + HEX$(POINT(1, 159)) + " " + HEX$(POINT(399, 319))
GameWarnings 0
IF GameOpen THEN i = 0
IF GameOpen THEN i = 0
_ECHO "gone " + HEX$(POINT(1, 319))
SYSTEM

SUB Tell (what AS STRING)
    DIM i AS LONG
    IF GameOpen THEN _ECHO what + ":" + STR$(arcgWarnN)
    FOR i = 1 TO arcgWarnN: _ECHO "  " + arcgWarnText(i): NEXT
END SUB
