'===============================================================================
' arcadebox ('$IMPORT:'arcadebox')
'===============================================================================
' 2D games as plain statements: sprites, animation, maps, a camera, keys and game
' controllers, sounds, songs, particles and saved scores.
'
'   '$IMPORT:'arcadebox'
'   Game "Catch", 160, 120
'   PictureArt "ball", ".yy.|yyyy|yyyy|.yy."
'   DIM ball AS Sprite
'   ball.Place 80, 60, "ball"
'   DO WHILE GameOpen
'       ball.MoveByKeys 2
'       ball.Draw
'   LOOP
'   SYSTEM
'
' The loop runs 60 times a second. Each time the program moves what moves and
' draws what is to be seen; the picture starts empty. x and y are pixels of the
' game, whatever the size of the window, and speeds are pixels per frame.
'
' Names that start with arc are the module's own and may change.
'===============================================================================

CONST arcgMaxPics = 400 ' pictures
CONST arcgMaxTurned = 400 ' turned pictures kept
CONST arcgMaxDots = 600, arcgMaxPops = 32, arcgMaxShows = 48
CONST arcgMaxVoices = 12

' A thing in the game. Every field may be read and set. A sprite without a picture,
' or a hidden one, is not drawn and touches nothing.
TYPE Sprite
    x AS SINGLE ' the middle of the picture
    y AS SINGLE
    vx AS SINGLE ' pixels per frame, for Move
    vy AS SINGLE
    pic AS STRING ' the name of its picture
    turn AS SINGLE ' degrees clockwise; a picture points up at 0
    size AS SINGLE ' 2 = twice as large; 0 is the same as 1
    flip AS LONG ' -1 = mirrored, looking left
    hidden AS LONG
    blink AS LONG ' frames it still blinks, after a hit for example
    frame AS LONG ' which frame of the picture, from 1; 0 = the animation plays
    w AS SINGLE ' the box that touches; 0 = what is drawn of the picture
    h AS SINGLE
    onGround AS LONG ' set by Move: -1 while it stands on a tile
    hitWall AS LONG ' set by Move: -1 a wall on the left, 1 on the right
    hitTop AS LONG ' set by Move: -1 a ceiling
    life AS LONG ' these three are for the program: arcadebox does not use them
    kind AS LONG
    timer AS LONG
    arcPic AS LONG
    arcWas AS STRING
    arcSince AS LONG
    arcDrawn AS LONG
    arcCoyote AS LONG
    arcBuffer AS LONG
    arcRising AS LONG
END TYPE

' the window
DIM SHARED arcgOpen AS LONG, arcgStarted AS LONG, arcgQuit AS LONG, arcgTitle AS STRING
DIM SHARED arcgW AS LONG, arcgH AS LONG, arcgCanvas AS LONG, arcgScreen AS LONG
DIM SHARED arcgWinW AS LONG, arcgWinH AS LONG, arcgFull AS LONG, arcgWantFull AS LONG
DIM SHARED arcgPutX AS LONG, arcgPutY AS LONG, arcgPutW AS LONG, arcgPutH AS LONG
DIM SHARED arcgFrame AS LONG, arcgBack AS _UNSIGNED LONG, arcgScaleAsked AS LONG
arcgBack = &HFF000000~&

' keys, mouse and game controllers
DIM SHARED arcgDownN AS LONG, arcgDown(1 TO 32) AS LONG
DIM SHARED arcgHitN AS LONG, arcgHit(1 TO 32) AS LONG
DIM SHARED arcgActN AS LONG, arcgActName(1 TO 64) AS STRING, arcgActKeys(1 TO 64) AS STRING
DIM SHARED arcgJumps AS LONG, arcgTwo AS LONG
DIM SHARED arcgPadN AS LONG, arcgPad(1 TO 4, 1 TO 14) AS LONG, arcgPadWas(1 TO 4, 1 TO 14) AS LONG
DIM SHARED arcgMx AS SINGLE, arcgMy AS SINGLE, arcgMouse(1 TO 3) AS LONG, arcgMouseHit(1 TO 3) AS LONG

' pictures: the frames side by side in one image, and a copy for the graphics card
DIM SHARED arcgPicN AS LONG, arcgpName(1 TO 400) AS STRING, arcgpImg(1 TO 400) AS LONG, arcgpFast(1 TO 400) AS LONG
DIM SHARED arcgpW(1 TO 400) AS LONG, arcgpH(1 TO 400) AS LONG, arcgpFrames(1 TO 400) AS LONG, arcgpRate(1 TO 400) AS SINGLE
DIM SHARED arcgpX1(1 TO 400) AS LONG, arcgpY1(1 TO 400) AS LONG, arcgpX2(1 TO 400) AS LONG, arcgpY2(1 TO 400) AS LONG
DIM SHARED arcgLetter(0 TO 255) AS _UNSIGNED LONG, arcgLettersSet AS LONG
DIM SHARED arcgTurnN AS LONG, arcgtPic(1 TO 400) AS LONG, arcgtFrame(1 TO 400) AS LONG, arcgtStep(1 TO 400) AS LONG
DIM SHARED arcgtImg(1 TO 400) AS LONG, arcgtUsed(1 TO 400) AS LONG

' the map
REDIM SHARED arcgMap(0) AS STRING
DIM SHARED arcgRows AS LONG, arcgCols AS LONG, arcgCell AS LONG, arcgMapAge AS LONG
DIM SHARED arcgTilePic(0 TO 255) AS LONG, arcgTileKind(0 TO 255) AS LONG
REDIM SHARED arcgWay(0) AS LONG, arcgQueue(0) AS LONG
DIM SHARED arcgWayAge(1 TO 4) AS LONG, arcgWayTo(1 TO 4) AS LONG, arcgWayUsed(1 TO 4) AS LONG, arcgWaySize AS LONG

' the camera: the point of the world in the top left corner
DIM SHARED arcgCamX AS SINGLE, arcgCamY AS SINGLE, arcgShake AS LONG, arcgShakeX AS LONG, arcgShakeY AS LONG

' particles, rising texts, animations that play once
DIM SHARED arcgDotN AS LONG, arcgdX(1 TO 600) AS SINGLE, arcgdY(1 TO 600) AS SINGLE, arcgdVx(1 TO 600) AS SINGLE
DIM SHARED arcgdVy(1 TO 600) AS SINGLE, arcgdInk(1 TO 600) AS _UNSIGNED LONG, arcgdLeft(1 TO 600) AS LONG
DIM SHARED arcgPopN AS LONG, arcgoX(1 TO 32) AS SINGLE, arcgoY(1 TO 32) AS SINGLE, arcgoText(1 TO 32) AS STRING
DIM SHARED arcgoInk(1 TO 32) AS _UNSIGNED LONG, arcgoLeft(1 TO 32) AS LONG
DIM SHARED arcgShowN AS LONG, arcgsX(1 TO 48) AS SINGLE, arcgsY(1 TO 48) AS SINGLE, arcgsPic(1 TO 48) AS LONG, arcgsAge(1 TO 48) AS LONG

' text: the 8x8 letters in up to 16 colours; texts in a TrueType font, which are
' drawn on the window itself so that they are sharp
DIM SHARED arcgSheet(1 TO 16) AS LONG, arcgSheetInk(1 TO 16) AS _UNSIGNED LONG, arcgSheetUsed(1 TO 16) AS LONG
DIM SHARED arcgFontAsked AS STRING, arcgFontFile AS STRING, arcgThaiFile AS STRING, arcgFontLooked AS LONG, arcgCpLen AS LONG
DIM SHARED arcgFontN AS LONG, arcgfPx(1 TO 8) AS LONG, arcgfMain(1 TO 8) AS LONG, arcgfThai(1 TO 8) AS LONG
DIM SHARED arcgfCell(1 TO 8) AS LONG, arcgfTop(1 TO 8) AS LONG, arcgfBase(1 TO 8) AS LONG, arcgfLift(1 TO 8) AS LONG, arcgfUsed(1 TO 8) AS LONG
DIM SHARED arcgStripN AS LONG, arcgiText(1 TO 64) AS STRING, arcgiPx(1 TO 64) AS LONG, arcgiInk(1 TO 64) AS _UNSIGNED LONG
DIM SHARED arcgiImg(1 TO 64) AS LONG, arcgiW(1 TO 64) AS LONG, arcgiFont(1 TO 64) AS LONG, arcgiUsed(1 TO 64) AS LONG
DIM SHARED arcgWordN AS LONG, arcgwX(1 TO 64) AS SINGLE, arcgwY(1 TO 64) AS SINGLE, arcgwText(1 TO 64) AS STRING
DIM SHARED arcgwInk(1 TO 64) AS _UNSIGNED LONG, arcgwSize(1 TO 64) AS SINGLE

' sounds
DIM SHARED arcgVolume AS SINGLE, arcgvLeft(1 TO 12) AS LONG, arcgvLong(1 TO 12) AS LONG, arcgvWait(1 TO 12) AS LONG
DIM SHARED arcgvWave(1 TO 12) AS LONG, arcgvFrom(1 TO 12) AS SINGLE, arcgvTo(1 TO 12) AS SINGLE, arcgvLoud(1 TO 12) AS SINGLE
DIM SHARED arcgvPhase(1 TO 12) AS SINGLE, arcgvNoise(1 TO 12) AS SINGLE, arcgVoices AS LONG
DIM SHARED arcgSoundN AS LONG, arcgSoundFile(1 TO 64) AS STRING, arcgSoundAt(1 TO 64) AS LONG
DIM SHARED arcgMusic AS LONG, arcgMusicFile AS STRING, arcgMusicLoud AS SINGLE
arcgVolume = 1

' songs: their tracks, and each as a sound from the first time it plays
DIM SHARED arcgSongN AS LONG, arcgnName(1 TO 32) AS STRING, arcgnSound(1 TO 32) AS LONG, arcgnTempo(1 TO 32) AS SINGLE
DIM SHARED arcgTrackN AS LONG, arcgkSong(1 TO 128) AS LONG, arcgkWave(1 TO 128) AS STRING, arcgkNotes(1 TO 128) AS STRING
DIM SHARED arcgkLoud(1 TO 128) AS SINGLE, arcgSong AS LONG
REDIM SHARED arcgMix(0) AS SINGLE

'-------------------------------------------------------------------------------
' The window
'-------------------------------------------------------------------------------

' Opens the window: its title and the size of the game in pixels. The window is
' several times as large when the screen has the room, and the game is scaled to
' it, also when the user changes its size. F11 switches to the full screen.
SUB Game (title AS STRING, w AS LONG, h AS LONG)
    DIM k AS LONG
    arcgTitle = title
    arcgW = w: arcgH = h
    IF arcgW < 16 THEN arcgW = 16
    IF arcgH < 16 THEN arcgH = 16
    IF arcgCanvas < -1 THEN _FREEIMAGE arcgCanvas
    arcgCanvas = _NEWIMAGE(arcgW, arcgH, 33)
    k = arcgScaleAsked
    IF k < 1 THEN
        k = INT(_DESKTOPWIDTH * .8 / arcgW)
        IF INT(_DESKTOPHEIGHT * .8 / arcgH) < k THEN k = INT(_DESKTOPHEIGHT * .8 / arcgH)
        IF k < 1 THEN k = 1
    END IF
    arcgWinW = arcgW * k: arcgWinH = arcgH * k
    arcNewScreen
    _TITLE title
    _RESIZE ON
    IF arcgOpen = 0 THEN RANDOMIZE TIMER
    arcgOpen = -1: arcgQuit = 0
    arcgCamX = 0: arcgCamY = 0
    _DEST arcgCanvas
END SUB

' How many times as large as the game the window opens, before Game. Without it
' arcadebox takes the largest that fits the screen well.
SUB GameScale (times AS LONG)
    arcgScaleAsked = times
END SUB

' The condition of the main loop, DO WHILE GameOpen: shows what was drawn, waits
' for the next frame (60 a second), reads the keys and empties the picture. 0 once
' the user has closed the window. LINE, CIRCLE and the other drawing statements of
' the language draw on the game too.
FUNCTION GameOpen%
    IF arcgOpen = 0 THEN Game "", 320, 180
    IF arcgStarted THEN arcFinish
    IF arcgQuit THEN
        arcgStarted = 0
        GameMusicOff
        _DEST 0
        GameOpen% = 0
        EXIT FUNCTION
    END IF
    arcgStarted = -1
    arcgFrame = arcgFrame + 1
    arcPoll
    IF _EXIT THEN arcgQuit = -1
    _DEST arcgCanvas
    LINE (0, 0)-(arcgW - 1, arcgH - 1), arcgBack, BF
    GameOpen% = -1
END FUNCTION

' Ends the loop of GameOpen, as the close button of the window does.
SUB GameClose
    arcgQuit = -1
END SUB

' The colour of the empty picture: GameBack GameColor("sky").
SUB GameBack (ink AS _UNSIGNED LONG)
    arcgBack = ink OR &HFF000000~&
END SUB

' Width of the game in pixels.
FUNCTION GameWidth&
    GameWidth& = arcgW
END FUNCTION

' Height of the game in pixels.
FUNCTION GameHeight&
    GameHeight& = arcgH
END FUNCTION

' The number of this frame, from 1. 60 frames are a second.
FUNCTION GameFrame&
    GameFrame& = arcgFrame
END FUNCTION

' -1 in every n-th frame: IF GameEvery(60) THEN is once a second.
FUNCTION GameEvery% (n AS LONG)
    IF n < 2 THEN GameEvery% = -1 ELSE GameEvery% = (arcgFrame MOD n = 0)
END FUNCTION

' The full screen, or the window again with GameFullScreen 0. F11 does the same.
SUB GameFullScreen (OPTIONAL on AS LONG = -1)
    arcgWantFull = (on <> 0)
END SUB

' A whole number from lowest to highest, both included: RandomFrom(1, 6) is a die.
FUNCTION RandomFrom& (lowest AS LONG, highest AS LONG)
    RandomFrom& = lowest + INT(RND * (highest - lowest + 1))
END FUNCTION

' A colour by its name, or as "#RRGGBB". The names are black, white, red, orange,
' yellow, lime, green, cyan, sky, blue, purple, pink, brown, tan, grey and silver,
' each also as a darker one: "dark red".
FUNCTION GameColor~& (colour AS STRING)
    DIM s AS STRING, dark AS LONG, c AS LONG
    s = LCASE$(LTRIM$(RTRIM$(colour)))
    IF LEFT$(s, 1) = "#" AND LEN(s) = 7 THEN
        GameColor~& = &HFF000000~& OR VAL("&H" + MID$(s, 2) + "&")
        EXIT FUNCTION
    END IF
    IF LEFT$(s, 5) = "dark " THEN dark = -1: s = MID$(s, 6)
    SELECT CASE s
        CASE "black": c = 107
        CASE "white": c = 119
        CASE "red": c = 114
        CASE "orange": c = 111
        CASE "yellow": c = 121
        CASE "lime": c = 108
        CASE "green": c = 103
        CASE "cyan": c = 99
        CASE "sky": c = 97
        CASE "blue": c = 98
        CASE "purple": c = 112
        CASE "pink": c = 109
        CASE "brown": c = 110
        CASE "tan": c = 116
        CASE "grey", "gray": c = 100
        CASE "silver": c = 115
        CASE ELSE: c = 119
    END SELECT
    IF arcgLettersSet = 0 THEN arcLetters
    IF dark THEN c = c - 32
    GameColor~& = arcgLetter(c)
END FUNCTION

'-------------------------------------------------------------------------------
' Keys, mouse and game controllers
'-------------------------------------------------------------------------------

' -1 while a key is down. name is an action or a key.
'
'   actions:  left right up down jump fire start
'   keys:     a to z, 0 to 9, space enter esc tab backspace shift ctrl alt
'             home end pgup pgdn insert delete f1 to f12, the arrows: arrowleft
'             arrowright arrowup arrowdown
'   game controller:  pad left, pad right, pad up, pad down (cross or stick),
'             pad a, pad b, pad x, pad y, pad l, pad r, pad start, pad back;
'             "pad2 a" is the second controller
'
' An action answers to the arrow keys or W A S D, to Space and to the controller,
' without setting anything up. "left2", "jump2" and so on are the second player:
' W A S D and the second controller, and the first player keeps the arrows.
FUNCTION KeyHeld% (key AS STRING)
    KeyHeld% = arcAsk%(key, 0)
END FUNCTION

' -1 only in the frame in which the key goes down. Names as in KeyHeld.
FUNCTION KeyPressed% (key AS STRING)
    KeyPressed% = arcAsk%(key, -1)
END FUNCTION

' Gives an action other keys, or makes one: SetKeys "bomb", "b,shift,pad y".
SUB SetKeys (action AS STRING, keys AS STRING)
    DIM i AS LONG, s AS STRING
    s = LCASE$(action)
    FOR i = 1 TO arcgActN
        IF arcgActName(i) = s THEN EXIT FOR
    NEXT
    IF i > 64 THEN EXIT SUB
    IF i > arcgActN THEN arcgActN = i
    arcgActName(i) = s
    arcgActKeys(i) = LCASE$(keys)
