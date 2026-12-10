' Catch the coins: the arrow keys, W A S D or a game controller.
'$IMPORT:'arcadebox'

Game "Coins", 160, 120
PictureArt "cat", "o....o..|oo..oo..|oooooo..|okokoo.o|oooooo.o|.ooooooo|.oooooo.|.o.oo.o./o....o..|oo..oo..|oooooo..|okokoo..|oooooo.o|.ooooooo|.oooooo.|..oo.oo."
PictureArt "coin", ".yyyy.|yywyyy|ywyyyY|yyyyyY|yyyyYY|.yyYY./..yy..|.yyyY.|.ywyY.|.yyyY.|.yyyY.|..YY..", 4

DIM cat AS Sprite, coin AS Sprite
cat.Place 80, 60, "cat"
coin.Place 30, 30, "coin"

DO WHILE GameOpen
    cat.MoveByKeys 1.5
    IF cat.Touches(coin) THEN
        score = score + 1
        GameSound "coin"
        PopText coin.x, coin.y, "+1", GameColor("yellow")
        coin.Place RandomFrom(10, 150), RandomFrom(20, 110)
    END IF
    coin.Draw
    cat.Draw
    GameText 4, 4, "Coins" + STR$(score)
LOOP
SYSTEM
