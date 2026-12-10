' A held jump goes higher than a short one, and lands again.
'$IMPORT:'arcadebox'
$CONSOLE
Game "jump", 64, 96
PictureArt "wall", STRING$(8, "b") + "|b|b|b|b|b|b|b"
PictureArt "man", "rrrr|rrrr|rrrr|rrrr"
MapTile "#", "wall", "solid"
FOR i = 1 TO 11: MapRow "        ": NEXT
MapRow "########"
DIM m AS Sprite
m.Place 32, 80, "man"
DO WHILE GameOpen
    m.WalkAndJump 1, 5
    IF GameFrame = 40 THEN
        _ECHO "stands" + STR$(m.y) + STR$(m.onGround)
        OPEN "arcadebox_jump.ready" FOR OUTPUT AS #1: CLOSE #1
    END IF
    IF GameFrame >= 40 THEN
        IF m.onGround = 0 THEN
            IF top = 0 OR m.y < top THEN top = m.y
        ELSEIF top THEN
            jumps = jumps + 1
            IF jumps = 1 THEN _ECHO "high" + STR$(86 - top > 45 AND 86 - top < 52): first = top ELSE _ECHO "short" + STR$(top > first + 15)
            _ECHO "lands" + STR$(m.y)
            top = 0
        END IF
    END IF
LOOP
KILL "arcadebox_jump.ready"
SYSTEM
