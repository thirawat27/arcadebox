' Circles, turned boxes, things that fall and bounce, slopes, lines and ways across.
'$IMPORT:'arcadebox'
$CONSOLE
Game "shapes", 80, 80
PictureArt "ten", STRING$(10, "r") + "|||||||||" + STRING$(10, "r")
PictureArt "bar", STRING$(20, "r") + "|" + STRING$(20, "r")
PictureArt "four", "rrrr|rrrr|rrrr|rrrr"
PictureArt "tile", STRING$(8, "b") + "|||||||" + STRING$(8, "b")
DIM a AS Sprite, b AS Sprite, c(1 TO 4) AS Sprite, shot(1 TO 3) AS Sprite

' two circles of radius 5: their boxes meet at the corners before they do
a.Place 20, 20, "ten": b.Place 28, 28, "ten"
r$ = r$ + "boxes" + STR$(a.Touches(b))
a.isRound = -1: b.isRound = -1: r$ = r$ + " circles" + STR$(a.Touches(b))
b.x = 27: b.y = 27: r$ = r$ + STR$(a.Touches(b))
b.isRound = 0: b.x = 29: b.y = 29: r$ = r$ + " circle and box" + STR$(a.Touches(b))
b.x = 28: b.y = 28: _ECHO r$ + STR$(a.Touches(b)) + STR$(b.Touches(a)): r$ = ""

' a bar 20 long and 2 high, turned
a.Place 40, 40, "bar": b.Place 40, 43, "ten": b.w = 2: b.h = 2: b.isRound = 0: a.isRound = 0
a.turn = 90: a.isTilted = -1: r$ = r$ + "tilted" + STR$(a.Touches(b))
a.turn = 45: r$ = r$ + STR$(a.Touches(b)) + STR$(a.IsAt(46, 46)) + STR$(a.IsAt(46, 34))
b.x = 46: b.y = 42: r$ = r$ + STR$(a.Touches(b))
c(3).Place 46, 46, "ten": r$ = r$ + " any" + STR$(a.TouchesAny(c()))
c(3).x = 48: c(3).y = 32: r$ = r$ + STR$(a.TouchesAny(c()))
a.isTilted = 0: _ECHO r$ + STR$(a.TouchesAny(c())): r$ = ""

' balls of the same weight change their speeds; a bat keeps its own
a.Place 20, 20, "ten": b.Place 28, 20, "ten": a.turn = 0: b.w = 0: b.h = 0: a.isRound = -1: b.isRound = -1
a.vx = 2: a.vy = 0: b.vx = -1: b.vy = 0
_ECHO "bounce" + STR$(a.BounceOff(b)) + STR$(a.vx) + STR$(b.vx) + STR$(a.x) + STR$(b.x) + STR$(a.BounceOff(b))
a.x = 20: b.x = 28: a.vx = 2: b.vx = 0
_ECHO "wall" + STR$(a.BounceOff(b, .5, -1)) + STR$(a.vx) + STR$(b.vx) + STR$(a.x) + STR$(b.x)

' pairs of two arrays
FOR i = 1 TO 4: c(i).Place i * 15, 60, "ten": NEXT
shot(1).Place 30, 60, "ten": shot(2).Place 52, 60, "ten": shot(3).Place 45, 60, "ten": shot(3).Hide
n = NextTouch(shot(), c())
DO WHILE n
    pairs$ = pairs$ + STR$(TouchFirst) + "-" + _TOSTR$(TouchSecond)
    n = NextTouch(shot(), c(), n)
LOOP
_ECHO "pairs" + pairs$ + STR$(TouchFirst) + STR$(NextTouch(shot(), c(), 1000))
_ECHO "line" + STR$(SpriteOnLine(c(), 0, 60, 80, 60)) + STR$(SpriteOnLine(c(), 80, 60, 0, 60)) + STR$(SpriteOnLine(c(), 0, 0, 80, 20)) + STR$(SpriteOnLine(c(), 37, 40, 37, 80))
FOR i = 1 TO 4: c(i).x = 30 + i: NEXT
FOR i = 1 TO 60: SpreadSprites c(): NEXT
n = 0
FOR i = 1 TO 4: FOR j = i + 1 TO 4: n = n - c(i).Touches(c(j)): NEXT: NEXT
_ECHO "spread" + STR$(n)

