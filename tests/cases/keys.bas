' Keys, actions, a game controller and the mouse, from a script.
'$IMPORT:'arcadebox'
$CONSOLE
GameScale 2
Game "keys", 100, 80
SetKeys "bomb", "g, shift"
DO WHILE GameOpen
    IF KeyPressed("b") THEN _ECHO "b"
    IF KeyPressed("left") THEN _ECHO "left"
    IF KeyPressed("left2") THEN _ECHO "left 2"
    IF KeyHeld("left") THEN held = held + 1
    IF KeyPressed("fire") THEN _ECHO "fire"
    IF KeyPressed("jump") THEN _ECHO "jump"
    IF KeyPressed("bomb") THEN _ECHO "bomb"
    IF KeyPressed("start") THEN _ECHO "start"
    IF KeyPressed("pad right") THEN _ECHO "pad right" + STR$(KeyHeld("right"))
    IF MousePressed THEN _ECHO "mouse" + STR$(MouseAtX) + STR$(MouseAtY)
    IF GameFrame = 3 THEN OPEN "arcadebox_keys.ready" FOR OUTPUT AS #1: CLOSE #1
LOOP
KILL "arcadebox_keys.ready"
_ECHO "held" + STR$(held > 3) + " closed"
SYSTEM