END SUB

' Where the mouse is, in the world of the sprites (the camera is counted in).
FUNCTION MouseAtX!
    MouseAtX! = arcgMx + arcgCamX
END FUNCTION

FUNCTION MouseAtY!
    MouseAtY! = arcgMy + arcgCamY
END FUNCTION

' -1 while a mouse button is down: 1 left, 2 right, 3 middle.
FUNCTION MouseHeld% (OPTIONAL button AS LONG = 1)
    IF button >= 1 AND button <= 3 THEN MouseHeld% = arcgMouse(button)
END FUNCTION

' -1 only in the frame in which the mouse button goes down.
FUNCTION MousePressed% (OPTIONAL button AS LONG = 1)
    IF button >= 1 AND button <= 3 THEN MousePressed% = arcgMouseHit(button)
END FUNCTION

'-------------------------------------------------------------------------------
' Pictures
'-------------------------------------------------------------------------------

' A picture drawn with letters, without a file. | starts the next row and / the
' next frame of an animation, which plays at speed frames a second.
'
'   PictureArt "heart", ".r.r.|rrrrr|rrrrr|.rrr.|..r.."
'
'   . or a space  nothing       k black   w white   r red     o orange  y yellow
'   l lime   g green   c cyan   a sky     b blue    p purple  m pink    n brown
'   t tan    d grey    s silver           a capital letter is the darker colour
SUB PictureArt (name$, art AS STRING, OPTIONAL speed AS SINGLE = 8)
    DIM i AS LONG, c AS LONG, x AS LONG, y AS LONG, w AS LONG, h AS LONG, n AS LONG, img AS LONG, was AS LONG
    IF arcgLettersSet = 0 THEN arcLetters
    n = 1
    FOR i = 1 TO LEN(art) ' its size
        c = ASC(art, i)
        IF c = 124 THEN
            x = 0: y = y + 1
        ELSEIF c = 47 THEN
            x = 0: y = 0: n = n + 1
        ELSE
            x = x + 1
            IF x > w THEN w = x
            IF y >= h THEN h = y + 1
        END IF
    NEXT
    IF w = 0 THEN EXIT SUB
    img = _NEWIMAGE(w * n, h, 32)
    was = _DEST
    _DEST img
    x = 0: y = 0: n = 0
    FOR i = 1 TO LEN(art)
        c = ASC(art, i)
        IF c = 124 THEN
            x = 0: y = y + 1
        ELSEIF c = 47 THEN
            x = 0: y = 0: n = n + 1
        ELSE
            IF arcgLetter(c) THEN PSET (n * w + x, y), arcgLetter(c)
            x = x + 1
        END IF
    NEXT
    _DEST was
    arcAddPicture name$, img, w, h, n + 1, speed
END SUB

' The colour of a letter in the PictureArt statements after this one.
SUB PictureInk (letter AS STRING, ink AS _UNSIGNED LONG)
    IF arcgLettersSet = 0 THEN arcLetters
    IF letter <> "" THEN arcgLetter(ASC(letter)) = ink
END SUB

' A picture from a file (PNG, JPEG, BMP, GIF). frames is how many frames of an
' animation lie side by side in it, and speed how many play in a second. Without
' the file the picture is a pink box, so that the game still runs.
SUB PictureFile (name$, file AS STRING, OPTIONAL frames AS LONG = 1, OPTIONAL speed AS SINGLE = 8)
    DIM img AS LONG, n AS LONG
    n = frames
    IF n < 1 THEN n = 1
    img = arcLoadImage&(file)
    IF img < -1 THEN
        arcAddPicture name$, img, _WIDTH(img) \ n, _HEIGHT(img), n, speed
    ELSE
        arcMissing name$, 16, 16
    END IF
END SUB

' A picture cut from a sheet of equal cells, counted from 1, row by row: frames of
' them from the cell first on.
SUB PictureSheet (name$, file AS STRING, cellW AS LONG, cellH AS LONG, first AS LONG, OPTIONAL frames AS LONG = 1, OPTIONAL speed AS SINGLE = 8)
    DIM img AS LONG, strip AS LONG, i AS LONG, across AS LONG, n AS LONG, cx AS LONG, cy AS LONG
    IF cellW < 1 OR cellH < 1 THEN EXIT SUB
    n = frames
    IF n < 1 THEN n = 1
    img = arcLoadImage&(file)
    IF img < -1 THEN across = _WIDTH(img) \ cellW
    IF across < 1 THEN
        IF img < -1 THEN _FREEIMAGE img
        arcMissing name$, cellW, cellH
        EXIT SUB
    END IF
    strip = _NEWIMAGE(cellW * n, cellH, 32)
    FOR i = 0 TO n - 1
        cx = ((first - 1 + i) MOD across) * cellW
        cy = ((first - 1 + i) \ across) * cellH
        _PUTIMAGE (i * cellW, 0)-(i * cellW + cellW - 1, cellH - 1), img, strip, (cx, cy)-(cx + cellW - 1, cy + cellH - 1)
    NEXT
    _FREEIMAGE img
    arcAddPicture name$, strip, cellW, cellH, n, speed
END SUB

' A picture from an image of the program (_NEWIMAGE, drawn on with _DEST). It is
' copied: the program may free its image.
SUB PictureImage (name$, image AS LONG, OPTIONAL frames AS LONG = 1, OPTIONAL speed AS SINGLE = 8)
    DIM img AS LONG, n AS LONG
    n = frames
    IF n < 1 THEN n = 1
    IF image >= -1 THEN EXIT SUB
    img = _NEWIMAGE(_WIDTH(image), _HEIGHT(image), 32)
    _PUTIMAGE (0, 0), image, img
    arcAddPicture name$, img, _WIDTH(img) \ n, _HEIGHT(img), n, speed
END SUB

' Width and height of a picture (of one frame); 0 when there is no such picture.
FUNCTION PictureWidth& (name$)
    DIM p AS LONG
    p = arcPicture&(name$)
    IF p THEN PictureWidth& = arcgpW(p)
END FUNCTION

FUNCTION PictureHeight& (name$)
    DIM p AS LONG
    p = arcPicture&(name$)
    IF p THEN PictureHeight& = arcgpH(p)
END FUNCTION

' Draws a picture without a sprite, its top left corner at x, y of the window: for
' lives, icons and title pictures. The camera does not move it.
SUB GamePicture (name$, x AS SINGLE, y AS SINGLE, OPTIONAL size AS SINGLE = 1)
    DIM p AS LONG
    p = arcPicture&(name$)
    IF p THEN arcPaint p, arcFrameNow&(p, 0, 0), CLNG(x), CLNG(y), CLNG(arcgpW(p) * size), CLNG(arcgpH(p) * size), 0
END SUB

' Draws a picture again and again across the foot of the window, behind everything
' else: call it first. It moves speed times as fast as the camera: .5 looks far away,
' 0 stands still. drift moves it by itself, in pixels per frame. fill = -1 repeats it
' upwards too, for stars and walls.
SUB Backdrop (name$, OPTIONAL speed AS SINGLE = 0, OPTIONAL drift AS SINGLE = 0, OPTIONAL fill AS LONG = 0)
    DIM p AS LONG, x AS LONG, y AS LONG, f AS LONG
    p = arcPicture&(name$)
    IF p = 0 THEN EXIT SUB
    f = arcFrameNow&(p, 0, 0)
    x = -(CLNG(arcgCamX * speed + arcgFrame * drift) MOD arcgpW(p))
    IF x > 0 THEN x = x - arcgpW(p)
    DO WHILE x < arcgW
        y = arcgH - arcgpH(p) ' from the foot up
        DO
            arcPaint p, f, x, y, arcgpW(p), arcgpH(p), 0
            y = y - arcgpH(p)
        LOOP WHILE fill <> 0 AND y + arcgpH(p) > 0
        x = x + arcgpW(p)
    LOOP
END SUB

'-------------------------------------------------------------------------------
' Sprites
'-------------------------------------------------------------------------------

' Puts the sprite at x, y and shows it, with another picture if one is given.
SUB Sprite_Place (s AS Sprite, x AS SINGLE, y AS SINGLE, OPTIONAL picture AS STRING = "")
    s.x = x: s.y = y
    IF picture <> "" THEN s.pic = picture
    s.hidden = 0
END SUB

' Puts the sprite in the middle of the nth tile of the map that is this letter, and
' shows it. A letter without a MapTile is only a mark and is not seen.
SUB Sprite_StartAt (s AS Sprite, letter AS STRING, OPTIONAL nth AS LONG = 1, OPTIONAL picture AS STRING = "")
    DIM r AS LONG, c AS LONG, n AS LONG
    IF picture <> "" THEN s.pic = picture
    s.hidden = -1
    IF letter = "" THEN EXIT SUB
    FOR r = 0 TO arcgRows - 1
        c = 0
        DO
            c = INSTR(c + 1, arcgMap(r), LEFT$(letter, 1))
            IF c = 0 THEN EXIT DO
            n = n + 1
            IF n = nth THEN
                s.x = (c - .5) * arcgCell: s.y = (r + .5) * arcgCell
                s.hidden = 0
                EXIT SUB
            END IF
        LOOP
    NEXT
END SUB

' Takes the sprite out of the game until Place or StartAt.
SUB Sprite_Hide (s AS Sprite)
    s.hidden = -1
END SUB

' -1 when the sprite is in the game: it has a picture and is not hidden.
FUNCTION Sprite_IsShown% (s AS Sprite)
    Sprite_IsShown% = (s.hidden = 0 AND s.pic <> "")
END FUNCTION

' Draws the sprite, if the camera sees it.
SUB Sprite_Draw (s AS Sprite)
    DIM p AS LONG, f AS LONG, x AS LONG, y AS LONG, w AS LONG, h AS LONG, big AS SINGLE, way AS LONG, t AS LONG
    IF s.hidden THEN EXIT SUB
    IF s.blink > 0 THEN
        s.blink = s.blink - 1
        IF s.blink AND 4 THEN EXIT SUB
    END IF
    p = arcPicOf&(s)
    IF p = 0 THEN EXIT SUB
    big = s.size
    IF big = 0 THEN big = 1
    f = arcFrameNow&(p, s.arcSince, s.frame)
    way = 0
    IF s.turn <> 0 THEN way = CLNG(s.turn * 64 / 360) AND 63
    IF way THEN
        ' a mirrored sprite is the mirrored picture turned the other way
        IF s.flip THEN way = 64 - way
        t = arcTurned&(p, f, way)
        w = CLNG(_WIDTH(arcgtImg(t)) * big): h = w
        x = INT(s.x - arcgCamX - w / 2 + .5): y = INT(s.y - arcgCamY - h / 2 + .5)
        IF x >= arcgW OR y >= arcgH OR x + w <= 0 OR y + h <= 0 THEN EXIT SUB
        IF s.flip THEN
            _PUTIMAGE (x + w - 1, y)-(x, y + h - 1), arcgtImg(t), _DEST
        ELSE
            _PUTIMAGE (x, y)-(x + w - 1, y + h - 1), arcgtImg(t), _DEST
        END IF
    ELSE
        w = CLNG(arcgpW(p) * big): h = CLNG(arcgpH(p) * big)
        arcPaint p, f, INT(s.x - arcgCamX - w / 2 + .5), INT(s.y - arcgCamY - h / 2 + .5), w, h, s.flip
    END IF
END SUB

' Moves the sprite by vx, vy. Solid tiles of the map stop it: then hitWall, hitTop
' or onGround say where, and the speed that way becomes 0. The map also ends in
' walls on the left and the right.
SUB Sprite_Move (s AS Sprite)
    IF s.hidden THEN EXIT SUB
    arcSlide s, s.vx, s.vy, -1
    IF s.hitWall THEN s.vx = 0
    IF s.hitTop <> 0 AND s.vy < 0 THEN s.vy = 0
    IF s.onGround <> 0 AND s.vy > 0 THEN s.vy = 0
END SUB

' Moves the sprite in all directions with left, right, up and down, in front of
' solid tiles and inside the map or the window. The second player has player 2.
SUB Sprite_MoveByKeys (s AS Sprite, speed AS SINGLE, OPTIONAL player AS LONG = 1)
    DIM dx AS SINGLE, dy AS SINGLE, p AS STRING
    IF s.hidden THEN EXIT SUB
    IF player = 2 THEN p = "2"
    dx = KeyHeld("left" + p) - KeyHeld("right" + p)
    dy = KeyHeld("up" + p) - KeyHeld("down" + p)
    IF dx <> 0 AND dy <> 0 THEN dx = dx * .7071: dy = dy * .7071
    IF dx < 0 THEN s.flip = -1
    IF dx > 0 THEN s.flip = 0
    s.vx = dx * speed: s.vy = dy * speed
    arcSlide s, s.vx, s.vy, 0
    Sprite_KeepInside s
END SUB

' A hero that runs and jumps: left, right and jump, with gravity and the tiles of
' the map as the ground. jump is the speed upwards, 5 for about 50 pixels; a short
' press jumps lower. A jump just after an edge or just before landing still counts.
SUB Sprite_WalkAndJump (s AS Sprite, speed AS SINGLE, jump AS SINGLE, OPTIONAL gravity AS SINGLE = .25, OPTIONAL player AS LONG = 1)
    DIM p AS STRING, dx AS SINGLE
    IF s.hidden THEN EXIT SUB
    arcgJumps = -1
    IF player = 2 THEN p = "2"
    dx = KeyHeld("left" + p) - KeyHeld("right" + p)
    IF dx < 0 THEN s.flip = -1
    IF dx > 0 THEN s.flip = 0
    s.vx = dx * speed
    IF s.onGround THEN s.arcCoyote = 6 ELSE IF s.arcCoyote > 0 THEN s.arcCoyote = s.arcCoyote - 1
    IF KeyPressed("jump" + p) THEN s.arcBuffer = 6 ELSE IF s.arcBuffer > 0 THEN s.arcBuffer = s.arcBuffer - 1
    IF s.arcBuffer > 0 AND s.arcCoyote > 0 THEN
        s.vy = -jump
        s.arcBuffer = 0: s.arcCoyote = 0: s.arcRising = -1
    END IF
    IF s.arcRising THEN
        IF s.vy >= 0 THEN
            s.arcRising = 0
        ELSEIF KeyHeld("jump" + p) = 0 THEN
            s.vy = s.vy * .45: s.arcRising = 0
        END IF
    END IF
    s.vy = s.vy + gravity
    IF s.vy > 7 THEN s.vy = 7
    Sprite_Move s
END SUB

' Moves the sprite where it points (see turn). Walls stop it.
SUB Sprite_Forward (s AS Sprite, speed AS SINGLE)
    s.vx = SIN(s.turn * .01745329) * speed
    s.vy = -COS(s.turn * .01745329) * speed
    IF s.hidden = 0 THEN arcSlide s, s.vx, s.vy, 0
END SUB

' Turns the sprite towards the point x, y, at most most degrees at a time.
SUB Sprite_TurnTo (s AS Sprite, x AS SINGLE, y AS SINGLE, OPTIONAL most AS SINGLE = 360)
    DIM a AS SINGLE
    IF x = s.x AND y = s.y THEN EXIT SUB
    a = _ATAN2(x - s.x, s.y - y) * 57.29578 - s.turn
    a = a - 360 * INT((a + 180) / 360)
    IF a > most THEN a = most
    IF a < -most THEN a = -most
    s.turn = s.turn + a
    s.turn = s.turn - 360 * INT(s.turn / 360)
END SUB

' Moves the sprite straight towards the point x, y. It stops there, or at a wall.
SUB Sprite_GoTo (s AS Sprite, x AS SINGLE, y AS SINGLE, speed AS SINGLE)
    DIM dx AS SINGLE, dy AS SINGLE, d AS SINGLE
    IF s.hidden THEN EXIT SUB
    dx = x - s.x: dy = y - s.y
    d = SQR(dx * dx + dy * dy)
    IF d > speed AND d > 0 THEN dx = dx * speed / d: dy = dy * speed / d
    s.vx = dx: s.vy = dy
    IF dx < -.01 THEN s.flip = -1
    IF dx > .01 THEN s.flip = 0
    arcSlide s, dx, dy, 0
END SUB

