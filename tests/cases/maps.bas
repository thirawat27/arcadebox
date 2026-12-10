' Walls, ledges, tiles that are taken, the shortest way and the camera.
'$IMPORT:'arcadebox'
$CONSOLE
Game "maps", 64, 48
PictureArt "wall", STRING$(8, "b") + "|b|b|b|b|b|b|b"
PictureArt "man", "rrrr|rrrr|rrrr|rrrr"
MapTile "#", "wall", "solid"
MapTile "=", "wall", "ledge"
MapRow "################"
MapRow "#P   #     o   #"
MapRow "#    #  #      #"
MapRow "#  ==#  # Z    #"
MapRow "#       #      #"
MapRow "####  ###   ####|#  #    #   #  #"
MapRow "################"
DIM m AS Sprite
m.StartAt "P", 1, "man"
_ECHO "size" + STR$(MapWidth) + STR$(MapHeight) + " walls" + STR$(MapCount("#"))
_ECHO "start" + STR$(m.x) + STR$(m.y)
m.vx = -50: m.Move: _ECHO "left wall" + STR$(m.x) + STR$(m.hitWall) + STR$(m.vx)
m.vx = 100: m.Move: _ECHO "right wall" + STR$(m.x) + STR$(m.hitWall)
m.vy = -30: m.Move: _ECHO "ceiling" + STR$(m.y) + STR$(m.hitTop)
m.vy = 100: m.Move: _ECHO "ledge" + STR$(m.y) + STR$(m.onGround)
m.Place 28, 34: m.vy = -20: m.Move: _ECHO "through the ledge" + STR$(m.y) + STR$(m.onGround)
m.Place 12, 12: m.vy = 100: m.Move: _ECHO "floor" + STR$(m.y) + STR$(m.onGround)
m.vy = 1: m.Move: _ECHO "stands" + STR$(m.y) + STR$(m.onGround)
' the way goes under the first wall, over the second one and through a ledge
m.Place 12, 12
FOR i = 1 TO 400
    m.FindWay 84, 28, 2
    IF MapAt$(m.x, m.y) = "#" THEN _ECHO "in a wall"
    IF m.x = 84 AND m.y = 28 THEN EXIT FOR
NEXT
_ECHO "way" + STR$(m.x) + STR$(m.y) + " " + MapAt$(m.x, m.y) + STR$(i < 120)
m.FindWay 12, 52, 2: _ECHO "no way" + STR$(m.x) + STR$(m.y)
MapPut 12, 44, " ": m.Place 12, 12
FOR i = 1 TO 200: m.FindWay 12, 52, 2: NEXT
_ECHO "a wall less" + STR$(m.x) + STR$(m.y)
m.Place 92, 12
_ECHO "coin" + STR$(m.TouchesTile("o")) + STR$(m.TakesTile("#")) + STR$(m.TakesTile("xo")) + STR$(m.TakesTile("o")) + STR$(MapCount("o"))
CameraFollow m: _ECHO "camera" + STR$(CameraX) + STR$(CameraY)
CameraAt 0, 0: _ECHO "corner" + STR$(CameraX) + STR$(CameraY)
CameraAt 1000, 1000: _ECHO "far corner" + STR$(CameraX) + STR$(CameraY)
_ECHO "outside [" + MapAt$(-1, 5) + "] [" + MapAt$(5, 500) + "]"
MapClear: _ECHO "cleared" + STR$(MapHeight): MapRow "##": _ECHO "level 2" + STR$(MapWidth) + STR$(MapHeight)
SYSTEM
