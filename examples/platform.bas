' Run and jump: take every coin, jump on the slimes, then reach the flag.
' Arrow keys or W A S D, Space to jump, or a game controller.
'$IMPORT:'arcadebox'

Game "Fox run", 320, 180
GameBack GameColor("sky")
DrawPictures

MapTile "#", "grass", "solid"
MapTile "%", "earth", "solid"
MapTile "=", "plank", "ledge"
MapTile "o", "coin"
MapTile "^", "spikes"
MapTile "F", "flag"
MapTile "t", "tree"

' P is the fox and S a slime: marks, because they are no tiles
MapRow "                                                                "
MapRow "                                                                "
MapRow "                                    o o                         "
MapRow "                o                  =====          o o           "
MapRow "               ===                                ===           "
MapRow "        o o               o                  ==            o    "
MapRow "       =====      S     ####    ===                      ===    "
MapRow "                 ####   %%%%             S                      "
MapRow " P  t         o         %%%%  t   S      ###    o  t  S    t  F "
MapRow "############  #####^^^^#%%%%##########^^^%%%##  ################"
MapRow "%%%%%%%%%%%%  %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%  %%%%%%%%%%%%%%%%"

DIM SHARED fox AS Sprite
DIM slime(1 TO 4) AS Sprite
StartAgain
FOR i = 1 TO 4
    slime(i).StartAt "S", i, "slime"
    slime(i).vx = .5
NEXT
coins = MapCount("o")

DO WHILE GameOpen
    IF won = 0 THEN fox.WalkAndJump 1.6, 5.4
    IF fox.onGround = 0 THEN
        fox.pic = "fox jump"
    ELSEIF fox.vx <> 0 THEN
        fox.pic = "fox run"
    ELSE
        fox.pic = "fox"
    END IF
    IF fox.TakesTile("o") THEN
        score = score + 10
        GameSound "coin"
        PopText fox.x, fox.y - 8, "+10", GameColor("yellow")
    END IF

    FOR i = 1 TO 4
        slime(i).vy = slime(i).vy + .25
        ahead! = slime(i).x + SGN(slime(i).vx) * 8
        slime(i).Move
        ' slimes turn round at walls and at edges
        IF slime(i).hitWall THEN slime(i).vx = -slime(i).hitWall * .5
        IF slime(i).onGround <> 0 AND MapAt$(ahead!, slime(i).y + 12) = " " THEN slime(i).vx = -slime(i).vx
        slime(i).flip = (slime(i).vx < 0)
        IF fox.Touches(slime(i)) THEN
            IF fox.vy > 0 AND fox.y < slime(i).y - 3 THEN
                fox.vy = -4
                score = score + 50
                GameSound "hit"
                Burst slime(i).x, slime(i).y, GameColor("lime")
                PopText slime(i).x, slime(i).y, "+50"
                slime(i).Hide
            ELSE
                hurt = -1
            END IF
        END IF
    NEXT
    IF fox.TouchesTile("^") OR fox.y > MapHeight + 20 THEN hurt = -1
    IF hurt THEN
        GameSound "lose"
        CameraShake 12
        Burst fox.x, fox.y, GameColor("orange"), 30
        StartAgain
        hurt = 0
    END IF
    IF won = 0 AND MapCount("o") = 0 AND fox.TouchesTile("F") THEN won = -1: GameSound "power"

    CameraFollow fox
    Backdrop "hills", .3
    MapDraw
    DrawSprites slime()
    fox.Draw
    GamePicture "coin", 6, 4
    GameText 24, 8, _TOSTR$(coins - MapCount("o")) + "/" + _TOSTR$(coins)
    GameText 250, 8, "SCORE" + STR$(score)
    IF won THEN CenterText 70, "YOU DID IT!", GameColor("yellow"), 3
LOOP
SYSTEM

SUB StartAgain
    fox.StartAt "P", 1, "fox"
    fox.vy = 0
    fox.blink = 60
END SUB

SUB DrawPictures
    DIM hills AS LONG, x AS LONG, y AS LONG
        body$ = "........o..o|.......oo.oo|.......ooooo|.......ookok|o......owwwk|oo.....oowww|Ooo.ooooooo.|.Ooooooooo..|..oooowwoo..|...ooooooo.."
    PictureArt "fox", body$ + "|...oo..oo...|...OO..OO..."
    PictureArt "fox run", body$ + "|..oo....oo..|.OO......OO./" + body$ + "|....oooo....|....OOOO....", 10
    PictureArt "fox jump", body$ + "|.OO......OO.|............"