' Moves the sprite towards the point x, y by the shortest way around the solid tiles
' of the map. It stays where it is when there is no way. Any number of sprites may
' do this at once.
SUB Sprite_FindWay (s AS Sprite, x AS SINGLE, y AS SINGLE, speed AS SINGLE)
    DIM c AS LONG, r AS LONG, w AS LONG, d AS LONG, best AS LONG, toC AS LONG, toR AS LONG, i AS LONG, nc AS LONG, nr AS LONG
    DIM mx AS SINGLE, my AS SINGLE, dx AS SINGLE, dy AS SINGLE
    IF s.hidden THEN EXIT SUB
    IF arcgCell = 0 OR arcgRows = 0 THEN Sprite_GoTo s, x, y, speed: EXIT SUB
    c = INT(s.x / arcgCell): r = INT(s.y / arcgCell)
    toC = INT(x / arcgCell): toR = INT(y / arcgCell)
    IF c = toC AND r = toR THEN Sprite_GoTo s, x, y, speed: EXIT SUB
    IF c < 0 OR r < 0 OR c >= arcgCols OR r >= arcgRows THEN EXIT SUB
    IF toC < 0 OR toR < 0 OR toC >= arcgCols OR toR >= arcgRows THEN EXIT SUB
    w = arcWayTo&(toC, toR)
    best = arcgWay(w + r * arcgCols + c)
    IF best < 1 THEN EXIT SUB
    toC = -1
    FOR i = 1 TO 4
        nc = c: nr = r
        SELECT CASE i
            CASE 1: nc = c - 1
            CASE 2: nc = c + 1
            CASE 3: nr = r - 1
            CASE 4: nr = r + 1
        END SELECT
        IF nc >= 0 AND nr >= 0 AND nc < arcgCols AND nr < arcgRows THEN
            d = arcgWay(w + nr * arcgCols + nc)
            IF d >= 0 AND d < best THEN best = d: toC = nc: toR = nr
        END IF
    NEXT
    IF toC < 0 THEN EXIT SUB
    mx = (toC + .5) * arcgCell - s.x: my = (toR + .5) * arcgCell - s.y
    ' first into the middle of the lane, so that corners do not hold it
    IF toC <> c THEN
        IF ABS(my) > .5 THEN dy = arcUpTo!(my, speed) ELSE dx = arcUpTo!(mx, speed)
    ELSE
        IF ABS(mx) > .5 THEN dx = arcUpTo!(mx, speed) ELSE dy = arcUpTo!(my, speed)
    END IF
    IF dx < 0 THEN s.flip = -1
    IF dx > 0 THEN s.flip = 0
    s.vx = dx: s.vy = dy
    arcSlide s, dx, dy, 0
END SUB

' Sends the sprite back when it has reached the edge of the map or the window: its
' vx or vy changes sign.
SUB Sprite_BounceInside (s AS Sprite)
    DIM x1 AS SINGLE, y1 AS SINGLE, x2 AS SINGLE, y2 AS SINGLE
    arcBox s, x1, y1, x2, y2
    IF x1 < 0 THEN s.vx = ABS(s.vx)
    IF x2 > arcWorldW! THEN s.vx = -ABS(s.vx)
    IF y1 < 0 THEN s.vy = ABS(s.vy)
    IF y2 > arcWorldH! THEN s.vy = -ABS(s.vy)
    Sprite_KeepInside s
END SUB

' Holds the sprite inside the map, or inside the window when there is no map.
SUB Sprite_KeepInside (s AS Sprite)
    DIM x1 AS SINGLE, y1 AS SINGLE, x2 AS SINGLE, y2 AS SINGLE
    arcBox s, x1, y1, x2, y2
    IF x2 > arcWorldW! THEN s.x = s.x - (x2 - arcWorldW!): x1 = x1 - (x2 - arcWorldW!)
    IF x1 < 0 THEN s.x = s.x - x1
    IF y2 > arcWorldH! THEN s.y = s.y - (y2 - arcWorldH!): y1 = y1 - (y2 - arcWorldH!)
    IF y1 < 0 THEN s.y = s.y - y1
END SUB

' A sprite that leaves the map or the window on one side comes back on the other.
SUB Sprite_WrapAround (s AS Sprite)
    DIM x1 AS SINGLE, y1 AS SINGLE, x2 AS SINGLE, y2 AS SINGLE
    arcBox s, x1, y1, x2, y2
    IF x2 < 0 THEN s.x = s.x + arcWorldW! + (x2 - x1)
    IF x1 > arcWorldW! THEN s.x = s.x - arcWorldW! - (x2 - x1)
    IF y2 < 0 THEN s.y = s.y + arcWorldH! + (y2 - y1)
    IF y1 > arcWorldH! THEN s.y = s.y - arcWorldH! - (y2 - y1)
END SUB

' -1 when nothing of the sprite is inside the map, or the window when there is none.
FUNCTION Sprite_IsOutside% (s AS Sprite)
    DIM x1 AS SINGLE, y1 AS SINGLE, x2 AS SINGLE, y2 AS SINGLE
    arcBox s, x1, y1, x2, y2
    Sprite_IsOutside% = (x2 < 0 OR y2 < 0 OR x1 > arcWorldW! OR y1 > arcWorldH!)
END FUNCTION

' -1 when the two sprites touch. Only what is drawn of their pictures counts, as a
' box; w and h of a sprite make the box smaller or larger.
FUNCTION Sprite_Touches% (s AS Sprite, other AS Sprite)
    DIM x1 AS SINGLE, y1 AS SINGLE, x2 AS SINGLE, y2 AS SINGLE
    DIM ox1 AS SINGLE, oy1 AS SINGLE, ox2 AS SINGLE, oy2 AS SINGLE
    IF s.hidden <> 0 OR other.hidden <> 0 OR s.pic = "" OR other.pic = "" THEN EXIT FUNCTION
    arcBox s, x1, y1, x2, y2
    arcBox other, ox1, oy1, ox2, oy2
    Sprite_Touches% = (x1 < ox2 AND ox1 < x2 AND y1 < oy2 AND oy1 < y2)
END FUNCTION

' The index of the first sprite of an array that this one touches, or 0: the array
' starts at 1.  hit = shot.TouchesAny(enemy())
FUNCTION Sprite_TouchesAny& (s AS Sprite, others() AS Sprite)
    DIM i AS LONG, x1 AS SINGLE, y1 AS SINGLE, x2 AS SINGLE, y2 AS SINGLE
    DIM ox1 AS SINGLE, oy1 AS SINGLE, ox2 AS SINGLE, oy2 AS SINGLE
    IF s.hidden <> 0 OR s.pic = "" THEN EXIT FUNCTION
    arcBox s, x1, y1, x2, y2
    FOR i = LBOUND(others) TO UBOUND(others)
        IF i > 0 THEN
            IF others(i).hidden = 0 THEN
                IF others(i).pic <> "" THEN
                    arcBox others(i), ox1, oy1, ox2, oy2
                    IF x1 < ox2 AND ox1 < x2 AND y1 < oy2 AND oy1 < y2 THEN Sprite_TouchesAny& = i: EXIT FUNCTION
                END IF
            END IF
        END IF
    NEXT
END FUNCTION

' -1 when the point x, y is on the sprite: ship.IsAt(MouseAtX, MouseAtY).
FUNCTION Sprite_IsAt% (s AS Sprite, x AS SINGLE, y AS SINGLE)
    DIM x1 AS SINGLE, y1 AS SINGLE, x2 AS SINGLE, y2 AS SINGLE
    IF s.hidden <> 0 OR s.pic = "" THEN EXIT FUNCTION
    arcBox s, x1, y1, x2, y2
    Sprite_IsAt% = (x >= x1 AND x < x2 AND y >= y1 AND y < y2)
END FUNCTION

' -1 when the sprite touches a tile of the map that is one of these letters.
FUNCTION Sprite_TouchesTile% (s AS Sprite, letters AS STRING)
    DIM r AS LONG, c AS LONG
    Sprite_TouchesTile% = arcTileUnder%(s, letters, r, c)
END FUNCTION

' As TouchesTile, and the tile is taken off the map: for coins and keys.
FUNCTION Sprite_TakesTile% (s AS Sprite, letters AS STRING)
    DIM r AS LONG, c AS LONG
    IF arcTileUnder%(s, letters, r, c) THEN
        MapPut (c + .5) * arcgCell, (r + .5) * arcgCell, " "
        Sprite_TakesTile% = -1
    END IF
END FUNCTION

' How far apart the middles of two sprites are, in pixels.
FUNCTION Sprite_DistanceTo! (s AS Sprite, other AS Sprite)
    Sprite_DistanceTo! = _HYPOT(other.x - s.x, other.y - s.y)
END FUNCTION

' The index of a sprite of the array that is not in the game now, or 0. For shots
' and the like:  i = SpareSprite(shot()): IF i THEN shot(i).Place ship.x, ship.y, "shot"
FUNCTION SpareSprite& (all() AS Sprite)
    DIM i AS LONG
    FOR i = LBOUND(all) TO UBOUND(all)
        IF i > 0 THEN
            IF all(i).hidden <> 0 OR all(i).pic = "" THEN SpareSprite& = i: EXIT FUNCTION
        END IF
    NEXT
END FUNCTION

' How many sprites of the array are in the game.
FUNCTION CountSprites& (all() AS Sprite)
    DIM i AS LONG, n AS LONG
    FOR i = LBOUND(all) TO UBOUND(all)
        IF all(i).hidden = 0 THEN IF all(i).pic <> "" THEN n = n + 1
    NEXT
    CountSprites& = n
END FUNCTION

' Draws every sprite of the array.
SUB DrawSprites (all() AS Sprite)
    DIM i AS LONG
    FOR i = LBOUND(all) TO UBOUND(all)
        IF all(i).hidden = 0 THEN Sprite_Draw all(i)
    NEXT
END SUB

' Moves every sprite of the array by its vx, vy, through walls, and hides those that
' have left the map or the window: for shots, rain and stars.
SUB FlySprites (all() AS Sprite)
    DIM i AS LONG
    FOR i = LBOUND(all) TO UBOUND(all)
        IF all(i).hidden = 0 THEN
            IF all(i).pic <> "" THEN
                all(i).x = all(i).x + all(i).vx: all(i).y = all(i).y + all(i).vy
                IF Sprite_IsOutside(all(i)) THEN all(i).hidden = -1
            END IF
        END IF
    NEXT
END SUB

'-------------------------------------------------------------------------------
' The map
'-------------------------------------------------------------------------------

' What a letter of the map looks like. kind is "solid" for walls and ground,
' "ledge" for ground that Move and WalkAndJump land on but can jump through from
' below, and "" for what is only seen. The first tile gives the size of all.
SUB MapTile (letter AS STRING, picture AS STRING, OPTIONAL kind AS STRING = "")
    DIM c AS LONG
    IF letter = "" THEN EXIT SUB
    c = ASC(letter)
    arcgTilePic(c) = arcPicture&(picture)
    arcgTileKind(c) = 0
    IF LCASE$(kind) = "solid" THEN arcgTileKind(c) = 1
    IF LCASE$(kind) = "ledge" THEN arcgTileKind(c) = 2
    IF arcgCell = 0 AND arcgTilePic(c) > 0 THEN arcgCell = arcgpW(arcgTilePic(c))
    arcgMapAge = arcgMapAge + 1
END SUB

' Adds a row to the foot of the map, one letter for each tile; | starts another row.
SUB MapRow (row AS STRING)
    DIM p AS LONG, q AS LONG
    IF arcgCell = 0 THEN arcgCell = 16
    p = 1
    DO
        q = INSTR(p, row, "|")
        IF q = 0 THEN q = LEN(row) + 1
        IF arcgRows > UBOUND(arcgMap) THEN REDIM _PRESERVE arcgMap(arcgRows * 2 + 8) AS STRING
        arcgMap(arcgRows) = MID$(row, p, q - p)
        arcgRows = arcgRows + 1
        IF q - p > arcgCols THEN arcgCols = q - p
        p = q + 1
    LOOP WHILE p <= LEN(row)
    arcgMapAge = arcgMapAge + 1
END SUB

' Reads the map from a text file, a row in every line, instead of the one there is.
' -1 when it could be read.
FUNCTION MapLoad% (file AS STRING)
    DIM f AS LONG, row AS STRING
    IF _FILEEXISTS(file) = 0 THEN EXIT FUNCTION
    MapClear
    f = FREEFILE
    OPEN file FOR INPUT AS #f
    DO UNTIL EOF(f)
        LINE INPUT #f, row
        IF RIGHT$(row, 1) = CHR$(13) THEN row = LEFT$(row, LEN(row) - 1)
        MapRow row
    LOOP
    CLOSE #f
    MapLoad% = -1
END FUNCTION

' Takes all rows away, for the next level. The tiles stay.
SUB MapClear
    arcgRows = 0: arcgCols = 0
    arcgCamX = 0: arcgCamY = 0
    arcgMapAge = arcgMapAge + 1
END SUB

' Draws the part of the map that the camera sees.
SUB MapDraw
    DIM r AS LONG, c AS LONG, r1 AS LONG, r2 AS LONG, c1 AS LONG, c2 AS LONG, p AS LONG, x0 AS LONG, y0 AS LONG
    IF arcgRows = 0 THEN EXIT SUB
    c1 = INT(arcgCamX / arcgCell): c2 = INT((arcgCamX + arcgW) / arcgCell)
    r1 = INT(arcgCamY / arcgCell): r2 = INT((arcgCamY + arcgH) / arcgCell)
    IF c1 < 0 THEN c1 = 0
    IF r1 < 0 THEN r1 = 0
    IF r2 >= arcgRows THEN r2 = arcgRows - 1
    x0 = INT(.5 - arcgCamX): y0 = INT(.5 - arcgCamY)
    FOR r = r1 TO r2
        FOR c = c1 TO c2
            IF c >= LEN(arcgMap(r)) THEN EXIT FOR
            p = arcgTilePic(ASC(arcgMap(r), c + 1))
            ' a tile of another size stands in the middle of its place, on its foot
            IF p THEN arcPaint p, arcFrameNow&(p, 0, 0), x0 + c * arcgCell + (arcgCell - arcgpW(p)) \ 2, y0 + (r + 1) * arcgCell - arcgpH(p), arcgpW(p), arcgpH(p), 0
        NEXT
    NEXT
END SUB

' The letter of the map at the point x, y of the world; "" outside.
FUNCTION MapAt$ (x AS SINGLE, y AS SINGLE)
    DIM r AS LONG, c AS LONG
    IF arcgCell = 0 THEN EXIT FUNCTION
    r = INT(y / arcgCell): c = INT(x / arcgCell)
    IF r < 0 OR c < 0 OR r >= arcgRows THEN EXIT FUNCTION
    MapAt$ = MID$(arcgMap(r), c + 1, 1)
END FUNCTION

' Puts another letter at the point x, y of the world: " " takes the tile away.
SUB MapPut (x AS SINGLE, y AS SINGLE, letter AS STRING)
    DIM r AS LONG, c AS LONG
    IF arcgCell = 0 OR letter = "" THEN EXIT SUB
    r = INT(y / arcgCell): c = INT(x / arcgCell)
    IF r < 0 OR c < 0 OR r >= arcgRows OR c >= arcgCols THEN EXIT SUB
    IF LEN(arcgMap(r)) <= c THEN arcgMap(r) = arcgMap(r) + SPACE$(c + 1 - LEN(arcgMap(r)))
    ' the ways of FindWay change only with walls
    IF arcgTileKind(ASC(arcgMap(r), c + 1)) = 1 OR arcgTileKind(ASC(letter)) = 1 THEN arcgMapAge = arcgMapAge + 1
    MID$(arcgMap(r), c + 1, 1) = letter
END SUB

' How many tiles of the map are this letter.
FUNCTION MapCount& (letter AS STRING)
    DIM r AS LONG, c AS LONG, n AS LONG
    IF letter = "" THEN EXIT FUNCTION
    FOR r = 0 TO arcgRows - 1
        c = INSTR(arcgMap(r), LEFT$(letter, 1))
        DO WHILE c
            n = n + 1
            c = INSTR(c + 1, arcgMap(r), LEFT$(letter, 1))
        LOOP
    NEXT
    MapCount& = n
END FUNCTION

' Size of the map in pixels.
FUNCTION MapWidth&
    MapWidth& = arcgCols * arcgCell
END FUNCTION

FUNCTION MapHeight&
    MapHeight& = arcgRows * arcgCell
END FUNCTION

'-------------------------------------------------------------------------------
' The camera
'-------------------------------------------------------------------------------

' Keeps the sprite in the middle of the window, without showing what is beyond the
' edges of the map. Call it before anything is drawn.
SUB CameraFollow (s AS Sprite)
    CameraAt s.x, s.y
END SUB

' Looks at the point x, y of the world, as CameraFollow does.
SUB CameraAt (x AS SINGLE, y AS SINGLE)
    DIM w AS SINGLE, h AS SINGLE
    arcgCamX = x - arcgW / 2: arcgCamY = y - arcgH / 2
    IF arcgRows THEN
        w = arcgCols * arcgCell - arcgW: h = arcgRows * arcgCell - arcgH
        IF arcgCamX > w THEN arcgCamX = w
        IF arcgCamX < 0 THEN arcgCamX = 0
        IF w < 0 THEN arcgCamX = w / 2
        IF arcgCamY > h THEN arcgCamY = h
        IF arcgCamY < 0 THEN arcgCamY = 0
        IF h < 0 THEN arcgCamY = h / 2
    END IF
