' Find the gems while the ghosts find you: they know the shortest way. The arrow keys
' move the first player, W A S D the second one. Text in Thai is drawn as it is.
'$IMPORT:'arcadebox'

Game "Maze", 304, 208
GameBack _RGB32(24, 20, 37)

PictureArt "wall", "bbbbbbbbbbbbbbbb|baaaaaaaaaaaaaaB|babbbbbbbbbbbbBB|babbbbbbbbbbbbBB|babbbbbbbbbbbbBB|babbbbbbbbbbbbBB|babbbbbbbbbbbbBB|babbbbbbbbbbbbBB|babbbbbbbbbbbbBB|babbbbbbbbbbbbBB|babbbbbbbbbbbbBB|babbbbbbbbbbbbBB|babbbbbbbbbbbbBB|babbbbbbbbbbbbBB|bBBBBBBBBBBBBBBB|BBBBBBBBBBBBBBBB"
PictureArt "gem", "................|................|................|................|.....cccccc.....|....cwwccccC....|...cwccccccCC...|....cccccccC....|.....cccccC.....|......cccC......|.......cC.......|................"
PictureArt "red one", "..nnnnnn..|.nnnnnnnn.|.nttttttn.|.tkttttkt.|.tttttttt.|..tttttt..|.rrrrrrrr.|trrrrrrrrt|.bbbbbbbb.|.bbb..bbb.|.kk....kk."
PictureArt "green one", "..yyyyyy..|.yyyyyyyy.|.yttttttY.|.tkttttkt.|.tttttttt.|..tttttt..|.gggggggg.|tggggggggt|.dddddddd.|.ddd..ddd.|.kk....kk."
PictureArt "ghost", "...mmmmmm...|..mmmmmmmm..|.mwwmmmwwmm.|.mwkmmmwkmm.|.mwkmmmwkmm.|.mmmmmmmmmm.|.mmmmmmmmmm.|.mmmmmmmmmm.|.mmmmmmmmmm.|.mm.mmmm.mm.|.m...mm...m./...mmmmmm...|..mmmmmmmm..|.mwwmmmwwmm.|.mwkmmmwkmm.|.mwkmmmwkmm.|.mmmmmmmmmm.|.mmmmmmmmmm.|.mmmmmmmmmm.|.mmmmmmmmmm.|.mmm.mm.mmm.|..m..mm..m..", 5

MapTile "#", "wall", "solid"
MapTile "*", "gem"
MapRow "###################|#*   #   *   #   *#|# ## # ##### # ## #|# #  #   #   #  # #|#   ### # # ### * #"
MapRow "# #*    G G     # #|# # ## ## ## ## # #|#   #*  # #  *#   #|### # ### ### # ###|#   #    P    #   #"
MapRow "# ###### Q ###### #|#*       *       *#|###################"

DIM hero(1 TO 2) AS Sprite, ghost(1 TO 2) AS Sprite
gems = MapCount("*")
hero(1).StartAt "P", 1, "red one"
hero(2).StartAt "Q", 1, "green one"
FOR i = 1 TO 2
    ghost(i).StartAt "G", i, "ghost"
    hero(i).life = 3
    ' the tiles are 16 wide: a smaller box goes round corners easily
    hero(i).h = 9
NEXT

DO WHILE GameOpen
    left = MapCount("*")
    FOR i = 1 TO 2
        IF hero(i).IsShown AND left > 0 THEN
            hero(i).MoveByKeys 1.4, i
            IF hero(i).TakesTile("*") THEN
                GameSound "coin"
                Burst hero(i).x, hero(i).y, GameColor("cyan"), 12
            END IF
            IF hero(i).blink = 0 AND hero(i).TouchesAny(ghost()) > 0 THEN
                hero(i).life = hero(i).life - 1
                hero(i).blink = 120
                GameSound "hit"
                CameraShake 10
                IF hero(i).life = 0 THEN hero(i).Hide: GameSound "lose"
            END IF
        END IF
        ' every ghost goes for the hero that is nearer to it
        n = 1
        IF hero(2).IsShown AND (hero(1).IsShown = 0 OR ghost(i).DistanceTo(hero(2)) < ghost(i).DistanceTo(hero(1))) THEN n = 2
        IF hero(n).IsShown AND left > 0 THEN ghost(i).FindWay hero(n).x, hero(n).y, .5 + i * .2
    NEXT

    MapDraw
    DrawSprites hero()
    DrawSprites ghost()
    GameText 6, 4, "GEMS " + _TOSTR$(gems - left) + "/" + _TOSTR$(gems)
    GameBar 190, 4, 40, 7, hero(1).life / 3, GameColor("red")
    GameBar 240, 4, 40, 7, hero(2).life / 3, GameColor("green")
    IF left = 0 THEN CenterText 88, "ชนะแล้ว เก่งมาก!", GameColor("yellow"), 3
    IF CountSprites(hero()) = 0 THEN CenterText 88, "จบเกม", GameColor("red"), 3
LOOP
SYSTEM
