' What arcadebox can do, one scene after the other. It plays by itself: the left and
' right arrow keys change the scene, and the mouse joins in. Escape ends it.
'$IMPORT:'arcadebox'

CONST SCENES = 7, SECONDS = 9

Game "arcadebox showcase", 320, 200
DrawPictures

DIM SHARED item(1 TO 800) AS Sprite, hero AS Sprite, ghost(1 TO 4) AS Sprite
DIM SHARED sceneAge AS LONG, shown AS LONG, taken AS LONG
DIM SHARED goalX AS SINGLE, goalY AS SINGLE, lit AS LONG, litAge AS LONG
scene = 1

DO WHILE GameOpen
    IF KeyPressed("esc") THEN GameClose
    turnTo = 0
    IF KeyPressed("right") OR sceneAge >= SECONDS * 60 THEN turnTo = 1
    IF KeyPressed("left") THEN turnTo = -1
    IF turnTo THEN scene = (scene - 1 + turnTo + SCENES) MOD SCENES + 1
    IF scene <> shown THEN
        shown = scene
        sceneAge = 0
        taken = 0
        MapClear
        FOR i = 1 TO 800: item(i).Hide: item(i).size = 1: item(i).turn = 0: NEXT
        FOR i = 1 TO 4: ghost(i).Hide: NEXT
        hero.vx = 0: hero.vy = 0: hero.flip = 0
    END IF

    SELECT CASE scene
        CASE 1: TitleScene
        CASE 2: CrowdScene
        CASE 3: RocketScene
        CASE 4: WorldScene
        CASE 5: MazeScene
        CASE 6: FireworkScene
        CASE 7: SoundScene
    END SELECT

    ' one dot for each scene, along the foot
    FOR i = 1 TO SCENES
        IF i = scene THEN
            GameBar 119 + i * 10, 192, 8, 4, sceneAge / (SECONDS * 60), GameColor("yellow")
        ELSE
            GameBox CameraX + 122 + i * 10, CameraY + 193, 2, 2, GameColor("grey")
        END IF
    NEXT
    sceneAge = sceneAge + 1
LOOP
SYSTEM

' The name of the scene and one line about it, in the top left corner.
SUB Caption (title AS STRING, about AS STRING)
        GameBox CameraX, CameraY, GameWidth, 38, _RGBA32(0, 0, 0, 130)
    GameText 7, 6, title, GameColor("white"), 2
    GameText 7, 25, about, GameColor("silver")
END SUB

' Letters on a wave, a sky that drifts, pictures that turn.
SUB TitleScene
    DIM i AS LONG, a AS SINGLE, word AS STRING
    GameBack _RGB32(16, 14, 40)
    Backdrop "stars", 0, -.3, -1
    Backdrop "near stars", 0, -1, -1
    word = "ARCADEBOX"
    FOR i = 1 TO 9
        a = sceneAge / 14 - i * .55
        GameText 18 + (i - 1) * 32, 66 + 10 * SIN(a) + 2, MID$(word, i, 1), _RGB32(60, 30, 110), 4
        GameText 16 + (i - 1) * 32, 64 + 10 * SIN(a), MID$(word, i, 1), GameColor(MID$("red   orangeyellowlime  cyan  sky   pink  red   orange", i * 6 - 5, 6)), 4
    NEXT
    FOR i = 1 TO 6
        IF sceneAge = 0 THEN item(i).Place 160, 100, "rocket"
        a = sceneAge / 40 + i * 1.0472
        item(i).x = 160 + 140 * COS(a)
        item(i).y = 86 + 62 * SIN(a)
        item(i).turn = a * 57.2958 + 180
        item(i).Draw
        IF sceneAge MOD 4 = 0 THEN Burst item(i).x - 8 * SIN(item(i).turn / 57.2958), item(i).y + 8 * COS(item(i).turn / 57.2958), GameColor("orange"), 1
    NEXT
    CenterText 124, "2D games in plain BASIC", GameColor("white")
    CenterText 138, "สร้างเกม 2 มิติด้วยภาษา BASIC", GameColor("yellow"), 1.5
    IF sceneAge MOD 60 < 42 THEN CenterText 172, "LEFT / RIGHT: CHANGE THE SCENE", GameColor("silver")
