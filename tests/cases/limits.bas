' As many instruments, songs, tunes, texts and font sizes as there may be and more,
' and pictures, texts and bars that are smaller than a pixel.
'$IMPORT:'arcadebox'
$CONSOLE
Game "limits", 80, 60
DIM bar(1 TO 5) AS LONG

' 64 instruments of the program leave room for those that are there without it
SynthNote 1, "C4", "saw"
FOR i = 1 TO 70: Instrument "mine" + _TOSTR$(i), "sine": NEXT
_ECHO "instruments" + STR$(InstrumentText$("mine64") <> "") + STR$(InstrumentText$("mine65") <> "") + " " + InstrumentText$("pulse")
SynthNote 2, "C4": _ECHO "a note " + arcgeName(arcgmIns(2))
Instrument "mine3", "saw": _ECHO "changed " + InstrumentText$("mine3")
TunePattern "drums", 1, "k | s | h | C4"
TuneSave "drums", "arcadebox_limits.wav": Size

' a song or tune that was cleared makes room for another
FOR i = 1 TO 40
    n$ = "level" + _TOSTR$(i)
    SongTrack n$, "square", "C4": SongSave n$, "arcadebox_limits.wav"
    IF _FILEEXISTS("arcadebox_limits.wav") THEN songs = songs + 1: KILL "arcadebox_limits.wav"
    SongClear n$
    TunePattern n$, 1, "C4": TuneSave n$, "arcadebox_limits.wav"
    IF _FILEEXISTS("arcadebox_limits.wav") THEN tunes = tunes + 1: KILL "arcadebox_limits.wav"
    TuneClear n$
NEXT
_ECHO "cleared" + STR$(songs) + STR$(tunes) + STR$(arcSongAt&("level40"))
FOR i = 1 TO 20: TunePattern "keep" + _TOSTR$(i), 1, "C4": NEXT
_ECHO "full" + STR$(arcTuneAt&("keep15", 0) > 0) + STR$(arcTuneAt&("keep20", 0) > 0) + STR$(arcTuneAt&("drums", 0) > 0)

' a frame of an animation is at least a pixel
img = _NEWIMAGE(4, 4, 32)
_DEST img: LINE (0, 0)-(3, 3), _RGB32(255, 0, 0), BF: _DEST 0
PictureImage "thin", img, 20: _FREEIMAGE img
_ECHO "thin" + STR$(PictureWidth("thin")) + STR$(arcgpFrames(arcPicture&("thin")))

' two pictures out of one sheet read it once, and a file that was written anew again
WriteSheet 255
PictureSheet "one", "arcadebox_limits.bmp", 2, 2, 1: h = arcgCutImg
PictureSheet "two", "arcadebox_limits.bmp", 2, 2, 2: _ECHO "one sheet" + STR$(h < -1 AND arcgCutImg = h)
WriteSheet 100
PictureSheet "three", "arcadebox_limits.bmp", 2, 2, 1
KILL "arcadebox_limits.bmp"
PictureSheet "lost", "arcadebox_limits.bmp", 2, 2, 1

DO WHILE GameOpen
    _SOURCE _DEST
    IF GameFrame = 1 THEN
        Backdrop "thin"
        GamePicture "one", 0, 0: GamePicture "three", 4, 0: GamePicture "lost", 8, 0
        _ECHO "sheets " + HEX$(POINT(0, 0)) + " " + HEX$(POINT(4, 0)) + " " + HEX$(POINT(9, 1))
        ' part of a bar that is less than a pixel, a flat bar and none
        ink~& = _RGB32(0, 255, 0)
        GameBar 10, 20, 20, 5, .001, ink~&: GameBar 10, 30, 20, 1, 1, ink~&
        GameBar 10, 40, 0, 5, 1, ink~&: GameBar 10, 50, 20, 5, .5, ink~&
        FOR y = 18 TO 56: FOR x = 8 TO 32
            IF POINT(x, y) = ink~& THEN bar(y \ 10) = bar(y \ 10) + 1
        NEXT: NEXT
        _ECHO "bars" + STR$(bar(2)) + STR$(bar(3)) + STR$(bar(4)) + STR$(bar(5)) + " " + HEX$(POINT(9, 42))
        _ECHO "width" + STR$(GameTextWidth(STRING$(20, "W"), 1.3)) + STR$(GameTextWidth(STRING$(20, "W"), 2))
    ELSE
        ' more texts in a frame than 64, all drawn and kept
        FOR i = 1 TO 70: GameText i, i MOD 50, "ก" + STR$(i): NEXT
        IF GameFrame = 2 THEN _ECHO "sheet let go" + STR$(arcgCutImg)
        _ECHO "texts" + STR$(arcgWordN) + STR$(arcgStripN)
        IF GameFrame = 4 THEN GameClose
    END IF
LOOP

' a ninth size of the letters takes the place of one other
GameFont ""
n = arcgStripN
FOR i = 1 TO 9: f = arcFontAt&(20 + i): NEXT
f = arcFontAt&(24)
_ECHO "sizes" + STR$(arcgFontN) + STR$(arcgfPx(f)) + STR$(arcgfPx(arcFontAt&(29))) + " texts kept" + STR$(arcgStripN = n)
SYSTEM

SUB Size
    OPEN "arcadebox_limits.wav" FOR BINARY AS #1: _ECHO "drums" + STR$(LOF(1) > 1000): CLOSE #1
    KILL "arcadebox_limits.wav"
END SUB

' A bitmap of 4x2 pixels in a grey.
SUB WriteSheet (grey AS LONG)
    DIM s AS STRING
    s = "BM" + MKL$(78) + MKL$(0) + MKL$(54) + MKL$(40) + MKL$(4) + MKL$(2) + MKI$(1) + MKI$(24) + STRING$(24, 0) + STRING$(24, grey)
    OPEN "arcadebox_limits.bmp" FOR OUTPUT AS #1: CLOSE #1
    OPEN "arcadebox_limits.bmp" FOR BINARY AS #1: PUT #1, 1, s: CLOSE #1
END SUB
