' The lost lanterns: a small adventure. Walk through the cave with the
' arrow keys or a controller, talk to the hermit, find the three lanterns, mind the bats.
' It shows scenes, menus, dialogues, timers, light, layers, a small map and sparks.
'
' It needs one more package, which keeps the best times in quest_scores.db:
' qbit install tuplewood
'$IMPORT:'arcadebox'
'$IMPORT:'db'

DIM SHARED hero AS Sprite, hermit AS Sprite, bat(1 TO 4) AS Sprite, lamp(1 TO 3) AS Sprite
DIM SHARED found AS LONG, frames AS LONG, place AS LONG, player AS STRING
DIM SHARED book AS Db

Game "The lost lanterns", 320, 180
Pictures
book.Open "quest_scores.db"
book.Exec "CREATE TABLE IF NOT EXISTS best (name TEXT, seconds REAL, day TEXT)"
player = GameLoadText("player")
found = KeysLoad ' the key that the player chose for the pause
IF KeysOf("pause") = "" THEN SetKeys "pause", "p, pad back"
GameSayLook _RGBA32(20, 16, 44, 235), GameColor("white"), 40, "click"
SceneGo "title", "cut"

DO WHILE GameOpen
    SELECT CASE SceneName$
        CASE "title": TitleScene
        CASE "cave": CaveScene
        CASE "name": NameScene
        CASE "best": BestScene
        CASE "keys": KeyScene
    END SELECT
    IF KeyPressed("f12") THEN GameShot "quest.png"
LOOP
book.Close
SYSTEM

SUB TitleScene
    IF SceneStarts THEN GameBack _RGB32(22, 18, 44): TweenStart "fall", -30, 34, 50, "bounce"
    CenterText TweenAt("fall"), "THE LOST LANTERNS", GameColor("yellow"), 2
    IF SceneChanging THEN EXIT SUB
    SELECT CASE GameMenu("Start|Best times|Key for the pause|Leave", 82)
        CASE 1: SceneGo "cave", "circle"
        CASE 2: place = 0: SceneGo "best"
        CASE 3: SceneGo "keys"
        CASE 4: GameClose
    END SELECT
END SUB

SUB CaveScene
    DIM i AS LONG
    IF SceneStarts THEN StartCave
    IF KeyPressed("pause") AND GameSaying = 0 THEN GamePause NOT GamePaused

    IF GameSaying = 0 AND GamePaused = 0 THEN
        frames = frames + 1
        hero.MoveByKeys 1.3
        IF hero.vx <> 0 OR hero.vy <> 0 THEN hero.pic = "walk" ELSE hero.pic = "stand"
        IF hero.Touches(hermit) AND TimerLeft("talk") = 0 THEN
            GameSay "Still" + STR$(3 - found) + " to find. Mind the bats, they do not like the light.", "Hermit", "hermit"
            TimerSet "talk", 240
        END IF
        FOR i = 1 TO 4
            ' a bat that sees the hero flies after them
            IF bat(i).CanSee(hero) THEN bat(i).FindWay hero.x, hero.y, .8, -1 ELSE bat(i).BounceInside
        NEXT
        i = hero.TouchesAny(bat())
        IF i THEN
            IF hero.Hurt(1, 90) THEN GameFlash GameColor("red"): CameraShake 10: GameSound "hit"
        END IF
        i = hero.TouchesAny(lamp())
        IF i THEN
            lamp(i).Hide: found = found + 1
            GameSoundAt "power", lamp(i).x, lamp(i).y
            Sparks "gold", hero.x, hero.y, 40
            PopText hero.x, hero.y - 12, _TOSTR$(found) + "/3", GameColor("yellow")
        END IF
        IF hero.life = 0 THEN GameSound "lose": SceneGo "title", "wipe"
        IF found = 3 THEN SceneGo "name", "circle", 80
    END IF

    CameraFollow hero, .12
    MapDraw
    hermit.Draw
    FOR i = 1 TO 3
        lamp(i).Draw
        IF lamp(i).IsShown THEN Sparks "fire", lamp(i).x, lamp(i).y - 4, .3: GameLight lamp(i).x, lamp(i).y, 34
    NEXT
    hero.Draw
    DrawSprites bat()
    MapDrawFront
    GameLight hero.x, hero.y, 58 + 14 * found + 3 * GameNoise(frames / 9)
    GameLight hermit.x, hermit.y, 40
    GameDark .93, _RGB32(8, 6, 24)

    GameHearts 6, 6, hero.life, 3
    GameText 40, 5, _TOSTR$(frames \ 60) + " s"
    MapMini 254, 6, 60, 40
    MapMiniDot hero.x, hero.y, GameColor("white")
    IF GamePaused THEN CenterText 80, "PAUSE", GameColor("yellow"), 2
