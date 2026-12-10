' Shoot the saucers before they land. Arrow keys or W A S D, Space to fire, or a
' game controller. The best score is kept.
'$IMPORT:'arcadebox'

Game "Saucers", 240, 180
GameBack _RGB32(14, 14, 34)

PictureArt "ship", ".....w.....|....wsw....|....wsw....|...wcccw...|...wcCcw...|..wwcccww..|.wwwwwwwww.|wwrwwwwwrww|wrr.www.rrw|r...ooo...r|....yyy....|.....y.....", 12
PictureArt "shot", "yy|ww|yy|oo|oo"
PictureArt "bomb", ".rr.|rwwr|rwwr|.rr./.mm.|mwwm|mwwm|.mm."
PictureArt "saucer", "....aaaa....|...aaawaa...|..aaaaawaa..|.ssssssssss.|sysssyysssys|.SSSSSSSSSS.|...S....S.../....aaaa....|...aaawaa...|..aaaaawaa..|.ssssssssss.|sssyssssysss|.SSSSSSSSSS.|...S....S...", 4
PictureArt "star", "d"
PictureArt "near star", "s|s"
PictureArt "boom", "......|..ww..|.wwww.|.wwww.|..ww..|....../.yyyy.|yywwyy|ywwwwy|ywwwwy|yywwyy|.yyyy./oyyyyo|yy..yy|y....y|y....y|yy..yy|oyyyyo/o.oo.o|......|o....o|o....o|......|o.oo.o", 15

DIM SHARED ship AS Sprite, star(1 TO 60) AS Sprite
DIM SHARED shot(1 TO 12) AS Sprite, bomb(1 TO 12) AS Sprite, saucer(1 TO 24) AS Sprite
FOR i = 1 TO 60
    star(i).Place RandomFrom(0, 239), RandomFrom(0, 179), "star"
    star(i).vy = .3
    IF i > 45 THEN star(i).pic = "near star": star(i).vy = .9
NEXT
best = GameLoad("best")
over = -1

DO WHILE GameOpen
    IF over THEN
        IF KeyPressed("fire") OR KeyPressed("start") THEN
            over = 0: score = 0: lives = 3: wave = 0
            FOR i = 1 TO 24: saucer(i).Hide: NEXT
            FOR i = 1 TO 12: bomb(i).Hide: NEXT
            ship.Place 120, 165, "ship"
        END IF
    ELSE
        ship.MoveByKeys 2.2
        IF reload > 0 THEN reload = reload - 1
        IF KeyHeld("fire") AND reload = 0 THEN
            i = SpareSprite(shot())
            IF i THEN
                shot(i).Place ship.x, ship.y - 8, "shot"
                shot(i).vy = -5
                reload = 10
                GameSound "shoot", .5
            END IF
        END IF
        IF CountSprites(saucer()) = 0 THEN
            wave = wave + 1
            FOR i = 1 TO 5 + wave
                IF i <= 24 THEN saucer(i).Place RandomFrom(20, 220), -10 - i * 16, "saucer": saucer(i).timer = RandomFrom(0, 300)
            NEXT
        END IF
    END IF

    FOR i = 1 TO 60
        star(i).y = star(i).y + star(i).vy
        star(i).WrapAround
    NEXT
    FlySprites shot()
    FlySprites bomb()
    FOR i = 1 TO 24
        IF saucer(i).IsShown THEN
            saucer(i).timer = saucer(i).timer + 1
            saucer(i).x = saucer(i).x + COS(saucer(i).timer / 30) * 1.4
            saucer(i).y = saucer(i).y + .25 + wave * .04
            IF RandomFrom(1, 240) = 1 AND saucer(i).y > 0 THEN
                b = SpareSprite(bomb())
                IF b THEN bomb(b).Place saucer(i).x, saucer(i).y + 6, "bomb": bomb(b).vy = 1.6
            END IF
            hit = saucer(i).TouchesAny(shot())
            IF hit THEN
                shot(hit).Hide
                saucer(i).Hide
                score = score + 10
                GameSound "boom", .6
                PlayPicture "boom", saucer(i).x, saucer(i).y
                Burst saucer(i).x, saucer(i).y, GameColor("orange"), 20
                PopText saucer(i).x, saucer(i).y, "10"
            ELSEIF saucer(i).y > 186 THEN
                saucer(i).Hide
                hurt = -1
            END IF
        END IF
    NEXT
    IF ship.blink = 0 AND over = 0 THEN
        IF ship.TouchesAny(bomb()) OR ship.TouchesAny(saucer()) THEN hurt = -1
    END IF
    IF hurt <> 0 AND over = 0 THEN
        lives = lives - 1
        ship.blink = 90
        CameraShake 20
        GameSound "hit"
        Burst ship.x, ship.y, GameColor("cyan"), 30
        IF lives = 0 THEN
            over = -1
            ship.Hide
            GameSound "lose"
            IF score > best THEN best = score: GameSave "best", best
        END IF
    END IF
    hurt = 0

    DrawSprites star()
    DrawSprites shot()
    DrawSprites bomb()
    DrawSprites saucer()
    ship.Draw
    GameText 4, 4, _TOSTR$(score), GameColor("yellow")
    GameText 160, 4, "BEST " + _TOSTR$(best), GameColor("silver")
    FOR i = 1 TO lives: GamePicture "ship", 4 + (i - 1) * 10, 166, .7: NEXT
    IF over THEN
        CenterText 60, "SAUCERS", GameColor("cyan"), 3
        IF GameFrame MOD 60 < 40 THEN CenterText 100, "PRESS SPACE"
    END IF
LOOP
SYSTEM