END SUB

' The point of the world in the top left corner of the window. x - CameraX is where
' a point of the world is in the window, for LINE and the like.
FUNCTION CameraX!
    CameraX! = arcgCamX
END FUNCTION

FUNCTION CameraY!
    CameraY! = arcgCamY
END FUNCTION

' Shakes the picture for some frames, after an explosion for example.
SUB CameraShake (frames AS LONG)
    IF frames > arcgShake THEN arcgShake = frames
END SUB

'-------------------------------------------------------------------------------
' Text, shapes and effects
'-------------------------------------------------------------------------------

' A text at x, y of the window; the camera does not move it. size 1 is 8 pixels
' high. Other text than English, Thai for example, is UTF-8 and drawn in a font of
' the computer, sharp on the window and over everything else.
SUB GameText (x AS SINGLE, y AS SINGLE, text AS STRING, OPTIONAL ink AS _UNSIGNED LONG = &HFFFFFFFF~&, OPTIONAL size AS SINGLE = 1)
    IF arcIsPlain%(text) THEN
        arcLetterText CLNG(x), CLNG(y), text, ink, size
    ELSEIF arcgWordN < 64 THEN
        arcgWordN = arcgWordN + 1
        arcgwX(arcgWordN) = x: arcgwY(arcgWordN) = y
        arcgwText(arcgWordN) = text: arcgwInk(arcgWordN) = ink: arcgwSize(arcgWordN) = size
    END IF
END SUB

' A text in the middle of the window's width.
SUB CenterText (y AS SINGLE, text AS STRING, OPTIONAL ink AS _UNSIGNED LONG = &HFFFFFFFF~&, OPTIONAL size AS SINGLE = 1)
    GameText (arcgW - GameTextWidth(text, size)) / 2, y, text, ink, size
END SUB

' Width of a text in pixels of the game.
FUNCTION GameTextWidth! (text AS STRING, OPTIONAL size AS SINGLE = 1)
    DIM n AS LONG
    IF arcIsPlain%(text) THEN
        GameTextWidth! = LEN(text) * 8 * size
    ELSE
        n = arcStrip&(text, arcTextPx&(size), &HFFFFFFFF~&)
        GameTextWidth! = arcgiW(n) / arcScale!
    END IF
END FUNCTION

' Draws all text in this TrueType font file. "" goes back to the 8x8 letters.
SUB GameFont (file AS STRING)
    arcgFontAsked = ""
    IF file <> "" AND _FILEEXISTS(file) THEN arcgFontAsked = file
    arcDropFonts
END SUB

' A text that rises from the point x, y of the world and goes away: "+10".
SUB PopText (x AS SINGLE, y AS SINGLE, text AS STRING, OPTIONAL ink AS _UNSIGNED LONG = &HFFFFFFFF~&)
    DIM i AS LONG
    IF arcgPopN = arcgMaxPops THEN arcDropPop 1
    arcgPopN = arcgPopN + 1
    i = arcgPopN
    arcgoX(i) = x: arcgoY(i) = y: arcgoText(i) = text: arcgoInk(i) = ink: arcgoLeft(i) = 45
END SUB

' Throws sparks from the point x, y of the world.
SUB Burst (x AS SINGLE, y AS SINGLE, ink AS _UNSIGNED LONG, OPTIONAL count AS LONG = 16)
    DIM i AS LONG, a AS SINGLE, v AS SINGLE
    FOR i = 1 TO count
        IF arcgDotN = arcgMaxDots THEN EXIT SUB
        arcgDotN = arcgDotN + 1
        a = RND * 6.2832: v = .3 + RND * 2
        arcgdX(arcgDotN) = x: arcgdY(arcgDotN) = y
        arcgdVx(arcgDotN) = COS(a) * v: arcgdVy(arcgDotN) = SIN(a) * v - .6
        arcgdInk(arcgDotN) = ink: arcgdLeft(arcgDotN) = 18 + INT(RND * 20)
    NEXT
END SUB

' Plays the frames of a picture once at the point x, y of the world.
SUB PlayPicture (name$, x AS SINGLE, y AS SINGLE)
    DIM p AS LONG
    p = arcPicture&(name$)
    IF p = 0 OR arcgShowN = arcgMaxShows THEN EXIT SUB
    arcgShowN = arcgShowN + 1
    arcgsX(arcgShowN) = x: arcgsY(arcgShowN) = y: arcgsPic(arcgShowN) = p: arcgsAge(arcgShowN) = 0
END SUB

' A filled box in the world, from its top left corner.
SUB GameBox (x AS SINGLE, y AS SINGLE, w AS SINGLE, h AS SINGLE, ink AS _UNSIGNED LONG)
    DIM x1 AS LONG, y1 AS LONG, x2 AS LONG, y2 AS LONG
    x1 = INT(x - arcgCamX + .5): y1 = INT(y - arcgCamY + .5)
    x2 = INT(x - arcgCamX + w + .5) - 1: y2 = INT(y - arcgCamY + h + .5) - 1
    IF x2 < x1 OR y2 < y1 OR x2 < 0 OR y2 < 0 OR x1 >= arcgW OR y1 >= arcgH THEN EXIT SUB
    LINE (x1, y1)-(x2, y2), ink, BF
END SUB

' A filled circle in the world.
SUB GameBall (x AS SINGLE, y AS SINGLE, radius AS SINGLE, ink AS _UNSIGNED LONG)
    DIM cx AS LONG, cy AS LONG, dy AS LONG, dx AS LONG, r AS LONG
    cx = INT(x - arcgCamX + .5): cy = INT(y - arcgCamY + .5): r = INT(radius + .5)
    IF cx + r < 0 OR cy + r < 0 OR cx - r >= arcgW OR cy - r >= arcgH THEN EXIT SUB
    FOR dy = -r TO r
        IF (radius + .3) * (radius + .3) >= dy * dy THEN
            dx = INT(SQR((radius + .3) * (radius + .3) - dy * dy + .25))
            LINE (cx - dx, cy + dy)-(cx + dx, cy + dy), ink, BF
        END IF
    NEXT
END SUB

' A bar for health or time at x, y of the window: part from 0 to 1 of it is filled.
SUB GameBar (x AS SINGLE, y AS SINGLE, w AS SINGLE, h AS SINGLE, part AS SINGLE, ink AS _UNSIGNED LONG)
    DIM p AS SINGLE, x1 AS LONG, y1 AS LONG, x2 AS LONG, y2 AS LONG
    p = part
    IF p < 0 THEN p = 0
    IF p > 1 THEN p = 1
    x1 = CLNG(x): y1 = CLNG(y): x2 = x1 + CLNG(w) - 1: y2 = y1 + CLNG(h) - 1
    LINE (x1, y1)-(x2, y2), _RGB32(0, 0, 0), BF
    IF p > 0 THEN LINE (x1 + 1, y1 + 1)-(x1 + CLNG((w - 2) * p), y2 - 1), ink, BF
END SUB

'-------------------------------------------------------------------------------
' Sounds
'-------------------------------------------------------------------------------

' Plays a sound: one that needs no file (coin, jump, shoot, hit, boom, power, lose,
' click, step) or a sound file (WAV, OGG, MP3, FLAC). Sounds play over each other.
SUB GameSound (sound AS STRING, OPTIONAL volume AS SINGLE = 1)
    DIM v AS SINGLE, h AS LONG
    v = volume * arcgVolume
    IF v <= 0 THEN EXIT SUB
    SELECT CASE LCASE$(sound)
        CASE "coin": arcVoice 0, 988, 988, .25 * v, .07, 0: arcVoice 0, 1319, 1319, .25 * v, .28, .07
        CASE "jump": arcVoice 0, 260, 620, .22 * v, .18, 0
        CASE "shoot": arcVoice 0, 1100, 180, .2 * v, .14, 0
        CASE "hit": arcVoice 1, 3200, 700, .4 * v, .12, 0: arcVoice 0, 300, 90, .25 * v, .14, 0
        CASE "boom": arcVoice 1, 2400, 120, .6 * v, .6, 0: arcVoice 2, 120, 35, .6 * v, .5, 0
        CASE "power": arcVoice 0, 523, 523, .2 * v, .08, 0: arcVoice 0, 659, 659, .2 * v, .08, .08: arcVoice 0, 784, 784, .2 * v, .08, .16: arcVoice 0, 1047, 1047, .2 * v, .25, .24
        CASE "lose": arcVoice 0, 494, 466, .22 * v, .18, 0: arcVoice 0, 370, 349, .22 * v, .18, .18: arcVoice 0, 247, 165, .22 * v, .5, .36
        CASE "click": arcVoice 0, 900, 700, .15 * v, .03, 0
        CASE "step": arcVoice 1, 900, 400, .15 * v, .04, 0
        CASE ELSE
            h = arcSoundOf&(sound)
            IF h > 0 THEN _SNDPLAYCOPY h, arcUnit!(v)
    END SELECT
END SUB

' Plays a sound file again and again as the music, instead of the one that plays. The
' same file again goes on.
SUB GameMusic (file AS STRING, OPTIONAL volume AS SINGLE = .6)
    IF file = arcgMusicFile AND arcgMusic > 0 AND arcgSong = 0 THEN
        arcgMusicLoud = volume
        _SNDVOL arcgMusic, arcUnit!(volume * arcgVolume)
        EXIT SUB
    END IF
    GameMusicOff
    IF _FILEEXISTS(file) = 0 THEN EXIT SUB
    arcgMusic = _SNDOPEN(file, "STREAM")
    IF arcgMusic <= 0 THEN arcgMusic = 0: EXIT SUB
    arcgMusicFile = file: arcgMusicLoud = volume
    _SNDVOL arcgMusic, arcUnit!(volume * arcgVolume)
    _SNDLOOP arcgMusic
END SUB

' Adds a track to a song, which needs no file. wave is square, pulse, triangle, sine,
' noise or drums, and notes is a line such as "C4 E G C5 - . G4 .":
'
'   C4 F#4 Bb3    a note and its octave, 0 to 8; without one, that of the note before
'   -             the note before goes on
'   .             a silence
'   k s h         bass drum, snare drum, hi-hat
'   C4:2 .:4 k:.5 a length after a colon; without one it is 1, half a beat
'
' Spaces and | between them are only for the eye. What is none of these is a silence.
' A track that is shorter than the others starts again until they end, so that one
' bar of drums is enough.
SUB SongTrack (name$, wave AS STRING, notes AS STRING, OPTIONAL volume AS SINGLE = 1)
    DIM i AS LONG
    IF arcgTrackN = 128 THEN EXIT SUB
    i = arcSongAt&(name$)
    IF i = 0 THEN
        IF arcgSongN = 32 THEN EXIT SUB
        arcgSongN = arcgSongN + 1: i = arcgSongN
        arcgnName(i) = name$
    END IF
    arcDropSong i
    arcgTrackN = arcgTrackN + 1
    arcgkSong(arcgTrackN) = i: arcgkWave(arcgTrackN) = LCASE$(wave)
    arcgkNotes(arcgTrackN) = notes: arcgkLoud(arcgTrackN) = arcUnit!(volume)
END SUB

' Takes all tracks of a song away, to write it anew.
SUB SongClear (name$)
    DIM i AS LONG, t AS LONG, n AS LONG
    i = arcSongAt&(name$)
    IF i = 0 THEN EXIT SUB
    arcDropSong i
    FOR t = 1 TO arcgTrackN
        IF arcgkSong(t) <> i THEN
            n = n + 1
            arcgkSong(n) = arcgkSong(t): arcgkWave(n) = arcgkWave(t)
            arcgkNotes(n) = arcgkNotes(t): arcgkLoud(n) = arcgkLoud(t)
        END IF
    NEXT
    arcgTrackN = n
END SUB

' Plays a song as the music, tempo beats a minute, again and again or with again = 0
' only once. The same song again goes on. It is worked out when it first plays at
' this tempo and then plays by itself: a slow frame does not disturb it.
SUB GameSong (name$, OPTIONAL tempo AS SINGLE = 120, OPTIONAL volume AS SINGLE = .6, OPTIONAL again AS LONG = -1)
    DIM i AS LONG, beats AS SINGLE
    beats = tempo
    IF beats < 20 THEN beats = 20
    IF beats > 600 THEN beats = 600
    i = arcSongAt&(name$)
    IF i > 0 AND i = arcgSong THEN
        IF arcgnTempo(i) = beats AND _SNDPLAYING(arcgMusic) <> 0 THEN
            arcgMusicLoud = volume
            _SNDVOL arcgMusic, arcUnit!(volume * arcgVolume)
            EXIT SUB
        END IF
    END IF
    IF i > 0 THEN
        IF arcgnSound(i) = 0 OR arcgnTempo(i) <> beats THEN
            arcDropSong i
            arcgnTempo(i) = beats
            arcgnSound(i) = arcSongSound&(i, beats)
        END IF
    END IF
    GameMusicOff
    IF i = 0 THEN EXIT SUB
    IF arcgnSound(i) < 1 THEN EXIT SUB
    arcgSong = i: arcgMusic = arcgnSound(i): arcgMusicLoud = volume
    _SNDVOL arcgMusic, arcUnit!(volume * arcgVolume)
    IF again THEN _SNDLOOP arcgMusic ELSE _SNDPLAY arcgMusic
END SUB

' Stops the music, a file or a song.
SUB GameMusicOff
    IF arcgMusic > 0 THEN
        _SNDSTOP arcgMusic
        IF arcgSong = 0 THEN _SNDCLOSE arcgMusic
    END IF
    arcgMusic = 0: arcgMusicFile = "": arcgSong = 0
END SUB

' How loud everything is, from 0 to 1.
SUB GameVolume (volume AS SINGLE)
    arcgVolume = arcUnit!(volume)
    IF arcgMusic > 0 THEN _SNDVOL arcgMusic, arcUnit!(arcgMusicLoud * arcgVolume)
END SUB

'-------------------------------------------------------------------------------
' Saved values
'-------------------------------------------------------------------------------

' Keeps a number until the game is played again: GameSave "best", score. It is kept
' for the user of the computer, by the title of the game.
SUB GameSave (key AS STRING, value AS DOUBLE)
    DIM f AS LONG, all AS STRING, row AS STRING, file AS STRING, e AS LONG
    file = arcSaveFile$(-1)
    IF file = "" THEN EXIT SUB
    TRY
        IF _FILEEXISTS(file) THEN
            f = FREEFILE
            OPEN file FOR INPUT AS #f
            DO UNTIL EOF(f)
                LINE INPUT #f, row
                IF LEFT$(row, LEN(key) + 1) <> key + "=" AND row <> "" THEN all = all + row + CHR$(10)
            LOOP
            CLOSE #f
        END IF
        f = FREEFILE
        OPEN file FOR OUTPUT AS #f
        PRINT #f, all + key + "=" + LTRIM$(STR$(value))
        CLOSE #f
    CATCH e
        ' a disk that cannot be written to does not stop the game
        CLOSE #f
    END TRY
END SUB

' The number kept with GameSave, or otherwise when there is none.
FUNCTION GameLoad# (key AS STRING, OPTIONAL otherwise AS DOUBLE = 0)
    DIM f AS LONG, row AS STRING, file AS STRING
    GameLoad# = otherwise
    file = arcSaveFile$(0)
    IF file = "" THEN EXIT FUNCTION
    IF _FILEEXISTS(file) = 0 THEN EXIT FUNCTION
    f = FREEFILE
    OPEN file FOR INPUT AS #f
    DO UNTIL EOF(f)
        LINE INPUT #f, row
        IF LEFT$(row, LEN(key) + 1) = key + "=" THEN GameLoad# = VAL(MID$(row, LEN(key) + 2))
    LOOP
    CLOSE #f
END FUNCTION

'===============================================================================
' The module's own procedures
'===============================================================================

'--- the window ---

' The window at the size of arcgWinW, arcgWinH, and where the game goes in it.
SUB arcNewScreen
    DIM old AS LONG, k AS SINGLE
    old = arcgScreen
    arcgScreen = _NEWIMAGE(arcgWinW, arcgWinH, 33)
    SCREEN arcgScreen
    IF old < -1 THEN _FREEIMAGE old
    k = arcgWinW / arcgW
    IF arcgWinH / arcgH < k THEN k = arcgWinH / arcgH
    ' whole steps keep the pixels square; a window just short of one is filled
    IF k >= 1 AND k - INT(k) < .25 THEN k = INT(k)
    arcgPutW = CLNG(arcgW * k): arcgPutH = CLNG(arcgH * k)
    arcgPutX = (arcgWinW - arcgPutW) \ 2: arcgPutY = (arcgWinH - arcgPutH) \ 2
END SUB