END SUB

SUB StartCave
    DIM i AS LONG
    GamePause 0: GameSayOff: MapClear
    found = 0: frames = 0
    MapRow "##############################"
    MapRow "#H  .   #       .   #     b L#"
    MapRow "#  P    #  ####     #  ####  #"
    MapRow "#    .  .  #L ~~    .     #  #"
    MapRow "####  ###  #  ~~ #### ##  #  #"
    MapRow "#        .    ~  #     #     #"
    MapRow "#  ~~~  ####     #  .  ##### #"
    MapRow "#  ~~~     #  .     b        #"
    MapRow "# .   b    #  ####  ###  ~~  #"
    MapRow "#####   ####     #    #  ~~  #"
    MapRow "#L     .      b  .    #      #"
    MapRow "##############################"
    MapLayer "drops", 1.4, -1 ' water that drips nearer to the eye
    FOR i = 1 TO 9: MapRow "   '        '      '   '         '     '      ": MapRow "": NEXT
    MapLayer ""
    hero.StartAt "P", 1, "stand": hero.life = 3: hero.blink = 0: hero.h = 8
    hermit.StartAt "H", 1, "hermit"
    FOR i = 1 TO 4
        bat(i).StartAt "b", i, "bat": bat(i).vx = RandomFrom(-8, 8) / 10: bat(i).vy = .5: bat(i).isRound = -1
        IF i < 4 THEN lamp(i).StartAt "L", i, "lamp"
    NEXT
    TimerSet "talk", 240
    GameSay "Welcome, traveller. My three lanterns are lost in this dark cave. Please find them. With every one of them you will see farther.", "Hermit", "hermit"
END SUB

SUB NameScene
    DIM add AS DbQuery
    GameBack _RGB32(22, 18, 44)
    CenterText 40, "All found! Your name", GameColor("yellow")
    GameType player, 14
    CenterText 70, player + MID$("_ ", 1 + (SceneFrame \ 20) MOD 2, 1), GameColor("white"), 2
    CenterText 120, "Press Enter", GameColor("silver")
    IF (KeyPressed("enter") OR KeyPressed("pad a")) AND player <> "" AND SceneChanging = 0 THEN
        GameSaveText "player", player
        add.Prepare book, "INSERT INTO best VALUES (:name, :seconds, :day)"
        add.SetStr "name", player: add.SetNum "seconds", frames / 60: add.SetStr "day", Db_Today
        add.Exec: add.Free
        place = book.LastId
        SceneGo "best"
    END IF
END SUB

SUB BestScene
    STATIC rows(1 TO 7) AS STRING, mine AS LONG, count AS LONG
    DIM q AS DbQuery, i AS LONG
    IF SceneStarts THEN
        count = 0: mine = 0
        q.Prepare book, "SELECT rowid AS id, name, seconds, day FROM best ORDER BY seconds, rowid LIMIT 7"
        DO WHILE q.Fetch
            count = count + 1
            IF q.Num("id") = place THEN mine = count
            rows(count) = q.Str("name") + "|" + _TOSTR$(CLNG(q.Num("seconds"))) + "|" + q.Str("day")
        LOOP
        q.Free
    END IF
    GameBack _RGB32(22, 18, 44)
    CenterText 14, "BEST TIMES", GameColor("yellow"), 2
    FOR i = 1 TO count
        IF i = mine THEN TableRow i, rows(i), GameColor("yellow") ELSE TableRow i, rows(i), GameColor("white")
    NEXT
    IF count = 0 THEN CenterText 80, "Nobody has found them all yet"
    IF KeyPressed("enter") OR KeyPressed("esc") OR KeyPressed("pad a") OR MousePressed THEN SceneGo "title"