END SUB

' Many sprites at once. They keep away from the mouse while its button is held.
SUB CrowdScene
    DIM i AS LONG, n AS LONG, dx AS SINGLE, dy AS SINGLE, far AS SINGLE
    GameBack _RGB32(24, 40, 56)
    IF sceneAge = 0 THEN
        FOR i = 1 TO 800
            item(i).Place RandomFrom(8, 312), RandomFrom(8, 192), _TRIM$(MID$("coin  heart gem   ball  ", (i MOD 4) * 6 + 1, 6))
            item(i).vx = RandomFrom(-150, 150) / 100
            item(i).vy = RandomFrom(-150, 150) / 100
        NEXT
    END IF
    n = 50 + sceneAge * 2
    IF n > 800 THEN n = 800
    FOR i = 1 TO n
        IF MouseHeld THEN
            dx = item(i).x - MouseAtX: dy = item(i).y - MouseAtY
            far = dx * dx + dy * dy + 20
            IF far < 4000 THEN item(i).vx = item(i).vx + dx * 12 / far: item(i).vy = item(i).vy + dy * 12 / far
            IF ABS(item(i).vx) > 4 THEN item(i).vx = SGN(item(i).vx) * 4
            IF ABS(item(i).vy) > 4 THEN item(i).vy = SGN(item(i).vy) * 4
        END IF
        item(i).BounceInside
        item(i).Draw
    NEXT
    Caption "SPRITES", _TOSTR$(n) + " at once. Hold the mouse!"
END SUB

' Rockets that turn towards a goal, at every size.
SUB RocketScene
    DIM i AS LONG, gx AS SINGLE, gy AS SINGLE
    GameBack _RGB32(10, 10, 30)
    Backdrop "stars", 0, -.2, -1
    gx = 160 + 110 * COS(sceneAge / 45)
    gy = 110 + 60 * SIN(sceneAge / 27)
    IF MouseHeld THEN gx = MouseAtX: gy = MouseAtY
    GameBall gx, gy, 5 + 2 * SIN(sceneAge / 5), GameColor("yellow")
    FOR i = 1 TO 24
        IF sceneAge = 0 THEN
            item(i).Place RandomFrom(0, 320), RandomFrom(0, 200), "rocket"
            item(i).size = .6 + i / 14
            item(i).turn = RandomFrom(0, 359)
        END IF
        item(i).TurnTo gx, gy, 5.5 - i / 7
        item(i).Forward 2.6 - i / 20
        IF (sceneAge + i) MOD 5 = 0 THEN Burst item(i).x, item(i).y, GameColor("orange"), 1
        item(i).Draw
    NEXT
    Caption "TURN AND FOLLOW", "TurnTo, Forward, any size"
END SUB

' A world of tiles that is wider than the window, with hills far behind it.
SUB WorldScene
    DIM i AS LONG, row AS LONG, col AS LONG, tiles$, ground AS LONG
    GameBack GameColor("sky")
    IF sceneAge = 0 THEN
        MapTile "#", "grass", "solid"
        MapTile "%", "earth", "solid"
        MapTile "o", "coin"
        MapTile "t", "tree"
        FOR row = 1 TO 13
            tiles$ = ""
            FOR col = 1 TO 110
                ground = 11 - INT(1.6 + 1.6 * SIN(col / 5))
                IF col MOD 17 > 14 THEN ground = 99
                IF row = ground THEN
                    tiles$ = tiles$ + "#"
                ELSEIF row > ground THEN
                    tiles$ = tiles$ + "%"
                ELSEIF row = ground - 1 AND col MOD 3 = 0 THEN
                    tiles$ = tiles$ + "o"
                ELSEIF row = ground - 1 AND col MOD 11 = 4 THEN
                    tiles$ = tiles$ + "t"
                ELSE
                    tiles$ = tiles$ + " "
                END IF
            NEXT
            MapRow tiles$
        NEXT
        hero.Place 24, 40, "fox"
    END IF
    ' the fox jumps when it meets a step or the end of the ground
    hero.vx = 2
    hero.vy = hero.vy + .25
    hero.Move
    IF hero.onGround THEN
        IF hero.hitWall <> 0 OR MapAt$(hero.x + 12, hero.y + 20) = " " THEN hero.vy = -4.6
    END IF
    IF hero.TakesTile("o") THEN
        taken = taken + 1
        PopText hero.x, hero.y - 10, "+1", GameColor("yellow")
        IF taken MOD 2 = 0 THEN GameSound "coin", .3
    END IF
    IF hero.y > MapHeight + 30 THEN hero.Place hero.x + 40, 10: hero.vy = 0
    IF hero.onGround THEN hero.pic = "fox run" ELSE hero.pic = "fox jump"
    CameraFollow hero
    Backdrop "hills", .3
    MapDraw
    hero.Draw
    Caption "WORLDS", "Tiles, a camera, jumps. Coins" + STR$(taken)