' Window pixels for one pixel of the game.
FUNCTION arcScale!
    IF arcgW = 0 THEN arcScale! = 1 ELSE arcScale! = arcgPutW / arcgW
END FUNCTION

' Shows the frame that is ready and waits for the next one.
SUB arcFinish
    DIM i AS LONG, n AS LONG, x AS LONG, y AS LONG, k AS SINGLE, w AS LONG, h AS LONG
    _DEST arcgCanvas
    arcDrawEffects
    arcgShakeX = 0: arcgShakeY = 0
    IF arcgShake > 0 THEN
        arcgShake = arcgShake - 1
        arcgShakeX = INT(RND * 5) - 2: arcgShakeY = INT(RND * 5) - 2
    END IF
    _DEST 0
    k = arcScale!
    LINE (0, 0)-(arcgWinW - 1, arcgWinH - 1), _RGB32(0, 0, 0), BF
    x = arcgPutX + CLNG(arcgShakeX * k): y = arcgPutY + CLNG(arcgShakeY * k)
    _PUTIMAGE (x, y)-(x + arcgPutW - 1, y + arcgPutH - 1), arcgCanvas, 0
    FOR i = 1 TO arcgWordN
        n = arcStrip&(arcgwText(i), arcTextPx&(arcgwSize(i)), arcgwInk(i))
        x = arcgPutX + CLNG(arcgwX(i) * k) - arcgfPx(arcgiFont(n)) \ 2
        ' the capitals stand where the 8x8 letters would
        y = arcgPutY + CLNG((arcgwY(i) + 7 * arcgwSize(i)) * k) - arcgfBase(arcgiFont(n))
        _PUTIMAGE (x, y), arcgiImg(n), 0
    NEXT
    arcgWordN = 0
    arcFeedSound
    _DISPLAY
    _LIMIT 60
    IF arcgWantFull <> arcgFull THEN
        arcgFull = arcgWantFull
        IF arcgFull THEN _FULLSCREEN _SQUAREPIXELS ELSE _FULLSCREEN _OFF
    END IF
    IF _RESIZE THEN
        w = _RESIZEWIDTH: h = _RESIZEHEIGHT
        IF arcgFull = 0 AND w >= 32 AND h >= 32 AND (w <> arcgWinW OR h <> arcgWinH) THEN arcgWinW = w: arcgWinH = h: arcNewScreen
    END IF
END SUB

' Particles, animations that play once and rising texts, over the sprites.
SUB arcDrawEffects
    DIM i AS LONG, x AS LONG, y AS LONG, f AS LONG, p AS LONG
    i = 1
    DO WHILE i <= arcgShowN
        p = arcgsPic(i)
        f = INT(arcgsAge(i) * arcgpRate(p) / 60) + 1
        IF f > arcgpFrames(p) OR arcgpRate(p) <= 0 THEN
            arcgsX(i) = arcgsX(arcgShowN): arcgsY(i) = arcgsY(arcgShowN)
            arcgsPic(i) = arcgsPic(arcgShowN): arcgsAge(i) = arcgsAge(arcgShowN)
            arcgShowN = arcgShowN - 1
        ELSE
            arcPaint p, f, INT(arcgsX(i) - arcgCamX - arcgpW(p) / 2 + .5), INT(arcgsY(i) - arcgCamY - arcgpH(p) / 2 + .5), arcgpW(p), arcgpH(p), 0
            arcgsAge(i) = arcgsAge(i) + 1
            i = i + 1
        END IF
    LOOP
    i = 1
    DO WHILE i <= arcgDotN
        arcgdX(i) = arcgdX(i) + arcgdVx(i): arcgdY(i) = arcgdY(i) + arcgdVy(i)
        arcgdVy(i) = arcgdVy(i) + .08
        arcgdLeft(i) = arcgdLeft(i) - 1
        IF arcgdLeft(i) <= 0 THEN
            arcgdX(i) = arcgdX(arcgDotN): arcgdY(i) = arcgdY(arcgDotN)
            arcgdVx(i) = arcgdVx(arcgDotN): arcgdVy(i) = arcgdVy(arcgDotN)
            arcgdInk(i) = arcgdInk(arcgDotN): arcgdLeft(i) = arcgdLeft(arcgDotN)
            arcgDotN = arcgDotN - 1
        ELSE
            x = INT(arcgdX(i) - arcgCamX): y = INT(arcgdY(i) - arcgCamY)
            IF arcgdLeft(i) > 12 THEN LINE (x, y)-(x + 1, y + 1), arcgdInk(i), BF ELSE PSET (x, y), arcgdInk(i)
            i = i + 1
        END IF
    LOOP
    i = 1
    DO WHILE i <= arcgPopN
        arcgoLeft(i) = arcgoLeft(i) - 1
        IF arcgoLeft(i) <= 0 THEN
            arcDropPop i
        ELSE
            arcgoY(i) = arcgoY(i) - .5
            GameText arcgoX(i) - arcgCamX - GameTextWidth(arcgoText(i)) / 2, arcgoY(i) - arcgCamY - 8, arcgoText(i), arcgoInk(i)
            i = i + 1
        END IF
    LOOP
END SUB

SUB arcDropPop (n AS LONG)
    DIM i AS LONG
    FOR i = n TO arcgPopN - 1
        arcgoX(i) = arcgoX(i + 1): arcgoY(i) = arcgoY(i + 1): arcgoText(i) = arcgoText(i + 1)
        arcgoInk(i) = arcgoInk(i + 1): arcgoLeft(i) = arcgoLeft(i + 1)
    NEXT
    arcgPopN = arcgPopN - 1
END SUB

'--- keys, mouse and game controllers ---

SUB arcPoll
    DIM k AS LONG, i AS LONG, j AS LONG, b AS LONG, d AS LONG, n AS LONG, up AS LONG
    ' keys that are up again without a word, in another window for example
    i = 1
    DO WHILE i <= arcgDownN
        k = arcgDown(i)
        up = (_KEYDOWN(k) = 0)
        IF up AND k >= 97 AND k <= 122 THEN up = (_KEYDOWN(k - 32) = 0)
        IF up THEN arcgDown(i) = arcgDown(arcgDownN): arcgDownN = arcgDownN - 1 ELSE i = i + 1
    LOOP
    arcgHitN = 0
    DO
        k = _KEYHIT
        IF k = 0 THEN EXIT DO
        j = ABS(k)
        IF j >= 65 AND j <= 90 THEN j = j + 32
        FOR i = 1 TO arcgDownN
            IF arcgDown(i) = j THEN EXIT FOR
        NEXT
        IF k > 0 THEN
            IF i > arcgDownN AND arcgDownN < 32 THEN
                arcgDownN = arcgDownN + 1: arcgDown(arcgDownN) = j
                IF arcgHitN < 32 THEN arcgHitN = arcgHitN + 1: arcgHit(arcgHitN) = j
                IF j = 34048 THEN arcgWantFull = NOT arcgWantFull ' F11
            END IF
        ELSEIF i <= arcgDownN THEN
            arcgDown(i) = arcgDown(arcgDownN): arcgDownN = arcgDownN - 1
        END IF
    LOOP
    FOR b = 1 TO 3: arcgMouseHit(b) = 0: NEXT
    DO WHILE _MOUSEINPUT
        arcgMx = (_MOUSEX - arcgPutX) / arcScale!: arcgMy = (_MOUSEY - arcgPutY) / arcScale!
        FOR b = 1 TO 3
            d = (_MOUSEBUTTON(b) <> 0)
            IF d <> 0 AND arcgMouse(b) = 0 THEN arcgMouseHit(b) = -1
            arcgMouse(b) = d
        NEXT
    LOOP
    ' controllers are looked for once a second
    IF arcgFrame MOD 60 = 1 THEN arcgPadN = _DEVICES - 2
    n = arcgPadN
    IF n > 4 THEN n = 4
    FOR i = 1 TO n
        FOR j = 1 TO 14: arcgPadWas(i, j) = arcgPad(i, j): NEXT
        DO WHILE _DEVICEINPUT(i + 2): LOOP
        k = _LASTBUTTON(i + 2)
        IF k >= 17 THEN
            FOR j = 1 TO 10: arcgPad(i, j) = (_BUTTON(j) <> 0): NEXT
            FOR j = 11 TO 14: arcgPad(i, j) = (_BUTTON(j + 3) <> 0): NEXT
        END IF
        IF _LASTAXIS(i + 2) >= 2 THEN
            IF _AXIS(2) < -.5 THEN arcgPad(i, 11) = -1
            IF _AXIS(2) > .5 THEN arcgPad(i, 12) = -1
            IF _AXIS(1) < -.5 THEN arcgPad(i, 13) = -1
            IF _AXIS(1) > .5 THEN arcgPad(i, 14) = -1
        END IF
    NEXT
END SUB

' Whether an action or a key is down, or went down in this frame.
FUNCTION arcAsk% (asked AS STRING, pressed AS LONG)
    DIM s AS STRING, i AS LONG, p AS LONG, q AS LONG
    s = LCASE$(asked)
    FOR i = 1 TO arcgActN
        IF arcgActName(i) = s THEN s = arcgActKeys(i): EXIT FOR
    NEXT
    IF i > arcgActN THEN
        SELECT CASE s
            CASE "left": s = "arrowleft,pad left": IF arcgTwo = 0 THEN s = s + ",a"
            CASE "right": s = "arrowright,pad right": IF arcgTwo = 0 THEN s = s + ",d"
            CASE "up": s = "arrowup,pad up": IF arcgTwo = 0 THEN s = s + ",w"
            CASE "down": s = "arrowdown,pad down": IF arcgTwo = 0 THEN s = s + ",s"
            CASE "jump": s = "space,arrowup,pad a": IF arcgTwo = 0 THEN s = s + ",w"
            CASE "fire": IF arcgJumps THEN s = "z,x,ctrl,pad x,pad r" ELSE s = "space,z,x,ctrl,pad a,pad x,pad r"
            CASE "start": s = "enter,pad start"
            CASE "left2": s = "a,pad2 left": arcgTwo = -1
            CASE "right2": s = "d,pad2 right": arcgTwo = -1
            CASE "up2": s = "w,pad2 up": arcgTwo = -1
            CASE "down2": s = "s,pad2 down": arcgTwo = -1
            CASE "jump2": s = "w,pad2 a": arcgTwo = -1
            CASE "fire2": s = "q,tab,pad2 x,pad2 r": arcgTwo = -1
        END SELECT
    END IF
    p = 1
    DO WHILE p <= LEN(s)
        q = INSTR(p, s, ",")
        IF q = 0 THEN q = LEN(s) + 1
        IF arcKey%(LTRIM$(RTRIM$(MID$(s, p, q - p))), pressed) THEN arcAsk% = -1: EXIT FUNCTION
        p = q + 1
    LOOP
END FUNCTION

FUNCTION arcKey% (s AS STRING, pressed AS LONG)
    DIM k AS LONG, twin AS LONG, pad AS LONG, b AS LONG
    IF LEFT$(s, 3) = "pad" AND INSTR(s, " ") > 0 THEN
        pad = 1
        IF LEFT$(s, 4) <> "pad " THEN pad = VAL(MID$(s, 4))
        IF pad < 1 OR pad > 4 THEN EXIT FUNCTION
        SELECT CASE MID$(s, INSTR(s, " ") + 1)
            CASE "a": b = 1
            CASE "b": b = 2
            CASE "y": b = 3
            CASE "x": b = 4
            CASE "l": b = 5
            CASE "r": b = 6
            CASE "back": b = 9
            CASE "start": b = 10
            CASE "up": b = 11
            CASE "down": b = 12
            CASE "left": b = 13
            CASE "right": b = 14
            CASE ELSE: EXIT FUNCTION
        END SELECT
        arcKey% = arcgPad(pad, b)
        IF pressed THEN arcKey% = (arcgPad(pad, b) <> 0 AND arcgPadWas(pad, b) = 0)
        EXIT FUNCTION
    END IF
    IF LEN(s) = 1 THEN
        k = ASC(s)
    ELSE
        SELECT CASE s
            CASE "arrowleft": k = 19200
            CASE "arrowright": k = 19712
            CASE "arrowup": k = 18432
            CASE "arrowdown": k = 20480
            CASE "space": k = 32
            CASE "enter": k = 13
            CASE "esc", "escape": k = 27
            CASE "tab": k = 9
            CASE "backspace": k = 8
            CASE "shift": k = 100304: twin = 100303
            CASE "ctrl": k = 100306: twin = 100305
            CASE "alt": k = 100308: twin = 100307
            CASE "home": k = 18176
            CASE "end": k = 20224
            CASE "pgup": k = 18688
            CASE "pgdn": k = 20736
            CASE "insert": k = 20992
            CASE "delete": k = 21248
            CASE "f11": k = 34048
            CASE "f12": k = 34304
            CASE ELSE
                IF LEFT$(s, 1) = "f" THEN
                    b = VAL(MID$(s, 2))
                    IF b >= 1 AND b <= 10 THEN k = 14848 + b * 256
                END IF
        END SELECT
    END IF
    IF k = 0 THEN EXIT FUNCTION
    FOR b = 1 TO arcgHitN
        IF arcgHit(b) = k OR arcgHit(b) = twin THEN arcKey% = -1: EXIT FUNCTION
    NEXT
    IF pressed THEN EXIT FUNCTION
    FOR b = 1 TO arcgDownN
        IF arcgDown(b) = k OR arcgDown(b) = twin THEN arcKey% = -1: EXIT FUNCTION
    NEXT
END FUNCTION

'--- pictures ---

' The colours of the letters of PictureArt, and of GameColor.
SUB arcLetters
    DIM i AS LONG, c AS LONG
    arcgLettersSet = -1
    arcgLetter(107) = _RGB32(20, 18, 32) ' k
    arcgLetter(119) = _RGB32(250, 250, 245) ' w
    arcgLetter(114) = _RGB32(228, 59, 68) ' r
    arcgLetter(111) = _RGB32(247, 138, 46) ' o
    arcgLetter(121) = _RGB32(254, 214, 74) ' y
    arcgLetter(108) = _RGB32(150, 220, 84) ' l
    arcgLetter(103) = _RGB32(62, 160, 84) ' g
    arcgLetter(99) = _RGB32(60, 214, 208) ' c
    arcgLetter(97) = _RGB32(116, 190, 248) ' a
    arcgLetter(98) = _RGB32(52, 108, 220) ' b
    arcgLetter(112) = _RGB32(148, 82, 200) ' p
    arcgLetter(109) = _RGB32(246, 128, 178) ' m
    arcgLetter(110) = _RGB32(156, 98, 58) ' n
    arcgLetter(116) = _RGB32(240, 190, 146) ' t
    arcgLetter(100) = _RGB32(112, 118, 138) ' d
    arcgLetter(115) = _RGB32(190, 198, 212) ' s
    FOR i = 97 TO 122
        IF arcgLetter(i) THEN
            arcgLetter(i - 32) = _RGB32(_RED32(arcgLetter(i)) * .6, _GREEN32(arcgLetter(i)) * .6, _BLUE32(arcgLetter(i)) * .66)
        END IF
    NEXT
    arcgLetter(75) = _RGB32(0, 0, 0) ' K
    arcgLetter(87) = _RGB32(222, 226, 232) ' W
END SUB

FUNCTION arcPicture& (name$)
    DIM i AS LONG
    FOR i = 1 TO arcgPicN
        IF arcgpName(i) = name$ THEN arcPicture& = i: EXIT FUNCTION
    NEXT
END FUNCTION

' The picture of a sprite, which is looked up only when its name has changed.
FUNCTION arcPicOf& (s AS Sprite)
    ' a sprite that was not drawn for a while starts its animation again
    IF s.arcDrawn < arcgFrame - 1 THEN s.arcSince = arcgFrame
    s.arcDrawn = arcgFrame
    IF s.arcPic > 0 THEN IF arcgpName(s.arcPic) = s.pic THEN arcPicOf& = s.arcPic: EXIT FUNCTION
    s.arcPic = arcPicture&(s.pic)
    s.arcSince = arcgFrame
    arcPicOf& = s.arcPic
END FUNCTION

FUNCTION arcFrameNow& (p AS LONG, since AS LONG, fixed AS LONG)
    DIM f AS LONG
    f = 1
    IF arcgpFrames(p) > 1 THEN
        IF fixed > 0 THEN f = (fixed - 1) MOD arcgpFrames(p) + 1 ELSE f = INT((arcgFrame - since) * arcgpRate(p) / 60) MOD arcgpFrames(p) + 1
    END IF
    arcFrameNow& = f
END FUNCTION

FUNCTION arcLoadImage& (file AS STRING)
    IF _FILEEXISTS(file) THEN arcLoadImage& = _LOADIMAGE(file, 32)
END FUNCTION

