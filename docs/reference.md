# Reference

Every statement and function of arcadebox. `[...]` may be left out. x and y are pixels of the
game, whatever the size of the window; speeds are pixels per frame, and there are 60 frames in
a second.

- [The window](#the-window)
- [Time](#time)
- [Scenes](#scenes)
- [Keys, mouse and game controllers](#keys-mouse-and-game-controllers)
- [Pictures](#pictures)
- [Sprites](#sprites)
- [Arrays of sprites](#arrays-of-sprites)
- [The map](#the-map)
- [Maps of Tiled](#maps-of-tiled)
- [The camera](#the-camera)
- [Text and shapes](#text-and-shapes)
- [Menus and dialogues](#menus-and-dialogues)
- [Effects](#effects)
- [Sounds](#sounds)
- [Songs](#songs)
- [The synthesizer](#the-synthesizer)
- [Tunes](#tunes)
- [Saved values](#saved-values)
- [Chance](#chance)
- [Colours](#colours)

## The window

| | |
|---|---|
| `Game title$, width, height` | opens the window. It is several times as large as the game when the screen has the room, and the user may change its size |
| `GameScale times` | before `Game`: the window is this many times as large |
| `DO WHILE GameOpen` ... `LOOP` | one turn for every frame, until the window is closed. The picture starts empty in every frame |
| `GameClose` | ends the loop |
| `GameBack ink~&` | the colour of the empty picture |
| `GameWidth`, `GameHeight` | the size of the game |
| `GameFrame` | the number of the frame |
| `GameEvery(n)` | -1 in every nth frame |
| `GameFullScreen [on]` | the full screen; 0 leaves it. F11 does it too |
| `GameWarnings [on]` | shows at the foot of the window which picture, sound, song, tune, instrument, note, key, colour or file the game asks for that is not there; each once, the first 8. Without it a wrong name does nothing (a colour is white). Call it before all else while you write the game; 0 turns it off |
| `GameDebug [on]` | shows the box of every sprite that is drawn, the frames a second, and how many sprites and sparks there are, while you write the game |
| `GameShot file$` | saves the picture of this frame, as the window shows it, to a PNG file |
| `RandomFrom(lowest, highest)` | a whole random number, both ends included |

Inside the loop the drawing statements of the language draw on the game too: `LINE`, `PSET`,
`CIRCLE`, `_PUTIMAGE`. They do not know the camera: subtract `CameraX` and `CameraY`.

## Time

| | |
|---|---|
| `GamePause [on]` | holds the sprites, their animations, sparks, timers, tweens and the music; the loop goes on, so that a menu can be drawn. `GamePause 0` goes on |
| `GamePaused` | -1 while the game is held: what the program moves itself it holds with `IF GamePaused = 0` |
| `GameSpeed speed` | .3 is slow motion, 1 as ever, 4 the most. Sounds and music keep their speed |
| `TimerSet name$, frames, [again]` | starts a timer; `again` -1 starts it again whenever it is done. The same name starts it anew. Up to 64 |
| `TimerDone(name$)` | -1 only in the frame in which it is done |
| `TimerLeft(name$)` · `TimerStop name$` | the frames that are left, 0 when it does not run; ends it |
| `TweenStart name$, from, upTo, frames, [ease$], [again]` | a value that glides from one number to another. `again` 1 starts from the beginning again, 2 goes there and back. Up to 64 |
| `TweenAt(name$)` · `TweenDone(name$)` | the value now; -1 once it has arrived |
| `GameEase(part, ease$)` | bends a part from 0 to 1: `linear`, `in` (starts slowly), `out` (ends slowly), `inout`, `back` (goes a little too far), `bounce`, `elastic` |

```basic
TweenStart "title", -20, 60, 45, "bounce"         ' before the loop
TimerSet "enemy", 90, -1

CenterText TweenAt("title"), "SPACE CATS"         ' in the loop
IF TimerDone("enemy") THEN enemies = enemies + 1
```

## Scenes

A title, a level and an end are scenes: names that the loop asks for.

| | |
|---|---|
| `SceneGo scene$, [how$], [frames]` | goes to another scene; it changes in the middle of the change, which takes 40 frames. `how$` is `fade`, `wipe`, `circle` or `cut` (at once) |
| `SceneIs(scene$)` · `SceneName$` | -1 while this scene plays; its name |
| `SceneStarts` | -1 only in its first frame: the place to set it up |
| `SceneFrame` | the number of the frame in the scene, from 1 |
| `SceneChanging` | -1 while one scene goes and the next one comes |

```basic
SceneGo "title", "cut"
DO WHILE GameOpen
    IF SceneIs("title") THEN
        CenterText 60, "PRESS ENTER"
        IF KeyPressed("start") THEN SceneGo "level"
    END IF
    IF SceneIs("level") THEN
        IF SceneStarts THEN score = 0
        GameText 4, 4, "SCORE" + STR$(score)
    END IF
LOOP
```

## Keys, mouse and game controllers

| | |
|---|---|
| `KeyHeld(name$)` | -1 while it is down |
| `KeyPressed(name$)` | -1 only in the frame in which it goes down |
| `SetKeys action$, keys$` | gives an action other keys, or makes one: `SetKeys "bomb", "b, shift, pad y"` |
| `MouseAtX`, `MouseAtY` | where the mouse is, in the world of the sprites |
| `MouseHeld([button])`, `MousePressed([button])` | 1 left, 2 right, 3 middle |
| `KeyAny$` | the name of a key or button that went down in this frame, or `""`: for a game that asks for its keys |
| `KeysOf$(action$)` | the keys that an action has now, as `SetKeys` takes them |
| `KeysSave` · `KeysLoad` | keeps the keys of all `SetKeys` for the next time; takes them again, -1 when there were some. Call `KeysLoad` after `Game` and the `SetKeys` of the game |
| `GameControllers` | how many controllers there are, up to 4 |
| `GameType text$, [most]` | adds what is typed to a text, Thai too, up to `most` letters (20); Backspace takes the last one away |

Names:

- Actions: `left` `right` `up` `down` `jump` `fire` `start`. They answer to the arrow keys or
  W A S D, to Space and to the controller. `left2`, `jump2` and so on are the second player, with
  W A S D and the second controller; a game that asks for them leaves the arrows to the first.
- Keys: `a` to `z`, `0` to `9`, `space` `enter` `esc` `tab` `backspace` `shift` `ctrl` `alt`
  `home` `end` `pgup` `pgdn` `insert` `delete`, `f1` to `f12`, `arrowleft` `arrowright`
  `arrowup` `arrowdown`. With the Thai keyboard a letter is the Latin one on the same key, but
  the system does not say when it goes up: a key that is held counts for a tenth of a second, and
  again once the keyboard repeats it. The arrows and Space are the same with every keyboard.
- Controller: `pad left` `pad right` `pad up` `pad down` (cross or stick), `pad a` `pad b`
  `pad x` `pad y` `pad l` `pad r` `pad start` `pad back`. `pad2 a` is the second controller.

## Pictures

Every picture has a name, which sprites and tiles use.

| | |
|---|---|
| `PictureArt name$, art$, [speed]` | drawn with letters: `\|` starts the next row and `/` the next frame, of which `speed` play in a second (8) |
| `PictureInk letter$, ink~&` | the colour of a letter in the `PictureArt` statements after it |
| `PictureFile name$, file$, [frames], [speed]` | from a PNG, JPEG, BMP or GIF file, with the frames side by side. Without the file it is a pink box, so the game still runs |
| `PictureSheet name$, file$, cellWidth, cellHeight, first, [frames], [speed]` | from a sheet of equal cells, counted from 1, row by row. Pictures cut from the same file one after the other read it once |
| `PictureImage name$, image&, [frames], [speed]` | from an image of the program (`_NEWIMAGE`). It is copied |
| `PictureFrames name$, from$, frames$, [speed]` | an animation of frames of another picture, in any order: `PictureFrames "walk", "hero", "1 2 3 2"` |
| `PictureWidth(name$)`, `PictureHeight(name$)` | the size of one frame; 0 when there is no such picture |
| `GamePicture name$, x, y, [size]` | draws one without a sprite, its top left corner at x, y of the window |
| `Backdrop name$, [speed], [drift], [fill], [upSpeed], [lift]` | repeats a picture across the foot of the window; call it before the rest. It moves `speed` times as fast as the camera (.5 looks far away) and `drift` pixels per frame by itself. `fill` -1 repeats it upwards too. `upSpeed` is the same up and down, and `lift` puts it so many pixels higher |

The letters:

| | | | |
|---|---|---|---|
| `.` or space: nothing | `k` black | `w` white | `r` red |
| `o` orange | `y` yellow | `l` lime | `g` green |
| `c` cyan | `a` sky | `b` blue | `p` purple |
| `m` pink | `n` brown | `t` tan | `d` grey |
| `s` silver | a capital letter is the darker colour | | |

## Sprites

`DIM hero AS Sprite`. x and y are the middle of the picture. A sprite without a picture, or a
hidden one, is not drawn and touches nothing.

| Field | |
|---|---|
| `x`, `y` | where it is |
| `vx`, `vy` | its speed, for `Move` |
| `pic` | the name of its picture: `hero.pic = "run"` |
| `turn` | degrees clockwise; pictures point up at 0 |
| `size` | 2 is twice as large |
| `flip` | -1: mirrored |
| `hidden` | -1: not in the game |
| `blink` | how many frames it still blinks |
| `frame` | the frame that is shown, from 1; 0 plays the animation |
| `w`, `h` | the box that touches; 0 is what is drawn of the picture |
| `onGround`, `hitWall`, `hitTop` | set when it moves: -1 on the ground; -1 a wall on the left, 1 on the right; -1 a ceiling |
| `isRound` | -1: it touches as a circle |
| `isTilted` | -1: its box is turned as the sprite is |
| `life` | for the program; `Hurt` takes some away |
| `kind`, `timer` | for the program; arcadebox does not use them |

| Method | |
|---|---|
| `Place x, y, [picture$]` | puts it there and shows it |
| `StartAt letter$, [nth], [picture$]` | puts it on the nth tile of the map with this letter |
| `Hide` · `IsShown` | out of the game until `Place` or `StartAt` |
| `Draw` | |
| `Move` | moves it by `vx`, `vy`; solid tiles stop it |
| `MoveByKeys speed, [player]` | in all directions, with the keys |
| `WalkAndJump speed, jump, [gravity], [player]` | runs and jumps. `jump` 5 is about 50 pixels high; a short press jumps lower. `gravity` is .25 |
| `Forward speed` | moves it where it points |
| `TurnTo x, y, [most]` | turns it towards a point, at most `most` degrees |
| `GoTo x, y, speed` | straight towards a point |
| `FindWay x, y, speed, [across], [avoid$]` | towards a point by the shortest way around the solid tiles. Any number of sprites may go to up to 16 places at once quickly. `across` -1 also goes across from tile to tile, and tiles with a letter of `avoid$` are walls to it |
| `BounceInside` | moves it by `vx`, `vy`, through tiles, and sends it back at the edge: no `Move` beside it |
| `KeepInside` · `WrapAround` · `IsOutside` | the edge is that of the map, or of the window when there is no map |
| `Touches(other)` | -1 when the boxes of the two touch |
| `TouchesAny(others())` | the index of the first one it touches, or 0 |
| `IsAt(x, y)` | -1 when the point is on it |
| `TouchesTile(letters$)` | -1 when it touches a tile with one of these letters |
| `TakesTile(letters$)` | the same, and the tile is taken off the map |
| `DistanceTo(other)` | from middle to middle |
| `PlayOnce picture$, [after$]` | plays the frames of a picture once; then the sprite has the picture `after$`, or stays on the last frame |
| `IsPlaying` · `PlayEnded` | -1 while it plays; -1 only in the frame in which it has ended |
| `FrameNow` · `FrameStarts(n)` | the frame that is shown; -1 only when the animation comes to frame n: for the sound of a step |
| `Fall [gravity], [bounce], [friction]` | moves it as a thing with weight (.25, 0, 0): `bounce` is the part of the speed it keeps when it meets a solid tile, `friction` the part it loses on the ground in a frame |
| `BounceOff(other, [bounce], [fixed])` | pushes two that touch apart and changes their speeds as balls do, larger ones are heavier; `fixed` -1: the other one stays. -1 when they touched |
| `StandsOn(other)` | -1 when it stands on another one, a lift, which then carries it. After both have moved |
| `Hurt([amount], [frames])` | takes 1 off `life` and lets it blink for 60 frames, in which it cannot be hurt. -1 when it was hurt |
| `DrawLife most, [ink~&]` | a small bar over it for its `life` |
| `CanSee(other)` | -1 when no solid tile is between the two |
| `StepsTo(x, y, [avoid$])` | how many tiles `FindWay` goes to a point; -1 when there is no way |
| `StartAtObject name$, [nth], [picture$]` · `IsIn(object)` | for [maps of Tiled](#maps-of-tiled) |

A method without brackets whose first number starts with a dot does not compile in QBNex 2.7.0:
write `ball.Fall 0.25`, not `ball.Fall .25`.

## Arrays of sprites

For shots, enemies and the like: `DIM shot(1 TO 20) AS Sprite`. The arrays start at 1.

| | |
|---|---|
| `SpareSprite(all())` | the index of one that is not in the game, or 0 |
| `CountSprites(all())` | how many are in the game |
| `DrawSprites all(), [byFoot]` | draws them; `byFoot` -1 draws those that stand lower later, in front of the others, for games seen from above |
| `FlySprites all()` | moves them by `vx`, `vy` through walls, and hides those that have left |
| `NextTouch(first(), second(), [after])` | the next two sprites of two arrays that touch, as a number, after the one numbered `after`; 0 when there are no more |
| `TouchFirst` · `TouchSecond` | which two they are |
| `SpreadSprites all()` | pushes those that touch each other apart, so that a crowd does not stand on one spot |
| `SpriteOnLine(all(), x1, y1, x2, y2)` | the index of the first one on a line, or 0: for a shot that is there at once |

```basic
n = NextTouch(shot(), enemy())
DO WHILE n
    shot(TouchFirst).Hide: enemy(TouchSecond).Hide
    n = NextTouch(shot(), enemy(), n)
LOOP
```

## The map

| | |
|---|---|
| `MapTile letter$, picture$, [kind$]` | what a letter looks like. `"solid"` stops sprites; `"ledge"` is ground that `Move` and `WalkAndJump` land on and jump through from below. The first tile with a picture gives the size of all, also of rows that are there already |
| `MapRow row$` | adds a row, one letter for each tile; `\|` starts another row |
| `MapLoad(file$)` | reads the map from a text file; -1 when it could |
| `MapClear` | takes all rows away, for the next level; the tiles stay |
| `MapDraw` | draws what the camera sees |
| `MapAt$(x, y)` | the letter at a point, `""` outside |
| `MapPut x, y, letter$` | puts another letter there; a space takes the tile away |
| `MapCount(letter$)` | how many tiles have this letter |
| `MapWidth`, `MapHeight` | in pixels |
| `MapLayer name$, [speed], [front]` | the rows after it go to another layer, which is only seen. It moves `speed` times as fast as the camera (1). `MapDraw` draws it behind the map, or with `front` -1 `MapDrawFront` before it. `MapLayer ""` goes back to the map |
| `MapLayerShow name$, [on]` | shows a layer; 0 hides it |
| `MapDrawFront` | draws the layers in front; call it after the sprites |
| `MapHits(x1, y1, x2, y2)` · `MapHitX` · `MapHitY` | -1 when a solid tile is on the line, and where the line meets it |
| `MapMini x, y, width, height, [back~&]` | the whole map in small, at x, y of the window |
| `MapMiniDot x, y, ink~&, [size]` | a dot on it for a point of the world |

A letter without a `MapTile` is a mark that is not seen: `MapRow "#  P  #"`, then
`hero.StartAt "P"`.

Slopes are kinds of `MapTile` too: `"slope up"` is higher on the right, `"slope down"` on the
left, and `"slope 0 50"` gives the height of the left and the right side in hundredths of a tile.
`Move`, `WalkAndJump` and `Fall` walk over them.

## Maps of Tiled

[Tiled](https://www.mapeditor.org) is a free editor for maps. The module `arcadebox_tiled`, which is
in the same package, reads them; only the games that import it carry it:

```basic
'$IMPORT:'arcadebox'
'$IMPORT:'arcadebox_tiled'
```

| | |
|---|---|
| `MapTiled(file$)` | reads a `.tmj`, `.json` or `.tmx` file instead of the map there is; -1 when it could |
| `MapProblem$` | why it could not |
| `MapProperty$(name$)` | a custom property of the map |
| `MapObjects([name$])` | how many objects have this name or class |
| `hero.StartAtObject name$, [nth], [picture$]` | puts a sprite in the middle of an object; a tile that was put in as an object gives its picture too |

- The map is orthogonal with square tiles, not infinite, up to 4 million tiles, with up to 24
  layers. The tiles are written as CSV, XML or Base64, not packed or packed with zlib or gzip;
  Zstandard cannot be read. Templates have to be detached.
- Tilesets may be in the map or in `.tsx` and `.tsj` files. Files are found from the folder of the
  map; an absolute path is refused.
- Turned and mirrored tiles, animated tiles, groups, offsets, opacity, parallax factors and image
  layers are drawn as in the editor. Tints are not.
- A tile with the class `solid`, `ledge` or `slope up` (any kind of `MapTile`) is of that kind, and
  so are all tiles of a layer with this class. A custom property `letter` of a tile gives it a
  letter for `TouchesTile`, `TakesTile`, `MapAt$` and `MapCount`.
- A layer with the class `front` is drawn by `MapDrawFront`, all others by `MapDraw`.

`DIM door AS MapObject` is an object of the map:

| | |
|---|---|
| `Find(name$, [nth])` | fills it in with the nth object of this name or class (`""`: any); -1 when there is one |
| `name`, `kind`, `layer` | its name, its class (or that of its tile) and its layer |
| `x`, `y`, `w`, `h`, `turn` | its upper left corner in the world, its size, and degrees clockwise |
| `shape` | `box` `ellipse` `point` `polygon` `line` `text` or `tile` |
| `pic`, `text`, `hidden` | the picture of a tile, the text of a text, -1 when it is hidden in the editor |
| `Value$(property$)` | a custom property |
| `PointCount` · `PointX(n)` · `PointY(n)` | the points of a polygon or a line in the world |
| `hero.IsIn(door)` | -1 when a sprite touches its box |

```basic
DIM door AS MapObject
IF MapTiled("cave.tmj") = 0 THEN PRINT MapProblem$: END
hero.StartAtObject "start", 1, "hero"
IF door.Find("door") THEN
    IF hero.IsIn(door) THEN PRINT "to "; door.Value$("to")
END IF
```

## The camera

| | |
|---|---|
| `CameraFollow sprite, [part]` | keeps it in the middle, inside the map. Before anything is drawn. `part` .1 lets the camera glide a tenth of the way in every frame |
| `CameraAt x, y` | looks at a point |
| `CameraX`, `CameraY` | the point of the world in the top left corner |
| `CameraShake frames` | |

## Text and shapes

| | |
|---|---|
| `GameText x, y, text$, [ink~&], [size]` | at x, y of the window; the camera does not move it. Size 1 is 8 pixels high |
| `CenterText y, text$, [ink~&], [size]` | in the middle |
| `GameTextWidth(text$, [size])` | |
| `GameTextBox x, y, width, text$, [ink~&], [size]` | several lines, none wider than `width`. A line ends at a space, in Thai between two syllables, and at `\|` or `CHR$(10)`; a Thai text with zero width spaces ends its lines only at them |
| `GameWords$(text$)` | of the module `arcadebox_thai`: the text with zero width spaces between its Thai words |
| `GameTextLines(text$, width, [size])` | how many lines that makes. They are 12 pixels apart, 14 when there are other letters than English |
| `GameFont file$` | a TrueType font for all text; `""` goes back |
| `GameBar x, y, width, height, part, ink~&` | a bar for health or time at x, y of the window; `part` is from 0 to 1 |
| `GameHearts x, y, now, most, [full$], [empty$]` | a row of hearts for the lives, or of two pictures |
| `GameBox x, y, width, height, ink~&` | a filled box in the world |
| `GameBall x, y, radius, ink~&` | a filled circle in the world |

English is drawn in the 8x8 letters. Any other text, Thai for example, is UTF-8, drawn in a
font of the computer, sharp and over everything else. On Linux, Thai needs a Thai font such as
`fonts-noto-core` or `fonts-thai-tlwg`.

## Menus and dialogues

| | |
|---|---|
| `GameMenu(options$, y, [ink~&], [size])` | shows the lines `"Start\|Sound\|End"` in the middle. Up and down, a controller or the mouse choose; Enter, Space, the A button or a click give the number of the line in this one frame, 0 in all others |
| `GameMenuAt` · `GameMenuTurn` | the line that is marked; -1 or 1 when left or right was pressed, to change its value |
| `GameSay text$, [who$], [picture$]` | says a text in a box at the foot of the window, letter after letter. Enter, Space, the A button or a click go on; long texts have pages, and up to 32 texts wait for each other |
| `GameSaying` · `GameSayOff` | -1 while there is a text; takes all away |
| `GameSayLook back~&, [ink~&], [speed], [sound$], [top]` | the colours, letters a second (30; 0 all at once), a sound for the letters, and `top` -1 for the head of the window |

```basic
GameSay "สวัสดีนักเดินทาง ไปทางไหนดี", "Mira"     ' once
IF GameSaying = 0 THEN hero.MoveByKeys 2          ' in the loop

IF GamePaused THEN
    SELECT CASE GameMenu("Go on|Volume" + STR$(loud) + "|Leave", 60)
        CASE 1: GamePause 0
        CASE 3: GameClose
    END SELECT
    IF GameMenuAt = 2 THEN loud = loud + GameMenuTurn: GameVolume loud / 10
END IF
```

Without more a line of Thai ends between two syllables. To end it between words, import
`arcadebox_thai` too, which asks the word list of
[siamtext](https://github.com/thirawat27/siamtext):

```basic
'$IMPORT:'arcadebox_thai'
GameSay GameWords("สวัสดีนักเดินทาง โคมไฟสามดวงของข้าหายไปในถ้ำมืดแห่งนี้")
```

## Effects

| | |
|---|---|
| `Burst x, y, ink~&, [count]` | throws sparks (16) |
| `PopText x, y, text$, [ink~&]` | a text that rises and goes away |
| `PlayPicture name$, x, y` | plays the frames of a picture once |
| `SparkKind name$, words$` | describes sparks in words (below); the same name again changes them. Up to 32 |
| `Sparks kind$, x, y, [count]` | throws some (1). In every frame it is a fire or rain; `count` .2 throws one in every fifth frame |
| `GameFlash [ink~&], [frames]` | the whole picture in one colour, white, which goes away in 12 frames |
| `GameTint ink~&, [part]` | colours all that is drawn so far: `part` .3 of blue for the night |
| `GameLight x, y, radius, [part]` | a light in the world for the next `GameDark`, up to 64 |
| `GameDark [part], [ink~&]` | makes all that is drawn so far dark but for the lights: 1 is black, .5 dusk (.85). What is drawn after it stays bright |

`Burst`, `PopText`, `PlayPicture` and `Sparks` are in the world, and go on by themselves.

The words of `SparkKind`, all of which may be left out:

| | |
|---|---|
| `red` `#FF8000` ... | up to 8 colours, one after the other over its life; dark red is `dark-red` |
| `speed a b` | pixels per frame, any from a to b (.3 2) |
| `angle a` `spread s` | where they fly: 0 is up, 90 right (0), within s degrees around it (360) |
| `gravity g` | the pull downwards (.08); smoke rises with less than 0 |
| `drag d` | the part of the speed they lose in every frame (0) |
| `life a b` | frames they live, any from a to b (18 38) |
| `size a b` | pixels at the start and at the end (2 1) |
| `fade` | they grow pale |
| `trail t` | a line behind them, t frames of their way long |
| `area w h` | they start anywhere in a box of this size |
| `picture name` | a picture instead of a dot, whose frames play once |

```basic
SparkKind "fire", "yellow orange red speed .3 1 angle 0 spread 40 gravity -.02 size 3 1 fade"
Sparks "fire", 80, 100                            ' in the loop
GameLight 80, 100, 50
GameDark .9
```

## Sounds

| | |
|---|---|
| `GameSound sound$, [volume]` | `coin` `jump` `shoot` `hit` `boom` `power` `lose` `click` `step` need no file. A sound of `SoundMake` or an `Instrument` plays with its name, also instead of one of these; otherwise a WAV, OGG, MP3 or FLAC file |
| `GameMusic file$, [volume]` | plays it again and again, instead of the music that plays. The same file again goes on |
| `GameMusicOff` | stops the music: a file, a song or a tune |
| `GameVolume volume` | of everything, from 0 to 1 |
| `GameSoundAt sound$, x, y, [volume]` | a sound at a point of the world: on the left or the right as the camera sees it, and softer the farther it is out of the window |
| `GameMusicFade music$, [frames], [volume]` | goes over from the music that plays to a file or a song in 120 frames; `""` fades to silence |

## Songs

Music written as notes, without a file. A song has a name and one or more tracks that play
together.

| | |
|---|---|
| `SongTrack name$, wave$, notes$, [volume]` | adds a track to the song. `wave$` is `square`, `pulse` (thinner), `triangle` (for a bass), `sine` (soft), `noise` or `drums`; `volume` is from 0 to 1 |
| `GameSong name$, [tempo], [volume], [again]` | plays it as the music, `tempo` beats a minute (120), at `volume` .6, again and again; `again` 0 plays it once. The same song again goes on |
| `SongClear name$` | takes its tracks away, to write it anew or to make room for another song |
| `SongSave name$, file$, [tempo]` | writes it to a WAV file as `GameSong` plays it once |

`GameMusicOff` stops it, `GameVolume` counts for it, and `GameSound` plays over it. There is one
music at a time: `GameSong` ends the file of `GameMusic` or a tune of `TunePlay`, and the other way
round.

The notes:

| | |
|---|---|
| `C4` `F#4` `Bb3` | a note from `C` to `B`, with `#` or `b`, and its octave from 0 to 8. `C4` is the middle C of a piano |
| `E` | without a number: the octave of the note before, 4 at the start |
| `-` | the note before goes on |
| `.` | a silence |
| `k` `s` `h` | bass drum, snare drum, hi-hat, in a track of any wave |
| `C4:2` `.:4` `k:.5` | a length, up to 64 |

Each of them is half a beat long, or that many times as long with a number after a colon. Spaces, commas
and `|` are only for the eye. What cannot be read is a silence, and a wave that is not known is
`square`. A track that is shorter than the others starts again until they end: one bar of drums
is enough for a song.

```basic
SongTrack "boss", "square", "A4 A C5 A4 D5 - C5 A4"
SongTrack "boss", "triangle", "A2 - A3 -"
SongTrack "boss", "drums", "k h s h"
GameSong "boss", 170
```

A song is worked out when it first plays at a tempo, which takes a small part of a second, and
the system plays it from then on: a slow frame does not disturb it. There may be 32 songs with
128 tracks in all, and a song may be five minutes long.

## The synthesizer

Sounds worked out sample by sample while the game runs: instruments, notes played now, and sound
effects made from numbers. Everything of it can also be written to a WAV file, the same file
every time.

| | |
|---|---|
| `Instrument name$, words$` | an instrument, written as words (below). The same name again changes it |
| `InstrumentText$(name$)` | its words again, all that is not as without them; `""` when there is none |
| `SynthNote channel, note$, [instrument$], [seconds], [volume]` | plays a note now on a channel from 1 to 8, which ends the note it played. `note$` is `C4`, `F#3`, `Bb2` or a number of half tones (69 is A4). Without an instrument it is the one before on this channel, `square` at first; `seconds` as long as the instrument says, -1 until `SynthOff` |
| `SynthOff [channel]` | lets the note go, which dies away as its instrument says; without a channel all 8 |
| `SoundMake name$, kind$, [seed]` | makes a sound effect as an instrument: `jump` `coin` `laser` `explosion` `hit` `powerup` or `random`. Seed 0 is the plain one of its kind; any other seed is another one, always the same for the same seed. `GameSound name$` plays it |
| `SoundSave name$, file$` | writes an instrument at its note and length to a WAV file |

```basic
Instrument "lead", "pulse attack .01 decay .1 sustain .6 release .2 vibrato .2 5"
SynthNote 1, "E5", "lead"

SoundMake "zap", "laser", 7               ' a laser, the 7th of its kind
GameSound "zap"
PRINT InstrumentText$("zap")              ' square duty .501 attack 0 decay .198 ...
```

The words of an instrument, in any order after its oscillators:

| | |
|---|---|
| `square` `triangle` `saw` `sine` `noise` | an oscillator; up to 4 sound together. `pulse` is a square of duty .25. The words after one until the next are its own: |
| `duty d` | the part of a square wave that is up (.5) |
| `tune t` | half tones above the note: -12 is an octave lower |
| `mix m` | how loud it is beside the others (1) |
| `attack a` `decay d` `sustain s` `release r` | the envelope: seconds up to the top (.005), seconds down to the level `s` from 0 to 1 that is held (1), seconds to silence once the note is let go (.05). `sustain 0` ends the sound after the decay |
| `vibrato depth speed` | the pitch goes `depth` half tones up and down, `speed` times a second (6) |
| `slide s` | the pitch goes `s` half tones a second up, or down when it is less than 0 |
| `curve c` | the slide changes by `c` half tones a second, every second |
| `arp 0 4 7` | half tones over the note, one after the other, `arpspeed n` of them a second (20) |
| `jump h t` | the note goes `h` half tones up after `t` seconds |
| `repeat t` | slide, curve, arp and jump start again every `t` seconds |
| `sweep s` | the duty of the square waves changes by `s` a second |
| `filter hz` | a low-pass filter: only what is below `hz` comes through |
| `lowest hz` | the sound ends when its pitch slides below `hz` |
| `volume v` | from 0 to 1 (.5) |
| `note n` `length t` | the note and the seconds it is held when the instrument plays as a sound, with `GameSound` and `SoundSave`: A4 and .25. With `sustain 0` it is held until its decay has ended |

Without an oscillator it is a square wave; a word that is not known is passed over. `square`
`pulse` `triangle` `saw` `sine` and `noise` are instruments without `Instrument`, and `kick`
`snare` and `hat` are drums. There may be 64 instruments of your own beside these.

## Tunes

Songs of a tracker: patterns of rows, each row a step for up to 8 channels, played in an order.
A tune plays in the background, a little of it in every frame of `GameOpen`, and every effect
of a row is worked out sample by sample, so a tune also goes to a WAV file.

| | |
|---|---|
| `TunePattern tune$, pattern, rows$` | adds rows to a pattern of a tune, a number from 1 to 32767. `/` or a line end starts the next row, `\|` the next channel |
| `TuneTempo tune$, tempo, [speed]` | `tempo` beats a minute (120), `speed` rows a beat (4) |
| `TuneOrder tune$, order$, [loopTo]` | the order of the patterns: `"1 1 2 3"`. At its end the tune goes on at place `loopTo` (1); 0 ends it. Without an order the patterns play in the order they were made |
| `TuneLoad tune$, text$` | a whole tune from a text (below) |
| `TuneFile(tune$, file$)` | the same from a text file; -1 when there was the file |
| `TuneMML tune$, mml$` | a whole tune written in MML (below) |
| `TuneClear tune$` | takes everything of it away, and makes room for another tune |
| `TunePlay tune$, [volume], [again]` | plays it as the music, at `volume` .6, again and again; `again` 0 plays it once |
| `TunePause [on]` | holds the tune where it is; `TunePause 0` goes on |
| `TuneStop` | |
| `TuneVolume volume` | of the tune that plays, from 0 to 1 |
| `TunePlaying` | -1 while a tune plays and is not held |
| `TuneSave tune$, file$, [volume]` | writes it to a WAV file as `TunePlay` plays it at this volume (.6): once through its order, until it would loop, and the notes die away |

A channel of a row is `note [instrument] [volume] [effect]`:

| | |
|---|---|
| `C4` `F#3` `Bb2` | a note, which ends the one before on the channel |
| `-` or nothing | nothing new: the note goes on |
| `.` or `off` | the note is let go |
| `k` `s` `h` | kick, snare, hat |
| `lead` | the instrument, for this channel from now on; `square` at first |
| `0` to `100` | the volume of the channel from now on (100); a number alone changes only the volume |
| `a37` | arpeggio: the note, 3 and 7 half tones over it, 60 steps a second |
| `u2` `d2` | the note slides up or down 2 half tones a beat |
| `g4` | the note that sounds glides to the note of this row, 4 half tones a beat |
| `v5` | vibrato of .5 half tones |
| `t140` `s2` | the tempo, and the speed (rows a beat), from now on |
| `j1` | after this row the tune goes on at place 1 of the order |

The effects `a` `u` `d` `g` `v` last for their row.

```basic
Instrument "lead", "pulse release .1"
Instrument "bass", "triangle release .05"
TuneTempo "level", 140
'                       lead              bass         drums
TunePattern "level", 1, "E5 lead        | C3 bass    | k / - | . | h / G5 | C3 | s / - | . | h"
TunePattern "level", 1, "C6 g6          | G2         | k / - | . | h / B5 | G2 | s / . | . | h"
TunePattern "level", 2, "A5 lead 70 v5  | A2 bass 80 | k / - | . | h / - | A2 | s / . | . | s"
TuneOrder "level", "1 1 2"
TunePlay "level"
```

A tune as a text, a statement in every line; `'` starts a remark:

```text
tempo 140 4
instrument lead pulse release .1
instrument bass triangle release .05
pattern 1
E5 lead | C3 bass | k
- | . | h
order 1 1 2
loop 1
```

`tempo` may give the speed after it; `speed`, `pattern`, `order` and `loop` are lines of their
own, `instrument` is followed by its name and its words, and any other line is a row of the
pattern before. `mml` followed by MML is the whole tune in MML.

MML, a channel for every part between commas:

| | |
|---|---|
| `c` `d` `e` `f` `g` `a` `b` | a note; `+` or `#` after it is a half tone higher, `-` lower. Then its length: `4` a quarter, `8` an eighth, `16`; and points: `c4.` |
| `r` | a silence, with a length as a note |
| `o4` `>` `<` | the octave, one higher, one lower |
| `l8` | the length of notes without one |
| `t120` | beats (quarter notes) a minute |
| `v12` | the volume, 0 to 15 |
| `@lead` | the instrument, with a space after its name |
| `&` | the note after it goes on instead of starting again: `c4&c8` |

```basic
TuneMML "theme", "t140 @lead o5 l8 e g >c4 <b a g4 e d e f e d c2, @bass o3 l4 c g a e f c g c"
```

A tune of MML is one pattern whose rows are as short as its shortest step needs, and it loops
as a tune does, from its first tempo, volumes and instruments again. There may be 16 tunes with
256 patterns in all, and a pattern may have 20000 rows. `GameMusicOff` stops a tune too,
`GameVolume` counts for it and for `SynthNote`, and the sounds of `GameSound` play over it.

## Saved values

| | |
|---|---|
| `GameSave key$, value` | keeps a number, for this user and this title of the game. The key and the title may be any text |
| `GameLoad(key$, [otherwise])` | gives it back, or `otherwise` (0) when there is none |
| `GameSaveText key$, text$` · `GameLoadText$(key$, [otherwise$])` | the same for a text |
| `GameSlot slot` | `GameSave` and `GameLoad` mean this saved game from now on: 1, 2, 3 ...; 0 is the place without slots |
| `GameSlotUsed(slot)` · `GameSlotClear slot` | -1 when something was saved in it; takes all of it away |
| `HighScoreAdd(score, name$, [table$])` | puts a score into the table of the best, which is kept, and gives its place from 1 to 10, or 0. A game may have several tables |
| `HighScorePlace(score, [table$])` | the place it would have, to ask for a name first |
| `HighScoreValue(place, [table$])` · `HighScoreName$(place, [table$])` | what is at a place |
| `HighScoreDraw y, [mark], [ink~&], [table$]` | draws the table, the place `mark` in a colour |
| `HighScoreClear [table$]` | empties it |

## Chance

| | |
|---|---|
| `RandomFrom(lowest, highest)` | a whole number, both ends included |
| `RandomChance(percent)` | -1 in so many of 100 cases |
| `RandomPick$(words$)` | one of the words of `"left\|right\|up"` |
| `RandomSeed seed` | from now on these three give the same numbers for the same seed, for levels made by chance; 0 ends it |
| `GameNoise(x, [y], [detail], [seed])` | smooth chance for hills, clouds and caves: from 0 to 1 for every point, near ones alike and always the same. Whole numbers are a hill apart, and `detail` up to 8 adds finer ones |

```basic
RandomSeed 7
FOR x = 1 TO 40
    height = INT(GameNoise(x / 8, 0, 3, 7) * 10)
    GameBox x * 8, 100 - height * 8, 8, height * 8, GameColor("green")
NEXT
```

## Colours

`GameColor(colour$)` gives `black` `white` `red` `orange` `yellow` `lime` `green` `cyan` `sky`
`blue` `purple` `pink` `brown` `tan` `grey` `silver`, each also with `dark ` before it, or
`#RRGGBB`. `_RGB32` works everywhere too.