END SUB

' Ghosts that find the shortest way, and somebody who runs from gem to gem.
SUB MazeScene
    DIM i AS LONG
    GameBack _RGB32(24, 20, 37)
    IF sceneAge = 0 THEN
        MapTile "#", "wall", "solid"
        MapRow " | |####################|#     #      #     #|# ### # #### # ### #|# #      ##      # #"
        MapRow "#   ## #    # ##   #"
        MapRow "# #      ##      # #|# ### # #### # ### #|#     #      #     #|####################"
        hero.Place 24, 56, "runner"
        goalX = 24: goalY = 56
        ghost(1).Place 296, 56, "ghost"
        ghost(2).Place 24, 152, "ghost"
        ghost(3).Place 296, 152, "ghost"
    END IF
    IF hero.DistanceTo(item(1)) < 3 OR item(1).IsShown = 0 THEN
        IF item(1).IsShown THEN taken = taken + 1: GameSound "coin", .4: Burst hero.x, hero.y, GameColor("cyan"), 14
        DO
            goalX = RandomFrom(1, 18) * 16 + 8: goalY = RandomFrom(3, 9) * 16 + 8
        LOOP WHILE MapAt$(goalX, goalY) = "#"
        item(1).Place goalX, goalY, "gem"
    END IF
    hero.FindWay goalX, goalY, 2
    FOR i = 1 TO 3
        ghost(i).FindWay hero.x, hero.y, .5 + i * .25
        IF hero.blink = 0 AND ghost(i).Touches(hero) THEN hero.blink = 50: CameraShake 8
    NEXT
    MapDraw
    item(1).Draw
    hero.Draw
    DrawSprites ghost()
    Caption "SHORTEST WAY", "FindWay goes round the walls"
END SUB

' Particles, animations that play once, rising texts, a window that shakes.
SUB FireworkScene
    DIM i AS LONG, x AS SINGLE, y AS SINGLE, ink AS _UNSIGNED LONG
    GameBack _RGB32(12, 10, 28)
    Backdrop "stars", 0, 0, -1
    FOR i = 0 TO 7: GameBox i * 44, 170 - (i * 37 MOD 30), 36, 60, _RGB32(26, 24, 52): NEXT
    IF sceneAge MOD 11 = 0 OR MousePressed THEN
        x = RandomFrom(30, 290): y = RandomFrom(75, 135)
        IF MouseHeld THEN x = MouseAtX: y = MouseAtY
        ink = GameColor(_TRIM$(MID$("red   yellowcyan  lime  pink  orange", RandomFrom(0, 5) * 6 + 1, 6)))
        Burst x, y, ink, 90
        Burst x, y, GameColor("white"), 20
        PlayPicture "flash", x, y
        IF sceneAge MOD 44 = 0 THEN PopText x, y, "WOW", ink
        IF sceneAge MOD 110 = 0 THEN CameraShake 12
        GameSound "boom", .25
    END IF
    Caption "EFFECTS", "Sparks, flashes, texts, a shake"
