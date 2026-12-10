' Keys, actions, a game controller and the mouse, from a script. The program tells the
' script when to go on, so that a slow machine sees the same.
'$IMPORT:'arcadebox'
$CONSOLE
DIM SHARED said AS LONG
GameScale 2
Game "keys", 100, 80
SetKeys "bomb", "g, shift"
DO WHILE GameOpen
    IF KeyPressed("b") THEN Say "b"
    IF KeyPressed("left") THEN Say "left"
    IF KeyPressed("left2") THEN Say "left 2"
    IF KeyHeld("left") THEN held = held + 1: IF held = 4 THEN Ready "held"
    IF KeyPressed("fire") THEN Say "fire"
    IF KeyPressed("jump") THEN Say "jump"
    IF KeyPressed("bomb") THEN Say "bomb"
    IF KeyPressed("start") THEN Say "start"
    IF KeyPressed("pad right") THEN Say "pad right" + STR$(KeyHeld("right"))
    IF MousePressed THEN Say "mouse" + STR$(MouseAtX) + STR$(MouseAtY)
    IF GameFrame = 3 THEN Ready "0"
LOOP
KILL "arcadebox_keys_held"
FOR i = 0 TO said: KILL "arcadebox_keys_" + _TOSTR$(i): NEXT
_ECHO "held" + STR$(held > 3) + " closed"
SYSTEM

' The script waits for the file of every line that is printed.
SUB Say (s AS STRING)
    _ECHO s
    said = said + 1
    Ready _TOSTR$(said)
END SUB

SUB Ready (what AS STRING)
    OPEN "arcadebox_keys_" + what FOR OUTPUT AS #1: CLOSE #1
END SUB