SUB arcMissing (name$, w AS LONG, h AS LONG)
    DIM img AS LONG, was AS LONG
    img = _NEWIMAGE(w, h, 32)
    was = _DEST
    _DEST img
    LINE (0, 0)-(w - 1, h - 1), _RGB32(255, 0, 255), BF
    LINE (0, 0)-(w - 1, h - 1), _RGB32(0, 0, 0)
    _DEST was
    arcAddPicture name$, img, w, h, 1, 0
END SUB

' Takes an image as a picture, and finds the box that is drawn on in its frames.
SUB arcAddPicture (name$, img AS LONG, w AS LONG, h AS LONG, frames AS LONG, speed AS SINGLE)
    DIM p AS LONG, i AS LONG, x AS LONG, y AS LONG, was AS LONG, x1 AS LONG, y1 AS LONG, x2 AS LONG, y2 AS LONG, f AS LONG
    p = arcPicture&(name$)
    IF p = 0 THEN
        IF arcgPicN = arcgMaxPics THEN _FREEIMAGE img: EXIT SUB
        arcgPicN = arcgPicN + 1: p = arcgPicN
    ELSE
        _FREEIMAGE arcgpImg(p)
        IF arcgpFast(p) < -1 THEN _FREEIMAGE arcgpFast(p)
        i = 1
        DO WHILE i <= arcgTurnN
            IF arcgtPic(i) = p THEN
                _FREEIMAGE arcgtImg(i)
                arcgtImg(i) = arcgtImg(arcgTurnN): arcgtPic(i) = arcgtPic(arcgTurnN): arcgtFrame(i) = arcgtFrame(arcgTurnN)
                arcgtStep(i) = arcgtStep(arcgTurnN): arcgtUsed(i) = arcgtUsed(arcgTurnN)
                arcgTurnN = arcgTurnN - 1
            ELSE
                i = i + 1
            END IF
        LOOP
    END IF
    x1 = w: y1 = h: x2 = -1: y2 = -1
    was = _SOURCE
    _SOURCE img
    FOR y = 0 TO h - 1
        FOR f = 0 TO frames - 1
            FOR x = 0 TO w - 1
                IF _ALPHA32(POINT(f * w + x, y)) > 60 THEN
                    IF x < x1 THEN x1 = x
                    IF x > x2 THEN x2 = x
                    IF y < y1 THEN y1 = y
                    y2 = y
                END IF
            NEXT
        NEXT
    NEXT
    _SOURCE was
    IF x2 < 0 THEN x1 = 0: y1 = 0: x2 = w - 1: y2 = h - 1
    arcgpName(p) = name$: arcgpImg(p) = img: arcgpFast(p) = _COPYIMAGE(img, 33)
    arcgpW(p) = w: arcgpH(p) = h: arcgpFrames(p) = frames: arcgpRate(p) = speed
    arcgpX1(p) = x1: arcgpY1(p) = y1: arcgpX2(p) = x2 + 1: arcgpY2(p) = y2 + 1
END SUB

' Draws frame f of a picture with its top left corner at x, y of the window.
SUB arcPaint (p AS LONG, f AS LONG, x AS LONG, y AS LONG, w AS LONG, h AS LONG, flip AS LONG)
    DIM sx AS LONG
    IF x >= arcgW OR y >= arcgH OR x + w <= 0 OR y + h <= 0 OR w < 1 OR h < 1 THEN EXIT SUB
    sx = (f - 1) * arcgpW(p)
    IF flip THEN
        _PUTIMAGE (x + w - 1, y)-(x, y + h - 1), arcgpFast(p), _DEST, (sx, 0)-(sx + arcgpW(p) - 1, arcgpH(p) - 1)
    ELSE
        _PUTIMAGE (x, y)-(x + w - 1, y + h - 1), arcgpFast(p), _DEST, (sx, 0)-(sx + arcgpW(p) - 1, arcgpH(p) - 1)
    END IF
END SUB

' A frame turned by way 64ths of a circle. The last 400 are kept.
FUNCTION arcTurned& (p AS LONG, f AS LONG, way AS LONG)
    DIM i AS LONG, best AS LONG, d AS LONG, img AS LONG, x AS LONG, y AS LONG, was AS LONG, from AS LONG
    DIM ca AS SINGLE, sa AS SINGLE, mx AS SINGLE, my AS SINGLE, sx AS LONG, sy AS LONG, c AS _UNSIGNED LONG
    FOR i = 1 TO arcgTurnN
        IF arcgtPic(i) = p THEN
            IF arcgtStep(i) = way AND arcgtFrame(i) = f THEN arcgtUsed(i) = arcgFrame: arcTurned& = i: EXIT FUNCTION
        END IF
    NEXT
    IF arcgTurnN < arcgMaxTurned THEN
        arcgTurnN = arcgTurnN + 1: best = arcgTurnN
    ELSE
        best = 1
        FOR i = 2 TO arcgTurnN
            IF arcgtUsed(i) < arcgtUsed(best) THEN best = i
        NEXT
        _FREEIMAGE arcgtImg(best)
    END IF
    d = INT(_HYPOT(arcgpW(p), arcgpH(p))) + 1
    IF (d AND 1) <> (arcgpW(p) AND 1) THEN d = d + 1
    img = _NEWIMAGE(d, d, 32)
    ca = COS(way * 6.2831853 / 64): sa = SIN(way * 6.2831853 / 64)
    was = _DEST: from = _SOURCE
    _DEST img: _SOURCE arcgpImg(p)
    FOR y = 0 TO d - 1
        my = y + .5 - d / 2
        FOR x = 0 TO d - 1
            mx = x + .5 - d / 2
            sx = INT(mx * ca + my * sa + arcgpW(p) / 2)
            sy = INT(my * ca - mx * sa + arcgpH(p) / 2)
            IF sx >= 0 AND sy >= 0 AND sx < arcgpW(p) AND sy < arcgpH(p) THEN
                c = POINT((f - 1) * arcgpW(p) + sx, sy)
                IF _ALPHA32(c) THEN PSET (x, y), c
            END IF
        NEXT
    NEXT
    _DEST was: _SOURCE from
    arcgtImg(best) = _COPYIMAGE(img, 33)
    _FREEIMAGE img
    arcgtPic(best) = p: arcgtFrame(best) = f: arcgtStep(best) = way: arcgtUsed(best) = arcgFrame
    arcTurned& = best
END FUNCTION

'--- sprites and the map ---

' The box of a sprite in the world that touches things.
SUB arcBox (s AS Sprite, x1 AS SINGLE, y1 AS SINGLE, x2 AS SINGLE, y2 AS SINGLE)
    DIM p AS LONG, big AS SINGLE, a AS SINGLE, b AS SINGLE
    p = s.arcPic
    IF p > 0 THEN IF arcgpName(p) <> s.pic THEN p = 0
    IF p = 0 THEN p = arcPicture&(s.pic): s.arcPic = p
    big = s.size
    IF big = 0 THEN big = 1
    IF p > 0 THEN
        a = (arcgpX1(p) - arcgpW(p) / 2) * big: b = (arcgpX2(p) - arcgpW(p) / 2) * big
        IF s.flip THEN x1 = s.x - b: x2 = s.x - a ELSE x1 = s.x + a: x2 = s.x + b
        y1 = s.y + (arcgpY1(p) - arcgpH(p) / 2) * big: y2 = s.y + (arcgpY2(p) - arcgpH(p) / 2) * big
    ELSE
        x1 = s.x: x2 = s.x: y1 = s.y: y2 = s.y
    END IF
    ' w and h are centred, with the foot where it was
    IF s.w > 0 THEN x1 = s.x - s.w / 2: x2 = s.x + s.w / 2
    IF s.h > 0 THEN y1 = y2 - s.h
END SUB

FUNCTION arcWorldW!
    IF arcgRows > 0 THEN arcWorldW! = arcgCols * arcgCell ELSE arcWorldW! = arcgW
END FUNCTION

FUNCTION arcWorldH!
    IF arcgRows > 0 THEN arcWorldH! = arcgRows * arcgCell ELSE arcWorldH! = arcgH
END FUNCTION

FUNCTION arcUpTo! (v AS SINGLE, most AS SINGLE)
    arcUpTo! = v
    IF v > most THEN arcUpTo! = most
    IF v < -most THEN arcUpTo! = -most
END FUNCTION

' The kind of a tile: 1 solid, 2 ledge. Beyond the sides of the map is solid.
FUNCTION arcKindAt& (c AS LONG, r AS LONG)
    IF c < 0 OR c >= arcgCols THEN arcKindAt& = 1: EXIT FUNCTION
    IF r < 0 OR r >= arcgRows THEN EXIT FUNCTION
    IF c < LEN(arcgMap(r)) THEN arcKindAt& = arcgTileKind(ASC(arcgMap(r), c + 1))
END FUNCTION

' Moves a sprite by dx, dy in front of the tiles, first across and then down. Ledges
' stop only what falls: they are nothing to a sprite that is seen from above.
SUB arcSlide (s AS Sprite, dx AS SINGLE, dy AS SINGLE, ledges AS LONG)
    DIM n AS LONG, i AS LONG, c AS LONG, r AS LONG, c1 AS LONG, c2 AS LONG, r1 AS LONG, r2 AS LONG, k AS LONG
    DIM x1 AS SINGLE, y1 AS SINGLE, x2 AS SINGLE, y2 AS SINGLE, sx AS SINGLE, sy AS SINGLE, foot AS SINGLE, stopped AS LONG
    s.hitWall = 0: s.hitTop = 0: s.onGround = 0
    IF arcgRows = 0 OR arcgCell = 0 THEN s.x = s.x + dx: s.y = s.y + dy: EXIT SUB
    n = INT(ABS(dx) / (arcgCell / 2))
    IF INT(ABS(dy) / (arcgCell / 2)) > n THEN n = INT(ABS(dy) / (arcgCell / 2))
    n = n + 1
    sx = dx / n: sy = dy / n
    FOR i = 1 TO n
        IF sx <> 0 THEN
            s.x = s.x + sx
            arcBox s, x1, y1, x2, y2
            r1 = INT((y1 + .01) / arcgCell): r2 = INT((y2 - .01) / arcgCell)
            IF sx > 0 THEN c = INT((x2 - .001) / arcgCell) ELSE c = INT(x1 / arcgCell)
            FOR r = r1 TO r2
                IF arcKindAt&(c, r) = 1 THEN
                    IF sx > 0 THEN s.x = s.x - (x2 - c * arcgCell): s.hitWall = 1 ELSE s.x = s.x + ((c + 1) * arcgCell - x1): s.hitWall = -1
                    sx = 0
                    EXIT FOR
                END IF
            NEXT
        END IF
        IF sy <> 0 THEN
            arcBox s, x1, y1, x2, y2
            foot = y2
            s.y = s.y + sy: y1 = y1 + sy: y2 = y2 + sy
            c1 = INT((x1 + .01) / arcgCell): c2 = INT((x2 - .01) / arcgCell)
            IF sy > 0 THEN r = INT((y2 - .001) / arcgCell) ELSE r = INT(y1 / arcgCell)
            stopped = 0
            FOR c = c1 TO c2
                k = arcKindAt&(c, r)
                IF c >= 0 AND c < arcgCols THEN
                    IF k = 1 THEN stopped = -1
                    IF k = 2 AND ledges <> 0 AND sy > 0 AND foot <= r * arcgCell + .01 THEN stopped = -1
                END IF
            NEXT
            IF stopped THEN
                IF sy > 0 THEN s.y = s.y - (y2 - r * arcgCell): s.onGround = -1 ELSE s.y = s.y + ((r + 1) * arcgCell - y1): s.hitTop = -1
                sy = 0
            END IF
        END IF
    NEXT
END SUB

' Whether a sprite is on a tile with one of the letters, and which tile that is.
FUNCTION arcTileUnder% (s AS Sprite, letters AS STRING, r AS LONG, c AS LONG)
    DIM x1 AS SINGLE, y1 AS SINGLE, x2 AS SINGLE, y2 AS SINGLE
    IF s.hidden <> 0 OR arcgRows = 0 THEN EXIT FUNCTION
    arcBox s, x1, y1, x2, y2
    FOR r = INT(y1 / arcgCell) TO INT((y2 - .01) / arcgCell)
        IF r >= 0 AND r < arcgRows THEN
            FOR c = INT(x1 / arcgCell) TO INT((x2 - .01) / arcgCell)
                IF c >= 0 AND c < LEN(arcgMap(r)) THEN
                    IF INSTR(letters, MID$(arcgMap(r), c + 1, 1)) THEN arcTileUnder% = -1: EXIT FUNCTION
                END IF
            NEXT
        END IF
    NEXT
END FUNCTION

' For every tile, the number of steps to the tile c, r; -1 without a way. Gives where
' they start in arcgWay. The ways to the last four places are kept.
FUNCTION arcWayTo& (c AS LONG, r AS LONG)
    DIM i AS LONG, best AS LONG, n AS LONG, at AS LONG, head AS LONG, tail AS LONG, t AS LONG, d AS LONG, j AS LONG, tc AS LONG
    n = arcgRows * arcgCols
    IF n <> arcgWaySize THEN
        REDIM arcgWay(4 * n) AS LONG, arcgQueue(n) AS LONG
        arcgWaySize = n
        FOR i = 1 TO 4: arcgWayAge(i) = -1: NEXT
    END IF
    best = 1
    FOR i = 1 TO 4
        IF arcgWayAge(i) = arcgMapAge AND arcgWayTo(i) = r * arcgCols + c THEN
            arcgWayUsed(i) = arcgFrame
            arcWayTo& = (i - 1) * n
            EXIT FUNCTION
        END IF
        IF arcgWayUsed(i) < arcgWayUsed(best) THEN best = i
    NEXT
    arcgWayAge(best) = arcgMapAge: arcgWayTo(best) = r * arcgCols + c: arcgWayUsed(best) = arcgFrame
    at = (best - 1) * n
    FOR i = at TO at + n - 1: arcgWay(i) = -1: NEXT
    arcgQueue(0) = r * arcgCols + c: tail = 1
    arcgWay(at + arcgQueue(0)) = 0
    DO WHILE head < tail
        t = arcgQueue(head): head = head + 1
        d = arcgWay(at + t) + 1
        tc = t MOD arcgCols
        FOR i = 1 TO 4
            j = -1
            SELECT CASE i
                CASE 1: IF tc > 0 THEN j = t - 1
                CASE 2: IF tc < arcgCols - 1 THEN j = t + 1
                CASE 3: j = t - arcgCols
                CASE 4: j = t + arcgCols
            END SELECT
            IF j >= 0 AND j < n THEN
                IF arcgWay(at + j) < 0 THEN
                    IF arcKindAt&(j MOD arcgCols, j \ arcgCols) <> 1 THEN
                        arcgWay(at + j) = d
                        arcgQueue(tail) = j: tail = tail + 1
                    END IF
                END IF
            END IF
        NEXT
    LOOP
    arcWayTo& = at
END FUNCTION

'--- sounds ---

FUNCTION arcUnit! (v AS SINGLE)
    arcUnit! = v
    IF v < 0 THEN arcUnit! = 0
    IF v > 1 THEN arcUnit! = 1
END FUNCTION

' Sound files, opened at their first use and kept.
FUNCTION arcSoundOf& (file AS STRING)
    DIM i AS LONG
    FOR i = 1 TO arcgSoundN
        IF arcgSoundFile(i) = file THEN arcSoundOf& = arcgSoundAt(i): EXIT FUNCTION
    NEXT
    IF arcgSoundN = 64 THEN EXIT FUNCTION
    arcgSoundN = arcgSoundN + 1
    arcgSoundFile(arcgSoundN) = file
    IF _FILEEXISTS(file) THEN arcgSoundAt(arcgSoundN) = _SNDOPEN(file)
    arcSoundOf& = arcgSoundAt(arcgSoundN)
END FUNCTION

' A tone: wave 0 square, 1 noise, 2 sine; its pitch slides; it starts after a wait.
SUB arcVoice (wave AS LONG, from AS SINGLE, upTo AS SINGLE, loud AS SINGLE, seconds AS SINGLE, wait AS SINGLE)
    DIM i AS LONG, best AS LONG, rate AS LONG
    rate = _SNDRATE
    IF rate <= 0 THEN EXIT SUB
    best = 1
    FOR i = 1 TO arcgMaxVoices
        IF arcgvLeft(i) = 0 THEN best = i: EXIT FOR
        IF arcgvLeft(i) + arcgvWait(i) < arcgvLeft(best) + arcgvWait(best) THEN best = i
    NEXT
    arcgvWave(best) = wave: arcgvFrom(best) = from / rate: arcgvTo(best) = upTo / rate: arcgvLoud(best) = loud
    arcgvLong(best) = seconds * rate: arcgvLeft(best) = arcgvLong(best): arcgvWait(best) = wait * rate
    arcgvPhase(best) = 0: arcgvNoise(best) = 0
    arcgVoices = -1
END SUB