END SUB

' The sounds that are there without any file.
SUB SoundScene
    DIM i AS LONG, n AS LONG, x AS SINGLE, y AS SINGLE, which$, press AS LONG
    GameBack _RGB32(38, 24, 52)
    press = 0
    IF sceneAge MOD 55 = 10 THEN press = (sceneAge \ 55) MOD 9 + 1
    FOR i = 1 TO 9
        which$ = _TRIM$(MID$("coin jump shoothit  boom powerlose clickstep ", i * 5 - 4, 5))
        x = 20 + ((i - 1) MOD 3) * 96
        y = 54 + ((i - 1) \ 3) * 42
        IF KeyPressed(_TOSTR$(i)) THEN press = i
        IF MousePressed AND MouseAtX >= x AND MouseAtX < x + 88 AND MouseAtY >= y AND MouseAtY < y + 34 THEN press = i
        IF press = i THEN lit = i: litAge = 20: GameSound which$, .7: Burst x + 44, y + 17, GameColor("yellow"), 12
        GameBox x, y + 2, 88, 34, _RGB32(20, 12, 30)
        IF lit = i AND litAge > 0 THEN GameBox x, y, 88, 34, GameColor("orange") ELSE GameBox x, y, 88, 34, _RGB32(88, 60, 120)
        GameText x + 8, y + 6, _TOSTR$(i), GameColor("yellow")
        GameText x + 8, y + 19, which$
    NEXT
    IF litAge > 0 THEN litAge = litAge - 1
    Caption "SOUNDS", "Built in. Press 1 to 9 or click"
END SUB

