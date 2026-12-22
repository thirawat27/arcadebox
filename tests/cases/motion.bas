' Sprites that move at the edge of things: a way at any speed, a box that is mirrored
' beside a wall, the edge of the window, animations, tiles before their pictures and
' tiles that are larger than the others.
'$IMPORT:'arcadebox'
$CONSOLE
Game "motion", 40, 40
PictureArt "wall", STRING$(16, "b") + "||||||||||||||" + "|" + STRING$(16, "b")
PictureArt "full", STRING$(16, "r") + "||||||||||||||" + "|" + STRING$(16, "r")
PictureArt "eight", STRING$(8, "b") + "|b|b|b|b|b|b|b"
PictureArt "man", "rrrrrr..|rrrrrr..|rrrrrr..|rrrrrr.."
PictureArt "run", "r|r/g|g/b|b/y|y", 4
FOR y = 1 TO 22: tree$ = tree$ + "|" + STRING$(8, "g"): NEXT
PictureArt "tree", STRING$(8, "g") + tree$ + "|" + STRING$(8, "g")
DIM m AS Sprite, a AS Sprite, b AS Sprite

' without a map the window is the edge, and vx, vy move the sprite
m.Place 20, 20, "eight": m.vx = 3: m.vy = -2
m.BounceInside: _ECHO "bounce" + STR$(m.x) + STR$(m.y)
FOR i = 1 TO 10: m.BounceInside: NEXT
_ECHO "comes back" + STR$(m.x) + STR$(m.y) + STR$(m.vx) + STR$(m.vy)
m.Hide: m.BounceInside: _ECHO "hidden" + STR$(m.x)

' rows before the first tile: the tile still gives the size
MapRow "#######|#P #  #|#  #  #|## ## #|#     #|# ### #|#   #E#|#######"
_ECHO "no tile yet" + STR$(MapWidth)
MapTile "x", "eight": _ECHO "small tiles" + STR$(MapWidth) + STR$(MapHeight)
MapTile "#", "wall", "solid": _ECHO "the first counts" + STR$(MapWidth)

' a sprite as large as a tile goes through a maze at any speed
FOR k = 5 TO 30
    m.StartAt "P", 1, "eight": m.size = 1
    FOR i = 1 TO 2000
        m.FindWay 44, 52, k / 10
        IF m.x = 44 AND m.y = 52 THEN n = n + 1: EXIT FOR
    NEXT
NEXT
_ECHO "arrived" + STR$(n)

' the ways to more places than four are kept
FOR i = 1 TO 6: d = arcWayTo&(i - 1, 4): NEXT
FOR i = 1 TO 6: arcgWay(arcWayTo&(i - 1, 4)) = 1000 + i: NEXT
FOR i = 1 TO 6: ways$ = ways$ + STR$(arcgWay(arcWayTo&(i - 1, 4))): NEXT
_ECHO "ways" + ways$
MapPut 12, 12, "#": _ECHO "a new wall" + STR$(arcgWay(arcWayTo&(1, 4)) < 1000)

' looks left beside a wall on its right: its box is mirrored into it, and it still falls
MapClear
FOR i = 1 TO 11: MapRow "#      #": NEXT
MapRow "########"
m.Place 40, 20, "man": m.vx = 50: m.vy = 0: m.Move
_ECHO "at the wall" + STR$(m.x) + STR$(m.hitWall)
m.flip = -1: m.vx = -.001
FOR i = 1 TO 60: m.vy = m.vy + .25: m.Move: NEXT
_ECHO "falls down" + STR$(m.y) + STR$(m.onGround) + STR$(CLNG(m.x))

' a tree of 24 pixels on its foot in row 6 is seen while its place is below the window
MapClear
FOR i = 1 TO 12: MapRow MID$("       T      ", 1 - 7 * (i = 7), 7): NEXT
MapTile "T", "tree"
a.Place 5, 5, "eight": b.Place 15, 5, "run": b.blink = 100
DO WHILE GameOpen
    _SOURCE _DEST
    IF GameFrame <= 9 THEN
        CameraAt 20, 19 + GameFrame: MapDraw
        IF POINT(4 - CameraX, 38 - CameraY) = GameColor("green") THEN seen = seen + 1
    END IF
    ' an animation goes on while the sprite blinks, and starts when the picture changes,
    ' also when something asks for the box of the sprite before it is drawn
    b.Draw
    IF b.arcSince <> 1 THEN late = late + 1
    IF GameFrame = 30 THEN
        a.pic = "run": n = a.Touches(b)
        a.Draw: _ECHO "starts" + STR$(arcFrameNow&(a.arcPic, a.arcSince, 0))
        GameClose
    END IF
    a.Draw
LOOP
_ECHO "tree" + STR$(seen) + " blinks" + STR$(b.blink) + STR$(late)
SYSTEM
