' What is seen: layers, lights, flashes, sparks, hearts, the order of sprites, and the
' picture of the window as a file.
'$IMPORT:'arcadebox'
$CONSOLE
GameScale 1
Game "looks", 60, 40
red~& = GameColor("red"): blue~& = GameColor("blue"): green~& = GameColor("green")
PictureArt "red", STRING$(8, "r") + "|" + STRING$(8, "r") + "||||||" + STRING$(8, "r")
FOR i = 1 TO 8: tile$ = tile$ + STRING$(8, "b") + "|": NEXT
PictureArt "blue", LEFT$(tile$, LEN(tile$) - 1)
PictureArt "dot", "g": PictureArt "abc", "r/g/b"
PictureFrames "back", "abc", "3 2 1 2 9", 6
DIM s AS Sprite, t AS Sprite, all(1 TO 3) AS Sprite, lift AS Sprite

' frames of another picture; a picture that plays once and gives way to another one
s.Place 5, 5, "back"
FOR i = 1 TO 5: s.frame = i: r$ = r$ + STR$(s.FrameNow): NEXT
s.frame = 0: s.PlayOnce "back", "dot"
DO WHILE GameOpen
    s.Draw: _SOURCE _DEST
    ink~& = POINT(5, 5)
    IF ink~& = blue~& THEN r$ = r$ + "b"
    IF ink~& = green~& THEN r$ = r$ + "g"
    IF ink~& = red~& THEN r$ = r$ + "r"
    IF s.PlayEnded THEN r$ = r$ + "!" + s.pic + STR$(s.IsPlaying)
    IF GameFrame = 55 THEN GameClose
LOOP
arcgQuit = 0
_ECHO "frames" + r$: r$ = ""

' layers: one behind that moves at half the speed, one in front
MapTile "#", "blue", "solid": MapTile "r", "red"
MapLayer "far", .5: MapRow "r r r r r r r r r r r r r r "
MapLayer "near", 1, -1: MapRow "  r"
MapLayer "": MapRow " ## #         |              |              |              |##############"
_ECHO "layers" + STR$(arcgRows) + STR$(arcgCols) + STR$(MapWidth)
IF GameOpen THEN
    _SOURCE _DEST
    MapDraw: Look 2, 0: Look 10, 0: Look 18, 0: MapDrawFront: Look 18, 0
    CameraAt 46, 20: MapDraw: Look 0, 0: Look 12, 0: Look 24, 0
    MapLayerShow "far", 0: LINE (0, 0)-(59, 39), &HFF000000~&, BF: MapDraw: Look 24, 0
END IF
_ECHO "drawn" + r$: r$ = ""

' the map in small, with a dot
IF GameOpen THEN
    MapMini 1, 1, 14, 100, &HFF000000~&
    Look 1, 1: Look 2, 1: Look 1, 5: Look 14, 5: Look 1, 6
    MapMiniDot 60, 12, GameColor("white"), 1: Look 8, 2
    MapPut 4, 12, "#": MapMini 1, 1, 14, 100, &HFF000000~&: Look 1, 2
END IF
_ECHO "small" + r$: r$ = ""

' dark but for a light, then lighter as the flash goes
IF GameOpen THEN
    LINE (0, 0)-(59, 39), &HFFFFFFFF~&, BF
    GameLight CameraX + 30, CameraY + 20, 10: GameLight 9000, 0, 5
    GameDark .6
    Look 30, 20: Look 0, 0: Look 36, 20: Look 39, 20
    LINE (0, 0)-(59, 39), &HFFFFFFFF~&, BF: GameDark 1: Look 30, 20
    LINE (0, 0)-(59, 39), &HFF000000~&, BF: GameTint red~&, .5: Look 30, 20
    GameFlash red~&, 2
END IF
_ECHO "dark" + r$: r$ = ""
' the window has what the frame before drew
FOR k = 1 TO 3
    IF GameOpen THEN _SOURCE 0: Look 30, 20
