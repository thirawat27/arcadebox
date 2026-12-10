' The pixels of pictures: frames, mirrored, larger, turned, from files and images.
'$IMPORT:'arcadebox'
$CONSOLE
GameScale 2
Game "pictures", 40, 30
PictureInk "1", _RGB32(255, 0, 0)
PictureInk "2", _RGB32(0, 255, 0)
PictureArt "two", "1.|12/.2|11", 60
DIM s AS Sprite, sheet AS STRING, img AS LONG
s.Place 5, 5, "two"
' a bitmap of 4x2 pixels: two cells, blue and white
sheet = "BM" + MKL$(78) + MKL$(0) + MKL$(54) + MKL$(40) + MKL$(4) + MKL$(2) + MKI$(1) + MKI$(24) + STRING$(24, 0)
FOR i = 1 TO 2: sheet = sheet + CHR$(255) + MKI$(0) + CHR$(255) + MKI$(0) + STRING$(6, 255): NEXT
OPEN "arcadebox_sheet.bmp" FOR BINARY AS #1: PUT #1, 1, sheet: CLOSE #1
PictureSheet "blue", "arcadebox_sheet.bmp", 2, 2, 1
PictureSheet "white", "arcadebox_sheet.bmp", 2, 2, 2
PictureFile "both", "arcadebox_sheet.bmp", 2
KILL "arcadebox_sheet.bmp"
PictureFile "lost", "no-such-file.png"
img = _NEWIMAGE(3, 3, 32)
_DEST img: PSET (1, 1), _RGB32(1, 2, 3): _DEST 0
PictureImage "dot", img: _FREEIMAGE img
_ECHO "sizes" + STR$(PictureWidth("two")) + STR$(PictureWidth("both")) + STR$(PictureHeight("lost")) + STR$(PictureWidth("none"))
GameBack _RGB32(0, 0, 64)
DO WHILE GameOpen
    ' _DEST is the game while the loop runs
    _SOURCE _DEST
    s.Place 5, 5, "two": s.frame = 1: s.flip = 0: s.size = 1: s.turn = 0: s.Draw
    Look "frame 1", 4, 4
    s.frame = 2: s.x = 15: s.Draw: Look "frame 2", 14, 4
    s.frame = 1: s.x = 25: s.flip = -1: s.Draw: Look "mirrored", 24, 4
    s.flip = 0: s.x = 35: s.turn = 90: s.Draw: Look "turned", 34, 4
    s.turn = 0: s.Place 10, 14: s.size = 2: s.Draw: Look "larger", 9, 13
    GamePicture "blue", 20, 12: Look "blue", 20, 12
    GamePicture "white", 24, 12: Look "white", 24, 12
    GamePicture "dot", 27, 11: Look "dot", 27, 11
    GamePicture "lost", 20, 14: _ECHO "lost " + HEX$(POINT(25, 20))
    GameBox 1, 22, 3, 2, _RGB32(9, 9, 9): Look "box", 3, 23
    GameClose
    IF GameFrame = 1 THEN EXIT DO
LOOP
x% = GameOpen
_SOURCE 0
_ECHO "window" + STR$(_WIDTH(0)) + STR$(_HEIGHT(0)) + " " + HEX$(POINT(8, 8)) + " " + HEX$(POINT(9, 9)) + " " + HEX$(POINT(10, 8))
SYSTEM

SUB Look (what$, x, y)
    _ECHO what$ + " " + HEX$(POINT(x, y)) + " " + HEX$(POINT(x + 1, y)) + " " + HEX$(POINT(x, y + 1)) + " " + HEX$(POINT(x + 1, y + 1))
END SUB