END SUB

SUB TableRow (i AS LONG, row AS STRING, ink AS _UNSIGNED LONG)
    DIM a AS LONG, b AS LONG, y AS LONG, s AS STRING
    a = INSTR(row, "|"): b = INSTR(a + 1, row, "|"): y = 36 + i * 17
    s = MID$(row, a + 1, b - a - 1) + " s"
    GameText 40, y, _TOSTR$(i) + ". " + LEFT$(row, a - 1), ink
    GameText 200 - GameTextWidth(s), y, s, ink
    GameText 216, y, MID$(row, b + 1), ink
END SUB

SUB KeyScene
    DIM k AS STRING
    GameBack _RGB32(22, 18, 44)
    GameTextBox 60, 50, 200, "The pause is now on " + KeysOf("pause") + ". Press the key that you want instead, or Esc to go back."
    k = KeyAny$
    IF k = "" OR SceneChanging <> 0 THEN EXIT SUB
    IF k <> "esc" THEN SetKeys "pause", k: KeysSave
    SceneGo "title"
END SUB

SUB Pictures
    DIM body AS STRING, img AS LONG, i AS LONG, x AS LONG
    body = "...nnnnnn...|..nnnnnnnn..|..nttttttn..|..tkttttkt..|..tttttttt..|...tttttt...|..rrrrrrrr..|.trrrrrrrrt.|.trrryyrrrt.|..rrrrrrrr.."
    PictureArt "hero", body + "|..bbb..bbb..|..kk....kk../" + body + "|..bbb..bbb..|..kk......../" + body + "|..bbb..bbb..|........kk.."
    PictureFrames "stand", "hero", "1": PictureFrames "walk", "hero", "1 2 1 3", 8
    PictureArt "hermit", "...wwwwww...|..wwwwwwww..|..wttttttw..|..tkttttkt..|..tttttttt..|..wwwwwwww..|..owwwwwwo..|.ooowwwwooo.|.oooowwoooo.|.oooooooooo.|.oooooooooo.|..oooooooo.."
    PictureArt "bat", "p..........p|pp..p..p..pp|pppppppppppp|.pppkppkppp.|..pppppppp..|....pppp..../............|....p..p....|..pppppppp..|.pppkppkppp.|pp.pppppp.pp|p...pppp...p", 9
    PictureArt "lamp", "..nn..|.nnnn.|.oyyo.|oywwyo|oywwyo|.oyyo.|.nnnn.|..nn.."
    FOR i = 1 TO 4
        img = _NEWIMAGE(16, 16, 32)
        _DEST img
        SELECT CASE i
            CASE 1: LINE (0, 0)-(15, 15), _RGB32(92, 80, 122), BF: LINE (0, 0)-(15, 2), _RGB32(134, 120, 168), BF: LINE (0, 13)-(15, 15), _RGB32(62, 52, 90), BF
            CASE 2: LINE (0, 0)-(15, 15), _RGB32(44, 104, 168), BF: LINE (2, 5)-(7, 5), _RGB32(120, 180, 226): LINE (8, 11)-(13, 11), _RGB32(120, 180, 226)
            CASE 3: FOR x = 1 TO 4: PSET (x * 3, 4 + (x * 5) MOD 9), _RGB32(112, 98, 132): NEXT
            CASE 4: LINE (8, 4)-(8, 7), _RGBA32(150, 200, 240, 150)
        END SELECT
        _DEST 0
        PictureImage MID$("rockpooldirtdrop", i * 4 - 3, 4), img
        _FREEIMAGE img
    NEXT
    MapTile "#", "rock", "solid": MapTile "~", "pool", "solid": MapTile ".", "dirt": MapTile "'", "drop"
    SparkKind "fire", "yellow orange red speed .2 .6 angle 0 spread 50 gravity -.02 life 14 26 size 2 1 fade"
    SparkKind "gold", "white yellow orange speed .5 2.4 gravity .05 life 20 45 size 2 1 trail 2"
END SUB