NEXT
_ECHO "flash" + r$: r$ = ""

' the sprite whose foot is lower is in front
MapClear: CameraAt 30, 20
all(1).Place 20, 24, "red": all(2).Place 20, 20, "blue": all(3).Place 20, 22, "blue"
IF GameOpen THEN
    _SOURCE _DEST
    DrawSprites all(): Look 20, 20: Look 20, 25
    DrawSprites all(), -1: Look 20, 21: Look 20, 24
    s.Place 40, 20, "blue": s.life = 5: s.DrawLife 10, green~&: Look 38, 11: Look 43, 11
    LINE (0, 0)-(59, 39), &HFF000000~&, BF
    GameHearts 0, 0, 2, 3, "red", "blue": Look 0, 0: Look 9, 0: Look 18, 0: Look 27, 0
    GameHearts 0, 20, 1, 2: Look 1, 21: Look 9, 21
END IF
_ECHO "order" + r$: r$ = ""

' sparks fly, change colour and go; a pause holds them
SparkKind "up", "red green speed 1 angle 90 spread 0 gravity 0 life 10 size 1"
Sparks "up", CameraX + 10, CameraY + 10, 3: Sparks "?", 1, 1
FOR k = 1 TO 14
    IF k = 4 THEN GamePause
    IF k = 6 THEN GamePause 0
    IF GameOpen THEN r$ = r$ + STR$(arcgSparkN)
    IF k = 3 OR k = 5 OR k = 10 THEN
        _SOURCE 0
        FOR i = 0 TO 59
            IF POINT(i, 10) <> POINT(59, 39) THEN r$ = r$ + "@" + _TOSTR$(i) + ":" + HEX$(POINT(i, 10))
        NEXT
    END IF
NEXT
_ECHO "sparks" + r$: r$ = ""

' a lift carries what stands on it; one that is hurt is safe while it blinks
lift.Place 30, 30, "blue": lift.vx = 1: lift.vy = -.5: s.Place 32, 20, "red": s.vy = 0: s.life = 2
FOR i = 1 TO 40
    lift.x = lift.x + lift.vx: lift.y = lift.y + lift.vy
    IF i = 8 THEN lift.vx = 0: lift.vy = 1
    s.vy = s.vy + .25: s.y = s.y + s.vy
    IF s.StandsOn(lift) THEN n = n + 1
NEXT
_ECHO "lift" + STR$(n) + STR$(s.x - lift.x) + STR$(lift.y - s.y) + STR$(s.onGround)
_ECHO "hurt" + STR$(s.Hurt(1, 2)) + STR$(s.Hurt) + STR$(s.life) + STR$(s.blink)
GameDebug
t.Place 1000, 10, "red": CameraAt 30, 20: MapRow STRING$(200, "."): t.x = 1000
CameraFollow t, .5: r$ = r$ + STR$(CameraX): CameraFollow t: r$ = r$ + STR$(CameraX)
_ECHO "camera" + r$: r$ = ""
GameDebug 0: MapClear: CameraAt 30, 20

' the picture of the window
IF GameOpen THEN LINE (0, 0)-(59, 39), red~&, BF: LINE (3, 4)-(10, 12), blue~&, BF: GameShot "arcadebox_looks.png"
IF GameOpen THEN shot& = _LOADIMAGE("arcadebox_looks.png", 32)
_SOURCE shot&: _ECHO "file" + STR$(_WIDTH(shot&)) + STR$(_HEIGHT(shot&)) + " " + HEX$(POINT(2, 4)) + " " + HEX$(POINT(3, 4)) + " " + HEX$(POINT(10, 12)) + " " + HEX$(POINT(11, 12)) + STR$(_FILEEXISTS("arcadebox_looks.png"))
KILL "arcadebox_looks.png"
SYSTEM

SUB Look (x, y)
    SHARED r$
    r$ = r$ + " " + HEX$(POINT(x, y))
END SUB