' Works out the tones sample by sample, a few frames ahead. Nothing is done while no
' tone sounds.
SUB arcFeedSound
    DIM n AS LONG, i AS LONG, v AS LONG, o AS SINGLE, part AS SINGLE, alive AS LONG
    IF arcgVoices = 0 THEN EXIT SUB
    n = CLNG((.06 - _SNDRAWLEN) * _SNDRATE)
    IF n > 6000 THEN n = 6000
    FOR i = 1 TO n
        o = 0: alive = 0
        FOR v = 1 TO arcgMaxVoices
            IF arcgvLeft(v) > 0 THEN
                alive = -1
                IF arcgvWait(v) > 0 THEN
                    arcgvWait(v) = arcgvWait(v) - 1
                ELSE
                    part = arcgvLeft(v) / arcgvLong(v)
                    arcgvPhase(v) = arcgvPhase(v) + arcgvTo(v) + (arcgvFrom(v) - arcgvTo(v)) * part
                    IF arcgvPhase(v) >= 1 THEN arcgvPhase(v) = arcgvPhase(v) - INT(arcgvPhase(v)): arcgvNoise(v) = RND * 2 - 1
                    SELECT CASE arcgvWave(v)
                        CASE 0: IF arcgvPhase(v) < .5 THEN o = o + arcgvLoud(v) * part ELSE o = o - arcgvLoud(v) * part
                        CASE 1: o = o + arcgvNoise(v) * arcgvLoud(v) * part
                        CASE 2: o = o + SIN(arcgvPhase(v) * 6.2831853) * arcgvLoud(v) * part
                    END SELECT
                    arcgvLeft(v) = arcgvLeft(v) - 1
                END IF
            END IF
        NEXT
        IF alive = 0 THEN arcgVoices = 0: EXIT FOR
        IF o > 1 THEN o = 1
        IF o < -1 THEN o = -1
        _SNDRAW o
    NEXT
END SUB

'--- songs ---

FUNCTION arcSongAt& (name$)
    DIM i AS LONG
    FOR i = 1 TO arcgSongN
        IF arcgnName(i) = name$ THEN arcSongAt& = i: EXIT FUNCTION
    NEXT
END FUNCTION

' Forgets the sound of a song that has changed.
SUB arcDropSong (song AS LONG)
    IF song = arcgSong THEN GameMusicOff
    IF arcgnSound(song) > 0 THEN _SNDCLOSE arcgnSound(song)
    arcgnSound(song) = 0
END SUB

' Reads what is at byte p of a line of notes and moves p behind it; 0 at the end.
' what is 0 a silence, 1 a note, 2 the note before goes on, 3 a bass drum, 4 a snare
' drum, 5 a hi-hat. key counts half tones, A4 is 69. octave is that of the note before.
FUNCTION arcNextNote% (s AS STRING, p AS LONG, octave AS LONG, what AS LONG, key AS LONG, steps AS SINGLE)
    DIM c AS LONG, v AS STRING
    DO WHILE arcIsGap%(s, p)
        p = p + 1
    LOOP
    IF p > LEN(s) THEN EXIT FUNCTION
    arcNextNote% = -1
    what = 0: steps = 1
    c = arcSmall&(s, p)
    p = p + 1
    SELECT CASE c
        CASE 97 TO 103 ' a to g
            what = 1
            key = INSTR("c d ef g a b", CHR$(c)) - 1
            IF arcSmall&(s, p) = 35 THEN key = key + 1: p = p + 1
            IF arcSmall&(s, p) = 98 THEN key = key - 1: p = p + 1
            c = arcSmall&(s, p) - 48
            IF c >= 0 AND c <= 9 THEN octave = c: p = p + 1
            IF octave > 8 THEN octave = 8
            key = key + 12 * (octave + 1)
        CASE 45: what = 2 ' -
        CASE 46 ' .
        CASE 107: what = 3 ' k
        CASE 115: what = 4 ' s
        CASE 104: what = 5 ' h
        CASE ELSE
            DO UNTIL p > LEN(s) OR arcIsGap%(s, p)
                p = p + 1
            LOOP
    END SELECT
    IF arcSmall&(s, p) <> 58 THEN EXIT FUNCTION ' :
    DO
        p = p + 1
        c = arcSmall&(s, p)
        ' a point belongs to the number only before a digit: C4:2. ends in a silence
        IF c = 46 THEN IF INSTR(v, ".") > 0 OR arcSmall&(s, p + 1) < 48 OR arcSmall&(s, p + 1) > 57 THEN EXIT DO
        IF c <> 46 AND (c < 48 OR c > 57) THEN EXIT DO
        IF LEN(v) < 9 THEN v = v + CHR$(c)
    LOOP
    IF VAL(v) > 0 THEN steps = VAL(v)
    IF steps < .125 THEN steps = .125
    IF steps > 64 THEN steps = 64
END FUNCTION

' The byte at p as a small letter; 0 behind the end.
FUNCTION arcSmall& (s AS STRING, p AS LONG)
    DIM c AS LONG
    IF p > LEN(s) THEN EXIT FUNCTION
    c = ASC(s, p)
    IF c >= 65 AND c <= 90 THEN c = c + 32
    arcSmall& = c
END FUNCTION

' Whether what is at p only parts the notes: spaces, | and commas.
FUNCTION arcIsGap% (s AS STRING, p AS LONG)
    DIM c AS LONG
    IF p > LEN(s) THEN EXIT FUNCTION
    c = ASC(s, p)
    arcIsGap% = (c <= 32 OR c = 124 OR c = 44)
END FUNCTION

' How long a line of notes is, in half beats.
FUNCTION arcTrackLong# (notes AS STRING)
    DIM p AS LONG, octave AS LONG, what AS LONG, key AS LONG, steps AS SINGLE, total AS DOUBLE
    p = 1
    DO WHILE arcNextNote%(notes, p, octave, what, key, steps)
        total = total + steps
    LOOP
    arcTrackLong# = total
END FUNCTION

' Works a song out in arcgMix, 44100 samples a second, and gives how many there are.
' Five minutes are the most.
FUNCTION arcMixSong& (song AS LONG, tempo AS SINGLE)
    DIM t AS LONG, p AS LONG, n AS LONG, octave AS LONG, what AS LONG, key AS LONG, steps AS SINGLE
    DIM total AS DOUBLE, at AS DOUBLE, half AS DOUBLE, now AS LONG, nowKey AS LONG, from AS LONG
    FOR t = 1 TO arcgTrackN
        IF arcgkSong(t) = song THEN
            at = arcTrackLong#(arcgkNotes(t))
            IF at > total THEN total = at
        END IF
    NEXT
    half = 44100# * 30 / tempo
    IF total * half > 13230000 THEN total = INT(13230000 / half)
    n = CLNG(total * half)
    arcMixSong& = n
    IF n = 0 THEN EXIT FUNCTION
    REDIM arcgMix(n) AS SINGLE
    FOR t = 1 TO arcgTrackN
        IF arcgkSong(t) = song THEN
            IF arcTrackLong#(arcgkNotes(t)) > 0 THEN
                p = 1: octave = 4: now = 0: from = 0: at = 0
                DO WHILE at < total
                    IF arcNextNote%(arcgkNotes(t), p, octave, what, key, steps) THEN
                        IF what <> 2 THEN
                            arcMixNote arcgkWave(t), now, nowKey, arcgkLoud(t), from, CLNG(at * half)
                            now = what: nowKey = key: from = CLNG(at * half)
                        END IF
                        at = at + steps
                    ELSE
                        p = 1: octave = 4
                    END IF
                LOOP
                arcMixNote arcgkWave(t), now, nowKey, arcgkLoud(t), from, n
            END IF
        END IF
    NEXT
END FUNCTION

' Adds a note or a drum to arcgMix, from one sample up to another.
SUB arcMixNote (wave AS STRING, what AS LONG, key AS LONG, loud AS SINGLE, from AS LONG, upTo AS LONG)
    DIM i AS LONG, n AS LONG, shape AS LONG, bits AS LONG
    DIM turn AS SINGLE, bend AS SINGLE, phase AS SINGLE, o AS SINGLE, v AS SINGLE, rest AS SINGLE, high AS SINGLE, fade AS SINGLE, hiss AS SINGLE
    n = upTo - from
    IF what = 0 OR n < 1 OR loud <= 0 THEN EXIT SUB
    bend = 1
    SELECT CASE what
        CASE 1
            turn = 440 * 2 ^ ((key - 69) / 12) / 44100
            rest = .5: fade = .9999 ' it starts strong and stays at half
            SELECT CASE wave
                CASE "pulse": shape = 4: v = .24
                CASE "triangle": shape = 3: v = .42
                CASE "sine": shape = 2: v = .42
                CASE "noise", "drums": shape = 1: v = .4: turn = turn * 8: rest = 0: fade = .9998
                CASE ELSE: v = .2 ' square
            END SELECT
        CASE 3: shape = 2: v = .8: turn = 160 / 44100: bend = .9997: fade = .9997
        CASE 4: shape = 1: v = .4: turn = 8000 / 44100: fade = .9996
        CASE 5: shape = 1: v = .2: turn = 1: fade = .9985
    END SELECT
    IF what > 1 AND n > 13230 THEN n = 13230 ' a drum has died away by then
    v = v * loud
    rest = rest * v: high = v - rest
    bits = 1: hiss = 1
    FOR i = 0 TO n - 1
        phase = phase + turn
        IF phase >= 1 THEN
            phase = phase - INT(phase)
            IF shape = 1 THEN
                bits = (bits \ 2) OR (((bits XOR (bits \ 2)) AND 1) * 16384)
                hiss = (bits AND 1) * 2 - 1
            END IF
        END IF
        SELECT CASE shape
            CASE 0: IF phase < .5 THEN o = 1 ELSE o = -1
            CASE 1: o = hiss
            CASE 2: o = SIN(phase * 6.2831853)
            CASE 3: o = 4 * ABS(phase - .5) - 1
            CASE 4: IF phase < .25 THEN o = 1.2 ELSE o = -.4
        END SELECT
        o = o * (rest + high)
        high = high * fade
        turn = turn * bend
        ' soft ends, so that nothing clicks
        IF i < 60 THEN o = o * i / 60
        IF n - i < 250 THEN o = o * (n - i) / 250
        arcgMix(from + i) = arcgMix(from + i) + o
    NEXT
END SUB

' A song as a sound of the system, by way of a WAV file that is there only while it is
' opened; -1 when it could not be.
FUNCTION arcSongSound& (song AS LONG, tempo AS SINGLE)
    DIM n AS LONG, i AS LONG, f AS LONG, e AS LONG, file AS STRING, b AS STRING, most AS SINGLE
    arcSongSound& = -1
    IF _SNDRATE <= 0 THEN EXIT FUNCTION
    n = arcMixSong&(song, tempo)
    IF n = 0 THEN EXIT FUNCTION
    most = 1
    FOR i = 0 TO n - 1
        IF ABS(arcgMix(i)) > most THEN most = ABS(arcgMix(i))
    NEXT
    REDIM wav(1 TO n) AS INTEGER
    FOR i = 1 TO n
        wav(i) = arcgMix(i - 1) * 32767 / most
    NEXT
    REDIM arcgMix(0) AS SINGLE
    b = "RIFF" + MKL$(36 + 2 * n) + "WAVEfmt " + MKL$(16) + MKI$(1) + MKI$(1) + MKL$(44100) + MKL$(88200) + MKI$(2) + MKI$(16) + "data" + MKL$(2 * n)
    file = arcTempFile$(".wav")
    f = FREEFILE
    TRY
        OPEN file FOR BINARY AS #f
        PUT #f, 1, b
        PUT #f, , wav()
        CLOSE #f
        i = _SNDOPEN(file)
        IF i > 0 THEN arcSongSound& = i
    CATCH e
        ' a disk that cannot be written to only means no music
        CLOSE #f
    END TRY
    IF _FILEEXISTS(file) THEN KILL file
END FUNCTION

' A name for a file of a moment that is not there yet.
FUNCTION arcTempFile$ (ending AS STRING)
    DIM i AS LONG, file AS STRING
    DO
        i = i + 1
        file = _DIR$("temp") + "arcadebox" + HEX$(CLNG(TIMER * 100)) + "-" + HEX$(i) + ending
    LOOP WHILE _FILEEXISTS(file)
    arcTempFile$ = file
END FUNCTION

'--- saved values ---

' The file of GameSave, in the user's folder for such files; make = -1 makes the
' folder. "" when there is none.
FUNCTION arcSaveFile$ (make AS LONG)
    DIM folder AS STRING, s AS STRING, i AS LONG, c AS LONG, e AS LONG, parts AS STRING, p AS LONG
    IF INSTR(_OS$, "WINDOWS") THEN
        folder = ENVIRON$("APPDATA")
        parts = "arcadebox|"
    ELSEIF INSTR(_OS$, "MACOSX") THEN
        folder = ENVIRON$("HOME")
        parts = "Library|Application Support|arcadebox|"
    ELSE
        folder = ENVIRON$("XDG_DATA_HOME")
        IF folder <> "" THEN
            parts = "arcadebox|"
        ELSE
            folder = ENVIRON$("HOME")
            parts = ".local|share|arcadebox|"
        END IF
    END IF
    IF folder = "" THEN EXIT FUNCTION
    DO WHILE parts <> ""
        p = INSTR(parts, "|")
        folder = folder + "/" + LEFT$(parts, p - 1)
        parts = MID$(parts, p + 1)
        IF make <> 0 AND _DIREXISTS(folder) = 0 THEN
            TRY
                MKDIR folder
            CATCH e
                folder = ""
            END TRY
            IF folder = "" THEN EXIT FUNCTION
        END IF
    LOOP
    FOR i = 1 TO LEN(arcgTitle) ' the title without what a file name may not hold
        c = ASC(arcgTitle, i)
        IF c < 32 OR INSTR("\/:*?" + CHR$(34) + "<>|.", CHR$(c)) > 0 THEN s = s + "_" ELSE s = s + CHR$(c)
    NEXT
    s = RTRIM$(LEFT$(s, 80))
    IF s = "" THEN s = "game"
    arcSaveFile$ = folder + "/" + s + ".save"
END FUNCTION

'--- text ---

' Whether a text is drawn with the 8x8 letters.
FUNCTION arcIsPlain% (s AS STRING)
    DIM i AS LONG
    IF arcgFontAsked <> "" THEN EXIT FUNCTION
    FOR i = 1 TO LEN(s)
        IF ASC(s, i) > 126 THEN EXIT FUNCTION
    NEXT
    arcIsPlain% = -1
END FUNCTION

SUB arcLetterText (x AS LONG, y AS LONG, s AS STRING, ink AS _UNSIGNED LONG, size AS SINGLE)
    DIM n AS LONG, i AS LONG, c AS LONG, d AS LONG, at AS LONG, sx AS LONG, sy AS LONG
    d = CLNG(8 * size)
    IF d < 1 OR y >= arcgH OR y + d <= 0 THEN EXIT SUB
    n = arcSheet&(ink)
    at = x
    FOR i = 1 TO LEN(s)
        c = ASC(s, i)
        IF c > 32 AND at + d > 0 AND at < arcgW THEN
            sx = (c AND 15) * 8: sy = (c \ 16) * 8
            _PUTIMAGE (at, y)-(at + d - 1, y + d - 1), arcgSheet(n), _DEST, (sx, sy)-(sx + 7, sy + 7)
        END IF
        at = at + d
    NEXT
END SUB

' The 8x8 letters in a colour. The last 16 colours are kept.
FUNCTION arcSheet& (ink AS _UNSIGNED LONG)
    DIM i AS LONG, best AS LONG, img AS LONG, was AS LONG
    best = 1
    FOR i = 1 TO 16
        IF arcgSheet(i) < -1 THEN IF arcgSheetInk(i) = ink THEN arcgSheetUsed(i) = arcgFrame: arcSheet& = i: EXIT FUNCTION
        IF arcgSheetUsed(i) < arcgSheetUsed(best) THEN best = i
    NEXT
    IF arcgSheet(best) < -1 THEN _FREEIMAGE arcgSheet(best)
    img = _NEWIMAGE(128, 128, 32)
    was = _DEST
    _DEST img
    _FONT 8
    _PRINTMODE _KEEPBACKGROUND
    COLOR ink
    FOR i = 33 TO 126
        _PRINTSTRING ((i AND 15) * 8, (i \ 16) * 8), CHR$(i)
    NEXT
    _DEST was
    arcgSheet(best) = _COPYIMAGE(img, 33)
    _FREEIMAGE img
    arcgSheetInk(best) = ink: arcgSheetUsed(best) = arcgFrame
    arcSheet& = best
END FUNCTION

' The size of the TrueType letters in pixels of the window for a size of GameText.
FUNCTION arcTextPx& (size AS SINGLE)
    DIM px AS LONG
    px = CLNG(11 * size * arcScale!)
    IF px < 8 THEN px = 8
    IF px > 300 THEN px = 300
    arcTextPx& = px
