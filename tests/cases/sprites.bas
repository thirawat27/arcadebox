' What touches what, turning, and the edges of the window.
'$IMPORT:'arcadebox'
$CONSOLE
Game "sprites", 100, 80
PictureArt "box", "....|.rr.|.rr.|...." ' 2x2 in the middle of 4x4
PictureArt "bar", "rr..|rr.." ' on the left half
DIM a AS Sprite, b AS Sprite, e(1 TO 4) AS Sprite
a.Place 10, 10, "box"
b.Place 11.9, 10, "box"
_ECHO "touch" + STR$(a.Touches(b))
b.x = 12: _ECHO "beside" + STR$(a.Touches(b))
b.size = 2: _ECHO "larger" + STR$(a.Touches(b))
b.size = 0: b.w = 6: _ECHO "own box" + STR$(a.Touches(b))
b.hidden = -1: _ECHO "hidden" + STR$(a.Touches(b))
b.w = 0: b.Place 12.5, 10, "bar"
_ECHO "bar" + STR$(a.Touches(b))
b.flip = -1: _ECHO "mirrored" + STR$(a.Touches(b))
_ECHO "at" + STR$(a.IsAt(10, 10)) + STR$(a.IsAt(12, 10))
_ECHO "none" + STR$(a.TouchesAny(e())) + STR$(CountSprites(e())) + " spare" + STR$(SpareSprite(e()))
e(1).Place 50, 50, "box": e(2).Place 60, 50, "box": e(3).Place 11, 11, "box"
_ECHO "any" + STR$(a.TouchesAny(e())) + STR$(CountSprites(e())) + " spare" + STR$(SpareSprite(e()))
e(1).vx = 60: FlySprites e()
_ECHO "flown" + STR$(e(1).IsShown) + STR$(e(2).IsShown) + " spare" + STR$(SpareSprite(e()))
b.Place 3, 4, "box": a.Place 0, 0
_ECHO "distance" + STR$(a.DistanceTo(b))
a.turn = 0: a.TurnTo 10, 0: _ECHO "right" + STR$(CLNG(a.turn))
a.TurnTo 0, -10, 30: _ECHO "back" + STR$(CLNG(a.turn))
a.turn = 10: a.TurnTo -1, -10, 5: _ECHO "over 0" + STR$(CLNG(a.turn))
a.turn = 2: a.TurnTo -10, -1, 5: _ECHO "below 0" + STR$(CLNG(a.turn))
a.Place 50, 40: a.turn = 180: a.Forward 3: _ECHO "down" + STR$(CLNG(a.x)) + STR$(CLNG(a.y))
a.Place -5, 200: a.KeepInside: _ECHO "inside" + STR$(a.x) + STR$(a.y)
a.vx = -2: a.Place 0, 40: a.BounceInside: _ECHO "bounce" + STR$(a.vx) + STR$(a.x)
a.Place -2, 40: _ECHO "outside" + STR$(a.IsOutside): a.WrapAround: _ECHO "wrapped" + STR$(a.x) + STR$(a.IsOutside)
a.Place 10, 10: a.GoTo 10, 30, 8: _ECHO "goto" + STR$(a.y): a.GoTo 10, 19, 8: _ECHO "there" + STR$(a.y)
SYSTEM
