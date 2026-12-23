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
- [The synthesizer](#the-synthesizer)
- [Tunes](#tunes)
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
| `GameWarnings [on]` | shows at the foot of the window which picture, sound, song, tune, instrument, note, key, colour or file the game asks for that is not there; each once, the first 8. Without it a wrong name does nothing (a colour is white). Call it before all else while you write the game; 0 turns it off |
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
| `FindWay x, y, speed` | towards a point by the shortest way around the solid tiles. Any number of sprites may go to up to 16 places at once quickly |
| `BounceInside` | moves it by `vx`, `vy`, through tiles, and sends it back at the edge: no `Move` beside it |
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
| `MapTile letter$, picture$, [kind$]` | what a letter looks like. `"solid"` stops sprites; `"ledge"` is ground that `Move` and `WalkAndJump` land on and jump through from below. The first tile with a picture gives the size of all, also of rows that are there already |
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
| `GameSound sound$, [volume]` | `coin` `jump` `shoot` `hit` `boom` `power` `lose` `click` `step` need no file. A sound of `SoundMake` or an `Instrument` plays with its name, also instead of one of these; otherwise a WAV, OGG, MP3 or FLAC file |
| `GameMusic file$, [volume]` | plays it again and again, instead of the music that plays. The same file again goes on |
| `GameMusicOff` | stops the music: a file, a song or a tune |
| `GameVolume volume` | of everything, from 0 to 1 |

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

## Colours

`GameColor(colour$)` gives `black` `white` `red` `orange` `yellow` `lime` `green` `cyan` `sky`
`blue` `purple` `pink` `brown` `tan` `grey` `silver`, each also with `dark ` before it, or
`#RRGGBB`. `_RGB32` works everywhere too.
