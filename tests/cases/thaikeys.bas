' The letter keys with the Thai keyboard on are those of the Latin letters: pressed, down
' for a moment and up again. The Latin ones are down until they are let go.
'$IMPORT:'arcadebox'
$CONSOLE
DIM SHARED said AS LONG
Game "thai keys", 100, 80
DO WHILE GameOpen
    IF KeyPressed("left") THEN Say "left"
    IF KeyPressed("right") THEN Say "right"
    IF KeyPressed("fire") THEN Say "fire"
    IF KeyPressed("p") THEN Say "p"
    IF KeyPressed("4") THEN Say "4"
    now = KeyHeld("left") + 2 * KeyHeld("right")
    IF now <> held THEN held = now: Say "held" + STR$(held)
    ' down for longer than a Thai letter is
    IF held <> 0 THEN frames = frames + 1 ELSE frames = 0
    IF frames = 20 THEN Say "still"
    IF GameFrame = 3 THEN Say "ready"
LOOP
FOR i = 1 TO said: KILL "arcadebox_thaikeys_" + _TOSTR$(i): NEXT
SYSTEM

' The script waits for the file of every line that is printed.
SUB Say (s AS STRING)
    _ECHO s
    said = said + 1
    OPEN "arcadebox_thaikeys_" + _TOSTR$(said) FOR OUTPUT AS #1: CLOSE #1
END SUB
