# arcadebox

2D games for [QBNex](https://github.com/thirawat27/QBNex) as plain BASIC statements: sprites,
animation, tile maps, a camera, keys and game controllers, sounds, songs, a synthesizer and the
tunes of a tracker, effects and saved scores. Written entirely in QBNex BASIC, with no native
library, the same on Windows, Linux and macOS.

[ภาษาไทย](README.th.md)

<p align="center"><img src="docs/images/showcase.gif" width="640" alt="The scenes of the showcase example"></p>

```basic
'$IMPORT:'arcadebox'

Game "Coins", 160, 120
PictureArt "cat", "o....o..|oo..oo..|oooooo..|okokoo.o|oooooo.o|.ooooooo|.oooooo.|.o.oo.o."
PictureArt "coin", ".yyyy.|yywyyy|ywyyyY|yyyyyY|yyyyYY|.yyYY."

DIM cat AS Sprite, coin AS Sprite
cat.Place 80, 60, "cat"
coin.Place 30, 30, "coin"

DO WHILE GameOpen
    cat.MoveByKeys 1.5
    IF cat.Touches(coin) THEN
        score = score + 1
        GameSound "coin"
        coin.Place RandomFrom(10, 150), RandomFrom(20, 110)
    END IF
    coin.Draw
    cat.Draw
    GameText 4, 4, "Coins" + STR$(score)
LOOP
SYSTEM
```

That is a whole game: no picture file, no sound file and nothing to set up. The loop runs 60
times a second. The arrow keys, W A S D and a game controller all move the cat, and the window
is scaled by itself (F11 is the full screen).

## Install

```sh
qbit install arcadebox          # from the registry
qbit install ./arcadebox        # or from a copy of this repository
```

`qbit update arcadebox` gets a newer version. More packages:
[qbit registry](https://github.com/thirawat27/qbit-registry).

## Showcase

[`examples/showcase.bas`](examples/showcase.bas) shows everything, one scene after the other,
and plays by itself. Left and right change the scene, and the mouse joins in.

```sh
qb run examples/showcase.bas
```

<table align="center">
  <tr>
    <td width="50%" align="center"><img src="docs/images/sprites.png" width="100%" alt="Hundreds of sprites"><br><b>Sprites</b><br>Hundreds at once</td>
    <td width="50%" align="center"><img src="docs/images/rockets.png" width="100%" alt="Rockets that follow a goal"><br><b>Turn and follow</b><br>Any angle, any size</td>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="docs/images/worlds.png" width="100%" alt="A world of tiles with hills behind it"><br><b>Worlds</b><br>Tiles, a camera and jumps</td>
    <td width="50%" align="center"><img src="docs/images/way.png" width="100%" alt="Ghosts in a maze"><br><b>Shortest way</b><br>Enemies that go round the walls</td>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="docs/images/effects.png" width="100%" alt="Fireworks"><br><b>Effects</b><br>Sparks, flashes, texts, a shake</td>
    <td width="50%" align="center"><img src="docs/images/sounds.png" width="100%" alt="The built-in sounds"><br><b>Sounds</b><br>Nine of them without a file</td>
  </tr>
</table>

## Games

<table align="center">
  <tr>
    <td width="33%" align="center"><img src="docs/images/platform.png" width="100%" alt="platform"><br><b><a href="examples/platform.bas">platform</a></b><br>Run, jump and take the coins</td>
    <td width="33%" align="center"><img src="docs/images/shooter.png" width="100%" alt="shooter"><br><b><a href="examples/shooter.bas">shooter</a></b><br>Waves, lives and a best score</td>
    <td width="33%" align="center"><img src="docs/images/maze.png" width="100%" alt="maze"><br><b><a href="examples/maze.bas">maze</a></b><br>Two players against two ghosts</td>
  </tr>
  <tr>
    <td width="33%" align="center"><img src="docs/images/music.png" width="100%" alt="music"><br><b><a href="examples/music.bas">music</a></b><br>A tune, sounds made from numbers, and a piano on the keys</td>
    <td width="33%" align="center"><img src="docs/images/songs.png" width="100%" alt="songs"><br><b><a href="examples/songs.bas">songs</a></b><br>Three songs that keep their speed in slow motion</td>
    <td width="33%" align="center"><img src="docs/images/quest.png" width="100%" alt="quest"><br><b><a href="examples/quest.bas">quest</a></b><br>A cave with dialogues, light and best times</td>
  </tr>
</table>

## The statements

The ones that games use most. [docs/reference.md](docs/reference.md) has all of them.

| | |
|---|---|
| `Game "Title", 320, 180` | opens the window, in pixels of the game |
| `DO WHILE GameOpen` ... `LOOP` | one turn for every frame |
| `PictureArt "heart", ".r.r.\|rrrrr\|.rrr.\|..r.."` | a picture drawn with letters; `/` starts the next frame |
| `PictureFile "hero", "hero.png", 4` | a picture from a file, here with 4 frames |
| `DIM hero AS Sprite` | a thing in the game: `x`, `y`, `vx`, `vy`, `pic`, `turn`, `size`, `flip` ... |
| `hero.Place 80, 60, "hero"` · `hero.Draw` · `hero.Hide` | |
| `hero.MoveByKeys 2` | in all directions, seen from above |
| `hero.WalkAndJump 1.6, 5` | a hero of a jumping game, with gravity |
| `ghost.FindWay hero.x, hero.y, 1` | the shortest way around the walls |
| `hero.Touches(ghost)` · `hero.TouchesAny(ghost())` | |
| `MapTile "#", "wall", "solid"` · `MapRow "#..#"` · `MapDraw` | a world of tiles |
| `hero.TakesTile("o")` | takes a coin off the map |
| `CameraFollow hero` · `CameraShake 10` | |
| `KeyHeld("left")` · `KeyPressed("fire")` · `MousePressed` | |
| `GameText 4, 4, "Score"` · `CenterText 60, "READY"` | Thai is drawn as it is |
| `GameSound "jump"` · `GameMusic "song.ogg"` | |
| `SongTrack "level", "square", "C4 E4 G4 C5"` · `GameSong "level", 120` | a song written as notes |
| `SoundMake "zap", "laser", 7` · `GameSound "zap"` | a sound effect made from numbers |
| `TunePattern "level", 1, "E5 lead \| C3 bass \| k"` · `TunePlay "level"` | a tune of a tracker, in the background |
| `Burst x, y, GameColor("red")` · `PopText x, y, "+10"` | |
| `GameSave "best", score` · `best = GameLoad("best")` | kept until the next time |

### Many things at once

```basic
DIM shot(1 TO 20) AS Sprite

i = SpareSprite(shot())                                   ' one that is not in use
IF i THEN shot(i).Place ship.x, ship.y, "shot": shot(i).vy = -5

FlySprites shot()                                         ' moves them; gone when outside
DrawSprites shot()
```

### A song without a file

```basic
SongTrack "level", "square", "E5 . G5 . C6 - B5 G5 | A5 - F5 - D5 - . ."
SongTrack "level", "triangle", "C3 - G3 - C3 - G3 - | F3 - C4 - D3 - A3 -"
SongTrack "level", "drums", "k . h . s . h ."      ' a short track repeats

GameSong "level", 130                              ' 130 beats a minute, again and again
```

A note is half a beat long, `-` holds it and `.` is a silence. `GameSound` plays over the song,
and a slow game does not make it stutter. [The reference](docs/reference.md#songs) has the rest,
and [`examples/songs.bas`](examples/songs.bas) plays three.

### A synthesizer and a tracker

```basic
Instrument "lead", "pulse attack .01 decay .1 sustain .6 release .2 vibrato .2 5"
Instrument "bass", "triangle + square tune 12 mix .2"

' rows of up to 8 channels: a note, an instrument, a volume and an effect
TuneTempo "level", 132, 4                          ' beats a minute, rows a beat
TunePattern "level", 1, "E5 lead | C3 bass | k / - | . | h / G5 g6 | C3 | s / - | . | h"
TunePattern "level", 2, "A5 | A2 | k / - | . | h / C6 | F2 | s / . | . | h"
TuneOrder "level", "1 1 2"
TunePlay "level"                                   ' in the background, again and again

TuneMML "theme", "t140 @lead o5 l8 e g >c4 <b a g4, @bass o3 l4 c g a"   ' or MML
SynthNote 1, "C5", "lead"                          ' a note now, on channel 1

SoundMake "zap", "laser", 7                        ' a sound from numbers: jump, coin, laser,
GameSound "zap"                                    '   explosion, hit, powerup or random
TuneSave "level", "level.wav"                      ' the same file every time
```

Instruments have up to four oscillators (square, triangle, saw, sine, noise), an envelope,
vibrato, slides, arpeggios and a low-pass filter. The tune is worked out a little in every frame
while the game runs; `SoundSave` and `TuneSave` write any sound or tune to a WAV file, and tunes
also load from a text file. [The reference](docs/reference.md#the-synthesizer) has all the
words, and [`examples/music.bas`](examples/music.bas) plays a tune with sounds and a piano on
the keys.

### Scenes, dialogues and light

```basic
SceneGo "title", "cut"
DO WHILE GameOpen
    IF SceneIs("title") THEN
        IF GameMenu("Start|Leave", 80) = 1 THEN SceneGo "cave", "circle"
    END IF
    IF SceneIs("cave") THEN
        IF SceneStarts THEN GameSay "It is dark in here ...", "Mira"
        IF GameSaying = 0 THEN hero.MoveByKeys 2
        CameraFollow hero, .1                      ' the camera glides after the hero
        MapDraw: hero.Draw
        GameLight hero.x, hero.y, 60: GameDark .9  ' all else is dark
        GameHearts 4, 4, hero.life, 3
        MapMini 250, 4, 64, 40                     ' the map in small
    END IF
LOOP
```

`GamePause`, `GameSpeed .3`, timers and gliding values are in the reference too, and so are maps of
the editor [Tiled](https://www.mapeditor.org) (`'$IMPORT:'arcadebox_tiled'`, `MapTiled "cave.tmj"`), slopes, balls that bounce
(`ball.Fall`, `ball.BounceOff`), sparks of your own, keys that the player chooses, saved games in
slots, a table of the best, and chance that can be repeated.

### With other packages

`'$IMPORT:'arcadebox'` uses no other package. The module `arcadebox_thai` ends the lines of a
dialogue between Thai words, with the word list of siamtext: `GameSay GameWords("...")`.
[`examples/quest.bas`](examples/quest.bas) keeps its best times in a database of
[tuplewood](https://github.com/thirawat27/tuplewood) and writes Thai dates with
[siamtext](https://github.com/thirawat27/siamtext) (`qbit install siamtext tuplewood`), and a song
sung by [lyricvox](https://github.com/thirawat27/lyricvox) is music for a game:

```basic
'$IMPORT:'lyricvox'
SongScript "t120 l8 o4 A B | ลา ลา"
IF SingToWav("song.wav") THEN GameMusic "song.wav"
```

### Two players

`"left2"`, `"fire2"` and so on are the second player, who has W A S D and the second
controller: `hero.MoveByKeys 2, 2` or `hero.WalkAndJump 1.6, 5, .25, 2`.

### Make it yours

```basic
GameBack GameColor("#203040")          ' the colour behind everything
GameScale 4                            ' before Game: a window 4 times as large
SetKeys "bomb", "b, shift, pad y"      ' an action of your own
PictureInk "r", _RGB32(200, 30, 60)    ' another red for the letters
GameFont "pixel.ttf"                   ' another font for all text
```

Nothing to see or hear? Put `GameWarnings` at the start while you write the game: a name that
is written wrong is shown at the foot of the window, such as `no picture "heor"`.

Every drawing statement of the language (`LINE`, `PSET`, `CIRCLE`, `_PUTIMAGE`) also works
inside the loop, in pixels of the game.

## Limits

- Pixel graphics in 2D: no 3D, no shaders, no network and no tools to draw pictures or maps.
- 60 frames a second at most. A game whose frame takes longer runs slower; it does not skip
  frames.
- At once: 400 pictures, 1,000 sparks and 600 dots of `Burst`, 64 lights, 32 texts of `PopText`.
  What is more is left out; of the texts the oldest one goes.
- Sprites are turned in 64 steps. They touch as boxes or circles, not pixel by pixel.
- Maps of `MapRow` have one letter for a tile, so 255 kinds of tiles; maps of Tiled have no such
  limit but must be orthogonal and not infinite.

## Layout of this repository

| Path | |
|---|---|
| `bas/arcadebox.bas` | the module; every public statement has its comment there |
| `bas/arcadebox_thai.bas` | Thai words for long texts, with siamtext |
| `bas/arcadebox_tiled.bas` | maps of the editor Tiled |
| `docs/` | the reference and the pictures |
| `examples/` | `hello`, `platform`, `shooter`, `maze`, `songs`, `music`, `quest` and `showcase` (everything) |
| `tests/cases/` | programs with scripted keys, mouse and controller, and what they must print. `friends` and `checks` also need `qbit install siamtext lyricvox tuplewood qbtest` |

The tests run with the QBNex conformance runner:
`cargo run -p qbnex-conformance -- --cases <arcadebox>/tests/cases`.

## License

[MIT](LICENSE): use it, change it and sell the games you make with it, as long as the copyright
notice and the license text stay with copies of arcadebox.