PictureArt "slime", "............|....llll....|..llllllll..|.lllwkllwkl.|.lllkkllkkl.|llllllllllll|lllGGGGGllll|gggggggggggg/............|............|............|...llllll...|.lllwkllwkl.|llllkkllkkll|lllGGGGGllll|gggggggggggg", 3
    PictureArt "grass", "llllllllllllllll|lglllglllglllgll|gggggggggggggggg|ggnggggnnggggngg|nnnngnnnnnngnnnn|nnnnnnnnnnnnnnnn|nnNnnnnnnnnNnnnn|nnnnnnnnnnnnnnnn|nnnnnnnNnnnnnnnn|nnnnnnnnnnnnnnnn|nNnnnnnnnnnnNnnn|nnnnnnnnnnnnnnnn|nnnnnnNnnnnnnnnn|nnnnnnnnnnnnnnnn|nnnNnnnnnnNnnnnn|nnnnnnnnnnnnnnnn"
    PictureArt "earth", "nnnnnnnnnnnnnnnn|nnnnnnnnnNnnnnnn|nnNnnnnnnnnnnnnn|nnnnnnnnnnnnnNnn|nnnnnnNnnnnnnnnn|nnnnnnnnnnnnnnnn|nnnnnnnnnnNnnnnn|nNnnnnnnnnnnnnnn|nnnnnnnnnnnnnnnn|nnnnnNnnnnnnNnnn|nnnnnnnnnnnnnnnn|nnnnnnnnnnnnnnnn|nnNnnnnnNnnnnnnn|nnnnnnnnnnnnnnnn|nnnnnnnnnnnnnnNn|nnnnnNnnnnnnnnnn"
    PictureArt "plank", "tttttttttttttttt|nnnnnnnnnnnnnnnn|nnnNnnnnnnnNnnnn|NNNNNNNNNNNNNNNN|..N..........N..|................|................|................|................|................|................|................|................|................|................|................"
    PictureArt "coin", "................|................|................|.....yyyyy......|....yywyyyY.....|....ywyyyyY.....|....ywyyyyY.....|....yyyyyyY.....|....yyyyyyY.....|.....yyYYY....../................|................|................|.......yy.......|......ywyY......|......ywyY......|......ywyY......|......yyyY......|......yyyY......|.......YY.......", 4
    PictureArt "spikes", "................|................|................|................|................|................|................|...s.......s....|...s.......s....|..wsS.....wsS...|..wsS.....wsS...|..wsS.....wsS...|.wssSS...wssSS..|.wssSS...wssSS..|.wssSS...wssSS..|wsssSSS.wsssSSS."
    PictureArt "flag", "..s.............|..srrrrrr.......|..srrrrrrrrr....|..srrrrrrrrrrr..|..srrrrrrrrr....|..srrrrrr.......|..s.............|..s.............|..s.............|..s.............|..s.............|..s.............|..s.............|..s.............|..s.............|.sss............/..s.............|..s...rrr.......|..srrrrrrrrrr...|..srrrrrrrrrrr..|..srrrrrrrrrr...|..srrr...rr.....|..s.............|..s.............|..s.............|..s.............|..s.............|..s.............|..s.............|..s.............|..s.............|.sss............", 4
    PictureArt "tree", ".....ggggg......|...ggglgggg.....|..gglllggggg....|.ggllgggggggg...|.gglgggggggGg...|.ggggggggggGg...|..gggggggGGg....|...gggGGGGg.....|.....gnng.......|......nN........|......nN........|......nN........|......nN........|......nN........|......nN........|.....nnNN......."
    ' hills, drawn with the statements of the language
    hills = _NEWIMAGE(320, 110, 32)
    _DEST hills
    FOR x = 0 TO 319
        y = 50 + 22 * SIN(x * 6.2832 / 320) + 10 * SIN(x * 6.2832 / 80)
        LINE (x, y)-(x, 109), _RGB32(120, 178, 214)
        y = 76 + 12 * SIN(x * 6.2832 / 160 + 1) + 6 * SIN(x * 6.2832 / 64)
        LINE (x, y)-(x, 109), _RGB32(104, 188, 150)
    NEXT
    _DEST 0
    PictureImage "hills", hills
    _FREEIMAGE hills
END SUB
