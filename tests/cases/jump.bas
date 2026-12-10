' A held jump goes higher than a short one, and lands again. The program tells the script
' when to go on, so that a slow machine gives the same jumps.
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
        Ready "stands"
    END IF
    IF GameFrame >= 40 THEN
        IF m.onGround = 0 THEN
            IF top = 0 OR m.y < top THEN top = m.y
            IF jumps = 0 AND m.vy > 0 THEN Ready "falls"
        ELSEIF top THEN
            jumps = jumps + 1
            IF jumps = 1 THEN _ECHO "high" + STR$(86 - top > 45 AND 86 - top < 52): first = top ELSE _ECHO "short" + STR$(top > first + 15)
            _ECHO "lands" + STR$(m.y)
            top = 0
            Ready "lands" + _TOSTR$(jumps)
        END IF
    END IF
LOOP
KILL "arcadebox_jump_stands": KILL "arcadebox_jump_falls"
KILL "arcadebox_jump_lands1": KILL "arcadebox_jump_lands2"
SYSTEM

SUB Ready (what AS STRING)
    OPEN "arcadebox_jump_" + what FOR OUTPUT AS #1: CLOSE #1
END SUB