SUB DrawPictures
    DIM img AS LONG, i AS LONG, x AS LONG, y AS LONG, fox$
    PictureArt "rocket", "....r....|...rrr...|...www...|..wwwww..|..wcccw..|..wcccw..|..wwwww..|r.wwwww.r|rrwwwwwrr|rr.sss.rr|...yyy...|....o....", 10
    PictureArt "coin", "..yyyyy..|.yywyyyY.|yywyyyyYY|ywyyyyyYY|ywyyyyyYY|yyyyyyyYY|yyyyyyYYY|.yyyYYYY.|..YYYYY../....y....|...ywY...|...ywY...|...ywY...|...ywY...|...yyY...|...yyY...|...yyY...|....Y....", 4
    PictureArt "heart", ".rr...rr.|rwwr.rrrr|rwrrrrrrr|rrrrrrrrr|.rrrrrrr.|..rrrrr..|...rrr...|....r...."
    PictureArt "gem", "..ccccc..|.cwwcccC.|cwwccccCC|cccccccCC|.cccccCC.|..cccCC..|...cCC...|....C...."
    PictureArt "ball", "..lllll..|.lwwlllg.|lwwllllgg|lwlllllgg|lllllllgg|lllllllgg|llllllggg|.llggggg.|..ggggg.."
    PictureArt "flash", ".......|...w...|..www..|.wwwww.|..www..|...w...|......./..yyy..|.yywyy.|yywwwyy|ywwwwwy|yywwwyy|.yywyy.|..yyy../o.ooo.o|.o...o.|o.....o|o.....o|o.....o|.o...o.|o.ooo.o", 15
    PictureArt "ghost", "...mmmmmm...|..mmmmmmmm..|.mwwmmmwwmm.|.mwkmmmwkmm.|.mwkmmmwkmm.|.mmmmmmmmmm.|.mmmmmmmmmm.|.mmmmmmmmmm.|.mmmmmmmmmm.|.mm.mmmm.mm.|.m...mm...m./...mmmmmm...|..mmmmmmmm..|.mwwmmmwwmm.|.mwkmmmwkmm.|.mwkmmmwkmm.|.mmmmmmmmmm.|.mmmmmmmmmm.|.mmmmmmmmmm.|.mmmmmmmmmm.|.mmm.mm.mmm.|..m..mm..m..", 5
    PictureArt "runner", "..nnnnnn..|.nnnnnnnn.|.nttttttn.|.tkttttkt.|.tttttttt.|..tttttt..|.rrrrrrrr.|trrrrrrrrt|.bbbbbbbb.|.bbb..bbb.|.kk....kk./..nnnnnn..|.nnnnnnnn.|.nttttttn.|.tkttttkt.|.tttttttt.|..tttttt..|.rrrrrrrr.|trrrrrrrrt|.bbbbbbbb.|..bbbbbb..|...kkkk...", 8
    fox$ = "........o..o|.......oo.oo|.......ooooo|.......ookok|o......owwwk|oo.....oowww|Ooo.ooooooo.|.Ooooooooo..|..oooowwoo..|...ooooooo.."
    PictureArt "fox", fox$ + "|...oo..oo...|...OO..OO..."
    PictureArt "fox run", fox$ + "|..oo....oo..|.OO......OO./" + fox$ + "|....oooo....|....OOOO....", 10
    PictureArt "fox jump", fox$ + "|.OO......OO.|............"
    PictureArt "wall", "bbbbbbbbbbbbbbbb|baaaaaaaaaaaaaaB|babbbbbbbbbbbbBB|babbbbbbbbbbbbBB|babbbbbbbbbbbbBB|babbbbbbbbbbbbBB|babbbbbbbbbbbbBB|babbbbbbbbbbbbBB|babbbbbbbbbbbbBB|babbbbbbbbbbbbBB|babbbbbbbbbbbbBB|babbbbbbbbbbbbBB|babbbbbbbbbbbbBB|babbbbbbbbbbbbBB|bBBBBBBBBBBBBBBB|BBBBBBBBBBBBBBBB"
    PictureArt "tree", ".....ggggg......|...ggglgggg.....|..gglllggggg....|.ggllgggggggg...|.gglgggggggGg...|.ggggggggggGg...|..gggggggGGg....|...gggGGGGg.....|.....gnng.......|......nN........|......nN........|......nN........|......nN........|......nN........|......nN........|.....nnNN......."

    ' pictures can also be drawn with the statements of the language
    FOR i = 1 TO 2
        img = _NEWIMAGE(160, 100, 32)
        _DEST img
        FOR x = 1 TO 40 - i * 12
            PSET (RandomFrom(1, 158), RandomFrom(1, 98)), _RGB32(70 + i * 80, 70 + i * 80, 110 + i * 70)
        NEXT
        _DEST 0
        IF i = 1 THEN PictureImage "stars", img ELSE PictureImage "near stars", img
        _FREEIMAGE img
    NEXT
    img = _NEWIMAGE(320, 110, 32)
    _DEST img
    FOR x = 0 TO 319
        y = 40 + 22 * SIN(x * 6.2832 / 320) + 10 * SIN(x * 6.2832 / 80)
        LINE (x, y)-(x, 109), _RGB32(120, 178, 214)
        y = 66 + 12 * SIN(x * 6.2832 / 160 + 1) + 6 * SIN(x * 6.2832 / 64)
        LINE (x, y)-(x, 109), _RGB32(104, 188, 150)
    NEXT
    _DEST 0
    PictureImage "hills", img
    _FREEIMAGE img
    ' two tiles: earth, and earth with grass on it
    FOR i = 1 TO 2
        img = _NEWIMAGE(16, 16, 32)
        _DEST img
        LINE (0, 0)-(15, 15), _RGB32(160, 102, 60), BF
        FOR x = 1 TO 9: PSET (RandomFrom(0, 15), RandomFrom(6, 15)), _RGB32(100, 58, 34): NEXT
        IF i = 2 THEN
            LINE (0, 0)-(15, 3), _RGB32(62, 160, 78), BF
            LINE (0, 0)-(15, 1), _RGB32(142, 218, 88), BF
            FOR x = 1 TO 14 STEP 4: LINE (x, 4)-(x + 1, 5), _RGB32(62, 160, 78), BF: NEXT
        END IF
        _DEST 0
        IF i = 1 THEN PictureImage "earth", img ELSE PictureImage "grass", img
        _FREEIMAGE img
    NEXT
END SUB
