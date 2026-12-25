' Timers, values that glide, the pause, slow motion and scenes.
'$IMPORT:'arcadebox'
$CONSOLE
Game "time", 40, 30
PictureArt "run", "r/g/b/y", 20
DIM s AS Sprite, h AS Sprite
s.Place 5, 5, "run": s.vx = 1
h.Place 20, 20, "run": h.PlayOnce "run", ""

FOR i = 0 TO 4: ease$ = ease$ + STR$(CLNG(1000 * GameEase(i / 4, "in"))): NEXT: _ECHO "in" + ease$: ease$ = ""
FOR i = 0 TO 4: ease$ = ease$ + STR$(CLNG(1000 * GameEase(i / 4, "out"))): NEXT: _ECHO "out" + ease$: ease$ = ""
FOR i = 0 TO 4: ease$ = ease$ + STR$(CLNG(1000 * GameEase(i / 4, "inout"))): NEXT: _ECHO "inout" + ease$: ease$ = ""
FOR i = 0 TO 4: ease$ = ease$ + STR$(CLNG(1000 * GameEase(i / 4, "back"))): NEXT: _ECHO "back" + ease$: ease$ = ""
FOR i = 0 TO 4: ease$ = ease$ + STR$(CLNG(1000 * GameEase(i / 4, "bounce"))): NEXT: _ECHO "bounce" + ease$: ease$ = ""
_ECHO "elastic" + STR$(GameEase(0, "elastic")) + STR$(GameEase(1, "elastic")) + STR$(GameEase(.5, "elastic") > 1)
_ECHO "outside" + STR$(GameEase(-3, "linear")) + STR$(GameEase(7, "linear"))

' ten frames on the clock, then ten that are held, then ten more
DO WHILE GameOpen
    IF GameFrame = 1 THEN
        TimerSet "once", 3: TimerSet "often", 5, -1: TimerSet "never", 4: TimerStop "never"
        TweenStart "way", 10, 20, 10
        TweenStart "round", 0, 4, 4, "linear", 1
        TweenStart "there", 0, 4, 4, "linear", 2
    END IF
    IF TimerDone("once") THEN once$ = once$ + STR$(GameFrame)
    IF TimerDone("often") THEN often$ = often$ + STR$(GameFrame)
    IF TimerDone("never") THEN once$ = once$ + " never"
    IF GameFrame <= 10 THEN way$ = way$ + STR$(TweenAt("way")): round$ = round$ + STR$(TweenAt("round")): there$ = there$ + STR$(TweenAt("there"))
    IF TweenDone("way") AND done = 0 THEN done = GameFrame
    IF GameFrame = 10 THEN GamePause
    IF GameFrame = 20 THEN held = GamePaused: GamePause 0
    IF GameFrame = 15 THEN _ECHO "left" + STR$(TimerLeft("often")) + STR$(TimerLeft("once")) + STR$(TimerLeft("?"))
    s.Move: s.Draw: h.Draw
    IF h.PlayEnded THEN ended$ = ended$ + STR$(GameFrame)
    IF s.FrameStarts(2) THEN steps$ = steps$ + STR$(GameFrame)
    IF GameFrame = 30 THEN GameClose
LOOP
_ECHO "once" + once$: _ECHO "often" + often$
_ECHO "way" + way$: _ECHO "round" + round$: _ECHO "there" + there$
_ECHO "done" + STR$(done) + STR$(TweenDone("round")) + STR$(TweenDone("?")) + STR$(TweenAt("way"))
_ECHO "held" + STR$(held) + " moved" + STR$(s.x) + " ended" + ended$ + " steps" + steps$

' a quarter of the speed: 30 frames take two seconds
arcgQuit = 0: GameSpeed .25
t# = TIMER(.001): n = 0
DO WHILE GameOpen: n = n + 1: IF n = 30 THEN GameClose
LOOP
_ECHO "slow" + STR$(TIMER(.001) - t# > 1.4)
GameSpeed 1: arcgQuit = 0

' scenes
SceneGo "title", "cut"
first = 0
DO WHILE GameOpen
    first = first + 1
    IF SceneStarts THEN log$ = log$ + " " + SceneName$ + STR$(first)
    IF SceneIs("title") AND first = 3 THEN SceneGo "play", "circle", 10
    IF first = 4 THEN SceneGo "play", "circle", 10: changing = SceneChanging
    IF first = 9 THEN _ECHO "frame" + STR$(SceneFrame) + STR$(SceneIs("play")) + STR$(SceneIs("title"))
    IF first = 14 THEN SceneGo "end", "wipe", 6
    IF first = 25 THEN SceneGo "title", "fade", 8
    IF first = 40 THEN GameClose
    GameTint GameColor("white"), 1
    _SOURCE 0
    ' the middle and the corner of the window as the last frame left it
    IF first = 8 OR first = 9 OR first = 14 OR first = 18 OR first = 40 THEN look$ = look$ + STR$(first) + ":" + HEX$(POINT(2, 2)) + "," + HEX$(POINT(_WIDTH(0) \ 2, _HEIGHT(0) \ 2))
LOOP
_ECHO "scenes" + log$ + STR$(changing) + STR$(SceneChanging)
_ECHO "window" + look$
SYSTEM