END FUNCTION

SUB arcDropFonts
    DIM i AS LONG
    FOR i = 1 TO arcgStripN
        _FREEIMAGE arcgiImg(i)
    NEXT
    arcgStripN = 0
    FOR i = 1 TO arcgFontN
        IF arcgfMain(i) >= 32 THEN _FREEFONT arcgfMain(i)
        IF arcgfThai(i) >= 32 THEN _FREEFONT arcgfThai(i)
    NEXT
    arcgFontN = 0: arcgFontLooked = 0
END SUB

' A text as an image of its own, at px pixels. The last 64 are kept.
FUNCTION arcStrip& (s AS STRING, px AS LONG, ink AS _UNSIGNED LONG)
    DIM i AS LONG, best AS LONG
    FOR i = 1 TO arcgStripN
        IF arcgiPx(i) = px AND arcgiInk(i) = ink THEN
            IF arcgiText(i) = s THEN arcgiUsed(i) = arcgFrame: arcStrip& = i: EXIT FUNCTION
        END IF
    NEXT
    i = arcFontAt&(px)
    IF arcgStripN < 64 THEN
        arcgStripN = arcgStripN + 1: best = arcgStripN
    ELSE
        best = 1
        FOR i = 2 TO 64
            IF arcgiUsed(i) < arcgiUsed(best) THEN best = i
        NEXT
        _FREEIMAGE arcgiImg(best)
    END IF
    arcgiText(best) = s: arcgiPx(best) = px: arcgiInk(best) = ink: arcgiUsed(best) = arcgFrame
    arcgiFont(best) = arcFontAt&(px)
    arcDrawStrip best
    arcStrip& = best
END FUNCTION

' The font at px pixels: one for Latin letters and one for Thai. 8 sizes are kept.
FUNCTION arcFontAt& (px AS LONG)
    DIM i AS LONG
    FOR i = 1 TO arcgFontN
        IF arcgfPx(i) = px THEN arcFontAt& = i: EXIT FUNCTION
    NEXT
    IF arcgFontLooked = 0 THEN arcFindFonts
    IF arcgFontN = 8 THEN
        arcDropFonts
        arcFindFonts
    END IF
    arcgFontN = arcgFontN + 1
    i = arcgFontN
    arcgfPx(i) = px: arcgfThai(i) = 0
    arcOpenFont arcgFontFile, px, arcgfMain(i), arcgfCell(i)
    IF arcgfMain(i) < 32 THEN
        arcgfMain(i) = 16: arcgfCell(i) = 16
    ELSEIF arcgThaiFile <> "" THEN
        DIM spare AS LONG
        arcOpenFont arcgThaiFile, px, arcgfThai(i), spare
    END IF
    arcMeasure i
    arcFontAt& = i
END FUNCTION

' Fonts that Windows, macOS and Linux have, Thai letters included.
SUB arcFindFonts
    DIM d AS STRING, t AS STRING
    arcgFontLooked = -1
    IF INSTR(_OS$, "WINDOWS") THEN
        d = ENVIRON$("WINDIR")
        IF d = "" THEN d = "C:\Windows"
        d = d + "\Fonts"
        arcgFontFile = arcFirst$(d, "LeelaUIb.ttf|tahomabd.ttf|segoeuib.ttf|arialbd.ttf")
        arcgThaiFile = arcFirst$(d, "LeelaUIb.ttf|tahomabd.ttf")
    ELSEIF INSTR(_OS$, "MACOSX") THEN
        d = "/System/Library/Fonts/Supplemental|/Library/Fonts|/System/Library/Fonts"
        arcgFontFile = arcFirst$(d, "Tahoma Bold.ttf|Arial Bold.ttf|Arial Unicode.ttf|Arial.ttf")
        arcgThaiFile = arcFirst$(d, "Tahoma Bold.ttf|Arial Unicode.ttf|Ayuthaya.ttf")
    ELSE
        t = "/usr/share/fonts/"
        d = t + "truetype/noto|" + t + "noto|" + t + "google-noto|" + t + "truetype/dejavu|" + t + "dejavu|" + t + "dejavu-sans-fonts|" + t + "TTF"
        d = d + "|" + t + "truetype/liberation|" + t + "liberation|" + t + "liberation-sans|" + t + "truetype/freefont|" + t + "truetype/tlwg|" + t + "tlwg"
        arcgFontFile = arcFirst$(d, "NotoSans-Bold.ttf|DejaVuSans-Bold.ttf|LiberationSans-Bold.ttf|FreeSansBold.ttf")
        arcgThaiFile = arcFirst$(d, "NotoSansThai-Bold.ttf|Garuda-Bold.ttf|Loma-Bold.ttf|Waree-Bold.ttf|FreeSerifBold.ttf")
    END IF
    IF arcgFontAsked <> "" THEN arcgFontFile = arcgFontAsked
    IF arcgThaiFile = arcgFontFile THEN arcgThaiFile = ""
END SUB

' The first of the names that is in one of the folders.
FUNCTION arcFirst$ (folders AS STRING, names AS STRING)
    DIM p AS LONG, q AS LONG, i AS LONG, j AS LONG, file AS STRING
    p = 1
    DO WHILE p <= LEN(names)
        q = INSTR(p, names + "|", "|")
        i = 1
        DO WHILE i <= LEN(folders)
            j = INSTR(i, folders + "|", "|")
            file = MID$(folders, i, j - i) + "/" + MID$(names, p, q - p)
            IF _FILEEXISTS(file) THEN arcFirst$ = file: EXIT FUNCTION
            i = j + 1
        LOOP
        p = q + 1
    LOOP
END FUNCTION

' _LOADFONT gives a letter a cell only as high as the size of the font, which cuts off
' the marks of Thai. This opens a copy of the font that says its letters are half as
' big in their cell, at twice the size.
SUB arcOpenFont (file AS STRING, px AS LONG, font AS LONG, cell AS LONG)
    DIM f AS LONG, b AS STRING, i AS LONG, n AS LONG, p AS LONG, em AS LONG, at AS LONG, tag AS STRING, twin AS STRING, head AS LONG, hhea AS LONG, e AS LONG
    font = 0: cell = px
    IF file = "" THEN EXIT SUB
    f = FREEFILE
    OPEN file FOR BINARY ACCESS READ AS #f
    b = SPACE$(LOF(f))
    GET #f, 1, b
    CLOSE #f
    IF LEN(b) > 100 THEN
        IF LEFT$(b, 4) = CHR$(0) + CHR$(1) + CHR$(0) + CHR$(0) OR LEFT$(b, 4) = "true" THEN
            n = arcWord&(b, 5)
            FOR i = 0 TO n - 1
                p = 13 + i * 16
                IF p + 15 > LEN(b) THEN EXIT FOR
                tag = MID$(b, p, 4)
                at = arcWord&(b, p + 8) * 65536 + arcWord&(b, p + 10) + 1
                IF tag = "head" THEN head = at
                IF tag = "hhea" THEN hhea = at
                ' widths for fixed sizes, which are not the sizes the letters have now
                IF tag = "hdmx" THEN MID$(b, p, 4) = "hdmw"
            NEXT
            IF head > 0 AND hhea > 0 AND head + 54 <= LEN(b) AND hhea + 36 <= LEN(b) THEN em = arcWord&(b, head + 18)
        END IF
    END IF
    IF em >= 16 AND em <= 8192 THEN
        arcPutWord b, head + 18, em * 2
        arcPutWord b, hhea + 4, (em * 5) \ 4
        arcPutWord b, hhea + 6, 65536 - (em * 3) \ 4
        arcPutWord b, hhea + 8, 0
        twin = arcTempFile$(".ttf")
        TRY
            OPEN twin FOR BINARY AS #f
            PUT #f, 1, b
            CLOSE #f
            font = _LOADFONT(twin, px * 2)
            cell = px * 2
            KILL twin
        CATCH e
            CLOSE #f
        END TRY
    END IF
    IF font < 32 THEN font = _LOADFONT(file, px): cell = px
END SUB

FUNCTION arcWord& (b AS STRING, p AS LONG)
    arcWord& = ASC(b, p) * 256& + ASC(b, p + 1)
END FUNCTION

SUB arcPutWord (b AS STRING, p AS LONG, v AS LONG)
    MID$(b, p, 2) = CHR$(v \ 256) + CHR$(v AND 255)
END SUB

' Where capitals stand in their cell, and how far a tone mark goes up over a vowel.
SUB arcMeasure (n AS LONG)
    DIM top AS LONG, bottom AS LONG, high AS LONG, low AS LONG
    arcInkRows n, 72, top, bottom
    arcgfTop(n) = top: arcgfBase(n) = bottom + 1: arcgfLift(n) = 0
    IF arcgfMain(n) < 32 THEN EXIT SUB
    arcInkRows n, &HE48, top, bottom
    arcInkRows n, &HE35, high, low
    IF bottom >= high AND low > high THEN arcgfLift(n) = bottom + 1 - high
    IF arcgfLift(n) > arcgfPx(n) \ 3 THEN arcgfLift(n) = arcgfPx(n) \ 3
END SUB

SUB arcInkRows (n AS LONG, c AS LONG, top AS LONG, bottom AS LONG)
    DIM img AS LONG, was AS LONG, x AS LONG, y AS LONG
    img = _NEWIMAGE(arcgfPx(n) * 4 + 64, arcgfCell(n), 32)
    was = _DEST
    _DEST img
    CLS , _RGB32(0, 0, 0)
    COLOR _RGB32(255, 255, 255)
    _PRINTMODE _KEEPBACKGROUND
    IF c >= &HE00 AND arcgfThai(n) >= 32 THEN _FONT arcgfThai(n) ELSE _FONT arcgfMain(n)
    _DEST was
    arcGlyph img, c, arcgfPx(n) * 2, 0
    was = _SOURCE
    _SOURCE img
    top = -1: bottom = -1
    FOR y = 0 TO _HEIGHT(img) - 1
        FOR x = 0 TO _WIDTH(img) - 1
            IF _GREEN32(POINT(x, y)) > 70 THEN
                IF top < 0 THEN top = y
                bottom = y
                EXIT FOR
            END IF
        NEXT
    NEXT
    _SOURCE was
    IF top < 0 THEN top = 0: bottom = _HEIGHT(img) - 1
    _FREEIMAGE img
END SUB

' Draws one character. A mark over or under a letter reaches back from x, and after
' spaces it has the room to.
SUB arcGlyph (img AS LONG, c AS LONG, x AS LONG, y AS LONG)
    DIM was AS LONG, g AS STRING
    IF c < 32 OR c = 127 THEN EXIT SUB
    IF c < 127 THEN
        _PRINTSTRING (x, y), CHR$(c), img
    ELSEIF _FONT(img) < 32 THEN
        _PRINTSTRING (x, y), "?", img
    ELSE
        was = _MAPUNICODE(254)
        _MAPUNICODE c TO 254
        IF arcIsMark%(c) THEN
            g = SPACE$(6)
            _PRINTSTRING (x - _PRINTWIDTH(g, img), y), g + CHR$(254), img
        ELSE
            _PRINTSTRING (x, y), CHR$(254), img
        END IF
        _MAPUNICODE was TO 254
    END IF
END SUB

' How far a character moves the next one.
FUNCTION arcAdvance& (img AS LONG, c AS LONG)
    DIM was AS LONG
    IF c < 32 OR c = 127 OR arcIsMark%(c) <> 0 THEN EXIT FUNCTION
    IF c < 127 THEN
        arcAdvance& = _PRINTWIDTH(CHR$(c), img)
    ELSEIF _FONT(img) < 32 THEN
        arcAdvance& = 8
    ELSE
        was = _MAPUNICODE(254)
        _MAPUNICODE c TO 254
        arcAdvance& = _PRINTWIDTH(CHR$(254), img)
        _MAPUNICODE was TO 254
    END IF
END FUNCTION

FUNCTION arcIsMark% (c AS LONG)
    IF c < 768 THEN EXIT FUNCTION
    IF c = &HE31 OR (c >= &HE34 AND c <= &HE3A) OR (c >= &HE47 AND c <= &HE4E) THEN arcIsMark% = -1: EXIT FUNCTION
    IF c = &HEB1 OR (c >= &HEB4 AND c <= &HEBC) OR (c >= &HEC8 AND c <= &HECE) THEN arcIsMark% = -1: EXIT FUNCTION
    IF c <= 879 OR (c >= &H200B AND c <= &H200F) OR c = &HFE0F THEN arcIsMark% = -1
END FUNCTION

' The character of a UTF-8 text at byte p; arcgCpLen is its number of bytes.
FUNCTION arcChar& (s AS STRING, p AS LONG)
    DIM a AS LONG, n AS LONG, i AS LONG, c AS LONG, b AS LONG
    a = ASC(s, p)
    arcgCpLen = 1
    arcChar& = a
    IF a < &HC2 THEN EXIT FUNCTION
    IF a < &HE0 THEN
        n = 1: c = a AND 31
    ELSEIF a < &HF0 THEN
        n = 2: c = a AND 15
    ELSEIF a < &HF5 THEN
        n = 3: c = a AND 7
    ELSE
        EXIT FUNCTION
    END IF
    IF p + n > LEN(s) THEN EXIT FUNCTION
    FOR i = 1 TO n
        b = ASC(s, p + i)
        IF (b AND &HC0) <> &H80 THEN EXIT FUNCTION
        c = c * 64 + (b AND 63)
    NEXT
    arcgCpLen = n + 1
    arcChar& = c
END FUNCTION

' Draws a text on an image of its own: pass 1 finds its width, pass 2 draws.
SUB arcDrawStrip (n AS LONG)
    DIM s AS STRING, font AS LONG, p AS LONG, c AS LONG, x AS LONG, w AS LONG, img AS LONG, m AS LONG, was AS LONG, pass AS LONG
    DIM high AS LONG, shift AS LONG, after AS LONG, dy AS LONG, inThai AS LONG, thai AS LONG, bytes AS LONG
    s = arcgiText(n): font = arcgiFont(n)
    m = arcgfPx(font) \ 2
    w = 1
    FOR pass = 1 TO 2
        IF pass = 2 THEN
            w = x + m
            IF w > 8000 THEN w = 8000
            arcgiW(n) = w - 2 * m
        END IF
        img = _NEWIMAGE(w, arcgfCell(font), 32)
        was = _DEST
        _DEST img
        ' clear, but already in the colour of the text: smooth edges blend to nothing
        CLS , arcgiInk(n) AND &HFFFFFF~&
        COLOR arcgiInk(n)
        _PRINTMODE _KEEPBACKGROUND
        _FONT arcgfMain(font)
        _DEST was
        x = m: p = 1: inThai = 0: high = 0: shift = 0
        DO WHILE p <= LEN(s)
            c = arcChar&(s, p): bytes = arcgCpLen
            p = p + bytes
            IF c > 65535 THEN c = &H25A1
            thai = (c >= &HE00 AND c <= &HE7F AND arcgfThai(font) >= 32)
            IF thai <> inThai THEN
                IF thai THEN _FONT arcgfThai(font), img ELSE _FONT arcgfMain(font), img
                inThai = thai
            END IF
            IF pass = 2 THEN
                IF arcgfMain(font) < 32 THEN
                    IF arcIsMark%(c) = 0 THEN arcGlyph img, c, x, 0
                ELSE
                    SELECT CASE c
                        CASE &HE31, &HE34 TO &HE37, &HE47, &HE4D ' over the letter
                            arcGlyph img, c, x - shift, 0
                            high = -1
                        CASE &HE48 TO &HE4C ' a tone mark, over the vowel if there is one
                            after = 0
                            IF p <= LEN(s) THEN after = arcChar&(s, p)
                            dy = 0
                            IF high <> 0 OR after = &HE33 THEN dy = arcgfLift(font)
                            arcGlyph img, c, x - shift, -dy
                        CASE &HE38 TO &HE3A, &HE4E ' under it
                            arcGlyph img, c, x, 0
                        CASE &HE33 ' sara am: its ring belongs over the letter before it
                            arcGlyph img, &HE4D, x - shift, 0
                            arcGlyph img, &HE32, x, 0
                            high = 0: shift = 0
                        CASE ELSE
                            arcGlyph img, c, x, 0
                            high = 0: shift = 0
                            ' the tail of these letters is where the marks would be
                            IF c = &HE1B OR c = &HE1D OR c = &HE1F THEN shift = arcgfPx(font) \ 8
                    END SELECT
                END IF
            END IF
            IF c = &HE33 THEN x = x + arcAdvance&(img, &HE32) ELSE x = x + arcAdvance&(img, c)
        LOOP
        IF pass = 1 THEN _FREEIMAGE img
    NEXT
    arcgiImg(n) = _COPYIMAGE(img, 33)
    _FREEIMAGE img
END SUB