' what falls comes to rest on the ground
MapTile "#", "tile", "solid": MapTile "/", "tile", "slope up": MapTile "\", "tile", "slope down"
MapTile "<", "tile", "slope 0 50": MapTile ">", "tile", "slope 50 100"
MapRow "          |          |          |          |          |          |          |          |##########"
a.Place 20, 10, "ten": a.vx = 1: a.vy = 0: a.isRound = 0
FOR i = 1 TO 400
    a.Fall 0.25, .6, .1
    IF a.onGround <> 0 AND hit = 0 THEN hit = i
    IF hit > 0 AND a.y < 59 THEN high = -1
    IF a.vy = 0 AND a.onGround <> 0 AND rest = 0 THEN rest = i
NEXT
_ECHO "falls" + STR$(hit) + STR$(high) + STR$(rest > hit) + STR$(a.y) + STR$(a.vx)

' over a hill: up, along the top and down, always on the ground
MapClear
MapRow "              |              |              |     /##\     |    /####\    |##############"
a.Place 20, 35, "ten": a.vy = 0: a.vx = 0: a.w = 4: low = 0: walked$ = "": air = 0
FOR i = 1 TO 80
    a.vx = 1: a.vy = a.vy + .25: a.Move
    IF a.onGround = 0 AND i > 5 THEN air = air + 1
    IF a.onGround THEN a.vy = 0
    IF i MOD 8 = 4 THEN walked$ = walked$ + STR$(a.x) + "," + _TOSTR$(a.y)
NEXT
_ECHO "hill" + walked$ + " air" + STR$(air)
' a wall and a gentle slope
MapClear
MapRow "         #|   <>#  #|##########"
a.Place 12, 11, "ten": a.vx = 0: a.vy = 0: walked$ = ""
FOR i = 1 TO 60
    a.vx = 1: a.vy = a.vy + .25: a.Move
    IF a.onGround THEN a.vy = 0
    IF i MOD 12 = 0 THEN walked$ = walked$ + STR$(a.x) + "," + _TOSTR$(a.y)
NEXT
_ECHO "gentle" + walked$ + STR$(a.hitWall)

' lines and ways
MapClear
MapRow "        |  ##    |        |    ww  |        "
r$ = r$ + "ray" + STR$(MapHits(4, 12, 60, 12)) + STR$(MapHitX) + STR$(MapHitY) + STR$(MapHits(60, 12, 4, 12)) + STR$(MapHitX) + STR$(MapHits(4, 20, 60, 20)) + STR$(MapHitX)
_ECHO r$ + STR$(MapHits(20, 12, 21, 12)) + STR$(MapHitX) + STR$(MapHits(20, 2, 20, 30)) + STR$(MapHitY): r$ = ""
a.Place 4, 4, "four": a.w = 0: b.Place 60, 36, "ten"
r$ = r$ + "sees" + STR$(a.CanSee(b))
b.y = 4: r$ = r$ + STR$(a.CanSee(b)) + " steps" + STR$(a.StepsTo(60, 36)) + STR$(a.StepsTo(20, 12)) + STR$(a.StepsTo(900, 0))
_ECHO r$ + STR$(a.StepsTo(44, 28)) + STR$(a.StepsTo(44, 28, "w")): r$ = ""
FOR way = 0 TO 1
    a.x = 4: a.y = 20: n = 0
    DO UNTIL (a.x = 28 AND a.y = 36) OR n = 500: a.FindWay 28, 36, 1, -way: n = n + 1: LOOP
    r$ = r$ + " frames" + STR$(n)
NEXT
' round the water, or through it
FOR way = 0 TO 1
    a.x = 20: a.y = 28: wet = 0
    IF way THEN avoid$ = "w"
    FOR i = 1 TO 200
        a.FindWay 60, 28, 1, 0, avoid$
        IF a.TouchesTile("w") THEN wet = -1
    NEXT
    r$ = r$ + STR$(a.x) + STR$(a.y) + " wet" + STR$(wet)
NEXT
_ECHO "ways" + r$
SYSTEM
