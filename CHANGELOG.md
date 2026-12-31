# Changelog

All notable changes to arcadebox are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-12-31

### Added

- Time: `GamePause`, `GamePaused`, `GameSpeed` for slow motion, timers (`TimerSet`, `TimerDone`, `TimerLeft`, `TimerStop`) and values that glide (`TweenStart`, `TweenAt`, `TweenDone`, `GameEase`).
- Scenes: `SceneGo` with a fade, a wipe or a circle, `SceneIs`, `SceneName$`, `SceneStarts`, `SceneFrame`, `SceneChanging`.
- Keys: `KeyAny$`, `KeysOf$`, `KeysSave` and `KeysLoad` for keys that the player chooses, `GameControllers`, and `GameType` for text that is typed.
- Animation: `PictureFrames`, and for sprites `PlayOnce`, `IsPlaying`, `PlayEnded`, `FrameNow`, `FrameStarts`.
- Sprites: `Fall` with bounce and friction, `BounceOff`, `StandsOn` for lifts, `Hurt`, `DrawLife`, `CanSee`, `StepsTo`, and the fields `isRound` and `isTilted` for the shape in which they touch.
- Arrays of sprites: `NextTouch` with `TouchFirst` and `TouchSecond`, `SpreadSprites`, `SpriteOnLine`, and `DrawSprites all(), -1`, which draws those that stand lower in front.
- Maps: layers (`MapLayer`, `MapLayerShow`, `MapDrawFront`), slopes, `MapHits` for a line of sight, and a small map (`MapMini`, `MapMiniDot`).
- Module `arcadebox_tiled`: maps of the editor Tiled with their layers, animated tiles and objects (`MapTiled`, `MapProblem$`, `MapProperty$`, `MapObjects`, the type `MapObject`, and `StartAtObject` and `IsIn` of a sprite).
- Module `arcadebox_thai`: `GameWords$` ends the lines of a long Thai text between words. It needs the package siamtext.
- Text: `GameTextBox`, `GameTextLines`, `GameHearts`, menus (`GameMenu`, `GameMenuAt`, `GameMenuTurn`) and dialogues (`GameSay`, `GameSaying`, `GameSayOff`, `GameSayLook`).
- Effects: sparks of your own (`SparkKind`, `Sparks`), light and dark (`GameLight`, `GameDark`), `GameTint`, `GameFlash`.
- Sound: `GameSoundAt` for a sound at a point of the world, `GameMusicFade`.
- Saving: `GameSaveText`, `GameLoadText$`, slots (`GameSlot`, `GameSlotUsed`, `GameSlotClear`) and tables of the best (`HighScoreAdd`, `HighScorePlace`, `HighScoreValue`, `HighScoreName$`, `HighScoreClear`, `HighScoreDraw`).
- Chance: `RandomSeed` for the same numbers again, `RandomChance`, `RandomPick$`, `GameNoise`.
- While you write a game: `GameDebug` shows the boxes of the sprites and the frames a second, and `GameShot` writes the picture to a PNG file.
- `FindWay` can go across from tile to tile and avoid letters, `CameraFollow` can glide, and `Backdrop` can move up and down and stand higher.
- Example `quest.bas`: a cave with dialogues, light and best times.

### Changed

- Games run faster: a frame with 1,000 sprites takes half the time, moving with `Move`, `Fall` or `WalkAndJump` about a quarter, `FindWay` to a new place about an eighth, and tunes and sounds of the synthesizer are worked out several times as fast. The pictures and the WAV files are the same.
- The words in `examples/maze.bas` are English.

### Fixed

- A map, a tune or saved values in a file that another program has open no longer stop the game with an error: `MapLoad` and `TuneFile` give 0, and `GameLoad` gives the value for "nothing saved".
- A `&H` number that is too long, in a map of Tiled, counts as 0; it stopped the game with error 6.

### Upgrading

- A program for 0.4.0 needs no changes unless it uses one of the new names above for a variable, SUB or FUNCTION of its own; rename that one. The names most likely to clash are those that start with `Scene`, `Timer`, `Tween`, `HighScore`, `Random` and `Sparks`.
- `life` of a sprite is still for the program; only `Hurt` and `DrawLife` use it.

## [0.4.0] - 2026-12-23

- Added `GameWarnings`: names of pictures, sounds, keys and files that are not there are shown at the foot of the window.
- Keys with letters work while the keyboard is set to Thai.
- `BounceInside` moves the sprite.
- Fixed sprites, maps, songs and saved values in unusual cases, and two programs that run at once no longer share a temporary file.

## [0.3.0] - 2026-12-14

- Added a synthesizer (`Instrument`, `SynthNote`, `SynthOff`), sound effects made from numbers (`SoundMake`), tunes of a tracker or in MML (`TunePattern`, `TuneLoad`, `TuneFile`, `TuneMML`, `TunePlay` and others), and WAV files (`SoundSave`, `TuneSave`, `SongSave`).

## [0.2.0] - 2026-12-10

- Added songs written as notes, without a file: `SongTrack` and `GameSong`.

## [0.1.0] - 2026-12-10

- First release: sprites, animation, tile maps, a camera, keys and game controllers, sounds, effects and saved scores.
