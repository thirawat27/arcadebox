# Reference

Every statement and function of arcadebox. `[...]` may be left out. x and y are pixels of the
game, whatever the size of the window; speeds are pixels per frame, and there are 60 frames in
a second.

- [The window](#the-window)
- [Keys, mouse and game controllers](#keys-mouse-and-game-controllers)
- [Pictures](#pictures)
- [Sprites](#sprites)
- [Arrays of sprites](#arrays-of-sprites)
- [The map](#the-map)
- [The camera](#the-camera)
- [Text and shapes](#text-and-shapes)
- [Effects](#effects)
- [Sounds](#sounds)
- [Songs](#songs)
- [Saved values](#saved-values)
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
| `RandomFrom(lowest, highest)` | a whole random number, both ends included |

Inside the loop the drawing statements of the language draw on the game too: `LINE`, `PSET`,
`CIRCLE`, `_PUTIMAGE`. They do not know the camera: subtract `CameraX` and `CameraY`.

## Keys, mouse and game controllers

| | |
|---|---|
| `KeyHeld(name$)` | -1 while it is down |
| `KeyPressed(name$)` | -1 only in the frame in which it goes down |
| `SetKeys action$, keys$` | gives an action other keys, or makes one: `SetKeys "bomb", "b, shift, pad y"` |
| `MouseAtX`, `MouseAtY` | where the mouse is, in the world of the sprites |
| `MouseHeld([button])`, `MousePressed([button])` | 1 left, 2 right, 3 middle |

Names:

- Actions: `left` `right` `up` `down` `jump` `fire` `start`. They answer to the arrow keys or
  W A S D, to Space and to the controller. `left2`, `jump2` and so on are the second player, with
  W A S D and the second controller; a game that asks for them leaves the arrows to the first.
- Keys: `a` to `z`, `0` to `9`, `space` `enter` `esc` `tab` `backspace` `shift` `ctrl` `alt`
  `home` `end` `pgup` `pgdn` `insert` `delete`, `f1` to `f12`, `arrowleft` `arrowright`
  `arrowup` `arrowdown`.
- Controller: `pad left` `pad right` `pad up` `pad down` (cross or stick), `pad a` `pad b`
  `pad x` `pad y` `pad l` `pad r` `pad start` `pad back`. `pad2 a` is the second controller.

## Pictures

Every picture has a name, which sprites and tiles use.

| | |
|---|---|
| `PictureArt name$, art$, [speed]` | drawn with letters: `\|` starts the next row and `/` the next frame, of which `speed` play in a second (8) |
| `PictureInk letter$, ink~&` | the colour of a letter in the `PictureArt` statements after it |
| `PictureFile name$, file$, [frames], [speed]` | from a PNG, JPEG, BMP or GIF file, with the frames side by side. Without the file it is a pink box, so the game still runs |
| `PictureSheet name$, file$, cellWidth, cellHeight, first, [frames], [speed]` | from a sheet of equal cells, counted from 1, row by row |
| `PictureImage name$, image&, [frames], [speed]` | from an image of the program (`_NEWIMAGE`). It is copied |
| `PictureWidth(name$)`, `PictureHeight(name$)` | the size of one frame; 0 when there is no such picture |
| `GamePicture name$, x, y, [size]` | draws one without a sprite, its top left corner at x, y of the window |
| `Backdrop name$, [speed], [drift], [fill]` | repeats a picture across the foot of the window; call it before the rest. It moves `speed` times as fast as the camera (.5 looks far away) and `drift` pixels per frame by itself. `fill` -1 repeats it upwards too |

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
| `life`, `kind`, `timer` | for the program; arcadebox does not use them |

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
| `FindWay x, y, speed` | towards a point by the shortest way around the solid tiles |
| `BounceInside` | moves it by `vx`, `vy` and sends it back at the edge |
| `KeepInside` · `WrapAround` · `IsOutside` | the edge is that of the map, or of the window when there is no map |
| `Touches(other)` | -1 when the boxes of the two touch |
| `TouchesAny(others())` | the index of the first one it touches, or 0 |
| `IsAt(x, y)` | -1 when the point is on it |
| `TouchesTile(letters$)` | -1 when it touches a tile with one of these letters |
| `TakesTile(letters$)` | the same, and the tile is taken off the map |
| `DistanceTo(other)` | from middle to middle |

## Arrays of sprites

For shots, enemies and the like: `DIM shot(1 TO 20) AS Sprite`. The arrays start at 1.

| | |
|---|---|
| `SpareSprite(all())` | the index of one that is not in the game, or 0 |
| `CountSprites(all())` | how many are in the game |
| `DrawSprites all()` | draws them |
| `FlySprites all()` | moves them by `vx`, `vy` through walls, and hides those that have left |

## The map

| | |
|---|---|
| `MapTile letter$, picture$, [kind$]` | what a letter looks like. `"solid"` stops sprites; `"ledge"` is ground that `Move` and `WalkAndJump` land on and jump through from below. The first tile gives the size of all |
| `MapRow row$` | adds a row, one letter for each tile; `\|` starts another row |
| `MapLoad(file$)` | reads the map from a text file; -1 when it could |
| `MapClear` | takes all rows away, for the next level; the tiles stay |
| `MapDraw` | draws what the camera sees |
| `MapAt$(x, y)` | the letter at a point, `""` outside |
| `MapPut x, y, letter$` | puts another letter there; a space takes the tile away |
| `MapCount(letter$)` | how many tiles have this letter |
| `MapWidth`, `MapHeight` | in pixels |

A letter without a `MapTile` is a mark that is not seen: `MapRow "#  P  #"`, then
`hero.StartAt "P"`.

## The camera

| | |
|---|---|
| `CameraFollow sprite` | keeps it in the middle, inside the map. Before anything is drawn |
| `CameraAt x, y` | looks at a point |
| `CameraX`, `CameraY` | the point of the world in the top left corner |
| `CameraShake frames` | |

## Text and shapes

| | |
|---|---|
| `GameText x, y, text$, [ink~&], [size]` | at x, y of the window; the camera does not move it. Size 1 is 8 pixels high |
| `CenterText y, text$, [ink~&], [size]` | in the middle |
| `GameTextWidth(text$, [size])` | |
| `GameFont file$` | a TrueType font for all text; `""` goes back |
| `GameBar x, y, width, height, part, ink~&` | a bar for health or time at x, y of the window; `part` is from 0 to 1 |
| `GameBox x, y, width, height, ink~&` | a filled box in the world |
| `GameBall x, y, radius, ink~&` | a filled circle in the world |

English is drawn in the 8x8 letters. Any other text, Thai for example, is UTF-8, drawn in a
font of the computer, sharp and over everything else. On Linux, Thai needs a Thai font such as
`fonts-noto-core` or `fonts-thai-tlwg`.

## Effects

| | |
|---|---|
| `Burst x, y, ink~&, [count]` | throws sparks (16) |
| `PopText x, y, text$, [ink~&]` | a text that rises and goes away |
| `PlayPicture name$, x, y` | plays the frames of a picture once |

They are in the world, and go on by themselves.

## Sounds

| | |
|---|---|
| `GameSound sound$, [volume]` | `coin` `jump` `shoot` `hit` `boom` `power` `lose` `click` `step` need no file; otherwise a WAV, OGG, MP3 or FLAC file |
| `GameMusic file$, [volume]` | plays it again and again, instead of the music that plays. The same file again goes on |
| `GameMusicOff` | stops the music, a file or a song |
| `GameVolume volume` | of everything, from 0 to 1 |

## Songs

Music written as notes, without a file. A song has a name and one or more tracks that play
together.

| | |
|---|---|
| `SongTrack name$, wave$, notes$, [volume]` | adds a track to the song. `wave$` is `square`, `pulse` (thinner), `triangle` (for a bass), `sine` (soft), `noise` or `drums`; `volume` is from 0 to 1 |
| `GameSong name$, [tempo], [volume], [again]` | plays it as the music, `tempo` beats a minute (120), at `volume` .6, again and again; `again` 0 plays it once. The same song again goes on |
| `SongClear name$` | takes its tracks away, to write it anew |

`GameMusicOff` stops it, `GameVolume` counts for it, and `GameSound` plays over it. There is one
music at a time: `GameSong` ends the file of `GameMusic`, and the other way round.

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

## Saved values

| | |
|---|---|
| `GameSave key$, value` | keeps a number, for this user and this title of the game |
| `GameLoad(key$, [otherwise])` | gives it back, or `otherwise` (0) when there is none |

## Colours

`GameColor(colour$)` gives `black` `white` `red` `orange` `yellow` `lime` `green` `cyan` `sky`
`blue` `purple` `pink` `brown` `tan` `grey` `silver`, each also with `dark ` before it, or
`#RRGGBB`. `_RGB32` works everywhere too.
