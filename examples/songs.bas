' Songs written as notes, without a file: 1 to 3 change the song, 0 stops it. The
' fox jumps with Space, and its sounds play over the music. While S is down the game
' is slow, and the song is not.
'$IMPORT:'arcadebox'

Game "Songs", 240, 128
GameBack GameColor("#203040")

' a note is half a beat long, - holds it and . is silent; a short track repeats
SongTrack "meadow", "square", "E5 . G5 . C6 - B5 G5 | A5 - F5 - D5 - . . | D5 . F5 . B5 - A5 F5 | G5 - E5 - C5 - . ."
SongTrack "meadow", "pulse", "C4 E G E C E G E | F4 A C5 A4 D F A F | G3 B D4 B3 G B D4 B3 | C4 E G E C E G E", .5
SongTrack "meadow", "triangle", "C3 - G3 - C3 - G3 - | F3 - C4 - D3 - A3 - | G2 - D3 - G2 - D3 - | C3 - G3 - C3 - G3 -"
SongTrack "meadow", "drums", "k . h . s . h ."

SongTrack "danger", "square", "A4 A4 C5 A4 D5 - C5 A4 | G4 G4 A#4 G4 C5 - A#4 G4 | A4 A4 C5 A4 E5 - D5 C5 | D#5 - D5 - C5 - B4 -"
SongTrack "danger", "triangle", "A2 A2 A3 A2 A2 A2 A3 A2 | G2 G2 G3 G2 G2 G2 G3 G2 | A2 A2 A3 A2 A2 A2 A3 A2 | D2 D2 D3 D2 E2 E2 E3 E2"
SongTrack "danger", "drums", "k h s h k k s h:.5 h:.5"

SongTrack "won", "square", "G4:.5 C5:.5 E5:.5 G5 E5:.5 G5:3"
SongTrack "won", "triangle", "C3 E3 G3 C3:3"

PictureArt "fox", "........o..o|.......oo.oo|.......ooooo|.......ookok|o......owwwk|oo.....oowww|Ooo.ooooooo.|.Ooooooooo..|..oooowwoo..|...ooooooo..|...oo..oo...|...OO..OO..."
PictureArt "ground", "llllllllllllllll|gggggggggggggggg|nnnnnnnnnnnnnnnn|nnNnnnnnnnnNnnnn|nnnnnnnnnnnnnnnn|nnnnnnNnnnnnnnnn|nnnnnnnnnnnnnnnn|nnnnnnnnnnNnnnnn|nNnnnnnnnnnnnnnn|nnnnnnnnnnnnnnnn|nnnnnNnnnnnnnNnn|nnnnnnnnnnnnnnnn|nnnnnnnnnnnnnnnn|nnNnnnnnNnnnnnnn|nnnnnnnnnnnnnnnn|nnnnnnnnnnnnnnNn"
MapTile "#", "ground", "solid"
MapRow " | | | | | | "
MapRow "###############"
DIM fox AS Sprite
fox.Place 60, 90, "fox"

GameSong "meadow", 132
playing$ = "1 meadow"
DO WHILE GameOpen
    IF KeyPressed("1") THEN GameSong "meadow", 132: playing$ = "1 meadow"
    IF KeyPressed("2") THEN GameSong "danger", 170: playing$ = "2 danger"
    IF KeyPressed("3") THEN GameSong "won", 140, .8, 0: playing$ = "3 won, only once"
    IF KeyPressed("0") THEN GameMusicOff: playing$ = "0 nothing"

    fox.WalkAndJump 1.6, 5
    IF KeyPressed("jump") THEN GameSound "jump"
    IF KeyHeld("s") THEN _DELAY .15

    MapDraw
    fox.Draw
    CenterText 12, "SONGS", GameColor("yellow"), 2
    CenterText 34, playing$
    CenterText 50, "1 2 3 song   0 stop", GameColor("silver")
    CenterText 62, "SPACE jump   S slow game", GameColor("silver")
LOOP
SYSTEM
