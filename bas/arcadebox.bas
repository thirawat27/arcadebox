'===============================================================================
' arcadebox ('$IMPORT:'arcadebox')
'===============================================================================
' 2D games as plain statements: sprites, animation, maps, a camera, keys and game
' controllers, sounds, songs, a synthesizer and tunes of a tracker, particles,
' scenes, dialogues, menus, light, and saved scores. The module arcadebox_tiled reads
' maps of the editor Tiled.
'
'   '$IMPORT:'arcadebox'
'   Game "Catch", 160, 120
'   PictureArt "ball", ".yy.|yyyy|yyyy|.yy."
'   DIM ball AS Sprite
'   ball.Place 80, 60, "ball"
'   DO WHILE GameOpen
'       ball.MoveByKeys 2
'       ball.Draw
'   LOOP
'   SYSTEM
'
' The loop runs 60 times a second. Each time the program moves what moves and
' draws what is to be seen; the picture starts empty. x and y are pixels of the
' game, whatever the size of the window, and speeds are pixels per frame.
'
' Names that start with arc are the module's own and may change.
'===============================================================================

CONST arcgMaxPics = 400 ' pictures
CONST arcgMaxTurned = 400 ' turned pictures kept
CONST arcgMaxDots = 600, arcgMaxPops = 32, arcgMaxShows = 48
CONST arcgMaxVoices = 12

' A thing in the game. Every field may be read and set. A sprite without a picture,
' or a hidden one, is not drawn and touches nothing.
TYPE Sprite
    x AS SINGLE ' the middle of the picture
    y AS SINGLE
    vx AS SINGLE ' pixels per frame, for Move
    vy AS SINGLE
    pic AS STRING ' the name of its picture
    turn AS SINGLE ' degrees clockwise; a picture points up at 0
    size AS SINGLE ' 2 = twice as large; 0 is the same as 1
    flip AS LONG ' -1 = mirrored, looking left
    hidden AS LONG
    blink AS LONG ' frames it still blinks, after a hit for example
    frame AS LONG ' which frame of the picture, from 1; 0 = the animation plays
    w AS SINGLE ' the box that touches; 0 = what is drawn of the picture
    h AS SINGLE
    onGround AS LONG ' set by Move: -1 while it stands on a tile
    hitWall AS LONG ' set by Move: -1 a wall on the left, 1 on the right
    hitTop AS LONG ' set by Move: -1 a ceiling
    life AS LONG ' for the program; Hurt takes some away
    kind AS LONG ' these two are for the program: arcadebox does not use them
    timer AS LONG
    isRound AS LONG ' -1 = it touches as a circle
    isTilted AS LONG ' -1 = its box turns with it
    arcPic AS LONG
    arcSince AS LONG
    arcDrawn AS LONG
    arcCoyote AS LONG
    arcBuffer AS LONG
    arcRising AS LONG
    arcOnce AS LONG
    arcOver AS LONG
    arcThen AS STRING
END TYPE

' the window
DIM SHARED arcgOpen AS LONG, arcgStarted AS LONG, arcgQuit AS LONG, arcgTitle AS STRING
DIM SHARED arcgW AS LONG, arcgH AS LONG, arcgCanvas AS LONG, arcgScreen AS LONG
DIM SHARED arcgWinW AS LONG, arcgWinH AS LONG, arcgFull AS LONG, arcgWantFull AS LONG
DIM SHARED arcgPutX AS LONG, arcgPutY AS LONG, arcgPutW AS LONG, arcgPutH AS LONG
DIM SHARED arcgFrame AS LONG, arcgBack AS _UNSIGNED LONG, arcgScaleAsked AS LONG
arcgBack = &HFF000000~&
DIM SHARED arcgWarn AS LONG, arcgWarnN AS LONG, arcgWarnText(1 TO 8) AS STRING ' GameWarnings

' keys, mouse and game controllers
DIM SHARED arcgDownN AS LONG, arcgDown(1 TO 32) AS LONG, arcgDownAs(1 TO 32) AS LONG, arcgDownTill(1 TO 32) AS LONG
DIM SHARED arcgHitN AS LONG, arcgHit(1 TO 32) AS LONG
DIM SHARED arcgActN AS LONG, arcgActName(1 TO 64) AS STRING, arcgActKeys(1 TO 64) AS STRING
DIM SHARED arcgJumps AS LONG, arcgTwo AS LONG
DIM SHARED arcgPadN AS LONG, arcgPad(1 TO 4, 1 TO 14) AS LONG, arcgPadWas(1 TO 4, 1 TO 14) AS LONG
DIM SHARED arcgMx AS SINGLE, arcgMy AS SINGLE, arcgMouse(1 TO 3) AS LONG, arcgMouseHit(1 TO 3) AS LONG

' pictures: the frames side by side in one image, and a copy for the graphics card
DIM SHARED arcgPicN AS LONG, arcgpName(1 TO 400) AS STRING, arcgpImg(1 TO 400) AS LONG, arcgpFast(1 TO 400) AS LONG
DIM SHARED arcgpW(1 TO 400) AS LONG, arcgpH(1 TO 400) AS LONG, arcgpFrames(1 TO 400) AS LONG, arcgpRate(1 TO 400) AS SINGLE
DIM SHARED arcgpX1(1 TO 400) AS LONG, arcgpY1(1 TO 400) AS LONG, arcgpX2(1 TO 400) AS LONG, arcgpY2(1 TO 400) AS LONG
DIM SHARED arcgLetter(0 TO 255) AS _UNSIGNED LONG, arcgLettersSet AS LONG
DIM SHARED arcgTurnN AS LONG, arcgtPic(1 TO 400) AS LONG, arcgtFrame(1 TO 400) AS LONG, arcgtStep(1 TO 400) AS LONG
DIM SHARED arcgtImg(1 TO 400) AS LONG, arcgtUsed(1 TO 400) AS LONG, arcgtAt(0 TO 4095) AS LONG
DIM SHARED arcgCutImg AS LONG, arcgCutFile AS STRING, arcgCutBytes AS STRING ' the sheet of the last PictureSheet

' the map
REDIM SHARED arcgMap(0) AS STRING, arcgGround(0) AS INTEGER ' and the letters as numbers, see arcMakeGround
DIM SHARED arcgRows AS LONG, arcgCols AS LONG, arcgCell AS LONG, arcgCellSet AS LONG, arcgMapAge AS LONG, arcgGroundAge AS LONG
arcgGroundAge = -1
DIM SHARED arcgTilePic(0 TO 256) AS LONG, arcgTileKind(0 TO 256) AS LONG
REDIM SHARED arcgWay(0) AS LONG, arcgQueue(0) AS LONG
DIM SHARED arcgWayAge(1 TO 16) AS LONG, arcgWayTo(1 TO 16) AS LONG, arcgWayUsed(1 TO 16) AS LONG, arcgWaySize AS LONG

' the camera: the point of the world in the top left corner
DIM SHARED arcgCamX AS SINGLE, arcgCamY AS SINGLE, arcgShake AS LONG, arcgShakeX AS LONG, arcgShakeY AS LONG

' particles, rising texts, animations that play once
DIM SHARED arcgDotN AS LONG, arcgdX(1 TO 600) AS SINGLE, arcgdY(1 TO 600) AS SINGLE, arcgdVx(1 TO 600) AS SINGLE
DIM SHARED arcgdVy(1 TO 600) AS SINGLE, arcgdInk(1 TO 600) AS _UNSIGNED LONG, arcgdLeft(1 TO 600) AS LONG
DIM SHARED arcgPopN AS LONG, arcgoX(1 TO 32) AS SINGLE, arcgoY(1 TO 32) AS SINGLE, arcgoText(1 TO 32) AS STRING
DIM SHARED arcgoInk(1 TO 32) AS _UNSIGNED LONG, arcgoLeft(1 TO 32) AS LONG
DIM SHARED arcgShowN AS LONG, arcgsX(1 TO 48) AS SINGLE, arcgsY(1 TO 48) AS SINGLE, arcgsPic(1 TO 48) AS LONG, arcgsAge(1 TO 48) AS LONG

' text: the 8x8 letters in up to 16 colours; texts in a TrueType font, which are
' drawn on the window itself so that they are sharp
DIM SHARED arcgSheet(1 TO 16) AS LONG, arcgSheetInk(1 TO 16) AS _UNSIGNED LONG, arcgSheetUsed(1 TO 16) AS LONG
DIM SHARED arcgFontAsked AS STRING, arcgFontFile AS STRING, arcgThaiFile AS STRING, arcgFontLooked AS LONG, arcgCpLen AS LONG
DIM SHARED arcgFontN AS LONG, arcgfPx(1 TO 8) AS LONG, arcgfMain(1 TO 8) AS LONG, arcgfThai(1 TO 8) AS LONG
DIM SHARED arcgfCell(1 TO 8) AS LONG, arcgfBase(1 TO 8) AS LONG, arcgfLift(1 TO 8) AS LONG, arcgfUsed(1 TO 8) AS LONG
DIM SHARED arcgStripN AS LONG, arcgiText(1 TO 256) AS STRING, arcgiPx(1 TO 256) AS LONG, arcgiInk(1 TO 256) AS _UNSIGNED LONG
DIM SHARED arcgiImg(1 TO 256) AS LONG, arcgiW(1 TO 256) AS LONG, arcgiFont(1 TO 256) AS LONG, arcgiBase(1 TO 256) AS LONG, arcgiUsed(1 TO 256) AS LONG
DIM SHARED arcgWordN AS LONG
REDIM SHARED arcgwX(1 TO 64) AS SINGLE, arcgwY(1 TO 64) AS SINGLE, arcgwText(1 TO 64) AS STRING
REDIM SHARED arcgwInk(1 TO 64) AS _UNSIGNED LONG, arcgwSize(1 TO 64) AS SINGLE

' sounds
DIM SHARED arcgVolume AS SINGLE, arcgvLeft(1 TO 12) AS LONG, arcgvLong(1 TO 12) AS LONG, arcgvWait(1 TO 12) AS LONG
DIM SHARED arcgvWave(1 TO 12) AS LONG, arcgvFrom(1 TO 12) AS SINGLE, arcgvTo(1 TO 12) AS SINGLE, arcgvLoud(1 TO 12) AS SINGLE
DIM SHARED arcgvPhase(1 TO 12) AS SINGLE, arcgvNoise(1 TO 12) AS SINGLE, arcgVoices AS LONG
DIM SHARED arcgSoundN AS LONG, arcgSoundFile(1 TO 64) AS STRING, arcgSoundAt(1 TO 64) AS LONG
DIM SHARED arcgMusic AS LONG, arcgMusicFile AS STRING, arcgMusicLoud AS SINGLE
arcgVolume = 1

' songs: their tracks, and each as a sound from the first time it plays
DIM SHARED arcgSongN AS LONG, arcgnName(1 TO 32) AS STRING, arcgnSound(1 TO 32) AS LONG, arcgnTempo(1 TO 32) AS SINGLE
DIM SHARED arcgTrackN AS LONG, arcgkSong(1 TO 128) AS LONG, arcgkWave(1 TO 128) AS STRING, arcgkNotes(1 TO 128) AS STRING
DIM SHARED arcgkLoud(1 TO 128) AS SINGLE, arcgSong AS LONG
REDIM SHARED arcgMix(0) AS SINGLE

' instruments: up to 4 oscillators each (wave 0 square, 1 triangle, 2 saw, 3 sine,
' 4 noise), the envelope and what moves the pitch. 64 of the program, and always room
' for the 9 that are there without Instrument
DIM SHARED arcgInsN AS LONG, arcgeName(1 TO 73) AS STRING, arcgeMine(1 TO 73) AS LONG, arcgeOscN(1 TO 73) AS LONG
DIM SHARED arcgeWave(1 TO 73, 1 TO 4) AS LONG, arcgeDuty(1 TO 73, 1 TO 4) AS SINGLE, arcgeTune(1 TO 73, 1 TO 4) AS SINGLE, arcgeMix(1 TO 73, 1 TO 4) AS SINGLE
DIM SHARED arcgeAttack(1 TO 73) AS SINGLE, arcgeDecay(1 TO 73) AS SINGLE, arcgeSustain(1 TO 73) AS SINGLE, arcgeRelease(1 TO 73) AS SINGLE
DIM SHARED arcgeVibrato(1 TO 73) AS SINGLE, arcgeVibSpeed(1 TO 73) AS SINGLE, arcgeSlide(1 TO 73) AS SINGLE, arcgeCurve(1 TO 73) AS SINGLE
DIM SHARED arcgeArpN(1 TO 73) AS LONG, arcgeArp(1 TO 73, 1 TO 8) AS SINGLE, arcgeArpSpeed(1 TO 73) AS SINGLE
DIM SHARED arcgeJump(1 TO 73) AS SINGLE, arcgeJumpAt(1 TO 73) AS SINGLE, arcgeRepeat(1 TO 73) AS SINGLE, arcgeSweep(1 TO 73) AS SINGLE
DIM SHARED arcgeFilter(1 TO 73) AS SINGLE, arcgeLowest(1 TO 73) AS SINGLE, arcgeVolume(1 TO 73) AS SINGLE
DIM SHARED arcgeNote(1 TO 73) AS SINGLE, arcgeLength(1 TO 73) AS SINGLE

' the voices of the synthesizer. Player 1 is heard: voices 1 to 8 are the channels of
' SynthNote, 9 to 16 those of the tune, 17 to 24 sounds. Player 2 (25 to 48) works out
' WAV files, at 44100 samples a second whatever the system has.
DIM SHARED arcgmOn(1 TO 48) AS LONG, arcgmIns(1 TO 48) AS LONG, arcgmKey(1 TO 48) AS SINGLE, arcgmVol(1 TO 48) AS SINGLE
DIM SHARED arcgmAge(1 TO 48) AS LONG, arcgmGate(1 TO 48) AS LONG, arcgmRel(1 TO 48) AS LONG, arcgmRelLvl(1 TO 48) AS SINGLE
DIM SHARED arcgmLvl(1 TO 48) AS SINGLE, arcgmRate(1 TO 48) AS SINGLE, arcgmDuty(1 TO 48) AS SINGLE
DIM SHARED arcgmPhase(1 TO 48, 1 TO 4) AS SINGLE, arcgmStep(1 TO 48, 1 TO 4) AS SINGLE, arcgmBits(1 TO 48, 1 TO 4) AS LONG, arcgmHiss(1 TO 48, 1 TO 4) AS SINGLE
DIM SHARED arcgmLow(1 TO 48) AS SINGLE, arcgmLowK(1 TO 48) AS SINGLE
DIM SHARED arcgmBend(1 TO 48) AS SINGLE, arcgmBendBy(1 TO 48) AS SINGLE, arcgmGlide(1 TO 48) AS SINGLE, arcgmGlideBy(1 TO 48) AS SINGLE
DIM SHARED arcgmArpA(1 TO 48) AS SINGLE, arcgmArpB(1 TO 48) AS SINGLE, arcgmVib(1 TO 48) AS SINGLE
DIM SHARED arcgPipe AS LONG, arcgSynthBusy AS LONG, arcgSeed AS DOUBLE, arcgSynthIns(1 TO 8) AS LONG

' tunes of the tracker: patterns of rows, 12 bytes for each of 8 channels in a row
' (note, instrument, volume, effect as INTEGERs, the effect's number as a SINGLE)
DIM SHARED arcgTuneN AS LONG, arcguName(1 TO 16) AS STRING, arcguTempo(1 TO 16) AS SINGLE, arcguSpeed(1 TO 16) AS SINGLE
DIM SHARED arcguOrder(1 TO 16) AS STRING, arcguLoop(1 TO 16) AS LONG, arcguChans(1 TO 16) AS LONG, arcguCleared(1 TO 16) AS LONG
DIM SHARED arcgPatN AS LONG, arcgqTune(1 TO 256) AS LONG, arcgqNum(1 TO 256) AS LONG, arcgqRows(1 TO 256) AS LONG, arcgqCells(1 TO 256) AS STRING
' the players of tunes: 1 is heard, 2 works out WAV files
DIM SHARED arcgyTune(1 TO 2) AS LONG, arcgyOn(1 TO 2) AS LONG, arcgyPaused(1 TO 2) AS LONG, arcgyAgain(1 TO 2) AS LONG, arcgyDone(1 TO 2) AS LONG
DIM SHARED arcgyPos(1 TO 2) AS LONG, arcgyRow(1 TO 2) AS LONG, arcgyLeft(1 TO 2) AS DOUBLE, arcgyTempo(1 TO 2) AS SINGLE, arcgySpeed(1 TO 2) AS SINGLE
DIM SHARED arcgyRate(1 TO 2) AS SINGLE, arcgyLoud(1 TO 2) AS SINGLE, arcgyIns(1 TO 2, 1 TO 8) AS LONG, arcgyVol(1 TO 2, 1 TO 8) AS SINGLE

' time: arcgClock counts the frames that were not paused; speed 1 is 60 a second
DIM SHARED arcgClock AS LONG, arcgTicked AS LONG, arcgPaused AS LONG, arcgSpeed AS SINGLE, arcgWait AS SINGLE, arcgHeldMusic AS LONG, arcgHeldTune AS LONG
arcgSpeed = 1
DIM SHARED arcgTimeN AS LONG, arcgxName(1 TO 64) AS STRING, arcgxDue(1 TO 64) AS LONG, arcgxEvery(1 TO 64) AS LONG, arcgxHit(1 TO 64) AS LONG
DIM SHARED arcgTweenN AS LONG, arcgzName(1 TO 64) AS STRING, arcgzFrom(1 TO 64) AS SINGLE, arcgzTo(1 TO 64) AS SINGLE
DIM SHARED arcgzSince(1 TO 64) AS LONG, arcgzLong(1 TO 64) AS LONG, arcgzEase(1 TO 64) AS STRING, arcgzAgain(1 TO 64) AS LONG

' scenes: the one that plays, the one that comes, and how the picture is covered between
DIM SHARED arcgScene AS STRING, arcgNextScene AS STRING, arcgSceneWait AS LONG, arcgSceneNew AS LONG, arcgSceneSince AS LONG
DIM SHARED arcgCoverHow AS STRING, arcgCoverAt AS LONG, arcgCoverLong AS LONG

' sprites that touch: two shapes, and the way out of each other (arcMeet)
DIM SHARED arcgaRound(1 TO 2) AS LONG, arcgaX(1 TO 2) AS SINGLE, arcgaY(1 TO 2) AS SINGLE, arcgaW(1 TO 2) AS SINGLE, arcgaH(1 TO 2) AS SINGLE
DIM SHARED arcgaCos(1 TO 2) AS SINGLE, arcgaSin(1 TO 2) AS SINGLE, arcgNx AS SINGLE, arcgNy AS SINGLE, arcgDeep AS SINGLE
DIM SHARED arcgX1 AS SINGLE, arcgY1 AS SINGLE, arcgX2 AS SINGLE, arcgY2 AS SINGLE ' the box of arcBox
DIM SHARED arcgTouchA AS LONG, arcgTouchB AS LONG, arcgBoxCall AS LONG
REDIM SHARED arcgbCall(0) AS LONG, arcgbKind(0) AS LONG, arcgbX1(0) AS SINGLE, arcgbY1(0) AS SINGLE, arcgbX2(0) AS SINGLE, arcgbY2(0) AS SINGLE

' slopes: the height of the ground on the left and the right of a tile, 0 to 100
DIM SHARED arcgSlopes AS LONG, arcgSlopeL(0 TO 255) AS SINGLE, arcgSlopeR(0 TO 255) AS SINGLE
DIM SHARED arcgWayNot(1 TO 16) AS STRING, arcgAvoids AS LONG, arcgRayX AS SINGLE, arcgRayY AS SINGLE

' more layers of the map. Kind 1 has the tiles of Tiled in arcgCells, 2 is an image, 3 has
' rows of letters
DIM SHARED arcgLayN AS LONG, arcgLayNow AS LONG, arcgLayName(1 TO 24) AS STRING, arcgLayKind(1 TO 24) AS LONG
DIM SHARED arcgLayBase(1 TO 24) AS LONG, arcgLayW(1 TO 24) AS LONG, arcgLayH(1 TO 24) AS LONG, arcgLayX(1 TO 24) AS SINGLE, arcgLayY(1 TO 24) AS SINGLE
DIM SHARED arcgLayParX(1 TO 24) AS SINGLE, arcgLayParY(1 TO 24) AS SINGLE, arcgLayFront(1 TO 24) AS LONG, arcgLayHidden(1 TO 24) AS LONG
DIM SHARED arcgLayPart(1 TO 24) AS SINGLE, arcgLayImg(1 TO 24) AS LONG, arcgLayTileX(1 TO 24) AS LONG, arcgLayTileY(1 TO 24) AS LONG, arcgLayLetter(1 TO 24) AS LONG
REDIM SHARED arcgLayRow(1 TO 24, 0) AS STRING, arcgCells(0) AS _UNSIGNED LONG
DIM SHARED arcgCellN AS LONG, arcgEdits AS LONG, arcgMapFile AS LONG ' -1 while the map is one of Tiled

' the tilesets of Tiled, and the tiles that have something of their own
DIM SHARED arcgSetN AS LONG, arcgSetFirst(1 TO 64) AS LONG, arcgSetCount(1 TO 64) AS LONG, arcgSetCols(1 TO 64) AS LONG, arcgSetW(1 TO 64) AS LONG, arcgSetH(1 TO 64) AS LONG
DIM SHARED arcgSetEdge(1 TO 64) AS LONG, arcgSetGap(1 TO 64) AS LONG, arcgSetX(1 TO 64) AS LONG, arcgSetY(1 TO 64) AS LONG, arcgSetImg(1 TO 64) AS LONG
DIM SHARED arcgOwnN AS LONG, arcgLastTile AS LONG
REDIM SHARED arcgOwnAt(0) AS LONG, arcgOwnLetter(0) AS LONG, arcgOwnImg(0) AS LONG, arcgOwnFilm(0) AS LONG, arcgOwnFilms(0) AS LONG, arcgOwnX(0) AS LONG, arcgOwnY(0) AS LONG, arcgOwnW(0) AS LONG, arcgOwnH(0) AS LONG
DIM SHARED arcgFilmN AS LONG
REDIM SHARED arcgFilmTile(0) AS LONG, arcgFilmTill(0) AS LONG
DIM SHARED arcgCopyN AS LONG, arcgCopyKey(1 TO 600) AS STRING, arcgCopyImg(1 TO 600) AS LONG
DIM SHARED arcgCellWas AS LONG, arcgCellWasSet AS LONG

' the small map
DIM SHARED arcgMiniImg AS LONG, arcgMiniKey AS STRING, arcgMiniX AS SINGLE, arcgMiniY AS SINGLE, arcgMiniK AS SINGLE

' sparks of kinds the program describes
DIM SHARED arcgKindN AS LONG, arcghName(1 TO 32) AS STRING, arcghInkN(1 TO 32) AS LONG, arcghInk(1 TO 32, 1 TO 8) AS _UNSIGNED LONG
DIM SHARED arcghSpeedA(1 TO 32) AS SINGLE, arcghSpeedB(1 TO 32) AS SINGLE, arcghAngle(1 TO 32) AS SINGLE, arcghSpread(1 TO 32) AS SINGLE
DIM SHARED arcghPull(1 TO 32) AS SINGLE, arcghDrag(1 TO 32) AS SINGLE, arcghLifeA(1 TO 32) AS SINGLE, arcghLifeB(1 TO 32) AS SINGLE
DIM SHARED arcghSizeA(1 TO 32) AS SINGLE, arcghSizeB(1 TO 32) AS SINGLE, arcghFade(1 TO 32) AS LONG, arcghTail(1 TO 32) AS SINGLE
DIM SHARED arcghW(1 TO 32) AS SINGLE, arcghH(1 TO 32) AS SINGLE, arcghPic(1 TO 32) AS STRING
DIM SHARED arcgSparkN AS LONG, arcgjKind(1 TO 1000) AS LONG, arcgjX(1 TO 1000) AS SINGLE, arcgjY(1 TO 1000) AS SINGLE
DIM SHARED arcgjVx(1 TO 1000) AS SINGLE, arcgjVy(1 TO 1000) AS SINGLE, arcgjAge(1 TO 1000) AS SINGLE, arcgjLong(1 TO 1000) AS SINGLE

' light, a flash, the frame rate and the picture of the screen
DIM SHARED arcgLightN AS LONG, arcglX(1 TO 64) AS SINGLE, arcglY(1 TO 64) AS SINGLE, arcglR(1 TO 64) AS SINGLE, arcglPart(1 TO 64) AS SINGLE, arcgDarkImg AS LONG
REDIM SHARED arcgDark(0) AS _UNSIGNED LONG
DIM SHARED arcgFlashInk AS _UNSIGNED LONG, arcgFlashLeft AS LONG, arcgFlashLong AS LONG
DIM SHARED arcgDebug AS LONG, arcgRate AS LONG, arcgRateN AS LONG, arcgRateAt AS DOUBLE, arcgSeen AS LONG, arcgSeenWas AS LONG, arcgShotFile AS STRING

' texts in several lines, the box of a dialogue and the menu
DIM SHARED arcgStepN AS LONG, arcgWrapN AS LONG, arcgWrapKey(1 TO 16) AS STRING, arcgWrapped(1 TO 16) AS STRING
REDIM SHARED arcgStepAt(1 TO 256) AS LONG, arcgStepX(1 TO 256) AS SINGLE, arcgStepBreak(1 TO 256) AS LONG, arcgwPart(1 TO 64) AS SINGLE
DIM SHARED arcgSayN AS LONG, arcgSayText(1 TO 32) AS STRING, arcgSayWho(1 TO 32) AS STRING, arcgSayPic(1 TO 32) AS STRING
DIM SHARED arcgSayAt AS LONG, arcgSayAge AS LONG, arcgSayFull AS LONG, arcgSayPages AS LONG, arcgSayDone AS LONG
DIM SHARED arcgSayBack AS _UNSIGNED LONG, arcgSayInk AS _UNSIGNED LONG, arcgSaySpeed AS SINGLE, arcgSaySound AS STRING, arcgSayTop AS LONG
arcgSayBack = &HE0182038~&: arcgSayInk = &HFFFFFFFF~&: arcgSaySpeed = 30
DIM SHARED arcgMenuAt AS LONG, arcgMenuFrame AS LONG, arcgMenuTurn AS LONG, arcgTyped AS STRING

' random numbers that come again, where a sound is, and the music that goes
DIM SHARED arcgRandomOn AS LONG, arcgRandomAt AS DOUBLE
DIM SHARED arcgPan AS SINGLE, arcgPanned AS LONG, arcgvPan(1 TO 12) AS SINGLE, arcgmPan(1 TO 48) AS SINGLE, arcgLeftOff AS SINGLE, arcgRightOff AS SINGLE
' what arcMixRun has worked out: the samples, what the panned sounds leave out on each side,
' and the sample in which the last voice or the tune ended
DIM SHARED arcgRun(0 TO 8191) AS SINGLE, arcgRunLeft(0 TO 8191) AS SINGLE, arcgRunRight(0 TO 8191) AS SINGLE, arcgRunEnd AS LONG
DIM SHARED arcgCopies(1 TO 16) AS LONG, arcgGoing AS LONG, arcgGoingFile AS LONG, arcgGoingLoud AS SINGLE, arcgTuneGoes AS LONG, arcgTuneLoud AS SINGLE
DIM SHARED arcgFadeAt AS LONG, arcgFadeLong AS LONG, arcgMark AS STRING, arcgSlot AS LONG
DIM SHARED arcgMusicOnce AS LONG, arcgFading AS LONG, arcgMouseMoved AS LONG
DIM SHARED arcgTableOf AS STRING, arcgTableText AS STRING, arcgTableKnown AS LONG

'-------------------------------------------------------------------------------
' The window
'-------------------------------------------------------------------------------

' Opens the window: its title and the size of the game in pixels. The window is
' several times as large when the screen has the room, and the game is scaled to
' it, also when the user changes its size. F11 switches to the full screen.
SUB Game (title AS STRING, w AS LONG, h AS LONG)
    DIM k AS LONG
    arcgTitle = title
    arcgW = w: arcgH = h
    IF arcgW < 16 THEN arcgW = 16
    IF arcgH < 16 THEN arcgH = 16
    IF arcgCanvas < -1 THEN _FREEIMAGE arcgCanvas
    arcgCanvas = _NEWIMAGE(arcgW, arcgH, 33)
    k = arcgScaleAsked
    IF k < 1 THEN
        k = INT(_DESKTOPWIDTH * .8 / arcgW)
        IF INT(_DESKTOPHEIGHT * .8 / arcgH) < k THEN k = INT(_DESKTOPHEIGHT * .8 / arcgH)
        IF k < 1 THEN k = 1
    END IF
    arcgWinW = arcgW * k: arcgWinH = arcgH * k
    arcNewScreen
    _TITLE title
    _RESIZE ON
    IF arcgOpen = 0 THEN RANDOMIZE TIMER
    arcgOpen = -1: arcgQuit = 0
    arcgCamX = 0: arcgCamY = 0
    _DEST arcgCanvas
END SUB

' How many times as large as the game the window opens, before Game. Without it
' arcadebox takes the largest that fits the screen well.
SUB GameScale (times AS LONG)
    arcgScaleAsked = times
END SUB

' The condition of the main loop, DO WHILE GameOpen: shows what was drawn, waits
' for the next frame (60 a second), reads the keys and empties the picture. 0 once
' the user has closed the window. LINE, CIRCLE and the other drawing statements of
' the language draw on the game too.
FUNCTION GameOpen%
    IF arcgOpen = 0 THEN Game "", 320, 180
    IF arcgStarted THEN arcFinish
    IF arcgQuit THEN
        arcgStarted = 0
        GameMusicOff
        _DEST 0
        GameOpen% = 0
        EXIT FUNCTION
    END IF
    arcgStarted = -1
    arcgFrame = arcgFrame + 1
    arcTick
    arcPoll
    arcSayKeys
    IF _EXIT THEN arcgQuit = -1
    _DEST arcgCanvas
    arcgLightN = 0
    LINE (0, 0)-(arcgW - 1, arcgH - 1), arcgBack, BF
    GameOpen% = -1
END FUNCTION

' Ends the loop of GameOpen, as the close button of the window does.
SUB GameClose
    arcgQuit = -1
END SUB

' The colour of the empty picture: GameBack GameColor("sky").
SUB GameBack (ink AS _UNSIGNED LONG)
    arcgBack = ink OR &HFF000000~&
END SUB

' Width of the game in pixels.
FUNCTION GameWidth&
    GameWidth& = arcgW
END FUNCTION

' Height of the game in pixels.
FUNCTION GameHeight&
    GameHeight& = arcgH
END FUNCTION

' The number of this frame, from 1. 60 frames are a second.
FUNCTION GameFrame&
    GameFrame& = arcgFrame
END FUNCTION

' -1 in every n-th frame: IF GameEvery(60) THEN is once a second.
FUNCTION GameEvery% (n AS LONG)
    IF n < 2 THEN GameEvery% = -1 ELSE GameEvery% = (arcgFrame MOD n = 0)
END FUNCTION

' The full screen, or the window again with GameFullScreen 0. F11 does the same.
SUB GameFullScreen (OPTIONAL on AS LONG = -1)
    arcgWantFull = (on <> 0)
END SUB

' Shows on the window which names the game asks for and arcadebox does not know: a
' picture, sound, song, tune, key or colour that is written wrong, a file that is
' not there. Without it such a name does nothing. Call it before all else, while you
' write the game, and take it out when it is ready; 0 turns it off again.
SUB GameWarnings (OPTIONAL on AS LONG = -1)
    arcgWarn = (on <> 0): arcgWarnN = 0
END SUB

' A whole number from lowest to highest, both included: RandomFrom(1, 6) is a die.
FUNCTION RandomFrom& (lowest AS LONG, highest AS LONG)
    IF arcgRandomOn THEN RandomFrom& = lowest + INT(arcRoll01# * (highest - lowest + 1#)) ELSE RandomFrom& = lowest + INT(RND * (highest - lowest + 1))
END FUNCTION

' A colour by its name, or as "#RRGGBB". The names are black, white, red, orange,
' yellow, lime, green, cyan, sky, blue, purple, pink, brown, tan, grey and silver,
' each also as a darker one: "dark red".
FUNCTION GameColor~& (colour AS STRING)
    DIM s AS STRING, dark AS LONG, c AS LONG
    s = LCASE$(LTRIM$(RTRIM$(colour)))
    IF LEFT$(s, 1) = "#" AND LEN(s) = 7 THEN
        GameColor~& = &HFF000000~& OR VAL("&H" + MID$(s, 2) + "&")
        EXIT FUNCTION
    END IF
    IF LEFT$(s, 5) = "dark " THEN dark = -1: s = MID$(s, 6)
    SELECT CASE s
        CASE "black": c = 107
        CASE "white": c = 119
        CASE "red": c = 114
        CASE "orange": c = 111
        CASE "yellow": c = 121
        CASE "lime": c = 108
        CASE "green": c = 103
        CASE "cyan": c = 99
        CASE "sky": c = 97
        CASE "blue": c = 98
        CASE "purple": c = 112
        CASE "pink": c = 109
        CASE "brown": c = 110
        CASE "tan": c = 116
        CASE "grey", "gray": c = 100
        CASE "silver": c = 115
        CASE ELSE: c = 119: arcWarn "colour", colour
    END SELECT
    IF arcgLettersSet = 0 THEN arcLetters
    IF dark THEN c = c - 32
    GameColor~& = arcgLetter(c)
END FUNCTION

'-------------------------------------------------------------------------------
' Time: pause, slow motion, timers and values that glide
'-------------------------------------------------------------------------------

' Holds the game: sprites do not move or play their pictures, sparks, timers, tweens
' and the music stand still. The loop goes on, so that a menu can be drawn, and what
' the program moves itself it holds with IF GamePaused = 0. GamePause 0 goes on.
SUB GamePause (OPTIONAL on AS LONG = -1)
    IF (on <> 0) = arcgPaused THEN EXIT SUB
    arcgPaused = (on <> 0)
    IF arcgPaused THEN
        arcgHeldMusic = 0: arcgHeldTune = 0
        IF arcgMusic > 0 THEN IF _SNDPLAYING(arcgMusic) THEN _SNDPAUSE arcgMusic: arcgHeldMusic = arcgMusic
        IF TunePlaying THEN TunePause: arcgHeldTune = -1
    ELSE
        IF arcgHeldMusic > 0 AND arcgHeldMusic = arcgMusic THEN IF arcgMusicOnce THEN _SNDPLAY arcgMusic ELSE _SNDLOOP arcgMusic
        IF arcgHeldTune THEN TunePause 0
    END IF
END SUB

' -1 while the game is held.
FUNCTION GamePaused%
    GamePaused% = arcgPaused
END FUNCTION

' How fast the whole game runs, from .1 to 4: .3 is slow motion, 1 is 60 frames a second.
' Sounds and music keep their speed.
SUB GameSpeed (speed AS SINGLE)
    arcgSpeed = arcWithin!(speed, .1, 4)
END SUB

' Starts a timer that is done after so many frames (60 are a second), and with again = -1
' again and again. The same name starts it anew.
SUB TimerSet (name$, frames AS LONG, OPTIONAL again AS LONG = 0)
    DIM i AS LONG
    i = arcTimerAt&(name$)
    IF i = 0 THEN
        IF arcgTimeN = 64 THEN EXIT SUB
        arcgTimeN = arcgTimeN + 1: i = arcgTimeN
        arcgxName(i) = name$
    END IF
    arcgxEvery(i) = 0: arcgxHit(i) = 0
    IF frames < 1 THEN arcgxDue(i) = arcgClock + 1 ELSE arcgxDue(i) = arcgClock + frames
    IF again THEN arcgxEvery(i) = arcgxDue(i) - arcgClock
END SUB

' -1 only in the frame in which the timer is done.
FUNCTION TimerDone% (name$)
    DIM i AS LONG
    i = arcTimerAt&(name$)
    IF i THEN TimerDone% = arcgxHit(i)
END FUNCTION

' How many frames the timer still has; 0 when it does not run.
FUNCTION TimerLeft& (name$)
    DIM i AS LONG
    i = arcTimerAt&(name$)
    IF i THEN IF arcgxDue(i) > arcgClock THEN TimerLeft& = arcgxDue(i) - arcgClock
END FUNCTION

' Ends a timer before it is done.
SUB TimerStop (name$)
    DIM i AS LONG
    i = arcTimerAt&(name$)
    IF i = 0 THEN EXIT SUB
    arcgxName(i) = arcgxName(arcgTimeN): arcgxDue(i) = arcgxDue(arcgTimeN)
    arcgxEvery(i) = arcgxEvery(arcgTimeN): arcgxHit(i) = arcgxHit(arcgTimeN)
    arcgTimeN = arcgTimeN - 1
END SUB

' A value that glides from one number to another in so many frames; TweenAt gives it.
' ease is how (see GameEase). again: 0 once, 1 from the start again, 2 there and back.
SUB TweenStart (name$, from AS SINGLE, upTo AS SINGLE, frames AS LONG, OPTIONAL ease AS STRING = "linear", OPTIONAL again AS LONG = 0)
    DIM i AS LONG
    i = arcTweenAt&(name$)
    IF i = 0 THEN
        IF arcgTweenN = 64 THEN EXIT SUB
        arcgTweenN = arcgTweenN + 1: i = arcgTweenN
        arcgzName(i) = name$
    END IF
    arcgzFrom(i) = from: arcgzTo(i) = upTo: arcgzSince(i) = arcgClock: arcgzLong(i) = frames
    IF frames < 1 THEN arcgzLong(i) = 1
    arcgzEase(i) = ease: arcgzAgain(i) = again
END SUB

' The value now; 0 when there is no such tween.
FUNCTION TweenAt! (name$)
    DIM i AS LONG, n AS LONG, part AS SINGLE
    i = arcTweenAt&(name$)
    IF i = 0 THEN arcWarn "tween", name$: EXIT FUNCTION
    n = arcgClock - arcgzSince(i)
    IF arcgzAgain(i) = 0 THEN
        IF n >= arcgzLong(i) THEN TweenAt! = arcgzTo(i): EXIT FUNCTION
    ELSEIF arcgzAgain(i) = 2 THEN
        n = n MOD (arcgzLong(i) * 2)
        IF n > arcgzLong(i) THEN n = arcgzLong(i) * 2 - n
    ELSE
        n = n MOD arcgzLong(i)
    END IF
    part = GameEase!(n / arcgzLong(i), arcgzEase(i))
    TweenAt! = arcgzFrom(i) + (arcgzTo(i) - arcgzFrom(i)) * part
END FUNCTION

' -1 once the value has arrived; never for one that starts again.
FUNCTION TweenDone% (name$)
    DIM i AS LONG
    i = arcTweenAt&(name$)
    IF i THEN TweenDone% = (arcgzAgain(i) = 0 AND arcgClock - arcgzSince(i) >= arcgzLong(i))
END FUNCTION

' Bends a part from 0 to 1: linear, in (starts slowly), out (ends slowly), inout, back
' (goes a little too far), bounce or elastic.
FUNCTION GameEase! (part AS SINGLE, ease AS STRING)
    DIM t AS SINGLE
    t = arcUnit!(part)
    SELECT CASE LCASE$(ease)
        CASE "in": t = t * t
        CASE "out": t = t * (2 - t)
        CASE "inout": IF t < .5 THEN t = 2 * t * t ELSE t = 1 - 2 * (1 - t) * (1 - t)
        CASE "back": t = 1 + 2.70158 * (t - 1) ^ 3 + 1.70158 * (t - 1) ^ 2
        CASE "bounce"
            IF t < 1 / 2.75 THEN
                t = 7.5625 * t * t
            ELSEIF t < 2 / 2.75 THEN
                t = 7.5625 * (t - 1.5 / 2.75) ^ 2 + .75
            ELSEIF t < 2.5 / 2.75 THEN
                t = 7.5625 * (t - 2.25 / 2.75) ^ 2 + .9375
            ELSE
                t = 7.5625 * (t - 2.625 / 2.75) ^ 2 + .984375
            END IF
        CASE "elastic": IF t > 0 AND t < 1 THEN t = 1 + 2 ^ (-10 * t) * SIN((10 * t - .75) * 2.0943951)
        CASE "linear", ""
        CASE ELSE: arcWarn "ease", ease
    END SELECT
    GameEase! = t
END FUNCTION

'-------------------------------------------------------------------------------
' Scenes
'-------------------------------------------------------------------------------

' Goes to another scene, a title or a level: a name that SceneIs asks for in the loop.
' how covers the picture and shows it again, frames long in all: fade, wipe, circle, or
' cut for at once. The scene changes in the middle.
SUB SceneGo (scene$, OPTIONAL how AS STRING = "fade", OPTIONAL frames AS LONG = 40)
    ' asked for again in every frame until it comes
    IF arcgSceneWait <> 0 AND arcgNextScene = scene$ THEN EXIT SUB
    IF arcgSceneWait = 0 THEN
        arcgCoverAt = 0: arcgCoverLong = frames: arcgCoverHow = LCASE$(how)
        IF frames < 2 OR arcgCoverHow = "cut" OR arcgStarted = 0 THEN arcgCoverLong = 0
        IF INSTR("|fade|wipe|circle|cut|", "|" + arcgCoverHow + "|") = 0 THEN arcWarn "scene change", how
    END IF
    arcgNextScene = scene$: arcgSceneWait = -1
END SUB

' -1 while this scene plays.
FUNCTION SceneIs% (scene$)
    SceneIs% = (arcgScene = scene$)
END FUNCTION

' The name of the scene that plays.
FUNCTION SceneName$
    SceneName$ = arcgScene
END FUNCTION

' -1 only in the first frame of a scene: the place to set it up.
FUNCTION SceneStarts%
    SceneStarts% = arcgSceneNew
END FUNCTION

' The number of this frame in its scene, from 1.
FUNCTION SceneFrame&
    SceneFrame& = arcgFrame - arcgSceneSince + 1
END FUNCTION

' -1 while one scene goes and the next one comes.
FUNCTION SceneChanging%
    SceneChanging% = (arcgSceneWait <> 0 OR arcgCoverAt < arcgCoverLong)
END FUNCTION

'-------------------------------------------------------------------------------
' Keys, mouse and game controllers
'-------------------------------------------------------------------------------

' -1 while a key is down. name is an action or a key.
'
'   actions:  left right up down jump fire start
'   keys:     a to z, 0 to 9, space enter esc tab backspace shift ctrl alt
'             home end pgup pgdn insert delete f1 to f12, the arrows: arrowleft
'             arrowright arrowup arrowdown
'   game controller:  pad left, pad right, pad up, pad down (cross or stick),
'             pad a, pad b, pad x, pad y, pad l, pad r, pad start, pad back;
'             "pad2 a" is the second controller
'
' An action answers to the arrow keys or W A S D, to Space and to the controller,
' without setting anything up. "left2", "jump2" and so on are the second player:
' W A S D and the second controller, and the first player keeps the arrows.
FUNCTION KeyHeld% (key AS STRING)
    KeyHeld% = arcAsk%(key, 0)
END FUNCTION

' -1 only in the frame in which the key goes down. Names as in KeyHeld.
FUNCTION KeyPressed% (key AS STRING)
    KeyPressed% = arcAsk%(key, -1)
END FUNCTION

' Gives an action other keys, or makes one: SetKeys "bomb", "b,shift,pad y".
SUB SetKeys (action AS STRING, keys AS STRING)
    DIM i AS LONG, s AS STRING
    s = LCASE$(action)
    FOR i = 1 TO arcgActN
        IF arcgActName(i) = s THEN EXIT FOR
    NEXT
    IF i > 64 THEN EXIT SUB
    IF i > arcgActN THEN arcgActN = i
    arcgActName(i) = s
    arcgActKeys(i) = LCASE$(keys)
END SUB

' The keys that an action has now, as SetKeys takes them; "" when it is none.
FUNCTION KeysOf$ (action AS STRING)
    DIM i AS LONG
    KeysOf$ = arcUsual$(LCASE$(action))
    FOR i = 1 TO arcgActN
        IF arcgActName(i) = LCASE$(action) THEN KeysOf$ = arcgActKeys(i)
    NEXT
END FUNCTION

' The name of a key or a button of a controller that went down in this frame, or "": for
' a game that asks for its keys.  k$ = KeyAny$: IF k$ <> "" THEN SetKeys "jump", k$
FUNCTION KeyAny$
    DIM i AS LONG, j AS LONG, names AS STRING, s AS STRING
    names = "arrowleft,arrowright,arrowup,arrowdown,space,enter,esc,tab,backspace,shift,ctrl,alt,home,end,pgup,pgdn,insert,delete"
    names = names + ",f1,f2,f3,f4,f5,f6,f7,f8,f9,f10,f12,"
    i = 1
    DO WHILE arcgHitN > 0 AND i < LEN(names)
        j = INSTR(i, names, ",")
        s = MID$(names, i, j - i)
        IF arcKey%(s, -1) THEN KeyAny$ = s: EXIT FUNCTION
        i = j + 1
    LOOP
    FOR i = 1 TO arcgHitN
        ' a comma parts keys in SetKeys
        IF arcgHit(i) > 32 AND arcgHit(i) < 127 AND arcgHit(i) <> 44 THEN KeyAny$ = CHR$(arcgHit(i)): EXIT FUNCTION
    NEXT
    FOR i = 1 TO 4
        FOR j = 1 TO 14
            IF arcgPad(i, j) <> 0 AND arcgPadWas(i, j) = 0 THEN
                s = "pad"
                IF i > 1 THEN s = s + _TOSTR$(i)
                s = s + " " + arcButton$(j)
                IF RIGHT$(s, 1) <> " " THEN KeyAny$ = s: EXIT FUNCTION
            END IF
        NEXT
    NEXT
END FUNCTION

' Keeps the keys of all SetKeys for the next time the game is played.
SUB KeysSave
    DIM i AS LONG, s AS STRING
    FOR i = 1 TO arcgActN
        s = s + arcgActName(i) + CHR$(9) + arcgActKeys(i) + CHR$(10)
    NEXT
    arcgMark = CHR$(1) + "K"
    arcKeep "", s
    arcgMark = ""
END SUB

' Takes the keys that KeysSave kept; -1 when there were some. Call it after Game and
' after the SetKeys of the game.
FUNCTION KeysLoad%
    DIM s AS STRING, i AS LONG, j AS LONG, found AS LONG
    arcgMark = CHR$(1) + "K"
    s = arcKept$("", found)
    arcgMark = ""
    DO WHILE s <> ""
        i = INSTR(s, CHR$(9)): j = INSTR(s, CHR$(10))
        IF i = 0 OR j < i THEN EXIT DO
        SetKeys LEFT$(s, i - 1), MID$(s, i + 1, j - i - 1)
        KeysLoad% = -1
        s = MID$(s, j + 1)
    LOOP
END FUNCTION

' How many game controllers there are, up to 4. They are looked for once a second.
FUNCTION GameControllers&
    GameControllers& = arcgPadN
    IF arcgPadN > 4 THEN GameControllers& = 4
    IF arcgPadN < 0 THEN GameControllers& = 0
END FUNCTION

' Adds what is typed in this frame to a text, any letter, Thai too, up to most letters;
' Backspace takes the last one away. For the name of a player.
SUB GameType (text$, OPTIONAL most AS LONG = 20)
    DIM p AS LONG, c AS LONG, n AS LONG, i AS LONG
    p = 1
    DO WHILE p <= LEN(text$)
        c = arcChar&(text$, p): p = p + arcgCpLen: n = n + 1
    LOOP
    p = 1
    DO WHILE p <= LEN(arcgTyped)
        c = arcChar&(arcgTyped, p)
        IF c = 8 THEN
            IF n > 0 THEN
                i = LEN(text$)
                DO WHILE i > 1 AND (ASC(text$, i) AND &HC0) = &H80
                    i = i - 1
                LOOP
                text$ = LEFT$(text$, i - 1): n = n - 1
            END IF
        ELSEIF n < most THEN
            text$ = text$ + MID$(arcgTyped, p, arcgCpLen): n = n + 1
        END IF
        p = p + arcgCpLen
    LOOP
END SUB

' Where the mouse is, in the world of the sprites (the camera is counted in).
FUNCTION MouseAtX!
    MouseAtX! = arcgMx + arcgCamX
END FUNCTION

FUNCTION MouseAtY!
    MouseAtY! = arcgMy + arcgCamY
END FUNCTION

' -1 while a mouse button is down: 1 left, 2 right, 3 middle.
FUNCTION MouseHeld% (OPTIONAL button AS LONG = 1)
    IF button >= 1 AND button <= 3 THEN MouseHeld% = arcgMouse(button)
END FUNCTION

' -1 only in the frame in which the mouse button goes down.
FUNCTION MousePressed% (OPTIONAL button AS LONG = 1)
    IF button >= 1 AND button <= 3 THEN MousePressed% = arcgMouseHit(button)
END FUNCTION

'-------------------------------------------------------------------------------
' Pictures
'-------------------------------------------------------------------------------

' A picture drawn with letters, without a file. | starts the next row and / the
' next frame of an animation, which plays at speed frames a second.
'
'   PictureArt "heart", ".r.r.|rrrrr|rrrrr|.rrr.|..r.."
'
'   . or a space  nothing       k black   w white   r red     o orange  y yellow
'   l lime   g green   c cyan   a sky     b blue    p purple  m pink    n brown
'   t tan    d grey    s silver           a capital letter is the darker colour
SUB PictureArt (name$, art AS STRING, OPTIONAL speed AS SINGLE = 8)
    DIM i AS LONG, c AS LONG, x AS LONG, y AS LONG, w AS LONG, h AS LONG, n AS LONG, img AS LONG, was AS LONG
    IF arcgLettersSet = 0 THEN arcLetters
    n = 1
    FOR i = 1 TO LEN(art) ' its size
        c = ASC(art, i)
        IF c = 124 THEN
            x = 0: y = y + 1
        ELSEIF c = 47 THEN
            x = 0: y = 0: n = n + 1
        ELSE
            x = x + 1
            IF x > w THEN w = x
            IF y >= h THEN h = y + 1
        END IF
    NEXT
    IF w = 0 THEN EXIT SUB
    img = _NEWIMAGE(w * n, h, 32)
    was = _DEST
    _DEST img
    x = 0: y = 0: n = 0
    FOR i = 1 TO LEN(art)
        c = ASC(art, i)
        IF c = 124 THEN
            x = 0: y = y + 1
        ELSEIF c = 47 THEN
            x = 0: y = 0: n = n + 1
        ELSE
            IF arcgLetter(c) THEN PSET (n * w + x, y), arcgLetter(c)
            x = x + 1
        END IF
    NEXT
    _DEST was
    arcAddPicture name$, img, w, h, n + 1, speed
END SUB

' The colour of a letter in the PictureArt statements after this one.
SUB PictureInk (letter AS STRING, ink AS _UNSIGNED LONG)
    IF arcgLettersSet = 0 THEN arcLetters
    IF letter <> "" THEN arcgLetter(ASC(letter)) = ink
END SUB

' A picture from a file (PNG, JPEG, BMP, GIF). frames is how many frames of an
' animation lie side by side in it, and speed how many play in a second. Without
' the file the picture is a pink box, so that the game still runs.
SUB PictureFile (name$, file AS STRING, OPTIONAL frames AS LONG = 1, OPTIONAL speed AS SINGLE = 8)
    DIM img AS LONG, n AS LONG
    n = frames
    IF n < 1 THEN n = 1
    img = arcLoadImage&(file)
    IF img < -1 THEN
        IF n > _WIDTH(img) THEN n = _WIDTH(img) ' a frame is at least a pixel wide
        arcAddPicture name$, img, _WIDTH(img) \ n, _HEIGHT(img), n, speed
    ELSE
        arcMissing name$, 16, 16
        arcWarnFile file
    END IF
END SUB

' A picture cut from a sheet of equal cells, counted from 1, row by row: frames of
' them from the cell first on.
SUB PictureSheet (name$, file AS STRING, cellW AS LONG, cellH AS LONG, first AS LONG, OPTIONAL frames AS LONG = 1, OPTIONAL speed AS SINGLE = 8)
    DIM img AS LONG, strip AS LONG, i AS LONG, across AS LONG, n AS LONG, cx AS LONG, cy AS LONG
    IF cellW < 1 OR cellH < 1 THEN EXIT SUB
    n = frames
    IF n < 1 THEN n = 1
    img = arcSheetImage&(file)
    IF img < -1 THEN across = _WIDTH(img) \ cellW
    IF across < 1 THEN
        arcMissing name$, cellW, cellH
        arcWarnFile file
        EXIT SUB
    END IF
    strip = _NEWIMAGE(cellW * n, cellH, 32)
    FOR i = 0 TO n - 1
        cx = ((first - 1 + i) MOD across) * cellW
        cy = ((first - 1 + i) \ across) * cellH
        _PUTIMAGE (i * cellW, 0)-(i * cellW + cellW - 1, cellH - 1), img, strip, (cx, cy)-(cx + cellW - 1, cy + cellH - 1)
    NEXT
    arcAddPicture name$, strip, cellW, cellH, n, speed
END SUB

' A picture from an image of the program (_NEWIMAGE, drawn on with _DEST). It is
' copied: the program may free its image.
SUB PictureImage (name$, image AS LONG, OPTIONAL frames AS LONG = 1, OPTIONAL speed AS SINGLE = 8)
    DIM img AS LONG, n AS LONG
    n = frames
    IF n < 1 THEN n = 1
    IF image >= -1 THEN EXIT SUB
    IF n > _WIDTH(image) THEN n = _WIDTH(image)
    img = _NEWIMAGE(_WIDTH(image), _HEIGHT(image), 32)
    _PUTIMAGE (0, 0), image, img
    arcAddPicture name$, img, _WIDTH(img) \ n, _HEIGHT(img), n, speed
END SUB

' An animation made of frames of another picture, in any order: PictureFrames "walk",
' "hero", "1 2 3 2", 8. from$ may be a picture of PictureArt, a file or a sheet.
SUB PictureFrames (name$, from$, frames AS STRING, OPTIONAL speed AS SINGLE = 8)
    DIM p AS LONG, i AS LONG, n AS LONG, f AS LONG, k AS LONG, img AS LONG, w AS STRING
    p = arcPicture&(from$)
    IF p = 0 THEN arcWarn "picture", from$: EXIT SUB
    i = 1
    DO
        w = arcTake$(frames, i)
        IF w = "" OR n = 256 THEN EXIT DO
        n = n + 1
    LOOP
    IF n = 0 THEN EXIT SUB
    img = _NEWIMAGE(arcgpW(p) * n, arcgpH(p), 32)
    i = 1
    FOR k = 0 TO n - 1
        f = CLNG(arcWithin!(VAL(arcTake$(frames, i)), 1, arcgpFrames(p))) - 1
        _PUTIMAGE (k * arcgpW(p), 0), arcgpImg(p), img, (f * arcgpW(p), 0)-(f * arcgpW(p) + arcgpW(p) - 1, arcgpH(p) - 1)
    NEXT
    arcAddPicture name$, img, arcgpW(p), arcgpH(p), n, speed
END SUB

' Width and height of a picture (of one frame); 0 when there is no such picture.
FUNCTION PictureWidth& (name$)
    DIM p AS LONG
    p = arcPicture&(name$)
    IF p THEN PictureWidth& = arcgpW(p)
END FUNCTION

FUNCTION PictureHeight& (name$)
    DIM p AS LONG
    p = arcPicture&(name$)
    IF p THEN PictureHeight& = arcgpH(p)
END FUNCTION

' Draws a picture without a sprite, its top left corner at x, y of the window: for
' lives, icons and title pictures. The camera does not move it.
SUB GamePicture (name$, x AS SINGLE, y AS SINGLE, OPTIONAL size AS SINGLE = 1)
    DIM p AS LONG
    p = arcPicture&(name$)
    IF p = 0 THEN arcWarn "picture", name$: EXIT SUB
    arcPaint p, arcFrameNow&(p, 0, 0), CLNG(x), CLNG(y), CLNG(arcgpW(p) * size), CLNG(arcgpH(p) * size), 0
END SUB

' Draws a picture again and again across the foot of the window, behind everything
' else: call it first. It moves speed times as fast as the camera: .5 looks far away,
' 0 stands still. drift moves it by itself, in pixels per frame. fill = -1 repeats it
' upwards too, for stars and walls. upSpeed is how fast it moves up and down with the
' camera, and lift puts it so many pixels higher.
SUB Backdrop (name$, OPTIONAL speed AS SINGLE = 0, OPTIONAL drift AS SINGLE = 0, OPTIONAL fill AS LONG = 0, OPTIONAL upSpeed AS SINGLE = 0, OPTIONAL lift AS SINGLE = 0)
    DIM p AS LONG, x AS LONG, y AS LONG, f AS LONG, foot AS LONG
    p = arcPicture&(name$)
    IF p = 0 THEN arcWarn "picture", name$: EXIT SUB
    foot = arcgH - CLNG(lift + arcgCamY * upSpeed)
    IF fill <> 0 AND foot < arcgH THEN foot = foot - arcgpH(p) * INT((foot - arcgH) / arcgpH(p))
    f = arcFrameNow&(p, 0, 0)
    x = -(CLNG(arcgCamX * speed + arcgClock * drift) MOD arcgpW(p))
    IF x > 0 THEN x = x - arcgpW(p)
    DO WHILE x < arcgW
        y = foot - arcgpH(p) ' from the foot up
        DO
            arcPaint p, f, x, y, arcgpW(p), arcgpH(p), 0
            y = y - arcgpH(p)
        LOOP WHILE fill <> 0 AND y + arcgpH(p) > 0
        x = x + arcgpW(p)
    LOOP
END SUB

'-------------------------------------------------------------------------------
' Sprites
'-------------------------------------------------------------------------------

' Puts the sprite at x, y and shows it, with another picture if one is given.
SUB Sprite_Place (s AS Sprite, x AS SINGLE, y AS SINGLE, OPTIONAL picture AS STRING = "")
    s.x = x: s.y = y
    IF picture <> "" THEN s.pic = picture
    s.hidden = 0
END SUB

' Puts the sprite in the middle of the nth tile of the map that is this letter, and
' shows it. A letter without a MapTile is only a mark and is not seen.
SUB Sprite_StartAt (s AS Sprite, letter AS STRING, OPTIONAL nth AS LONG = 1, OPTIONAL picture AS STRING = "")
    DIM r AS LONG, c AS LONG, n AS LONG
    IF picture <> "" THEN s.pic = picture
    s.hidden = -1
    IF letter = "" THEN EXIT SUB
    FOR r = 0 TO arcgRows - 1
        c = 0
        DO
            c = INSTR(c + 1, arcgMap(r), LEFT$(letter, 1))
            IF c = 0 THEN EXIT DO
            n = n + 1
            IF n = nth THEN
                s.x = (c - .5) * arcgCell: s.y = (r + .5) * arcgCell
                s.hidden = 0
                EXIT SUB
            END IF
        LOOP
    NEXT
END SUB

' Takes the sprite out of the game until Place or StartAt.
SUB Sprite_Hide (s AS Sprite)
    s.hidden = -1
END SUB

' -1 when the sprite is in the game: it has a picture and is not hidden.
FUNCTION Sprite_IsShown% (s AS Sprite)
    Sprite_IsShown% = (s.hidden = 0 AND s.pic <> "")
END FUNCTION

' Draws the sprite, if the camera sees it.
SUB Sprite_Draw (s AS Sprite)
    DIM p AS LONG, f AS LONG, x AS LONG, y AS LONG, w AS LONG, h AS LONG, big AS SINGLE, way AS LONG, img AS LONG
    IF s.hidden THEN EXIT SUB
    IF s.arcOnce THEN arcOnceStep s
    p = arcPicOf&(s) ' also while it blinks: the animation goes on
    IF arcgDebug THEN IF p THEN arcDebugBox s
    IF s.blink > 0 THEN
        IF arcgTicked THEN s.blink = s.blink - 1
        IF s.blink AND 4 THEN EXIT SUB
    END IF
    IF p = 0 THEN EXIT SUB
    w = arcgpW(p): h = arcgpH(p): img = arcgpFast(p)
    IF arcgpFrames(p) > 1 THEN f = arcFrameOf&(s, p, 0) - 1
    f = f * w ' where the frame starts in the image
    IF s.turn <> 0 THEN
        way = CLNG(s.turn * 64 / 360) AND 63
        IF way THEN
            ' a mirrored sprite is the mirrored picture turned the other way
            IF s.flip THEN way = 64 - way
            img = arcgtImg(arcTurned&(p, f \ w + 1, way))
            w = _WIDTH(img): h = w: f = 0
        END IF
    END IF
    way = f + w - 1: p = h - 1 ' the last pixel of the frame
    big = s.size
    IF big <> 0 AND big <> 1 THEN w = CLNG(w * big): h = CLNG(h * big)
    x = INT(s.x - arcgCamX - w / 2# + .5): y = INT(s.y - arcgCamY - h / 2# + .5)
    IF x >= arcgW OR y >= arcgH OR x + w <= 0 OR y + h <= 0 OR w < 1 OR h < 1 THEN EXIT SUB
    w = x + w - 1: h = y + h - 1
    IF s.flip THEN _PUTIMAGE (w, y)-(x, h), img, , (f, 0)-(way, p) ELSE _PUTIMAGE (x, y)-(w, h), img, , (f, 0)-(way, p)
END SUB

' Moves the sprite by vx, vy. Solid tiles of the map stop it: then hitWall, hitTop
' or onGround say where, and the speed that way becomes 0. The map also ends in
' walls on the left and the right.
SUB Sprite_Move (s AS Sprite)
    IF s.hidden <> 0 OR arcgPaused <> 0 THEN EXIT SUB
    arcReady s
    arcMoveOn s
END SUB

' Moves the sprite in all directions with left, right, up and down, in front of
' solid tiles and inside the map or the window. The second player has player 2.
SUB Sprite_MoveByKeys (s AS Sprite, speed AS SINGLE, OPTIONAL player AS LONG = 1)
    DIM dx AS SINGLE, dy AS SINGLE, p AS STRING
    IF s.hidden <> 0 OR arcgPaused <> 0 THEN EXIT SUB
    IF player = 2 THEN p = "2"
    dx = KeyHeld("left" + p) - KeyHeld("right" + p)
    dy = KeyHeld("up" + p) - KeyHeld("down" + p)
    IF dx <> 0 AND dy <> 0 THEN dx = dx * .7071: dy = dy * .7071
    IF dx < 0 THEN s.flip = -1
    IF dx > 0 THEN s.flip = 0
    s.vx = dx * speed: s.vy = dy * speed
    arcGo s, s.vx, s.vy, 0
    Sprite_KeepInside s
END SUB

' A hero that runs and jumps: left, right and jump, with gravity and the tiles of
' the map as the ground. jump is the speed upwards, 5 for about 50 pixels; a short
' press jumps lower. A jump just after an edge or just before landing still counts.
SUB Sprite_WalkAndJump (s AS Sprite, speed AS SINGLE, jump AS SINGLE, OPTIONAL gravity AS SINGLE = .25, OPTIONAL player AS LONG = 1)
    DIM p AS STRING, dx AS SINGLE
    IF s.hidden <> 0 OR arcgPaused <> 0 THEN EXIT SUB
    arcgJumps = -1
    IF player = 2 THEN p = "2"
    dx = KeyHeld("left" + p) - KeyHeld("right" + p)
    IF dx < 0 THEN s.flip = -1
    IF dx > 0 THEN s.flip = 0
    s.vx = dx * speed
    IF s.onGround THEN s.arcCoyote = 6 ELSE IF s.arcCoyote > 0 THEN s.arcCoyote = s.arcCoyote - 1
    IF KeyPressed("jump" + p) THEN s.arcBuffer = 6 ELSE IF s.arcBuffer > 0 THEN s.arcBuffer = s.arcBuffer - 1
    IF s.arcBuffer > 0 AND s.arcCoyote > 0 THEN
        s.vy = -jump
        s.arcBuffer = 0: s.arcCoyote = 0: s.arcRising = -1
    END IF
    IF s.arcRising THEN
        IF s.vy >= 0 THEN
            s.arcRising = 0
        ELSEIF KeyHeld("jump" + p) = 0 THEN
            s.vy = s.vy * .45: s.arcRising = 0
        END IF
    END IF
    s.vy = s.vy + gravity
    IF s.vy > 7 THEN s.vy = 7
    arcReady s
    arcMoveOn s
END SUB

' Moves the sprite where it points (see turn). Walls stop it.
SUB Sprite_Forward (s AS Sprite, speed AS SINGLE)
    s.vx = SIN(s.turn * .01745329) * speed
    s.vy = -COS(s.turn * .01745329) * speed
    IF s.hidden = 0 AND arcgPaused = 0 THEN arcGo s, s.vx, s.vy, 0
END SUB

' Turns the sprite towards the point x, y, at most most degrees at a time.
SUB Sprite_TurnTo (s AS Sprite, x AS SINGLE, y AS SINGLE, OPTIONAL most AS SINGLE = 360)
    DIM a AS SINGLE
    IF x = s.x AND y = s.y THEN EXIT SUB
    a = _ATAN2(x - s.x, s.y - y) * 57.29578 - s.turn
    a = a - 360 * INT((a + 180) / 360)
    IF a > most THEN a = most
    IF a < -most THEN a = -most
    s.turn = s.turn + a
    s.turn = s.turn - 360 * INT(s.turn / 360)
END SUB

' Moves the sprite straight towards the point x, y. It stops there, or at a wall.
SUB Sprite_GoTo (s AS Sprite, x AS SINGLE, y AS SINGLE, speed AS SINGLE)
    DIM dx AS SINGLE, dy AS SINGLE, d AS SINGLE
    IF s.hidden <> 0 OR arcgPaused <> 0 THEN EXIT SUB
    dx = x - s.x: dy = y - s.y
    d = SQR(dx * dx + dy * dy)
    IF d > speed AND d > 0 THEN dx = dx * speed / d: dy = dy * speed / d
    s.vx = dx: s.vy = dy
    IF dx < -.01 THEN s.flip = -1
    IF dx > .01 THEN s.flip = 0
    arcGo s, dx, dy, 0
END SUB

' Moves the sprite towards the point x, y by the shortest way around the solid tiles
' of the map. It stays where it is when there is no way. Any number of sprites may
' do this at once. across = -1 also goes across from tile to tile where both sides are
' open, and the tiles with a letter of avoid$, water for example, are walls to it.
SUB Sprite_FindWay (s AS Sprite, x AS SINGLE, y AS SINGLE, speed AS SINGLE, OPTIONAL across AS LONG = 0, OPTIONAL avoid AS STRING = "")
    DIM c AS LONG, r AS LONG, w AS LONG, d AS LONG, best AS LONG, toC AS LONG, toR AS LONG, i AS LONG, nc AS LONG, nr AS LONG
    DIM mx AS SINGLE, my AS SINGLE, dx AS SINGLE, dy AS SINGLE
    IF s.hidden <> 0 OR arcgPaused <> 0 THEN EXIT SUB
    IF arcgCell = 0 OR arcgRows = 0 THEN Sprite_GoTo s, x, y, speed: EXIT SUB
    c = INT(s.x / arcgCell): r = INT(s.y / arcgCell)
    toC = INT(x / arcgCell): toR = INT(y / arcgCell)
    IF c = toC AND r = toR THEN Sprite_GoTo s, x, y, speed: EXIT SUB
    IF c < 0 OR r < 0 OR c >= arcgCols OR r >= arcgRows THEN EXIT SUB
    IF toC < 0 OR toR < 0 OR toC >= arcgCols OR toR >= arcgRows THEN EXIT SUB
    w = arcWayTo&(toC, toR, avoid)
    best = arcgWay(w + r * arcgCols + c)
    IF best < 1 THEN EXIT SUB
    IF across THEN arcWayAcross s, c, r, w, speed: EXIT SUB
    toC = -1
    FOR i = 1 TO 4
        nc = c: nr = r
        SELECT CASE i
            CASE 1: nc = c - 1
            CASE 2: nc = c + 1
            CASE 3: nr = r - 1
            CASE 4: nr = r + 1
        END SELECT
        IF nc >= 0 AND nr >= 0 AND nc < arcgCols AND nr < arcgRows THEN
            d = arcgWay(w + nr * arcgCols + nc)
            IF d >= 0 AND d < best THEN best = d: toC = nc: toR = nr
        END IF
    NEXT
    IF toC < 0 THEN EXIT SUB
    mx = (toC + .5) * arcgCell - s.x: my = (toR + .5) * arcgCell - s.y
    ' first into the middle of the lane, so that corners do not hold it
    IF toC <> c THEN
        IF ABS(my) > .01 THEN dy = arcUpTo!(my, speed) ELSE dx = arcUpTo!(mx, speed)
    ELSE
        IF ABS(mx) > .01 THEN dx = arcUpTo!(mx, speed) ELSE dy = arcUpTo!(my, speed)
    END IF
    IF dx < 0 THEN s.flip = -1
    IF dx > 0 THEN s.flip = 0
    s.vx = dx: s.vy = dy
    arcGo s, dx, dy, 0
END SUB

' Moves the sprite by vx, vy, through tiles, and sends it back at the edge of the map
' or the window: its vx or vy changes sign.
SUB Sprite_BounceInside (s AS Sprite)
    IF s.hidden <> 0 OR arcgPaused <> 0 THEN EXIT SUB
    arcLook s
    arcBounce s
END SUB

' Holds the sprite inside the map, or inside the window when there is no map.
SUB Sprite_KeepInside (s AS Sprite)
    arcLook s
    arcKeepIn s
END SUB

' A sprite that leaves the map or the window on one side comes back on the other.
SUB Sprite_WrapAround (s AS Sprite)
    arcBox s
    IF arcgX2 < 0 THEN s.x = s.x + arcWorldW! + (arcgX2 - arcgX1)
    IF arcgX1 > arcWorldW! THEN s.x = s.x - arcWorldW! - (arcgX2 - arcgX1)
    IF arcgY2 < 0 THEN s.y = s.y + arcWorldH! + (arcgY2 - arcgY1)
    IF arcgY1 > arcWorldH! THEN s.y = s.y - arcWorldH! - (arcgY2 - arcgY1)
END SUB

' -1 when nothing of the sprite is inside the map, or the window when there is none.
FUNCTION Sprite_IsOutside% (s AS Sprite)
    arcBox s
    Sprite_IsOutside% = (arcgX2 < 0 OR arcgY2 < 0 OR arcgX1 > arcWorldW! OR arcgY1 > arcWorldH!)
END FUNCTION

' -1 when the two sprites touch. Only what is drawn of their pictures counts, as a
' box; w and h of a sprite make the box smaller or larger. With isRound a sprite touches
' as a circle, and with isTilted its box is turned as the sprite is.
FUNCTION Sprite_Touches% (s AS Sprite, other AS Sprite)
    IF s.hidden <> 0 OR other.hidden <> 0 OR s.pic = "" OR other.pic = "" THEN EXIT FUNCTION
    arcLook s: arcLook other
    Sprite_Touches% = arcTouch%(s, other)
END FUNCTION

' The index of the first sprite of an array that this one touches, or 0: the array
' starts at 1.  hit = shot.TouchesAny(enemy())
FUNCTION Sprite_TouchesAny& (s AS Sprite, others() AS Sprite)
    DIM i AS LONG, x1 AS SINGLE, y1 AS SINGLE, x2 AS SINGLE, y2 AS SINGLE, first AS LONG, shaped AS LONG, hit AS LONG
    IF s.hidden <> 0 OR s.pic = "" THEN EXIT FUNCTION
    arcBox s
    x1 = arcgX1: y1 = arcgY1: x2 = arcgX2: y2 = arcgY2
    shaped = s.isRound OR s.isTilted
    arcShape s, 1
    first = LBOUND(others)
    IF first < 1 THEN first = 1
    FOR i = first TO UBOUND(others)
        IF others(i).hidden = 0 THEN
            IF others(i).pic <> "" THEN
                IF others(i).arcPic > 0 THEN IF arcgpName(others(i).arcPic) <> others(i).pic THEN others(i).arcPic = 0
                IF others(i).arcPic = 0 THEN arcLook others(i)
                IF shaped OR others(i).isRound OR others(i).isTilted THEN
                    arcShape others(i), 2
                    hit = arcMeet%
                ELSE
                    arcBoxOf others(i)
                    hit = (x1 < arcgX2 AND arcgX1 < x2 AND y1 < arcgY2 AND arcgY1 < y2)
                END IF
                IF hit THEN Sprite_TouchesAny& = i: EXIT FUNCTION
            END IF
        END IF
    NEXT
END FUNCTION

' -1 when the point x, y is on the sprite: ship.IsAt(MouseAtX, MouseAtY).
FUNCTION Sprite_IsAt% (s AS Sprite, x AS SINGLE, y AS SINGLE)
    IF s.hidden <> 0 OR s.pic = "" THEN EXIT FUNCTION
    arcBox s
    IF s.isRound <> 0 OR s.isTilted <> 0 THEN arcShape s, 1: Sprite_IsAt% = (arcLineTo!(x, y, x, y) <= 1): EXIT FUNCTION
    Sprite_IsAt% = (x >= arcgX1 AND x < arcgX2 AND y >= arcgY1 AND y < arcgY2)
END FUNCTION

' -1 when the sprite touches a tile of the map that is one of these letters.
FUNCTION Sprite_TouchesTile% (s AS Sprite, letters AS STRING)
    DIM r AS LONG, c AS LONG
    Sprite_TouchesTile% = arcTileUnder%(s, letters, r, c)
END FUNCTION

' As TouchesTile, and the tile is taken off the map: for coins and keys.
FUNCTION Sprite_TakesTile% (s AS Sprite, letters AS STRING)
    DIM r AS LONG, c AS LONG
    IF arcTileUnder%(s, letters, r, c) THEN
        MapPut (c + .5) * arcgCell, (r + .5) * arcgCell, " "
        Sprite_TakesTile% = -1
    END IF
END FUNCTION

' How far apart the middles of two sprites are, in pixels.
FUNCTION Sprite_DistanceTo! (s AS Sprite, other AS Sprite)
    Sprite_DistanceTo! = _HYPOT(other.x - s.x, other.y - s.y)
END FUNCTION

' Plays the frames of a picture once, from the first one on. Then the sprite has the
' picture after$, or stays on the last frame without it. Call it once, not in every
' frame; another pic ends it.
SUB Sprite_PlayOnce (s AS Sprite, picture$, OPTIONAL after$ = "")
    DIM p AS LONG
    p = arcPicture&(picture$)
    IF p = 0 THEN arcWarn "picture", picture$: EXIT SUB
    s.pic = picture$: s.arcPic = p: s.frame = 0
    s.arcSince = arcgClock: s.arcDrawn = arcgFrame
    s.arcOnce = 1: s.arcThen = after$: s.arcOver = 0
END SUB

' -1 while the picture of PlayOnce plays.
FUNCTION Sprite_IsPlaying% (s AS Sprite)
    arcOnceStep s
    Sprite_IsPlaying% = (s.arcOnce = 1)
END FUNCTION

' -1 only in the frame in which the picture of PlayOnce has ended.
FUNCTION Sprite_PlayEnded% (s AS Sprite)
    arcOnceStep s
    Sprite_PlayEnded% = (s.arcOver > 0 AND s.arcOver = arcgFrame)
END FUNCTION

' The frame of its picture that the sprite shows now, from 1; 0 without a picture.
FUNCTION Sprite_FrameNow& (s AS Sprite)
    DIM p AS LONG
    arcOnceStep s
    p = arcPicOf&(s)
    IF p THEN Sprite_FrameNow& = arcFrameOf&(s, p, 0)
END FUNCTION

' -1 only when the animation of the sprite comes to frame n: for the sound of a step or
' the moment a sword hits.
FUNCTION Sprite_FrameStarts% (s AS Sprite, n AS LONG)
    DIM p AS LONG
    arcOnceStep s
    p = arcPicOf&(s)
    IF p = 0 OR arcgTicked = 0 OR s.frame > 0 THEN EXIT FUNCTION
    IF arcFrameOf&(s, p, 0) <> n THEN EXIT FUNCTION
    IF arcgClock <= s.arcSince THEN Sprite_FrameStarts% = -1 ELSE Sprite_FrameStarts% = (arcFrameOf&(s, p, 1) <> n)
END FUNCTION

' Moves the sprite as a thing with weight: gravity pulls it down, it bounces off the
' solid tiles with a part of its speed (1 = all of it), and friction takes a part of its
' speed over the ground in every frame.
SUB Sprite_Fall (s AS Sprite, OPTIONAL gravity AS SINGLE = .25, OPTIONAL bounce AS SINGLE = 0, OPTIONAL friction AS SINGLE = 0)
    IF s.hidden <> 0 OR arcgPaused <> 0 THEN EXIT SUB
    arcReady s
    arcFallOn s, gravity, bounce, friction
END SUB

' Pushes two sprites that touch apart and changes their speeds as balls or boxes do:
' larger ones are heavier. bounce 1 keeps the speed and 0 takes it. fixed = -1: the other
' one is a wall or a bat, which stays. -1 when they touched.
FUNCTION Sprite_BounceOff% (s AS Sprite, other AS Sprite, OPTIONAL bounce AS SINGLE = 1, OPTIONAL fixed AS LONG = 0)
    DIM a AS SINGLE, b AS SINGLE, v AS SINGLE, nx AS SINGLE, ny AS SINGLE, deep AS SINGLE
    IF s.hidden <> 0 OR other.hidden <> 0 OR s.pic = "" OR other.pic = "" THEN EXIT FUNCTION
    arcLook s: arcLook other
    arcShape s, 1: arcShape other, 2
    IF arcMeet% = 0 THEN EXIT FUNCTION
    Sprite_BounceOff% = -1
    a = 1 / (arcgaW(1) * arcgaH(1) + .01)
    IF fixed = 0 THEN b = 1 / (arcgaW(2) * arcgaH(2) + .01)
    nx = arcgNx: ny = arcgNy: deep = arcgDeep / (a + b)
    s.x = s.x - nx * deep * a: s.y = s.y - ny * deep * a
    other.x = other.x + nx * deep * b: other.y = other.y + ny * deep * b
    v = (other.vx - s.vx) * nx + (other.vy - s.vy) * ny
    IF v >= 0 THEN EXIT FUNCTION ' they part already
    v = -(1 + bounce) * v / (a + b)
    s.vx = s.vx - v * a * nx: s.vy = s.vy - v * a * ny
    other.vx = other.vx + v * b * nx: other.vy = other.vy + v * b * ny
END FUNCTION

' -1 when the sprite stands on top of another one, a lift for example, which then carries
' it along. Call it after the sprite and the other one have moved.
FUNCTION Sprite_StandsOn% (s AS Sprite, other AS Sprite)
    DIM x1 AS SINGLE, x2 AS SINGLE, y2 AS SINGLE, room AS SINGLE, wall AS LONG
    IF s.hidden <> 0 OR other.hidden <> 0 OR s.pic = "" OR other.pic = "" OR s.vy < 0 THEN EXIT FUNCTION
    arcBox s
    x1 = arcgX1: x2 = arcgX2: y2 = arcgY2
    arcBox other
    IF x2 <= arcgX1 OR x1 >= arcgX2 THEN EXIT FUNCTION
    room = s.vy + ABS(other.vy) + 1
    IF y2 < arcgY1 - ABS(other.vy) - .01 OR y2 > arcgY1 + room THEN EXIT FUNCTION
    IF arcgPaused = 0 THEN
        s.y = s.y + arcgY1 - y2
        wall = s.hitWall
        IF other.vx <> 0 THEN arcGo s, other.vx, 0, 0
        IF s.hitWall = 0 THEN s.hitWall = wall
        s.vy = 0
    END IF
    s.onGround = -1
    Sprite_StandsOn% = -1
END FUNCTION

' Takes amount off the life of the sprite, unless it still blinks from the last time, and
' lets it blink for so many frames. -1 when it was hurt.
FUNCTION Sprite_Hurt% (s AS Sprite, OPTIONAL amount AS LONG = 1, OPTIONAL frames AS LONG = 60)
    IF s.hidden <> 0 OR s.blink > 0 OR arcgPaused <> 0 THEN EXIT FUNCTION
    s.life = s.life - amount
    IF s.life < 0 THEN s.life = 0
    s.blink = frames
    Sprite_Hurt% = -1
END FUNCTION

' A small bar over the sprite for its life, of which most is all of it.
SUB Sprite_DrawLife (s AS Sprite, most AS LONG, OPTIONAL ink AS _UNSIGNED LONG = &HFF60D060~&)
    DIM w AS SINGLE
    IF s.hidden <> 0 OR s.pic = "" OR most < 1 THEN EXIT SUB
    arcBox s
    w = arcgX2 - arcgX1
    IF w < 12 THEN w = 12
    GameBar INT((arcgX1 + arcgX2 - w) / 2 - arcgCamX + .5), INT(arcgY1 - 6 - arcgCamY + .5), w, 4, s.life / most, ink
END SUB

' -1 when no solid tile is between the two sprites.
FUNCTION Sprite_CanSee% (s AS Sprite, other AS Sprite)
    IF s.hidden <> 0 OR other.hidden <> 0 THEN EXIT FUNCTION
    Sprite_CanSee% = (arcRay%(s.x, s.y, other.x, other.y) = 0)
END FUNCTION

' How many tiles FindWay goes to the point x, y; -1 when there is no way.
FUNCTION Sprite_StepsTo& (s AS Sprite, x AS SINGLE, y AS SINGLE, OPTIONAL avoid AS STRING = "")
    DIM c AS LONG, r AS LONG, toC AS LONG, toR AS LONG
    Sprite_StepsTo& = -1
    IF arcgCell = 0 OR arcgRows = 0 THEN EXIT FUNCTION
    c = INT(s.x / arcgCell): r = INT(s.y / arcgCell): toC = INT(x / arcgCell): toR = INT(y / arcgCell)
    IF c < 0 OR r < 0 OR c >= arcgCols OR r >= arcgRows THEN EXIT FUNCTION
    IF toC < 0 OR toR < 0 OR toC >= arcgCols OR toR >= arcgRows THEN EXIT FUNCTION
    Sprite_StepsTo& = arcgWay(arcWayTo&(toC, toR, avoid) + r * arcgCols + c)
END FUNCTION

' The index of a sprite of the array that is not in the game now, or 0. For shots
' and the like:  i = SpareSprite(shot()): IF i THEN shot(i).Place ship.x, ship.y, "shot"
FUNCTION SpareSprite& (all() AS Sprite)
    DIM i AS LONG
    FOR i = LBOUND(all) TO UBOUND(all)
        IF i > 0 THEN
            IF all(i).hidden <> 0 OR all(i).pic = "" THEN SpareSprite& = i: EXIT FUNCTION
        END IF
    NEXT
END FUNCTION

' How many sprites of the array are in the game.
FUNCTION CountSprites& (all() AS Sprite)
    DIM i AS LONG, n AS LONG
    FOR i = LBOUND(all) TO UBOUND(all)
        IF all(i).hidden = 0 THEN IF all(i).pic <> "" THEN n = n + 1
    NEXT
    CountSprites& = n
END FUNCTION

' Draws every sprite of the array. byFoot = -1 draws those that stand lower on the window
' later, so that they are in front: for games seen from above.
SUB DrawSprites (all() AS Sprite, OPTIONAL byFoot AS LONG = 0)
    DIM i AS LONG
    IF byFoot THEN arcDrawByFoot all(): EXIT SUB
    FOR i = LBOUND(all) TO UBOUND(all)
        IF all(i).hidden = 0 THEN Sprite_Draw all(i)
    NEXT
END SUB

' Moves every sprite of the array by its vx, vy, through walls, and hides those that
' have left the map or the window: for shots, rain and stars.
SUB FlySprites (all() AS Sprite)
    DIM i AS LONG, w AS SINGLE, h AS SINGLE
    IF arcgPaused THEN EXIT SUB
    w = arcWorldW!: h = arcWorldH!
    FOR i = LBOUND(all) TO UBOUND(all)
        IF all(i).hidden = 0 THEN
            IF all(i).pic <> "" THEN
                all(i).x = all(i).x + all(i).vx: all(i).y = all(i).y + all(i).vy
                IF all(i).arcPic > 0 THEN IF arcgpName(all(i).arcPic) <> all(i).pic THEN all(i).arcPic = 0
                IF all(i).arcPic = 0 THEN arcLook all(i)
                arcBoxOf all(i)
                IF arcgX2 < 0 OR arcgY2 < 0 OR arcgX1 > w OR arcgY1 > h THEN all(i).hidden = -1
            END IF
        END IF
    NEXT
END SUB

' The next two sprites of two arrays that touch, after the pair numbered after; 0 when
' there are no more. TouchFirst and TouchSecond say which they are:
'   n = NextTouch(shot(), enemy())
'   DO WHILE n
'       shot(TouchFirst).Hide: enemy(TouchSecond).Hide
'       n = NextTouch(shot(), enemy(), n)
'   LOOP
FUNCTION NextTouch& (first() AS Sprite, second() AS Sprite, OPTIONAL after AS LONG = 0)
    DIM i AS LONG, j AS LONG, k AS LONG, n AS LONG, wide AS LONG, shaped AS LONG, hit AS LONG
    DIM x1 AS SINGLE, y1 AS SINGLE, x2 AS SINGLE, y2 AS SINGLE
    arcgTouchA = 0: arcgTouchB = 0
    wide = UBOUND(second) - LBOUND(second) + 1
    IF wide < 1 OR after < 0 THEN EXIT FUNCTION
    arcRoomForBoxes wide
    n = after
    FOR i = LBOUND(first) + after \ wide TO UBOUND(first)
        IF first(i).hidden = 0 THEN
            IF first(i).pic <> "" THEN
                arcBox first(i)
                x1 = arcgX1: y1 = arcgY1: x2 = arcgX2: y2 = arcgY2
                shaped = first(i).isRound OR first(i).isTilted
                arcShape first(i), 1
                FOR k = n MOD wide TO wide - 1
                    j = LBOUND(second) + k
                    ' the box of each one of the second array is worked out once
                    IF arcgbCall(k) <> arcgBoxCall THEN
                        arcgbCall(k) = arcgBoxCall: arcgbKind(k) = 0
                        IF second(j).hidden = 0 THEN
                            IF second(j).pic <> "" THEN
                                IF second(j).arcPic > 0 THEN IF arcgpName(second(j).arcPic) <> second(j).pic THEN second(j).arcPic = 0
                                IF second(j).arcPic = 0 THEN arcLook second(j)
                                arcKeepBox second(j), k
                            END IF
                        END IF
                    END IF
                    IF arcgbKind(k) THEN
                        IF shaped OR arcgbKind(k) = 2 THEN
                            arcShape second(j), 2
                            hit = arcMeet%
                        ELSE
                            hit = (x1 < arcgbX2(k) AND arcgbX1(k) < x2 AND y1 < arcgbY2(k) AND arcgbY1(k) < y2)
                        END IF
                        IF hit THEN
                            arcgTouchA = i: arcgTouchB = j
                            NextTouch& = (i - LBOUND(first)) * wide + k + 1
                            EXIT FUNCTION
                        END IF
                    END IF
                NEXT
            END IF
        END IF
        n = 0
    NEXT
END FUNCTION

' The index in the first and in the second array of the pair that NextTouch found.
FUNCTION TouchFirst&
    TouchFirst& = arcgTouchA
END FUNCTION

FUNCTION TouchSecond&
    TouchSecond& = arcgTouchB
END FUNCTION

' Pushes the sprites of an array that touch each other apart, so that a crowd does not
' stand on one spot. Solid tiles stop them.
SUB SpreadSprites (all() AS Sprite)
    DIM i AS LONG, j AS LONG, a AS LONG, b AS LONG, low AS LONG, hit AS LONG, nx AS SINGLE, ny AS SINGLE, d AS SINGLE
    IF arcgPaused <> 0 OR UBOUND(all) <= LBOUND(all) THEN EXIT SUB
    IF arcgGroundAge <> arcgMapAge THEN arcMakeGround
    low = LBOUND(all)
    arcRoomForBoxes UBOUND(all) - low + 1
    FOR i = low TO UBOUND(all)
        arcgbKind(i - low) = 0
        IF all(i).hidden = 0 THEN IF all(i).pic <> "" THEN arcLook all(i): arcKeepBox all(i), i - low
    NEXT
    FOR i = low TO UBOUND(all) - 1
        a = i - low
        IF arcgbKind(a) THEN
            FOR j = i + 1 TO UBOUND(all)
                b = j - low
                IF arcgbKind(b) THEN
                    IF arcgbKind(a) = 1 AND arcgbKind(b) = 1 THEN
                        hit = (arcgbX1(a) < arcgbX2(b) AND arcgbX1(b) < arcgbX2(a) AND arcgbY1(a) < arcgbY2(b) AND arcgbY1(b) < arcgbY2(a))
                    ELSE
                        hit = -1
                    END IF
                    IF hit THEN
                        arcShape all(i), 1: arcShape all(j), 2
                        IF arcMeet% THEN
                            nx = arcgNx: ny = arcgNy: d = arcgDeep / 2
                            arcSlide all(i), -nx * d, -ny * d, 0
                            arcSlide all(j), nx * d, ny * d, 0
                            arcKeepBox all(i), a: arcKeepBox all(j), b
                        END IF
                    END IF
                END IF
            NEXT
        END IF
    NEXT
END SUB

' The index of the first sprite of the array on the line from x1, y1 to x2, y2, or 0: for
' a shot that is there at once. It does not see walls: ask MapHits first.
FUNCTION SpriteOnLine& (all() AS Sprite, x1 AS SINGLE, y1 AS SINGLE, x2 AS SINGLE, y2 AS SINGLE)
    DIM i AS LONG, best AS SINGLE, t AS SINGLE
    best = 2
    FOR i = LBOUND(all) TO UBOUND(all)
        IF i > 0 THEN
            IF all(i).hidden = 0 THEN
                IF all(i).pic <> "" THEN
                    arcLook all(i)
                    arcShape all(i), 1
                    t = arcLineTo!(x1, y1, x2, y2)
                    IF t < best THEN best = t: SpriteOnLine& = i
                END IF
            END IF
        END IF
    NEXT
END FUNCTION

'-------------------------------------------------------------------------------
' The map
'-------------------------------------------------------------------------------

' What a letter of the map looks like. kind is "solid" for walls and ground,
' "ledge" for ground that Move and WalkAndJump land on but can jump through from
' below, and "" for what is only seen. "slope up" is a hill that Move and WalkAndJump walk
' over, higher on the right, "slope down" on the left, and "slope 0 50" one with the height
' of its left and right side in hundredths. The first tile gives the size of all.
SUB MapTile (letter AS STRING, picture AS STRING, OPTIONAL kind AS STRING = "")
    DIM c AS LONG
    IF letter = "" THEN EXIT SUB
    c = ASC(letter)
    arcgTilePic(c) = arcPicture&(picture)
    IF arcgTilePic(c) = 0 THEN arcWarn "picture", picture
    arcSetKind c, kind
    IF arcgCellSet = 0 AND arcgTilePic(c) > 0 THEN arcgCell = arcgpW(arcgTilePic(c)): arcgCellSet = -1
    arcgMapAge = arcgMapAge + 1
END SUB

' Adds a row to the foot of the map, one letter for each tile; | starts another row.
SUB MapRow (row AS STRING)
    DIM p AS LONG, q AS LONG, r AS LONG
    IF arcgCell = 0 THEN arcgCell = 16 ' until the first MapTile
    p = 1
    DO
        q = INSTR(p, row, "|")
        IF q = 0 THEN q = LEN(row) + 1
        IF arcgLayNow THEN
            r = arcgLayH(arcgLayNow)
            IF r > UBOUND(arcgLayRow, 2) THEN REDIM _PRESERVE arcgLayRow(1 TO 24, r * 2 + 8) AS STRING
            arcgLayRow(arcgLayNow, r) = MID$(row, p, q - p)
            arcgLayH(arcgLayNow) = r + 1
            IF q - p > arcgLayW(arcgLayNow) THEN arcgLayW(arcgLayNow) = q - p
            p = q + 1
            _CONTINUE
        END IF
        IF arcgRows > UBOUND(arcgMap) THEN REDIM _PRESERVE arcgMap(arcgRows * 2 + 8) AS STRING
        arcgMap(arcgRows) = MID$(row, p, q - p)
        arcgRows = arcgRows + 1
        IF q - p > arcgCols THEN arcgCols = q - p
        p = q + 1
    LOOP WHILE p <= LEN(row)
    arcgMapAge = arcgMapAge + 1
END SUB

' Reads the map from a text file, a row in every line, instead of the one there is.
' -1 when it could be read.
FUNCTION MapLoad% (file AS STRING)
    DIM f AS LONG, row AS STRING, e AS LONG
    IF _FILEEXISTS(file) = 0 THEN EXIT FUNCTION
    f = FREEFILE
    TRY
        OPEN file FOR INPUT AS #f
        MapClear
        DO UNTIL EOF(f)
            LINE INPUT #f, row
            IF RIGHT$(row, 1) = CHR$(13) THEN row = LEFT$(row, LEN(row) - 1)
            MapRow row
        LOOP
        CLOSE #f
        MapLoad% = -1
    CATCH e
        ' another program has it open, for example
        CLOSE #f
    END TRY
END FUNCTION

' Takes all rows, layers and objects away, for the next level. The tiles stay.
SUB MapClear
    arcDropLayers
    arcgRows = 0: arcgCols = 0
    arcgCamX = 0: arcgCamY = 0
    arcgMapAge = arcgMapAge + 1
END SUB

' Draws the part of the map that the camera sees, and the layers behind it.
SUB MapDraw
    DIM r AS LONG, c AS LONG, r1 AS LONG, r2 AS LONG, c1 AS LONG, c2 AS LONG, p AS LONG, f AS LONG, x0 AS LONG, y0 AS LONG, x AS LONG, y AS LONG, w AS LONG, h AS LONG
    FOR c = 1 TO arcgLayN
        IF arcgLayFront(c) = 0 AND arcgLayHidden(c) = 0 THEN arcDrawLayer c
    NEXT
    IF arcgRows = 0 THEN EXIT SUB
    IF arcgGroundAge <> arcgMapAge THEN arcMakeGround
    arcLargestTile w, h
    x0 = INT(.5 - arcgCamX): y0 = INT(.5 - arcgCamY)
    c1 = INT(arcgCamX / arcgCell) - w: c2 = INT((arcgCamX + arcgW) / arcgCell) + w
    r1 = INT(arcgCamY / arcgCell): r2 = INT((arcgCamY + arcgH) / arcgCell) + h
    IF c1 < 0 THEN c1 = 0
    IF r1 < 0 THEN r1 = 0
    IF c2 >= arcgCols THEN c2 = arcgCols - 1
    IF r2 >= arcgRows THEN r2 = arcgRows - 1
    FOR r = r1 TO r2
        FOR c = c1 TO c2
            p = arcgTilePic(arcgGround(r * arcgCols + c))
            IF p THEN
                f = 0
                IF arcgpFrames(p) > 1 THEN f = INT(arcgClock * arcgpRate(p) / 60#) MOD arcgpFrames(p)
                ' a tile of another size stands in the middle of its place, on its foot
                w = arcgpW(p): h = arcgpH(p)
                x = x0 + c * arcgCell + (arcgCell - w) \ 2: y = y0 + (r + 1) * arcgCell - h
                IF x < arcgW AND y < arcgH AND x + w > 0 AND y + h > 0 THEN _PUTIMAGE (x, y), arcgpFast(p), , (f * w, 0)-(f * w + w - 1, h - 1)
            END IF
        NEXT
    NEXT
END SUB

' The letter of the map at the point x, y of the world; "" outside.
FUNCTION MapAt$ (x AS SINGLE, y AS SINGLE)
    DIM r AS LONG, c AS LONG
    IF arcgCell = 0 THEN EXIT FUNCTION
    r = INT(y / arcgCell): c = INT(x / arcgCell)
    IF r < 0 OR c < 0 OR r >= arcgRows THEN EXIT FUNCTION
    MapAt$ = MID$(arcgMap(r), c + 1, 1)
END FUNCTION

' Puts another letter at the point x, y of the world: " " takes the tile away.
SUB MapPut (x AS SINGLE, y AS SINGLE, letter AS STRING)
    DIM r AS LONG, c AS LONG, known AS LONG
    IF arcgCell = 0 OR letter = "" THEN EXIT SUB
    r = INT(y / arcgCell): c = INT(x / arcgCell)
    IF r < 0 OR c < 0 OR r >= arcgRows OR c >= arcgCols THEN EXIT SUB
    IF LEN(arcgMap(r)) <= c THEN arcgMap(r) = arcgMap(r) + SPACE$(c + 1 - LEN(arcgMap(r))): arcgGroundAge = -1
    IF arcgSetN THEN arcTakeCell c, r
    arcgEdits = arcgEdits + 1
    known = (arcgGroundAge = arcgMapAge)
    ' the ways of FindWay change only with walls
    IF arcgAvoids <> 0 OR arcgTileKind(ASC(arcgMap(r), c + 1)) = 1 OR arcgTileKind(ASC(letter)) = 1 THEN arcgMapAge = arcgMapAge + 1
    MID$(arcgMap(r), c + 1, 1) = letter
    IF known THEN arcgGround(r * arcgCols + c) = ASC(letter): arcgGroundAge = arcgMapAge
END SUB

' How many tiles of the map are this letter.
FUNCTION MapCount& (letter AS STRING)
    DIM r AS LONG, c AS LONG, n AS LONG
    IF letter = "" THEN EXIT FUNCTION
    FOR r = 0 TO arcgRows - 1
        c = INSTR(arcgMap(r), LEFT$(letter, 1))
        DO WHILE c
            n = n + 1
            c = INSTR(c + 1, arcgMap(r), LEFT$(letter, 1))
        LOOP
    NEXT
    MapCount& = n
END FUNCTION

' Size of the map in pixels.
FUNCTION MapWidth&
    MapWidth& = arcgCols * arcgCell
END FUNCTION

FUNCTION MapHeight&
    MapHeight& = arcgRows * arcgCell
END FUNCTION

' The rows after this go to another layer of the map, which is only seen: behind the map
' (MapDraw draws it), or with front = -1 before it (MapDrawFront). It moves speed times as
' fast as the camera. MapLayer "" goes back to the map itself.
SUB MapLayer (name$, OPTIONAL speed AS SINGLE = 1, OPTIONAL front AS LONG = 0)
    DIM n AS LONG
    arcgLayNow = 0
    IF name$ = "" THEN EXIT SUB
    n = arcLayerAt&(name$)
    IF n = 0 THEN
        n = arcNewLayer&(name$, 3)
        IF n = 0 THEN EXIT SUB
        arcgLayParX(n) = speed: arcgLayParY(n) = speed: arcgLayFront(n) = (front <> 0)
    END IF
    IF arcgLayKind(n) = 3 THEN arcgLayNow = n
END SUB

' Shows a layer, or hides it with MapLayerShow name$, 0.
SUB MapLayerShow (name$, OPTIONAL on AS LONG = -1)
    DIM n AS LONG
    n = arcLayerAt&(name$)
    IF n = 0 THEN arcWarn "layer", name$ ELSE arcgLayHidden(n) = (on = 0): arcgEdits = arcgEdits + 1
END SUB

' Draws the layers that are in front of the sprites. Call it after them.
SUB MapDrawFront
    DIM n AS LONG
    FOR n = 1 TO arcgLayN
        IF arcgLayFront(n) <> 0 AND arcgLayHidden(n) = 0 THEN arcDrawLayer n
    NEXT
END SUB

' -1 when a solid tile is on the line from x1, y1 to x2, y2: then MapHitX and MapHitY are
' the point where the line meets the first one.
FUNCTION MapHits% (x1 AS SINGLE, y1 AS SINGLE, x2 AS SINGLE, y2 AS SINGLE)
    MapHits% = arcRay%(x1, y1, x2, y2)
END FUNCTION

FUNCTION MapHitX!
    MapHitX! = arcgRayX
END FUNCTION

FUNCTION MapHitY!
    MapHitY! = arcgRayY
END FUNCTION

' The whole map in small, at x, y of the window and no larger than w and h.
SUB MapMini (x AS SINGLE, y AS SINGLE, w AS SINGLE, h AS SINGLE, OPTIONAL back AS _UNSIGNED LONG = &HB0000000~&)
    DIM k AS SINGLE, pw AS LONG, ph AS LONG
    arcgMiniK = 0
    IF arcgRows = 0 OR arcgCols = 0 OR arcgCell = 0 OR w < 1 OR h < 1 THEN EXIT SUB
    k = w / (arcgCols * arcgCell)
    IF h / (arcgRows * arcgCell) < k THEN k = h / (arcgRows * arcgCell)
    pw = CLNG(arcgCols * arcgCell * k): ph = CLNG(arcgRows * arcgCell * k)
    IF pw < 1 THEN pw = 1
    IF ph < 1 THEN ph = 1
    IF pw > 2000 OR ph > 2000 THEN EXIT SUB
    arcgMiniX = CLNG(x): arcgMiniY = CLNG(y): arcgMiniK = k
    IF arcgMiniKey <> STR$(pw) + STR$(ph) + STR$(arcgEdits) + STR$(arcgMapAge) + STR$(back) THEN
        arcgMiniKey = STR$(pw) + STR$(ph) + STR$(arcgEdits) + STR$(arcgMapAge) + STR$(back)
        arcMakeMini pw, ph, back
    END IF
    _PUTIMAGE (arcgMiniX, arcgMiniY), arcgMiniImg, _DEST
END SUB

' A dot on the small map of MapMini for the point x, y of the world.
SUB MapMiniDot (x AS SINGLE, y AS SINGLE, ink AS _UNSIGNED LONG, OPTIONAL size AS LONG = 2)
    DIM px AS LONG, py AS LONG
    IF arcgMiniK = 0 OR size < 1 THEN EXIT SUB
    IF x < 0 OR y < 0 OR x > arcgCols * arcgCell OR y > arcgRows * arcgCell THEN EXIT SUB
    px = INT(arcgMiniX + x * arcgMiniK - size / 2 + .5): py = INT(arcgMiniY + y * arcgMiniK - size / 2 + .5)
    LINE (px, py)-(px + size - 1, py + size - 1), ink, BF
END SUB

'-------------------------------------------------------------------------------
' The camera
'-------------------------------------------------------------------------------

' Keeps the sprite in the middle of the window, without showing what is beyond the
' edges of the map. Call it before anything is drawn. part below 1 lets the camera glide
' after it: .1 goes a tenth of the way in every frame.
SUB CameraFollow (s AS Sprite, OPTIONAL part AS SINGLE = 1)
    DIM x AS SINGLE, y AS SINGLE
    x = arcgCamX: y = arcgCamY
    CameraAt s.x, s.y
    IF part >= 1 OR part <= 0 THEN EXIT SUB
    arcgCamX = x + (arcgCamX - x) * part: arcgCamY = y + (arcgCamY - y) * part
END SUB

' Looks at the point x, y of the world, as CameraFollow does.
SUB CameraAt (x AS SINGLE, y AS SINGLE)
    DIM w AS SINGLE, h AS SINGLE
    arcgCamX = x - arcgW / 2: arcgCamY = y - arcgH / 2
    IF arcgRows THEN
        w = arcgCols * arcgCell - arcgW: h = arcgRows * arcgCell - arcgH
        IF arcgCamX > w THEN arcgCamX = w
        IF arcgCamX < 0 THEN arcgCamX = 0
        IF w < 0 THEN arcgCamX = w / 2
        IF arcgCamY > h THEN arcgCamY = h
        IF arcgCamY < 0 THEN arcgCamY = 0
        IF h < 0 THEN arcgCamY = h / 2
    END IF
END SUB

' The point of the world in the top left corner of the window. x - CameraX is where
' a point of the world is in the window, for LINE and the like.
FUNCTION CameraX!
    CameraX! = arcgCamX
END FUNCTION

FUNCTION CameraY!
    CameraY! = arcgCamY
END FUNCTION

' Shakes the picture for some frames, after an explosion for example.
SUB CameraShake (frames AS LONG)
    IF frames > arcgShake THEN arcgShake = frames
END SUB

'-------------------------------------------------------------------------------
' Text, shapes and effects
'-------------------------------------------------------------------------------

' A text at x, y of the window; the camera does not move it. size 1 is 8 pixels
' high. Other text than English, Thai for example, is UTF-8 and drawn in a font of
' the computer, sharp on the window and over everything else.
SUB GameText (x AS SINGLE, y AS SINGLE, text AS STRING, OPTIONAL ink AS _UNSIGNED LONG = &HFFFFFFFF~&, OPTIONAL size AS SINGLE = 1)
    DIM n AS LONG
    IF arcIsPlain%(text) THEN
        arcLetterText CLNG(x), CLNG(y), text, ink, size
    ELSE
        IF arcgWordN = UBOUND(arcgwX) THEN
            n = arcgWordN * 2
            REDIM _PRESERVE arcgwX(1 TO n) AS SINGLE, arcgwY(1 TO n) AS SINGLE, arcgwText(1 TO n) AS STRING
            REDIM _PRESERVE arcgwInk(1 TO n) AS _UNSIGNED LONG, arcgwSize(1 TO n) AS SINGLE, arcgwPart(1 TO n) AS SINGLE
        END IF
        arcgWordN = arcgWordN + 1
        arcgwPart(arcgWordN) = 0
        arcgwX(arcgWordN) = x: arcgwY(arcgWordN) = y
        arcgwText(arcgWordN) = text: arcgwInk(arcgWordN) = ink: arcgwSize(arcgWordN) = size
    END IF
END SUB

' A text in the middle of the window's width.
SUB CenterText (y AS SINGLE, text AS STRING, OPTIONAL ink AS _UNSIGNED LONG = &HFFFFFFFF~&, OPTIONAL size AS SINGLE = 1)
    GameText (arcgW - GameTextWidth(text, size)) / 2, y, text, ink, size
END SUB

' Width of a text in pixels of the game.
FUNCTION GameTextWidth! (text AS STRING, OPTIONAL size AS SINGLE = 1)
    DIM n AS LONG
    IF arcIsPlain%(text) THEN
        GameTextWidth! = LEN(text) * CLNG(8 * size)
    ELSE
        n = arcStrip&(text, arcTextPx&(size), &HFFFFFFFF~&)
        GameTextWidth! = arcgiW(n) / arcScale!
    END IF
END FUNCTION

' Draws all text in this TrueType font file. "" goes back to the 8x8 letters.
SUB GameFont (file AS STRING)
    DIM want AS STRING
    IF file <> "" AND _FILEEXISTS(file) THEN want = file
    IF want <> file THEN arcWarnFile file
    IF want = arcgFontAsked THEN EXIT SUB
    arcgFontAsked = want
    arcDropFonts
END SUB

' A text that rises from the point x, y of the world and goes away: "+10".
SUB PopText (x AS SINGLE, y AS SINGLE, text AS STRING, OPTIONAL ink AS _UNSIGNED LONG = &HFFFFFFFF~&)
    DIM i AS LONG
    IF arcgPopN = arcgMaxPops THEN arcDropPop 1
    arcgPopN = arcgPopN + 1
    i = arcgPopN
    arcgoX(i) = x: arcgoY(i) = y: arcgoText(i) = text: arcgoInk(i) = ink: arcgoLeft(i) = 45
END SUB

' Throws sparks from the point x, y of the world.
SUB Burst (x AS SINGLE, y AS SINGLE, ink AS _UNSIGNED LONG, OPTIONAL count AS LONG = 16)
    DIM i AS LONG, a AS SINGLE, v AS SINGLE
    FOR i = 1 TO count
        IF arcgDotN = arcgMaxDots THEN EXIT SUB
        arcgDotN = arcgDotN + 1
        a = RND * 6.2832: v = .3 + RND * 2
        arcgdX(arcgDotN) = x: arcgdY(arcgDotN) = y
        arcgdVx(arcgDotN) = COS(a) * v: arcgdVy(arcgDotN) = SIN(a) * v - .6
        arcgdInk(arcgDotN) = ink: arcgdLeft(arcgDotN) = 18 + INT(RND * 20)
    NEXT
END SUB

' Plays the frames of a picture once at the point x, y of the world.
SUB PlayPicture (name$, x AS SINGLE, y AS SINGLE)
    DIM p AS LONG
    p = arcPicture&(name$)
    IF p = 0 THEN arcWarn "picture", name$
    IF p = 0 OR arcgShowN = arcgMaxShows THEN EXIT SUB
    arcgShowN = arcgShowN + 1
    arcgsX(arcgShowN) = x: arcgsY(arcgShowN) = y: arcgsPic(arcgShowN) = p: arcgsAge(arcgShowN) = 0
END SUB

' A filled box in the world, from its top left corner.
SUB GameBox (x AS SINGLE, y AS SINGLE, w AS SINGLE, h AS SINGLE, ink AS _UNSIGNED LONG)
    DIM x1 AS LONG, y1 AS LONG, x2 AS LONG, y2 AS LONG
    x1 = INT(x - arcgCamX + .5): y1 = INT(y - arcgCamY + .5)
    x2 = INT(x - arcgCamX + w + .5) - 1: y2 = INT(y - arcgCamY + h + .5) - 1
    IF x2 < x1 OR y2 < y1 OR x2 < 0 OR y2 < 0 OR x1 >= arcgW OR y1 >= arcgH THEN EXIT SUB
    LINE (x1, y1)-(x2, y2), ink, BF
END SUB

' A filled circle in the world.
SUB GameBall (x AS SINGLE, y AS SINGLE, radius AS SINGLE, ink AS _UNSIGNED LONG)
    DIM cx AS LONG, cy AS LONG, dy AS LONG, dx AS LONG, r AS LONG
    cx = INT(x - arcgCamX + .5): cy = INT(y - arcgCamY + .5): r = INT(radius + .5)
    IF cx + r < 0 OR cy + r < 0 OR cx - r >= arcgW OR cy - r >= arcgH THEN EXIT SUB
    FOR dy = -r TO r
        IF (radius + .3) * (radius + .3) >= dy * dy THEN
            dx = INT(SQR((radius + .3) * (radius + .3) - dy * dy + .25))
            LINE (cx - dx, cy + dy)-(cx + dx, cy + dy), ink, BF
        END IF
    NEXT
END SUB

' A bar for health or time at x, y of the window: part from 0 to 1 of it is filled.
SUB GameBar (x AS SINGLE, y AS SINGLE, w AS SINGLE, h AS SINGLE, part AS SINGLE, ink AS _UNSIGNED LONG)
    DIM p AS SINGLE, x1 AS LONG, y1 AS LONG, x2 AS LONG, y2 AS LONG
    p = part
    IF p < 0 THEN p = 0
    IF p > 1 THEN p = 1
    x1 = CLNG(x): y1 = CLNG(y): x2 = x1 + CLNG(w) - 1: y2 = y1 + CLNG(h) - 1
    IF x2 < x1 OR y2 < y1 THEN EXIT SUB
    LINE (x1, y1)-(x2, y2), _RGB32(0, 0, 0), BF
    ' less than a pixel is nothing: LINE would draw the box the other way round
    x2 = x1 + CLNG((w - 2) * p)
    IF x2 > x1 AND y2 > y1 + 1 THEN LINE (x1 + 1, y1 + 1)-(x2, y2 - 1), ink, BF
END SUB

' Describes a kind of sparks in words, which Sparks throws. The same name again changes it.
'
'   SparkKind "fire", "yellow orange red speed .3 1 angle 0 spread 40 gravity -.02 size 3 1"
'
'   red #FF8000 ...  up to 8 colours, one after the other over its life (dark-red is dark red)
'   speed a b        pixels per frame, any from a to b (.3 2)
'   angle a spread s where they fly: 0 is up, 90 right (0), within s degrees around it (360)
'   gravity g        the pull downwards in every frame (.08); less than 0 rises
'   drag d           the part of the speed they lose in every frame (0)
'   life a b         frames they live, any from a to b (18 38)
'   size a b         pixels at the start and at the end (2 1)
'   fade             they grow pale
'   trail t          a line behind them, as long as t frames of their way
'   area w h         they start anywhere in a box of this size (0 0)
'   picture name     a picture instead of a dot, whose frames play once over the life
SUB SparkKind (name$, settings AS STRING)
    DIM i AS LONG, p AS LONG, w AS STRING
    FOR i = 1 TO arcgKindN
        IF arcghName(i) = name$ THEN EXIT FOR
    NEXT
    IF i > 32 THEN EXIT SUB
    IF i > arcgKindN THEN arcgKindN = i
    arcghName(i) = name$: arcghInkN(i) = 0: arcghPic(i) = ""
    arcghSpeedA(i) = .3: arcghSpeedB(i) = 2: arcghAngle(i) = 0: arcghSpread(i) = 360
    arcghPull(i) = .08: arcghDrag(i) = 0: arcghLifeA(i) = 18: arcghLifeB(i) = 38
    arcghSizeA(i) = 2: arcghSizeB(i) = 1: arcghFade(i) = 0: arcghTail(i) = 0: arcghW(i) = 0: arcghH(i) = 0
    p = 1
    DO
        w = LCASE$(arcTake$(settings, p))
        SELECT CASE w
            CASE "": EXIT DO
            CASE "speed"
                arcghSpeedA(i) = arcWithin!(arcNumber!(settings, p, .3), 0, 100)
                arcghSpeedB(i) = arcWithin!(arcNumber!(settings, p, arcghSpeedA(i)), 0, 100)
            CASE "angle": arcghAngle(i) = arcNumber!(settings, p, 0)
            CASE "spread": arcghSpread(i) = arcWithin!(arcNumber!(settings, p, 360), 0, 360)
            CASE "gravity": arcghPull(i) = arcWithin!(arcNumber!(settings, p, .08), -10, 10)
            CASE "drag": arcghDrag(i) = arcWithin!(arcNumber!(settings, p, 0), 0, 1)
            CASE "life"
                arcghLifeA(i) = arcWithin!(arcNumber!(settings, p, 18), 1, 3600)
                arcghLifeB(i) = arcWithin!(arcNumber!(settings, p, arcghLifeA(i)), 1, 3600)
            CASE "size"
                arcghSizeA(i) = arcWithin!(arcNumber!(settings, p, 2), 0, 200)
                arcghSizeB(i) = arcWithin!(arcNumber!(settings, p, arcghSizeA(i)), 0, 200)
            CASE "fade": arcghFade(i) = -1
            CASE "trail": arcghTail(i) = arcWithin!(arcNumber!(settings, p, 4), 0, 60)
            CASE "area"
                arcghW(i) = arcWithin!(arcNumber!(settings, p, 0), 0, 100000)
                arcghH(i) = arcWithin!(arcNumber!(settings, p, 0), 0, 100000)
            CASE "picture": arcghPic(i) = arcTake$(settings, p)
            CASE ELSE
                IF arcghInkN(i) < 8 THEN
                    IF LEFT$(w, 5) = "dark-" THEN w = "dark " + MID$(w, 6)
                    arcghInkN(i) = arcghInkN(i) + 1
                    arcghInk(i, arcghInkN(i)) = GameColor(w)
                END IF
        END SELECT
    LOOP
    IF arcghInkN(i) = 0 THEN arcghInkN(i) = 1: arcghInk(i, 1) = &HFFFFFFFF~&
END SUB

' Throws sparks of a kind from the point x, y of the world. Called in every frame it is a
' fire, smoke or rain; a count below 1 throws one now and then: .2 in every fifth frame.
SUB Sparks (kind$, x AS SINGLE, y AS SINGLE, OPTIONAL count AS SINGLE = 1)
    DIM i AS LONG, k AS LONG, n AS LONG, a AS SINGLE, v AS SINGLE
    FOR k = 1 TO arcgKindN
        IF arcghName(k) = kind$ THEN EXIT FOR
    NEXT
    IF k > arcgKindN THEN arcWarn "sparks", kind$: EXIT SUB
    IF arcgPaused THEN EXIT SUB
    n = INT(arcWithin!(count, 0, 1000))
    IF RND < count - n THEN n = n + 1
    FOR i = 1 TO n
        IF arcgSparkN = 1000 THEN EXIT SUB
        arcgSparkN = arcgSparkN + 1
        a = (arcghAngle(k) + (RND - .5) * arcghSpread(k)) * .01745329
        v = arcghSpeedA(k) + RND * (arcghSpeedB(k) - arcghSpeedA(k))
        arcgjKind(arcgSparkN) = k: arcgjAge(arcgSparkN) = 0
        arcgjX(arcgSparkN) = x + (RND - .5) * arcghW(k): arcgjY(arcgSparkN) = y + (RND - .5) * arcghH(k)
        arcgjVx(arcgSparkN) = SIN(a) * v: arcgjVy(arcgSparkN) = -COS(a) * v
        arcgjLong(arcgSparkN) = arcghLifeA(k) + RND * (arcghLifeB(k) - arcghLifeA(k))
    NEXT
END SUB

' A light at the point x, y of the world, radius pixels wide, for the next GameDark.
' part 1 is a full light and .5 half of one.
SUB GameLight (x AS SINGLE, y AS SINGLE, radius AS SINGLE, OPTIONAL part AS SINGLE = 1)
    IF arcgLightN = 64 OR radius <= 0 THEN EXIT SUB
    IF x + radius < arcgCamX OR y + radius < arcgCamY OR x - radius > arcgCamX + arcgW OR y - radius > arcgCamY + arcgH THEN EXIT SUB
    arcgLightN = arcgLightN + 1
    arcglX(arcgLightN) = x: arcglY(arcgLightN) = y: arcglR(arcgLightN) = radius: arcglPart(arcgLightN) = arcUnit!(part)
END SUB

' Makes all that is drawn so far dark, but for the lights of GameLight: part 1 is black
' and .5 dusk. What is drawn after it, the score for example, stays bright.
SUB GameDark (OPTIONAL part AS SINGLE = .85, OPTIONAL ink AS _UNSIGNED LONG = &HFF000000~&)
    DIM i AS LONG, n AS LONG, x AS LONG, y AS LONG, x1 AS LONG, y1 AS LONG, x2 AS LONG, y2 AS LONG, a AS LONG, most AS LONG, at AS LONG
    DIM base AS _UNSIGNED LONG, v AS _UNSIGNED LONG, r AS SINGLE, d AS SINGLE, dy AS SINGLE, cx AS SINGLE, cy AS SINGLE
    DIM rr AS SINGLE, light AS SINGLE, half AS SINGLE, from AS LONG, till AS LONG
    DIM sheet AS _MEM, dark AS _MEM
    IF arcgCanvas >= -1 THEN EXIT SUB
    most = CLNG(255 * arcUnit!(part)): base = ink AND &HFFFFFF~&
    IF arcgLightN = 0 THEN
        LINE (0, 0)-(arcgW - 1, arcgH - 1), base OR most * 16777216~&, BF
        EXIT SUB
    END IF
    n = arcgW * arcgH
    IF UBOUND(arcgDark) <> n - 1 THEN REDIM arcgDark(n - 1) AS _UNSIGNED LONG
    IF arcgDarkImg < -1 THEN
        IF _WIDTH(arcgDarkImg) <> arcgW OR _HEIGHT(arcgDarkImg) <> arcgH THEN _FREEIMAGE arcgDarkImg: arcgDarkImg = 0
    END IF
    IF arcgDarkImg >= -1 THEN arcgDarkImg = _NEWIMAGE(arcgW, arcgH, 32)
    v = base OR most * 16777216~&
    ' CLS and a copy fill the array much faster than _MEMFILL
    _DEST arcgDarkImg: CLS , v: _DEST arcgCanvas
    sheet = _MEMIMAGE(arcgDarkImg): dark = _MEM(arcgDark())
    _MEMCOPY sheet, sheet.OFFSET, n * 4 TO dark, dark.OFFSET
    FOR i = 1 TO arcgLightN
        cx = arcglX(i) - arcgCamX: cy = arcglY(i) - arcgCamY: r = arcglR(i)
        x1 = INT(arcWithin!(cx - r, 0, arcgW)): x2 = INT(arcWithin!(cx + r, -1, arcgW - 1))
        y1 = INT(arcWithin!(cy - r, 0, arcgH)): y2 = INT(arcWithin!(cy + r, -1, arcgH - 1))
        rr = r * r: light = arcglPart(i)
        FOR y = y1 TO y2
            dy = (y + .5 - cy) * (y + .5 - cy)
            IF dy < rr THEN
                at = y * arcgW
                ' the part of the row that is in the circle, and a pixel more
                half = SQR(rr - dy) + 2
                from = x1: till = x2
                IF cx - half > from THEN from = INT(cx - half)
                IF cx + half < till THEN till = INT(cx + half)
                FOR x = from TO till
                    d = (dy + (x + .5 - cx) * (x + .5 - cx)) / rr
                    IF d < 1 THEN
                        ' lights over each other add up
                        a = arcgDark(at + x) \ 16777216
                        a = a * (1 - light * (1 - d))
                        arcgDark(at + x) = base OR a * 16777216~&
                    END IF
                NEXT
            END IF
        NEXT
    NEXT
    _MEMCOPY dark, dark.OFFSET, n * 4 TO sheet, sheet.OFFSET
    _MEMFREE dark: _MEMFREE sheet
    _PUTIMAGE (0, 0), arcgDarkImg
    arcgLightN = 0
END SUB

' Colours all that is drawn so far: part .3 of blue for the night, of red when hurt.
SUB GameTint (ink AS _UNSIGNED LONG, OPTIONAL part AS SINGLE = .3)
    LINE (0, 0)-(arcgW - 1, arcgH - 1), (ink AND &HFFFFFF~&) OR CLNG(255 * arcUnit!(part)) * 16777216~&, BF
END SUB

' The whole picture in one colour, which goes away in so many frames.
SUB GameFlash (OPTIONAL ink AS _UNSIGNED LONG = &HFFFFFFFF~&, OPTIONAL frames AS LONG = 12)
    arcgFlashInk = ink: arcgFlashLeft = frames: arcgFlashLong = frames
END SUB

' A row of hearts: now of them full, most in all. Other pictures may take their place;
' without empty$ those that are lost are not drawn.
SUB GameHearts (x AS SINGLE, y AS SINGLE, now AS LONG, most AS LONG, OPTIONAL full$ = "", OPTIONAL empty$ = "")
    DIM i AS LONG, a AS STRING, b AS STRING, n AS LONG
    a = full$: b = empty$: n = most
    IF n > 100 THEN n = 100
    IF a = "" THEN
        a = CHR$(1) + "heart": b = CHR$(1) + "heart lost"
        IF arcPicture&(a) = 0 THEN arcHeart a, _RGB32(228, 59, 68), _RGB32(255, 170, 170): arcHeart b, _RGB32(70, 60, 80), _RGB32(70, 60, 80)
    END IF
    FOR i = 1 TO n
        IF i <= now THEN
            GamePicture a, x + (i - 1) * (PictureWidth(a) + 1), y
        ELSEIF b <> "" THEN
            GamePicture b, x + (i - 1) * (PictureWidth(a) + 1), y
        END IF
    NEXT
END SUB

' A text in several lines, none wider than w: a line ends at a space or, in Thai, between
' two letters that may be apart, and at | or CHR$(10). A Thai text with zero width spaces
' (GameWords of the module arcadebox_thai) ends its lines only at them. The lines are 12 pixels apart at size 1, 14 with other letters than English.
SUB GameTextBox (x AS SINGLE, y AS SINGLE, w AS SINGLE, text AS STRING, OPTIONAL ink AS _UNSIGNED LONG = &HFFFFFFFF~&, OPTIONAL size AS SINGLE = 1)
    DIM s AS STRING, p AS LONG, q AS LONG, at AS SINGLE
    s = arcWrap$(text, w, size) + CHR$(10)
    p = 1: at = y
    DO WHILE p <= LEN(s)
        q = INSTR(p, s, CHR$(10))
        IF q > p THEN GameText x, at, MID$(s, p, q - p), ink, size
        at = at + arcLineHigh!(text, size)
        p = q + 1
    LOOP
END SUB

' How many lines GameTextBox makes of a text.
FUNCTION GameTextLines& (text AS STRING, w AS SINGLE, OPTIONAL size AS SINGLE = 1)
    DIM s AS STRING, p AS LONG, n AS LONG
    s = arcWrap$(text, w, size)
    n = 1: p = INSTR(s, CHR$(10))
    DO WHILE p
        n = n + 1: p = INSTR(p + 1, s, CHR$(10))
    LOOP
    GameTextLines& = n
END FUNCTION

' Shows a menu in the middle of the window, its first line at y: "Start|Options|End". Up
' and down, the controller or the mouse choose; Enter, Space, the A button or a click take
' the line, whose number is then given back in this one frame, 0 in all others. Call it in
' every frame while the menu is there.
FUNCTION GameMenu& (options AS STRING, y AS SINGLE, OPTIONAL ink AS _UNSIGNED LONG = &HFFFED64A~&, OPTIONAL size AS SINGLE = 1)
    DIM n AS LONG, i AS LONG, p AS LONG, q AS LONG, s AS STRING, w AS SINGLE, x AS SINGLE, at AS SINGLE, high AS SINGLE, over AS LONG
    IF options = "" THEN EXIT FUNCTION
    n = 1
    FOR i = 1 TO LEN(options)
        IF ASC(options, i) = 124 THEN n = n + 1
    NEXT
    ' a menu that was not there in the frame before starts at its first line
    IF arcgMenuFrame < arcgFrame - 1 OR arcgMenuAt < 1 THEN arcgMenuAt = 1
    IF arcgMenuAt > n THEN arcgMenuAt = n
    arcgMenuFrame = arcgFrame
    IF KeyPressed("up") THEN arcgMenuAt = arcgMenuAt - 1: IF arcgMenuAt < 1 THEN arcgMenuAt = n
    IF KeyPressed("down") THEN arcgMenuAt = arcgMenuAt + 1: IF arcgMenuAt > n THEN arcgMenuAt = 1
    arcgMenuTurn = KeyPressed("left") - KeyPressed("right")
    high = arcLineHigh!(options, size) + 2 * size
    p = 1: at = y
    FOR i = 1 TO n
        q = INSTR(p, options, "|")
        IF q = 0 THEN q = LEN(options) + 1
        s = MID$(options, p, q - p)
        p = q + 1
        w = GameTextWidth(s, size): x = (arcgW - w) / 2
        IF arcgMx >= x AND arcgMx < x + w AND arcgMy >= at - 2 * size AND arcgMy < at + high - 2 * size THEN
            IF arcgMouseHit(1) THEN over = i
            IF arcgMouseMoved THEN arcgMenuAt = i
        END IF
        IF i = arcgMenuAt THEN
            GameText x - 12 * size, at, ">", ink, size
            GameText x, at, s, ink, size
        ELSE
            GameText x, at, s, &HFFBEC6D4~&, size
        END IF
        at = at + high
    NEXT
    IF arcTakes% THEN GameMenu& = arcgMenuAt
    IF over THEN GameMenu& = over: arcgMenuAt = over
    IF arcTakes% OR over <> 0 THEN arcgMenuFrame = 0
END FUNCTION

' The line of the menu that is marked.
FUNCTION GameMenuAt&
    GameMenuAt& = arcgMenuAt
END FUNCTION

' -1 when left was pressed in the menu in this frame, 1 for right: to change the value of
' the marked line, such as the volume.
FUNCTION GameMenuTurn&
    GameMenuTurn& = arcgMenuTurn
END FUNCTION

' Says a text in a box at the foot of the window, letter after letter, with the name of
' who says it and a picture. Enter, Space, the A button or a click show the rest and go
' on; a long text has several pages, and more texts wait until this one was read. The box
' is drawn by itself, over all else.
SUB GameSay (text AS STRING, OPTIONAL who$ = "", OPTIONAL picture$ = "")
    IF arcgSayN = 32 OR text = "" THEN EXIT SUB
    IF picture$ <> "" THEN IF arcPicture&(picture$) = 0 THEN arcWarn "picture", picture$
    arcgSayN = arcgSayN + 1
    arcgSayText(arcgSayN) = text: arcgSayWho(arcgSayN) = who$: arcgSayPic(arcgSayN) = picture$
    IF arcgSayN = 1 THEN arcgSayAt = 1: arcgSayAge = 0: arcgSayFull = 0: arcgSayDone = 0
END SUB

' -1 while a text of GameSay is there: IF GameSaying = 0 THEN hero.MoveByKeys 2
FUNCTION GameSaying%
    GameSaying% = (arcgSayN > 0)
END FUNCTION

' Takes the box away, and the texts that wait.
SUB GameSayOff
    arcgSayN = 0: arcgSayDone = 0
END SUB

' How the box looks: the colour behind (_RGBA32 lets the game shine through) and of the
' text, letters a second (0 shows all at once), a sound for the letters, top = -1 at the
' head of the window.
SUB GameSayLook (back AS _UNSIGNED LONG, OPTIONAL ink AS _UNSIGNED LONG = &HFFFFFFFF~&, OPTIONAL speed AS SINGLE = 30, OPTIONAL sound$ = "", OPTIONAL top AS LONG = 0)
    arcgSayBack = back: arcgSayInk = ink: arcgSaySpeed = speed: arcgSaySound = sound$: arcgSayTop = top
END SUB

' Shows the box of every sprite that is drawn, the frames a second, and how many sprites
' and sparks there are, while you write the game. 0 turns it off.
SUB GameDebug (OPTIONAL on AS LONG = -1)
    arcgDebug = (on <> 0): arcgRateAt = 0: arcgRateN = 0
END SUB

' Saves the picture of this frame, as the window shows it, to a PNG file.
SUB GameShot (file AS STRING)
    arcgShotFile = file
END SUB

'-------------------------------------------------------------------------------
' Sounds
'-------------------------------------------------------------------------------

' Plays a sound: one that needs no file (coin, jump, shoot, hit, boom, power, lose,
' click, step), one of SoundMake or Instrument, or a sound file (WAV, OGG, MP3,
' FLAC). Sounds play over each other.
SUB GameSound (sound AS STRING, OPTIONAL volume AS SINGLE = 1)
    DIM v AS SINGLE, h AS LONG
    v = volume * arcgVolume
    IF v <= 0 THEN EXIT SUB
    h = arcMadeAt&(sound)
    IF h THEN arcPlaySound h, arcUnit!(volume): EXIT SUB
    SELECT CASE LCASE$(sound)
        CASE "coin": arcVoice 0, 988, 988, .25 * v, .07, 0: arcVoice 0, 1319, 1319, .25 * v, .28, .07
        CASE "jump": arcVoice 0, 260, 620, .22 * v, .18, 0
        CASE "shoot": arcVoice 0, 1100, 180, .2 * v, .14, 0
        CASE "hit": arcVoice 1, 3200, 700, .4 * v, .12, 0: arcVoice 0, 300, 90, .25 * v, .14, 0
        CASE "boom": arcVoice 1, 2400, 120, .6 * v, .6, 0: arcVoice 2, 120, 35, .6 * v, .5, 0
        CASE "power": arcVoice 0, 523, 523, .2 * v, .08, 0: arcVoice 0, 659, 659, .2 * v, .08, .08: arcVoice 0, 784, 784, .2 * v, .08, .16: arcVoice 0, 1047, 1047, .2 * v, .25, .24
        CASE "lose": arcVoice 0, 494, 466, .22 * v, .18, 0: arcVoice 0, 370, 349, .22 * v, .18, .18: arcVoice 0, 247, 165, .22 * v, .5, .36
        CASE "click": arcVoice 0, 900, 700, .15 * v, .03, 0
        CASE "step": arcVoice 1, 900, 400, .15 * v, .04, 0
        CASE ELSE
            h = arcSoundOf&(sound)
            IF h > 0 AND arcgPan <> 0 THEN
                arcPlayBeside h, v
            ELSEIF h > 0 THEN
                _SNDPLAYCOPY h, arcUnit!(v)
            ELSEIF arcgWarn THEN
                IF _FILEEXISTS(sound) = 0 THEN arcWarn "sound", sound
            END IF
    END SELECT
END SUB

' Plays a sound at the point x, y of the world: on the left or the right as the camera
' sees it, and softer the farther it is out of the window; not at all a window away.
SUB GameSoundAt (sound AS STRING, x AS SINGLE, y AS SINGLE, OPTIONAL volume AS SINGLE = 1)
    DIM dx AS SINGLE, dy AS SINGLE
    IF arcgW = 0 THEN GameSound sound, volume: EXIT SUB
    dx = (x - arcgCamX - arcgW / 2) / (arcgW / 2): dy = (y - arcgCamY - arcgH / 2) / (arcgH / 2)
    arcgPan = arcWithin!(dx, -1, 1) * .8: arcgPanned = -1
    IF ABS(dy) > ABS(dx) THEN dx = dy
    ' 1 is the edge of the window, 3 a window farther
    IF ABS(dx) < 3 THEN GameSound sound, volume * arcUnit!((3 - ABS(dx)) / 2)
    arcgPan = 0
END SUB

' Goes over from the music that plays to a sound file or a song of SongTrack in so many
' frames: one becomes softer while the other becomes louder. "" fades to silence. A song
' plays at 120 beats a minute, or at the tempo GameSong last gave it.
SUB GameMusicFade (music$, OPTIONAL frames AS LONG = 120, OPTIONAL volume AS SINGLE = .6)
    DIM i AS LONG, tempo AS SINGLE
    IF music$ <> "" THEN
        ' the same music goes on
        IF arcgMusic > 0 AND arcgSong = 0 AND arcgMusicFile = music$ THEN EXIT SUB
        IF arcgSong > 0 THEN IF arcgnName(arcgSong) = music$ THEN EXIT SUB
    END IF
    arcGoingEnds
    IF frames < 1 THEN frames = 1
    arcgFadeAt = 0: arcgFadeLong = frames
    arcgTuneGoes = arcgyOn(1): arcgTuneLoud = arcgyLoud(1)
    arcgGoing = arcgMusic: arcgGoingFile = (arcgSong = 0): arcgGoingLoud = arcgMusicLoud
    arcgMusic = 0: arcgMusicFile = "": arcgSong = 0
    IF music$ = "" THEN EXIT SUB
    arcgFading = -1
    i = arcSongAt&(music$)
    IF i THEN
        tempo = arcgnTempo(i)
        IF tempo = 0 THEN tempo = 120
        GameSong music$, tempo, volume
    ELSE
        GameMusic music$, volume
    END IF
    arcgFading = 0
    IF arcgMusic > 0 THEN _SNDVOL arcgMusic, 0
END SUB

' Plays a sound file again and again as the music, instead of the one that plays. The
' same file again goes on.
SUB GameMusic (file AS STRING, OPTIONAL volume AS SINGLE = .6)
    IF file = arcgMusicFile AND arcgMusic > 0 AND arcgSong = 0 THEN
        arcgMusicLoud = volume
        _SNDVOL arcgMusic, arcUnit!(volume * arcgVolume)
        EXIT SUB
    END IF
    GameMusicOff
    IF _FILEEXISTS(file) = 0 THEN arcWarnFile file: EXIT SUB
    arcgMusic = _SNDOPEN(file, "STREAM")
    IF arcgMusic <= 0 THEN arcgMusic = 0: EXIT SUB
    arcgMusicFile = file: arcgMusicLoud = volume: arcgMusicOnce = 0
    _SNDVOL arcgMusic, arcUnit!(volume * arcgVolume)
    _SNDLOOP arcgMusic
END SUB

' Adds a track to a song, which needs no file. wave is square, pulse, triangle, sine,
' noise or drums, and notes is a line such as "C4 E G C5 - . G4 .":
'
'   C4 F#4 Bb3    a note and its octave, 0 to 8; without one, that of the note before
'   -             the note before goes on
'   .             a silence
'   k s h         bass drum, snare drum, hi-hat
'   C4:2 .:4 k:.5 a length after a colon; without one it is 1, half a beat
'
' Spaces and | between them are only for the eye. What is none of these is a silence.
' A track that is shorter than the others starts again until they end, so that one
' bar of drums is enough.
SUB SongTrack (name$, wave AS STRING, notes AS STRING, OPTIONAL volume AS SINGLE = 1)
    DIM i AS LONG
    IF arcgTrackN = 128 THEN EXIT SUB
    i = arcSongAt&(name$)
    IF i = 0 THEN
        i = arcSongAt&(CHR$(0)) ' the place of a song that was cleared
        IF i = 0 THEN
            IF arcgSongN = 32 THEN EXIT SUB
            arcgSongN = arcgSongN + 1: i = arcgSongN
        END IF
        arcgnName(i) = name$
    END IF
    arcDropSong i
    arcgTrackN = arcgTrackN + 1
    arcgkSong(arcgTrackN) = i: arcgkWave(arcgTrackN) = LCASE$(wave)
    arcgkNotes(arcgTrackN) = notes: arcgkLoud(arcgTrackN) = arcUnit!(volume)
END SUB

' Takes all tracks of a song away, to write it anew.
SUB SongClear (name$)
    DIM i AS LONG, t AS LONG, n AS LONG
    i = arcSongAt&(name$)
    IF i = 0 THEN EXIT SUB
    arcDropSong i
    FOR t = 1 TO arcgTrackN
        IF arcgkSong(t) <> i THEN
            n = n + 1
            arcgkSong(n) = arcgkSong(t): arcgkWave(n) = arcgkWave(t)
            arcgkNotes(n) = arcgkNotes(t): arcgkLoud(n) = arcgkLoud(t)
        END IF
    NEXT
    arcgTrackN = n
    arcgnName(i) = CHR$(0) ' SongTrack gives its place to the next song
END SUB

' Plays a song as the music, tempo beats a minute, again and again or with again = 0
' only once. The same song again goes on. It is worked out when it first plays at
' this tempo and then plays by itself: a slow frame does not disturb it.
SUB GameSong (name$, OPTIONAL tempo AS SINGLE = 120, OPTIONAL volume AS SINGLE = .6, OPTIONAL again AS LONG = -1)
    DIM i AS LONG, beats AS SINGLE
    beats = tempo
    IF beats < 20 THEN beats = 20
    IF beats > 600 THEN beats = 600
    i = arcSongAt&(name$)
    IF i > 0 AND i = arcgSong THEN
        IF arcgnTempo(i) = beats AND _SNDPLAYING(arcgMusic) <> 0 THEN
            arcgMusicLoud = volume
            _SNDVOL arcgMusic, arcUnit!(volume * arcgVolume)
            EXIT SUB
        END IF
    END IF
    IF i > 0 THEN
        IF arcgnSound(i) = 0 OR arcgnTempo(i) <> beats THEN
            arcDropSong i
            arcgnTempo(i) = beats
            arcgnSound(i) = arcSongSound&(i, beats)
        END IF
    END IF
    GameMusicOff
    IF i = 0 THEN arcWarn "song", name$: EXIT SUB
    IF arcgnSound(i) < 1 THEN EXIT SUB
    arcgSong = i: arcgMusic = arcgnSound(i): arcgMusicLoud = volume: arcgMusicOnce = (again = 0)
    _SNDVOL arcgMusic, arcUnit!(volume * arcgVolume)
    IF again THEN _SNDLOOP arcgMusic ELSE _SNDPLAY arcgMusic
END SUB

' Stops the music: a file, a song or a tune.
SUB GameMusicOff
    IF arcgFading = 0 THEN arcGoingEnds
    IF arcgMusic > 0 THEN
        _SNDSTOP arcgMusic
        IF arcgSong = 0 THEN _SNDCLOSE arcgMusic
    END IF
    arcgMusic = 0: arcgMusicFile = "": arcgSong = 0
    IF arcgFading = 0 THEN TuneStop
END SUB

' How loud everything is, from 0 to 1.
SUB GameVolume (volume AS SINGLE)
    arcgVolume = arcUnit!(volume)
    IF arcgMusic > 0 THEN _SNDVOL arcgMusic, arcUnit!(arcgMusicLoud * arcgVolume)
END SUB

'-------------------------------------------------------------------------------
' The synthesizer
'-------------------------------------------------------------------------------

' An instrument for SynthNote, the tunes and GameSound, written as words: one to four
' oscillators, then how the sound goes on. The same name again changes it.
'
'   Instrument "lead", "square duty .25 + saw tune 12 mix .3 attack .01 release .2"
'
'   square triangle saw sine noise    an oscillator (pulse is a square of duty .25);
'                    the words after it until the next one are its own:
'       duty d       the part of a square wave that is up, .5
'       tune t       half tones above the note: -12 is an octave lower
'       mix m        how loud it is beside the others, 1
'   attack a  decay d  sustain s  release r
'                    the envelope: seconds up to the top, seconds down to the level
'                    s (0 to 1) that is held, seconds to silence after the note.
'                    sustain 0 ends the sound after the decay
'   vibrato d s      the pitch goes d half tones up and down, s times a second (6)
'   slide s          half tones a second, down when it is less than 0
'   curve c          the slide changes by c half tones a second, every second
'   arp 0 4 7        half tones over the note one after the other, arpspeed n of
'                    them a second (20)
'   jump h t         the note goes h half tones up after t seconds
'   repeat t         slide, curve, arp and jump start again every t seconds
'   sweep s          the duty of the square waves changes by s a second
'   filter hz        a low-pass filter that lets through what is below hz (0: none)
'   lowest hz        the sound ends when its pitch slides below hz
'   volume v         0 to 1, .5
'   note n  length t the note and the seconds it is held when the instrument plays
'                    as a sound (GameSound, SoundSave): A4 and .25. With sustain 0 it
'                    is held until the decay has ended
'
' Without an oscillator it is a square wave. The instruments square, pulse, triangle,
' saw, sine and noise are there without one, and kick, snare and hat are drums.
SUB Instrument (name$, settings AS STRING)
    DIM i AS LONG, k AS LONG, n AS LONG
    i = arcInstrumentAt&(name$, 0)
    IF i = 0 THEN
        FOR k = 1 TO arcgInsN
            IF arcgeMine(k) THEN n = n + 1
        NEXT
        IF n >= 64 THEN EXIT SUB
        arcgInsN = arcgInsN + 1: i = arcgInsN
        arcgeName(i) = LCASE$(LTRIM$(RTRIM$(name$)))
    END IF
    arcSetInstrument i, settings
    arcgeMine(i) = -1
END SUB

' An instrument written out again as words, all that is not as it is without them:
' what SoundMake made, for example. "" when there is no such instrument.
FUNCTION InstrumentText$ (name$)
    DIM i AS LONG
    i = arcInstrumentAt&(name$, -1)
    IF i THEN InstrumentText$ = arcInstrumentWords$(i)
END FUNCTION

' Makes a sound effect as an instrument called name$, which GameSound then plays.
' kind$ is jump, coin, laser, explosion, hit, powerup or random. seed 0 is the plain
' one of its kind; any other seed is another one, always the same for the same seed.
SUB SoundMake (name$, kind$, OPTIONAL seed AS LONG = 0)
    DIM s AS STRING, w AS LONG
    arcgSeed = 0
    IF seed <> 0 THEN
        arcgSeed = (ABS(seed) MOD 2147483646) + 1
        ' the first numbers of a small seed are small
        FOR w = 1 TO 4: s = arcRoll$(0, 1): NEXT
    END IF
    SELECT CASE LCASE$(kind$)
        CASE "jump"
            s = "square duty " + arcRoll$(.2, .5) + " attack 0 decay " + arcRoll$(.18, .32) + " sustain 0 release 0"
            s = s + " slide " + arcRoll$(18, 40) + " note " + arcRoll$(52, 64) + " volume .5"
        CASE "coin"
            s = "square duty " + arcRoll$(.4, .5) + " attack 0 decay " + arcRoll$(.25, .45) + " sustain 0 release 0"
            s = s + " jump " + _TOSTR$(CLNG(arcRandom!(4, 8))) + " " + arcRoll$(.05, .09) + " note " + _TOSTR$(CLNG(arcRandom!(76, 86))) + " volume .45"
        CASE "laser"
            s = MID$("squaresaw   ", arcPick&(2) * 6 - 5, 6) + " duty " + arcRoll$(.2, .6) + " sweep " + arcRoll$(-.6, .6)
            s = s + " attack 0 decay " + arcRoll$(.12, .3) + " sustain 0 release 0 slide " + arcRoll$(-140, -60)
            s = s + " curve " + arcRoll$(0, 60) + " lowest " + arcRoll$(80, 200) + " note " + arcRoll$(80, 96) + " volume .4"
        CASE "explosion"
            s = "noise + noise tune -12 mix " + arcRoll$(.3, .8) + " attack 0 decay " + arcRoll$(.5, 1.1) + " sustain 0 release 0"
            s = s + " slide " + arcRoll$(-20, -5) + " filter " + arcRoll$(1500, 5000) + " note " + arcRoll$(40, 56) + " volume .5"
        CASE "hit"
            s = MID$("square noise  saw   ", arcPick&(3) * 7 - 6, 7) + " attack 0 decay " + arcRoll$(.08, .18) + " sustain 0 release 0"
            s = s + " slide " + arcRoll$(-90, -40) + " filter " + arcRoll$(2000, 6000) + " lowest 40 note " + arcRoll$(50, 66) + " volume .55"
        CASE "powerup"
            s = MID$("trianglesquare  saw     ", arcPick&(3) * 8 - 7, 8) + " attack 0 decay " + arcRoll$(.35, .6) + " sustain 0 release 0"
            s = s + " slide " + arcRoll$(8, 24) + " repeat " + arcRoll$(.08, .15) + " vibrato " + arcRoll$(0, .5) + " " + arcRoll$(8, 14)
            s = s + " note " + arcRoll$(50, 62) + " volume .45"
        CASE ELSE
            s = MID$("square  trianglesaw     sine    noise   ", arcPick&(5) * 8 - 7, 8) + " duty " + arcRoll$(.1, .9) + " sweep " + arcRoll$(-.5, .5)
            s = s + " attack " + arcRoll$(0, .1) + " decay " + arcRoll$(.1, .6) + " sustain 0 release 0 slide " + arcRoll$(-60, 60)
            s = s + " curve " + arcRoll$(-30, 30) + " vibrato " + arcRoll$(0, 1) + " " + arcRoll$(2, 20)
            IF arcPick&(2) = 2 THEN s = s + " filter " + arcRoll$(800, 8000)
            IF arcPick&(2) = 2 THEN s = s + " jump " + _TOSTR$(CLNG(arcRandom!(-12, 12))) + " " + arcRoll$(.05, .3)
            IF arcPick&(3) = 3 THEN s = s + " repeat " + arcRoll$(.1, .3)
            s = s + " note " + arcRoll$(36, 96) + " volume .45"
    END SELECT
    Instrument name$, s
END SUB

' Writes a sound (an instrument at its note and length) to a WAV file: 16 bits,
' one channel, 44100 samples a second. The same sound always gives the same file.
SUB SoundSave (name$, file AS STRING)
    DIM i AS LONG
    i = arcInstrumentAt&(name$, -1)
    IF i = 0 THEN arcWarn "sound", name$: EXIT SUB
    arcSilence 2
    arcgyRate(2) = 44100
    arcStartVoice 41, i, arcgeNote(i), 1, arcHeld&(i, 44100), 44100
    arcRender file, 0
END SUB

' Plays a note now on a channel from 1 to 8, which ends the note it was playing:
' SynthNote 1, "C4", "lead". note$ is a name such as C4, F#3 or Bb2, or a number of
' half tones (69 is A4). Without an instrument the one before on this channel plays,
' square at first. seconds is how long it is held, as long as the instrument says
' without it; -1 holds it until SynthOff.
SUB SynthNote (channel AS LONG, note$, OPTIONAL which$ = "", OPTIONAL seconds AS SINGLE = 0, OPTIONAL volume AS SINGLE = 1)
    DIM i AS LONG, k AS SINGLE, held AS LONG
    IF channel < 1 OR channel > 8 THEN EXIT SUB
    k = arcKeyOf!(note$, -1)
    IF k < 0 THEN arcWarn "note", note$: EXIT SUB
    IF which$ <> "" THEN arcgSynthIns(channel) = arcInstrumentAt&(which$, -1)
    i = arcgSynthIns(channel)
    IF i = 0 THEN arcWarn "instrument", which$
    IF i = 0 THEN i = arcInstrumentAt&("square", -1): arcgSynthIns(channel) = i
    arcLive
    held = -1
    IF seconds = 0 THEN held = arcHeld&(i, arcgyRate(1))
    IF seconds > 0 THEN held = CLNG(seconds * arcgyRate(1))
    arcStartVoice channel, i, k, arcUnit!(volume), held, arcgyRate(1)
END SUB

' Lets the note of a channel go: it dies away as its instrument says. Without a
' channel, those of all 8.
SUB SynthOff (OPTIONAL channel AS LONG = 0)
    DIM v AS LONG
    FOR v = 1 TO 8
        IF channel = 0 OR channel = v THEN arcReleaseVoice v
    NEXT
END SUB

'-------------------------------------------------------------------------------
' Tunes: songs of a tracker
'-------------------------------------------------------------------------------

' How fast a tune plays: tempo beats a minute and speed rows of its patterns in a
' beat. A tune starts at 120 and 4.
SUB TuneTempo (tune$, tempo AS SINGLE, OPTIONAL speed AS SINGLE = 4)
    DIM u AS LONG
    u = arcTuneAt&(tune$, -1)
    IF u = 0 THEN EXIT SUB
    arcguTempo(u) = arcWithin!(tempo, 20, 999)
    arcguSpeed(u) = arcWithin!(speed, .25, 64)
END SUB

' Adds rows to a pattern of a tune, 1 to 32767. / or a line end starts the next row,
' and | the next of up to 8 channels. A channel of a row is
'
'   note [instrument] [volume] [effect]        C4 lead 80 v5
'
'   note        C4 F#3 Bb2: a note; - nothing new, the note goes on; . or off ends it;
'               k s h: kick, snare, hat
'   instrument  its name; without one that of the channel before, square at first
'   volume      0 to 100; it stays for the channel
'   effect      a letter and a number, for this row:
'                 a37   arpeggio: the note, 3 and 7 half tones over it, quickly
'                 u2    slides up 2 half tones a beat;  d2 down
'                 g4    glides from the note before to this one, 4 half tones a beat
'                 v5    vibrato of .5 half tones
'                 t140  the tempo from now on;  s2 the speed (rows a beat)
'                 j1    after this row goes on at place 1 of the order
'
'   TunePattern "level", 1, "C4 lead | C3 bass 70 | k / - | - | h / E4 | . | s"
SUB TunePattern (tune$, pattern AS LONG, rows AS STRING)
    DIM u AS LONG, q AS LONG, p AS LONG, c AS LONG, e AS LONG, row AS STRING
    u = arcTuneAt&(tune$, -1)
    IF u = 0 THEN EXIT SUB
    q = arcPatternAt&(u, pattern, -1)
    IF q = 0 THEN EXIT SUB
    p = 1
    DO WHILE p <= LEN(rows)
        c = INSTR(p, rows, "/")
        e = INSTR(p, rows, CHR$(10))
        IF c = 0 OR (e > 0 AND e < c) THEN c = e
        IF c = 0 THEN c = LEN(rows) + 1
        row = arcNoReturn$(MID$(rows, p, c - p))
        IF LTRIM$(RTRIM$(row)) <> "" THEN arcAddRow u, q, row
        p = c + 1
    LOOP
END SUB

' The order in which the patterns play: "1 1 2 3". At its end the tune goes on at
' place loopTo of the order, 1 at first; 0 ends it. Without an order the patterns
' play in the order they were made.
SUB TuneOrder (tune$, order$, OPTIONAL loopTo AS LONG = 1)
    DIM u AS LONG, p AS LONG, w AS STRING
    u = arcTuneAt&(tune$, -1)
    IF u = 0 THEN EXIT SUB
    arcguOrder(u) = ""
    p = 1
    DO
        w = arcTake$(order$, p)
        IF w = "" THEN EXIT DO
        IF VAL(w) >= 1 AND VAL(w) <= 32767 THEN arcguOrder(u) = arcguOrder(u) + MKI$(VAL(w))
    LOOP
    arcguLoop(u) = loopTo
    IF loopTo < 0 THEN arcguLoop(u) = 0
END SUB

' Takes everything of a tune away, to write it anew.
SUB TuneClear (tune$)
    DIM u AS LONG, q AS LONG, n AS LONG
    u = arcTuneAt&(tune$, 0)
    IF u = 0 THEN EXIT SUB
    IF arcgyTune(1) = u THEN TuneStop
    FOR q = 1 TO arcgPatN
        IF arcgqTune(q) <> u THEN
            n = n + 1
            arcgqTune(n) = arcgqTune(q): arcgqNum(n) = arcgqNum(q)
            arcgqRows(n) = arcgqRows(q): arcgqCells(n) = arcgqCells(q)
        END IF
    NEXT
    FOR q = n + 1 TO arcgPatN: arcgqCells(q) = "": NEXT
    arcgPatN = n
    arcguTempo(u) = 120: arcguSpeed(u) = 4: arcguOrder(u) = "": arcguLoop(u) = 1: arcguChans(u) = 0
    arcguCleared(u) = -1
END SUB

' A whole tune from a text, a statement in every line ("' " starts a remark):
'
'   tempo 140            beats a minute, and the speed after it if there is one
'   speed 4              rows a beat
'   instrument lead square duty .25 release .1      as Instrument
'   pattern 1            the rows after it are pattern 1, as in TunePattern
'   C4 lead | C3 bass | k
'   order 1 1 2          and loop 2: where the order goes on at its end; 0 ends it
'   mml t120 o4 l8 cdefgab>c                         the whole tune as in TuneMML
SUB TuneLoad (tune$, text AS STRING)
    DIM p AS LONG, c AS LONG, ln AS STRING, w AS STRING, q AS LONG, pattern AS LONG, u AS LONG, k AS LONG
    TuneClear tune$
    u = arcTuneAt&(tune$, -1)
    IF u = 0 THEN EXIT SUB
    pattern = 1
    p = 1
    DO WHILE p <= LEN(text)
        c = INSTR(p, text, CHR$(10))
        IF c = 0 THEN c = LEN(text) + 1
        ln = arcNoReturn$(MID$(text, p, c - p))
        p = c + 1
        q = 1
        w = LCASE$(arcTake$(ln, q))
        SELECT CASE w
            CASE "", "'"
            CASE "tempo"
                arcguTempo(u) = arcWithin!(arcNumber!(ln, q, 120), 20, 999)
                arcguSpeed(u) = arcWithin!(arcNumber!(ln, q, arcguSpeed(u)), .25, 64)
            CASE "speed": arcguSpeed(u) = arcWithin!(arcNumber!(ln, q, 4), .25, 64)
            CASE "instrument"
                w = arcTake$(ln, q)
                IF w <> "" THEN Instrument w, MID$(ln, q)
            CASE "pattern": pattern = arcNumber!(ln, q, 1)
            CASE "order"
                k = arcguLoop(u)
                TuneOrder tune$, MID$(ln, q), k
            CASE "loop": arcguLoop(u) = arcNumber!(ln, q, 1)
            CASE "mml": TuneMML tune$, MID$(ln, q)
            CASE ELSE
                IF LEFT$(w, 1) <> "'" THEN TunePattern tune$, pattern, ln
        END SELECT
    LOOP
END SUB

' Reads a tune from a text file, as TuneLoad. -1 when there was the file.
FUNCTION TuneFile% (tune$, file AS STRING)
    DIM s AS STRING
    IF arcReadFile%(file, s) = 0 THEN EXIT FUNCTION
    IF LEFT$(s, 3) = CHR$(239) + CHR$(187) + CHR$(191) THEN s = MID$(s, 4) ' the mark of UTF-8
    TuneLoad tune$, s
    TuneFile% = -1
END FUNCTION

' A tune written in MML, a channel for every part between commas, up to 8:
'
'   TuneMML "theme", "t120 o4 l8 cdefgab>c, o3 l2 c g"
'
'   c d e f g a b   a note; + or # after it is a half tone higher, - lower; then
'                   its length (4 a quarter, 8 an eighth) and points: c4. e16
'   r               a silence, with a length as a note
'   o4  > <         the octave, one higher, one lower
'   l8              the length of notes without one
'   t120            beats (quarters) a minute
'   v12             the volume, 0 to 15
'   @lead           the instrument, with a space after its name
'   &               the note after it goes on instead of starting again
'
' The tune is made anew, as one pattern; it loops as a tune does.
SUB TuneMML (tune$, mml$)
    DIM u AS LONG
    TuneClear tune$
    u = arcTuneAt&(tune$, -1)
    IF u = 0 THEN EXIT SUB
    arcMML u, mml$
END SUB

' Plays a tune as the music, in the background while the game goes on: again and
' again, or with again = 0 once. It is worked out a little in every frame.
SUB TunePlay (tune$, OPTIONAL volume AS SINGLE = .6, OPTIONAL again AS LONG = -1)
    DIM u AS LONG
    u = arcTuneAt&(tune$, 0)
    GameMusicOff
    IF u = 0 THEN arcWarn "tune", tune$: EXIT SUB
    arcLive
    arcTuneStart 1, u, again
    arcgyLoud(1) = arcUnit!(volume)
END SUB

' Stops the tune that plays.
SUB TuneStop
    DIM v AS LONG
    arcgyOn(1) = 0: arcgyPaused(1) = 0: arcgyTune(1) = 0
    FOR v = 9 TO 16: arcgmOn(v) = 0: NEXT
END SUB

' Holds the tune where it is; TunePause 0 goes on.
SUB TunePause (OPTIONAL on AS LONG = -1)
    arcgyPaused(1) = (on <> 0)
END SUB

' How loud the tune that plays is, from 0 to 1.
SUB TuneVolume (volume AS SINGLE)
    arcgyLoud(1) = arcUnit!(volume)
END SUB

' -1 while a tune plays and is not held by TunePause.
FUNCTION TunePlaying%
    TunePlaying% = (arcgyOn(1) <> 0 AND arcgyPaused(1) = 0)
END FUNCTION

' Writes a tune to a WAV file (16 bits, one channel, 44100 samples a second) as
' TunePlay plays it at this volume: once through its order, until it would loop, and
' the notes die away. The same tune always gives the same file.
SUB TuneSave (tune$, file AS STRING, OPTIONAL volume AS SINGLE = .6)
    DIM u AS LONG
    u = arcTuneAt&(tune$, 0)
    IF u = 0 THEN arcWarn "tune", tune$: EXIT SUB
    arcSilence 2
    arcgyRate(2) = 44100
    arcTuneStart 2, u, 0
    arcgyLoud(2) = arcUnit!(volume)
    arcRender file, -1
END SUB

' Writes a song of SongTrack to a WAV file, at tempo beats a minute, as GameSong
' plays it once.
SUB SongSave (name$, file AS STRING, OPTIONAL tempo AS SINGLE = 120)
    DIM i AS LONG, n AS LONG
    i = arcSongAt&(name$)
    IF i = 0 THEN arcWarn "song", name$: EXIT SUB
    n = arcMixSong&(i, arcWithin!(tempo, 20, 600))
    IF n > 0 THEN i = arcMixToWav%(file, n)
    REDIM arcgMix(0) AS SINGLE
END SUB

'-------------------------------------------------------------------------------
' Saved values
'-------------------------------------------------------------------------------

' Keeps a number until the game is played again: GameSave "best", score. It is kept
' for the user of the computer, by the title of the game.
SUB GameSave (key AS STRING, value AS DOUBLE)
    arcgMark = arcSlotMark$(arcgSlot)
    arcKeep key, LTRIM$(STR$(value))
    arcgMark = ""
END SUB

' The number kept with GameSave, or otherwise when there is none.
FUNCTION GameLoad# (key AS STRING, OPTIONAL otherwise AS DOUBLE = 0)
    DIM found AS LONG, s AS STRING
    arcgMark = arcSlotMark$(arcgSlot)
    s = arcKept$(key, found)
    arcgMark = ""
    IF found THEN GameLoad# = VAL(s) ELSE GameLoad# = otherwise
END FUNCTION

' Keeps a text until the game is played again, as GameSave keeps a number.
SUB GameSaveText (key AS STRING, text AS STRING)
    arcgMark = arcSlotMark$(arcgSlot)
    arcKeep key, text
    arcgMark = ""
END SUB

' The text kept with GameSaveText, or otherwise$ when there is none.
FUNCTION GameLoadText$ (key AS STRING, OPTIONAL otherwise$ = "")
    DIM found AS LONG, s AS STRING
    arcgMark = arcSlotMark$(arcgSlot)
    s = arcKept$(key, found)
    arcgMark = ""
    IF found THEN GameLoadText$ = s ELSE GameLoadText$ = otherwise$
END FUNCTION

' GameSave and GameLoad, also of texts, mean this saved game from now on: 1, 2, 3 ... Each
' has values of its own; 0 is the place for what belongs to all, as without slots.
SUB GameSlot (slot AS LONG)
    IF slot >= 0 THEN arcgSlot = slot
END SUB

' -1 when something was saved in this slot.
FUNCTION GameSlotUsed% (slot AS LONG)
    GameSlotUsed% = arcSlotRows%(slot, 0)
END FUNCTION

' Takes all values of a slot away.
SUB GameSlotClear (slot AS LONG)
    DIM had AS LONG
    IF slot > 0 THEN had = arcSlotRows%(slot, -1)
END SUB

'-------------------------------------------------------------------------------
' The table of the best
'-------------------------------------------------------------------------------

' Puts a score into the table, which is kept, and gives its place from 1 to 10, or 0 when
' it is not one of the best. A game may have several tables, each with a name.
FUNCTION HighScoreAdd& (score AS DOUBLE, name$, OPTIONAL table$ = "")
    DIM s AS STRING, i AS LONG, at AS LONG, row AS STRING, who AS STRING, all AS STRING, n AS LONG
    at = HighScorePlace&(score, table$)
    IF at = 0 THEN EXIT FUNCTION
    FOR i = 1 TO LEN(name$)
        IF ASC(name$, i) < 32 THEN who = who + " " ELSE who = who + MID$(name$, i, 1)
    NEXT
    IF LEN(who) > 90 THEN
        i = 90 ' not in the middle of a letter
        DO WHILE i > 0 AND (ASC(who, i + 1) AND &HC0) = &H80: i = i - 1: LOOP
        who = LEFT$(who, i)
    END IF
    s = arcTable$(table$)
    FOR i = 1 TO 10
        IF i = at THEN
            row = LTRIM$(STR$(score)) + CHR$(9) + who
        ELSE
            n = n + 1
            row = arcTableRow$(s, n)
        END IF
        IF row <> "" THEN all = all + row + CHR$(10)
    NEXT
    arcgMark = CHR$(1) + "H"
    arcKeep table$, all
    arcgMark = ""
    HighScoreAdd& = at
END FUNCTION

' The place from 1 to 10 that a score would have, or 0: to ask for a name before
' HighScoreAdd. The same score as another one is behind it.
FUNCTION HighScorePlace& (score AS DOUBLE, OPTIONAL table$ = "")
    DIM s AS STRING, i AS LONG, row AS STRING
    s = arcTable$(table$)
    FOR i = 1 TO 10
        row = arcTableRow$(s, i)
        IF row = "" THEN HighScorePlace& = i: EXIT FUNCTION
        IF score > VAL(row) THEN HighScorePlace& = i: EXIT FUNCTION
    NEXT
END FUNCTION

' The score and the name at a place of the table; 0 and "" when it is empty.
FUNCTION HighScoreValue# (place AS LONG, OPTIONAL table$ = "")
    HighScoreValue# = VAL(arcTableRow$(arcTable$(table$), place))
END FUNCTION

FUNCTION HighScoreName$ (place AS LONG, OPTIONAL table$ = "")
    DIM row AS STRING
    row = arcTableRow$(arcTable$(table$), place)
    HighScoreName$ = MID$(row, INSTR(row, CHR$(9)) + 1)
END FUNCTION

' Empties the table.
SUB HighScoreClear (OPTIONAL table$ = "")
    arcgMark = CHR$(1) + "H"
    arcKeep table$, ""
    arcgMark = ""
END SUB

' Draws the table in the middle of the window, its first line at y; the place mark in the
' colour ink.
SUB HighScoreDraw (y AS SINGLE, OPTIONAL mark AS LONG = 0, OPTIONAL ink AS _UNSIGNED LONG = &HFFFED64A~&, OPTIONAL table$ = "")
    DIM s AS STRING, i AS LONG, row AS STRING, x1 AS SINGLE, x2 AS SINGLE, c AS _UNSIGNED LONG, n AS STRING
    x2 = arcgW - 16
    IF x2 > 240 THEN x2 = arcgW / 2 + 112
    x1 = arcgW - x2
    s = arcTable$(table$)
    FOR i = 1 TO 10
        row = arcTableRow$(s, i)
        IF row = "" THEN EXIT FOR
        c = &HFFFFFFFF~&
        IF i = mark THEN c = ink
        n = LTRIM$(STR$(VAL(row)))
        GameText x1, y + (i - 1) * 14, RIGHT$(" " + _TOSTR$(i), 2), c
        GameText x1 + 24, y + (i - 1) * 14, MID$(row, INSTR(row, CHR$(9)) + 1), c
        GameText x2 - GameTextWidth(n), y + (i - 1) * 14, n, c
    NEXT
END SUB

'-------------------------------------------------------------------------------
' Chance
'-------------------------------------------------------------------------------

' From now on RandomFrom, RandomChance and RandomPick give the same numbers for the same
' seed: for levels that are made by chance and still the same for everyone. 0 ends it.
SUB RandomSeed (seed AS LONG)
    DIM i AS LONG, x AS DOUBLE
    arcgRandomOn = (seed <> 0)
    arcgRandomAt = ABS(seed * 1#)
    arcgRandomAt = arcgRandomAt - INT(arcgRandomAt / 2147483646#) * 2147483646# + 1
    IF seed < 0 THEN arcgRandomAt = 2147483647# - arcgRandomAt
    IF arcgRandomAt < 1 THEN arcgRandomAt = 1
    ' the first numbers of seeds that are near each other are near each other too
    IF arcgRandomOn THEN FOR i = 1 TO 5: x = arcRoll01#: NEXT
END SUB

' -1 in so many of 100 cases: IF RandomChance(20) THEN drops a coin every fifth time.
FUNCTION RandomChance% (percent AS SINGLE)
    RandomChance% = (arcRoll01# * 100 < percent)
END FUNCTION

' One of the words between |: RandomPick$("left|right|up").
FUNCTION RandomPick$ (words AS STRING)
    DIM i AS LONG, n AS LONG, p AS LONG
    n = 1
    FOR i = 1 TO LEN(words)
        IF ASC(words, i) = 124 THEN n = n + 1
    NEXT
    n = INT(arcRoll01# * n)
    p = 1
    FOR i = 1 TO n: p = INSTR(p, words, "|") + 1: NEXT
    i = INSTR(p, words + "|", "|")
    RandomPick$ = MID$(words, p, i - p)
END FUNCTION

' Smooth chance for hills, clouds and caves: a number from 0 to 1 for every point x, y,
' near ones alike and always the same; whole numbers are a hill apart. detail adds finer
' hills, up to 8, and another seed is another land.
FUNCTION GameNoise! (x AS SINGLE, OPTIONAL y AS SINGLE = 0, OPTIONAL detail AS LONG = 1, OPTIONAL seed AS LONG = 0)
    DIM i AS LONG, n AS LONG, v AS SINGLE, part AS SINGLE, total AS SINGLE, k AS DOUBLE
    n = CLNG(arcWithin!(detail, 1, 8))
    part = 1: k = 1
    FOR i = 1 TO n
        v = v + part * arcNoise!(x * k, y * k, seed + i * 101)
        total = total + part
        part = part / 2: k = k * 2
    NEXT
    GameNoise! = v / total
END FUNCTION

'===============================================================================
' The module's own procedures
'===============================================================================

'--- the window ---

' The window at the size of arcgWinW, arcgWinH, and where the game goes in it.
SUB arcNewScreen
    DIM old AS LONG, k AS SINGLE
    old = arcgScreen
    arcgScreen = _NEWIMAGE(arcgWinW, arcgWinH, 33)
    SCREEN arcgScreen
    IF old < -1 THEN _FREEIMAGE old
    k = arcgWinW / arcgW
    IF arcgWinH / arcgH < k THEN k = arcgWinH / arcgH
    ' whole steps keep the pixels square; a window just short of one is filled
    IF k >= 1 AND k - INT(k) < .25 THEN k = INT(k)
    arcgPutW = CLNG(arcgW * k): arcgPutH = CLNG(arcgH * k)
    arcgPutX = (arcgWinW - arcgPutW) \ 2: arcgPutY = (arcgWinH - arcgPutH) \ 2
END SUB

' Window pixels for one pixel of the game.
FUNCTION arcScale!
    IF arcgW = 0 THEN arcScale! = 1 ELSE arcScale! = arcgPutW / arcgW
END FUNCTION

' Shows the frame that is ready and waits for the next one.
SUB arcFinish
    DIM i AS LONG, n AS LONG, x AS LONG, y AS LONG, k AS SINGLE, w AS LONG, h AS LONG
    arcDropSheet
    _DEST arcgCanvas
    arcDrawEffects
    IF arcgFlashLeft > 0 THEN
        LINE (0, 0)-(arcgW - 1, arcgH - 1), (arcgFlashInk AND &HFFFFFF~&) OR CLNG(_ALPHA32(arcgFlashInk) * arcgFlashLeft / arcgFlashLong) * 16777216~&, BF
        arcgFlashLeft = arcgFlashLeft - 1
    END IF
    IF arcgSayN THEN arcDrawSay
    IF arcgDebug THEN arcDrawDebug
    arcgShakeX = 0: arcgShakeY = 0
    IF arcgShake > 0 THEN
        arcgShake = arcgShake - 1
        arcgShakeX = INT(RND * 5) - 2: arcgShakeY = INT(RND * 5) - 2
    END IF
    _DEST 0
    k = arcScale!
    LINE (0, 0)-(arcgWinW - 1, arcgWinH - 1), _RGB32(0, 0, 0), BF
    x = arcgPutX + CLNG(arcgShakeX * k): y = arcgPutY + CLNG(arcgShakeY * k)
    _PUTIMAGE (x, y)-(x + arcgPutW - 1, y + arcgPutH - 1), arcgCanvas, 0
    FOR i = 1 TO arcgWordN
        n = arcStrip&(arcgwText(i), arcTextPx&(arcgwSize(i)), arcgwInk(i))
        x = arcgPutX + CLNG(arcgwX(i) * k) - arcgiPx(n) \ 2
        ' the capitals stand where the 8x8 letters would
        y = arcgPutY + CLNG((arcgwY(i) + 7 * arcgwSize(i)) * k) - arcgiBase(n)
        IF arcgwPart(i) > 0 THEN
            ' the first letters of it only
            w = arcgiPx(n) \ 2 + CLNG(arcgwPart(i) * k)
            IF w > _WIDTH(arcgiImg(n)) THEN w = _WIDTH(arcgiImg(n))
            _PUTIMAGE (x, y)-(x + w - 1, y + _HEIGHT(arcgiImg(n)) - 1), arcgiImg(n), 0, (0, 0)-(w - 1, _HEIGHT(arcgiImg(n)) - 1)
        ELSE
            _PUTIMAGE (x, y), arcgiImg(n), 0
        END IF
    NEXT
    arcgWordN = 0
    IF arcgCoverAt < arcgCoverLong THEN arcDrawCover
    IF arcgShotFile <> "" THEN arcWritePng arcgShotFile, arcgScreen, arcgPutX, arcgPutY, arcgPutW, arcgPutH: arcgShotFile = ""
    IF arcgWarnN THEN arcShowWarnings
    IF arcgFadeLong > 0 AND arcgPaused = 0 THEN arcFadeMusic
    ' in slow motion the picture stays for more than one frame of the screen
    arcgWait = arcgWait + 1 / arcgSpeed
    DO WHILE arcgWait >= .999
        arcFeedSound
        arcFeedSynth
        _DISPLAY
        _LIMIT 60
        arcgWait = arcgWait - 1
    LOOP
    IF arcgWantFull <> arcgFull THEN
        arcgFull = arcgWantFull
        IF arcgFull THEN _FULLSCREEN _SQUAREPIXELS ELSE _FULLSCREEN _OFF
    END IF
    IF _RESIZE THEN
        w = _RESIZEWIDTH: h = _RESIZEHEIGHT
        IF arcgFull = 0 AND w >= 32 AND h >= 32 AND (w <> arcgWinW OR h <> arcgWinH) THEN arcgWinW = w: arcgWinH = h: arcNewScreen
    END IF
END SUB

' For GameWarnings: keeps that there is no kind$ called name$. Each once, the first 8.
SUB arcWarn (kind$, name$)
    IF arcgWarn = 0 OR name$ = "" THEN EXIT SUB
    arcKeepWarning "no " + kind$ + " " + CHR$(34) + name$ + CHR$(34)
END SUB

SUB arcWarnFile (file AS STRING)
    IF arcgWarn = 0 THEN EXIT SUB
    IF _FILEEXISTS(file) THEN arcKeepWarning "cannot use the file " + CHR$(34) + file + CHR$(34) ELSE arcWarn "file", file
END SUB

SUB arcKeepWarning (s AS STRING)
    DIM i AS LONG
    FOR i = 1 TO arcgWarnN
        IF arcgWarnText(i) = s THEN EXIT SUB
    NEXT
    IF arcgWarnN < 8 THEN arcgWarnN = arcgWarnN + 1: arcgWarnText(arcgWarnN) = s
END SUB

' The warnings at the foot of the window, the last one lowest.
SUB arcShowWarnings
    DIM i AS LONG, n AS LONG, y AS LONG
    y = arcgWinH - arcgWarnN * 20
    FOR i = 1 TO arcgWarnN
        n = arcStrip&(arcgWarnText(i), 14, &HFFFFE060~&)
        LINE (0, y)-(arcgiW(n) + 7, y + 19), &HFF401010~&, BF
        _PUTIMAGE (4 - arcgiPx(n) \ 2, y + 15 - arcgiBase(n)), arcgiImg(n), 0
        y = y + 20
    NEXT
END SUB

' Particles, animations that play once and rising texts, over the sprites.
SUB arcDrawEffects
    DIM i AS LONG, x AS LONG, y AS LONG, f AS LONG, p AS LONG
    i = 1
    DO WHILE i <= arcgShowN
        p = arcgsPic(i)
        f = INT(arcgsAge(i) * arcgpRate(p) / 60) + 1
        IF f > arcgpFrames(p) OR arcgpRate(p) <= 0 THEN
            arcgsX(i) = arcgsX(arcgShowN): arcgsY(i) = arcgsY(arcgShowN)
            arcgsPic(i) = arcgsPic(arcgShowN): arcgsAge(i) = arcgsAge(arcgShowN)
            arcgShowN = arcgShowN - 1
        ELSE
            arcPaint p, f, INT(arcgsX(i) - arcgCamX - arcgpW(p) / 2 + .5), INT(arcgsY(i) - arcgCamY - arcgpH(p) / 2 + .5), arcgpW(p), arcgpH(p), 0
            IF arcgPaused = 0 THEN arcgsAge(i) = arcgsAge(i) + 1
            i = i + 1
        END IF
    LOOP
    IF arcgSparkN THEN arcDrawSparks
    i = 1
    DO WHILE i <= arcgDotN
        IF arcgPaused = 0 THEN
            arcgdX(i) = arcgdX(i) + arcgdVx(i): arcgdY(i) = arcgdY(i) + arcgdVy(i)
            arcgdVy(i) = arcgdVy(i) + .08
            arcgdLeft(i) = arcgdLeft(i) - 1
        END IF
        IF arcgdLeft(i) <= 0 THEN
            arcgdX(i) = arcgdX(arcgDotN): arcgdY(i) = arcgdY(arcgDotN)
            arcgdVx(i) = arcgdVx(arcgDotN): arcgdVy(i) = arcgdVy(arcgDotN)
            arcgdInk(i) = arcgdInk(arcgDotN): arcgdLeft(i) = arcgdLeft(arcgDotN)
            arcgDotN = arcgDotN - 1
        ELSE
            x = INT(arcgdX(i) - arcgCamX): y = INT(arcgdY(i) - arcgCamY)
            IF arcgdLeft(i) > 12 THEN LINE (x, y)-(x + 1, y + 1), arcgdInk(i), BF ELSE PSET (x, y), arcgdInk(i)
            i = i + 1
        END IF
    LOOP
    i = 1
    DO WHILE i <= arcgPopN
        IF arcgPaused = 0 THEN arcgoLeft(i) = arcgoLeft(i) - 1
        IF arcgoLeft(i) <= 0 THEN
            arcDropPop i
        ELSE
            IF arcgPaused = 0 THEN arcgoY(i) = arcgoY(i) - .5
            GameText arcgoX(i) - arcgCamX - GameTextWidth(arcgoText(i)) / 2, arcgoY(i) - arcgCamY - 8, arcgoText(i), arcgoInk(i)
            i = i + 1
        END IF
    LOOP
END SUB

SUB arcDropPop (n AS LONG)
    DIM i AS LONG
    FOR i = n TO arcgPopN - 1
        arcgoX(i) = arcgoX(i + 1): arcgoY(i) = arcgoY(i + 1): arcgoText(i) = arcgoText(i + 1)
        arcgoInk(i) = arcgoInk(i + 1): arcgoLeft(i) = arcgoLeft(i + 1)
    NEXT
    arcgPopN = arcgPopN - 1
END SUB

'--- keys, mouse and game controllers ---

SUB arcPoll
    DIM k AS LONG, i AS LONG, j AS LONG, b AS LONG, d AS LONG, n AS LONG, up AS LONG
    ' keys that are up again without a word, in another window for example
    i = 1
    DO WHILE i <= arcgDownN
        k = arcgDown(i)
        up = (_KEYDOWN(k) = 0)
        IF up AND k >= 97 AND k <= 122 THEN up = (_KEYDOWN(k - 32) = 0)
        IF k > &H40000000 THEN up = (arcgFrame >= arcgDownTill(i))
        IF up THEN arcLetGo i ELSE i = i + 1
    LOOP
    arcgHitN = 0: arcgTyped = ""
    DO
        k = _KEYHIT
        IF k = 0 THEN EXIT DO
        ' what is typed, as UTF-8
        IF (k >= 32 AND k <= 126) OR k = 8 THEN arcgTyped = arcgTyped + CHR$(k)
        IF k > &H40000000 THEN arcgTyped = arcgTyped + arcUtf8$(k - &H40000000)
        d = ABS(k)
        IF d >= 65 AND d <= 90 THEN d = d + 32
        j = arcLatinKey&(d)
        FOR i = 1 TO arcgDownN
            IF arcgDownAs(i) = j THEN EXIT FOR
        NEXT
        IF k > 0 THEN
            ' Nothing tells when a key with a Thai letter goes up: it is down for a tenth of
            ' a second, and longer when the keyboard repeats it
            IF i <= arcgDownN THEN arcgDownTill(i) = arcgFrame + 6
            IF i > arcgDownN AND arcgDownN < 32 THEN
                arcgDownN = arcgDownN + 1: arcgDown(arcgDownN) = d: arcgDownAs(arcgDownN) = j: arcgDownTill(arcgDownN) = arcgFrame + 6
                IF arcgHitN < 32 THEN arcgHitN = arcgHitN + 1: arcgHit(arcgHitN) = j
                IF j = 34048 THEN arcgWantFull = NOT arcgWantFull ' F11
            END IF
        ELSEIF i <= arcgDownN AND d < &H40000000 THEN
            arcLetGo i
        END IF
    LOOP
    FOR b = 1 TO 3: arcgMouseHit(b) = 0: NEXT
    arcgMouseMoved = 0
    DO WHILE _MOUSEINPUT
        arcgMouseMoved = -1
        arcgMx = (_MOUSEX - arcgPutX) / arcScale!: arcgMy = (_MOUSEY - arcgPutY) / arcScale!
        FOR b = 1 TO 3
            d = (_MOUSEBUTTON(b) <> 0)
            IF d <> 0 AND arcgMouse(b) = 0 THEN arcgMouseHit(b) = -1
            arcgMouse(b) = d
        NEXT
    LOOP
    ' controllers are looked for once a second
    IF arcgFrame MOD 60 = 1 THEN arcgPadN = _DEVICES - 2
    n = arcgPadN
    IF n > 4 THEN n = 4
    FOR i = 1 TO n
        FOR j = 1 TO 14: arcgPadWas(i, j) = arcgPad(i, j): NEXT
        DO WHILE _DEVICEINPUT(i + 2): LOOP
        k = _LASTBUTTON(i + 2)
        IF k >= 17 THEN
            FOR j = 1 TO 10: arcgPad(i, j) = (_BUTTON(j) <> 0): NEXT
            FOR j = 11 TO 14: arcgPad(i, j) = (_BUTTON(j + 3) <> 0): NEXT
        END IF
        IF _LASTAXIS(i + 2) >= 2 THEN
            IF _AXIS(2) < -.5 THEN arcgPad(i, 11) = -1
            IF _AXIS(2) > .5 THEN arcgPad(i, 12) = -1
            IF _AXIS(1) < -.5 THEN arcgPad(i, 13) = -1
            IF _AXIS(1) > .5 THEN arcgPad(i, 14) = -1
        END IF
    NEXT
END SUB

' Takes key i off those that are down.
SUB arcLetGo (i AS LONG)
    arcgDown(i) = arcgDown(arcgDownN): arcgDownAs(i) = arcgDownAs(arcgDownN): arcgDownTill(i) = arcgDownTill(arcgDownN)
    arcgDownN = arcgDownN - 1
END SUB

' The Latin letter or sign on the key of a Thai one (the Kedmanee layout), or k itself:
' W A S D are the same keys with the Thai keyboard.
FUNCTION arcLatinKey& (k AS LONG)
    DIM p AS LONG
    arcLatinKey& = k
    p = k - &H40000000 - &HE00
    IF p < 1 OR p > 89 THEN EXIT FUNCTION
    ' the keys of U+0E01 to U+0E59; a space is a letter that has none
    p = ASC("d-\8\s'0c=;gped[r,if95mto[xz/ra4,pia]/;lkls.vvotykebu7n66b    7gcf.w1qhjhujny  q2345890-=", p)
    IF p <> 32 THEN arcLatinKey& = p
END FUNCTION

' Whether an action or a key is down, or went down in this frame.
FUNCTION arcAsk% (asked AS STRING, pressed AS LONG)
    DIM s AS STRING, i AS LONG, p AS LONG, q AS LONG
    s = LCASE$(asked)
    FOR i = 1 TO arcgActN
        IF arcgActName(i) = s THEN s = arcgActKeys(i): EXIT FOR
    NEXT
    IF i > arcgActN THEN
        i = LEN(s)
        IF i > 2 THEN IF ASC(s, i) = 50 THEN IF INSTR("|left2|right2|up2|down2|jump2|fire2|", "|" + s + "|") THEN arcgTwo = -1
        IF arcUsual$(s) <> "" THEN s = arcUsual$(s)
    END IF
    p = 1
    DO WHILE p <= LEN(s)
        q = INSTR(p, s, ",")
        IF q = 0 THEN q = LEN(s) + 1
        IF arcKey%(LTRIM$(RTRIM$(MID$(s, p, q - p))), pressed) THEN arcAsk% = -1: EXIT FUNCTION
        p = q + 1
    LOOP
END FUNCTION

' The keys of an action that has none of SetKeys; "" when it is no action.
FUNCTION arcUsual$ (action AS STRING)
    DIM s AS STRING, wasd AS STRING
    SELECT CASE action
        CASE "left": s = "arrowleft,pad left": wasd = ",a"
        CASE "right": s = "arrowright,pad right": wasd = ",d"
        CASE "up": s = "arrowup,pad up": wasd = ",w"
        CASE "down": s = "arrowdown,pad down": wasd = ",s"
        CASE "jump": s = "space,arrowup,pad a": wasd = ",w"
        CASE "fire": IF arcgJumps THEN s = "z,x,ctrl,pad x,pad r" ELSE s = "space,z,x,ctrl,pad a,pad x,pad r"
        CASE "start": s = "enter,pad start"
        CASE "left2": s = "a,pad2 left"
        CASE "right2": s = "d,pad2 right"
        CASE "up2": s = "w,pad2 up"
        CASE "down2": s = "s,pad2 down"
        CASE "jump2": s = "w,pad2 a"
        CASE "fire2": s = "q,tab,pad2 x,pad2 r"
    END SELECT
    IF arcgTwo = 0 THEN s = s + wasd
    arcUsual$ = s
END FUNCTION

FUNCTION arcKey% (s AS STRING, pressed AS LONG)
    DIM k AS LONG, twin AS LONG, pad AS LONG, b AS LONG
    IF LEFT$(s, 3) = "pad" AND INSTR(s, " ") > 0 THEN
        pad = 1
        IF LEFT$(s, 4) <> "pad " THEN pad = VAL(MID$(s, 4))
        IF pad < 1 OR pad > 4 THEN arcWarn "key", s: EXIT FUNCTION
        SELECT CASE MID$(s, INSTR(s, " ") + 1)
            CASE "a": b = 1
            CASE "b": b = 2
            CASE "y": b = 3
            CASE "x": b = 4
            CASE "l": b = 5
            CASE "r": b = 6
            CASE "back": b = 9
            CASE "start": b = 10
            CASE "up": b = 11
            CASE "down": b = 12
            CASE "left": b = 13
            CASE "right": b = 14
            CASE ELSE: arcWarn "key", s: EXIT FUNCTION
        END SELECT
        arcKey% = arcgPad(pad, b)
        IF pressed THEN arcKey% = (arcgPad(pad, b) <> 0 AND arcgPadWas(pad, b) = 0)
        EXIT FUNCTION
    END IF
    IF LEN(s) = 1 THEN
        k = ASC(s)
    ELSE
        SELECT CASE s
            CASE "arrowleft": k = 19200
            CASE "arrowright": k = 19712
            CASE "arrowup": k = 18432
            CASE "arrowdown": k = 20480
            CASE "space": k = 32
            CASE "enter": k = 13
            CASE "esc", "escape": k = 27
            CASE "tab": k = 9
            CASE "backspace": k = 8
            CASE "shift": k = 100304: twin = 100303
            CASE "ctrl": k = 100306: twin = 100305
            CASE "alt": k = 100308: twin = 100307
            CASE "home": k = 18176
            CASE "end": k = 20224
            CASE "pgup": k = 18688
            CASE "pgdn": k = 20736
            CASE "insert": k = 20992
            CASE "delete": k = 21248
            CASE "f11": k = 34048
            CASE "f12": k = 34304
            CASE ELSE
                IF LEFT$(s, 1) = "f" THEN
                    b = VAL(MID$(s, 2))
                    IF b >= 1 AND b <= 10 THEN k = 14848 + b * 256
                END IF
        END SELECT
    END IF
    IF k = 0 THEN arcWarn "key", s: EXIT FUNCTION
    FOR b = 1 TO arcgHitN
        IF arcgHit(b) = k OR arcgHit(b) = twin THEN arcKey% = -1: EXIT FUNCTION
    NEXT
    IF pressed THEN EXIT FUNCTION
    FOR b = 1 TO arcgDownN
        IF arcgDownAs(b) = k OR arcgDownAs(b) = twin THEN arcKey% = -1: EXIT FUNCTION
    NEXT
END FUNCTION

' The name of button b of a controller, as arcKey% knows it; "" when it has none.
FUNCTION arcButton$ (b AS LONG)
    SELECT CASE b
        CASE 1: arcButton$ = "a"
        CASE 2: arcButton$ = "b"
        CASE 3: arcButton$ = "y"
        CASE 4: arcButton$ = "x"
        CASE 5: arcButton$ = "l"
        CASE 6: arcButton$ = "r"
        CASE 9: arcButton$ = "back"
        CASE 10: arcButton$ = "start"
        CASE 11: arcButton$ = "up"
        CASE 12: arcButton$ = "down"
        CASE 13: arcButton$ = "left"
        CASE 14: arcButton$ = "right"
    END SELECT
END FUNCTION

'--- pictures ---

' The colours of the letters of PictureArt, and of GameColor.
SUB arcLetters
    DIM i AS LONG
    arcgLettersSet = -1
    arcgLetter(107) = _RGB32(20, 18, 32) ' k
    arcgLetter(119) = _RGB32(250, 250, 245) ' w
    arcgLetter(114) = _RGB32(228, 59, 68) ' r
    arcgLetter(111) = _RGB32(247, 138, 46) ' o
    arcgLetter(121) = _RGB32(254, 214, 74) ' y
    arcgLetter(108) = _RGB32(150, 220, 84) ' l
    arcgLetter(103) = _RGB32(62, 160, 84) ' g
    arcgLetter(99) = _RGB32(60, 214, 208) ' c
    arcgLetter(97) = _RGB32(116, 190, 248) ' a
    arcgLetter(98) = _RGB32(52, 108, 220) ' b
    arcgLetter(112) = _RGB32(148, 82, 200) ' p
    arcgLetter(109) = _RGB32(246, 128, 178) ' m
    arcgLetter(110) = _RGB32(156, 98, 58) ' n
    arcgLetter(116) = _RGB32(240, 190, 146) ' t
    arcgLetter(100) = _RGB32(112, 118, 138) ' d
    arcgLetter(115) = _RGB32(190, 198, 212) ' s
    FOR i = 97 TO 122
        IF arcgLetter(i) THEN
            arcgLetter(i - 32) = _RGB32(_RED32(arcgLetter(i)) * .6, _GREEN32(arcgLetter(i)) * .6, _BLUE32(arcgLetter(i)) * .66)
        END IF
    NEXT
    arcgLetter(75) = _RGB32(0, 0, 0) ' K
    arcgLetter(87) = _RGB32(222, 226, 232) ' W
END SUB

FUNCTION arcPicture& (name$)
    DIM i AS LONG
    STATIC last AS LONG ' most often the one asked for before
    IF last > 0 AND last <= arcgPicN THEN IF arcgpName(last) = name$ THEN arcPicture& = last: EXIT FUNCTION
    FOR i = 1 TO arcgPicN
        IF arcgpName(i) = name$ THEN last = i: arcPicture& = i: EXIT FUNCTION
    NEXT
END FUNCTION

' The picture of a sprite, which is looked up only when its name has changed.
FUNCTION arcPicOf& (s AS Sprite)
    ' a sprite that was not drawn for a while starts its animation again
    IF s.arcDrawn < arcgFrame - 1 AND s.arcOnce = 0 THEN s.arcSince = arcgClock
    s.arcDrawn = arcgFrame
    IF s.arcPic > 0 THEN IF arcgpName(s.arcPic) = s.pic THEN arcPicOf& = s.arcPic: EXIT FUNCTION
    arcLook s
    IF s.arcPic = 0 THEN arcWarn "picture", s.pic
    arcPicOf& = s.arcPic
END FUNCTION

' Looks the picture of a sprite up when its name has changed: s.arcPic, 0 without one.
' Another picture starts its animation. Then arcBoxOf, arcShape and arcSlide may be called.
SUB arcLook (s AS Sprite)
    IF s.arcPic > 0 THEN IF arcgpName(s.arcPic) = s.pic THEN EXIT SUB
    s.arcPic = arcPicture&(s.pic): s.arcSince = arcgClock: s.arcOnce = 0
END SUB

FUNCTION arcFrameNow& (p AS LONG, since AS LONG, fixed AS LONG)
    DIM f AS LONG
    f = 1
    IF arcgpFrames(p) > 1 THEN
        IF fixed > 0 THEN f = (fixed - 1) MOD arcgpFrames(p) + 1 ELSE f = INT((arcgClock - since) * arcgpRate(p) / 60#) MOD arcgpFrames(p) + 1
    END IF
    arcFrameNow& = f
END FUNCTION

' All bytes of a file; 0 when it cannot be read, as when another program has it open.
FUNCTION arcReadFile% (file AS STRING, b AS STRING)
    DIM f AS LONG, e AS LONG
    b = ""
    IF _FILEEXISTS(file) = 0 THEN EXIT FUNCTION
    f = FREEFILE
    TRY
        OPEN file FOR BINARY ACCESS READ AS #f
        b = SPACE$(LOF(f))
        GET #f, 1, b
        CLOSE #f
        arcReadFile% = -1
    CATCH e
        b = ""
        CLOSE #f
    END TRY
END FUNCTION

FUNCTION arcLoadImage& (file AS STRING)
    IF _FILEEXISTS(file) THEN arcLoadImage& = _LOADIMAGE(file, 32)
END FUNCTION

' The image of a sheet, which is kept until the next frame is shown: a game cuts many
' pictures out of the same one. A file that has changed since is loaded again.
FUNCTION arcSheetImage& (file AS STRING)
    DIM b AS STRING
    IF arcReadFile%(file, b) = 0 THEN IF _FILEEXISTS(file) = 0 THEN EXIT FUNCTION
    IF arcgCutImg >= -1 OR file <> arcgCutFile OR b <> arcgCutBytes THEN
        arcDropSheet
        arcgCutImg = arcLoadImage&(file): arcgCutFile = file: arcgCutBytes = b
    END IF
    arcSheetImage& = arcgCutImg
END FUNCTION

SUB arcDropSheet
    IF arcgCutImg < -1 THEN _FREEIMAGE arcgCutImg
    arcgCutImg = 0: arcgCutBytes = ""
END SUB

SUB arcMissing (name$, w AS LONG, h AS LONG)
    DIM img AS LONG, was AS LONG
    img = _NEWIMAGE(w, h, 32)
    was = _DEST
    _DEST img
    LINE (0, 0)-(w - 1, h - 1), _RGB32(255, 0, 255), BF
    LINE (0, 0)-(w - 1, h - 1), _RGB32(0, 0, 0)
    _DEST was
    arcAddPicture name$, img, w, h, 1, 0
END SUB

' Takes an image as a picture, and finds the box that is drawn on in its frames.
SUB arcAddPicture (name$, img AS LONG, w AS LONG, h AS LONG, frames AS LONG, speed AS SINGLE)
    DIM p AS LONG, i AS LONG, x AS LONG, y AS LONG, wide AS LONG, x1 AS LONG, y1 AS LONG, x2 AS LONG, y2 AS LONG, f AS LONG
    DIM sheet AS _MEM, m AS _MEM
    p = arcPicture&(name$)
    IF p = 0 THEN
        IF arcgPicN = arcgMaxPics THEN _FREEIMAGE img: EXIT SUB
        arcgPicN = arcgPicN + 1: p = arcgPicN
    ELSE
        _FREEIMAGE arcgpImg(p)
        IF arcgpFast(p) < -1 THEN _FREEIMAGE arcgpFast(p)
        i = 1
        DO WHILE i <= arcgTurnN
            IF arcgtPic(i) = p THEN
                _FREEIMAGE arcgtImg(i)
                arcgtImg(i) = arcgtImg(arcgTurnN): arcgtPic(i) = arcgtPic(arcgTurnN): arcgtFrame(i) = arcgtFrame(arcgTurnN)
                arcgtStep(i) = arcgtStep(arcgTurnN): arcgtUsed(i) = arcgtUsed(arcgTurnN)
                arcgTurnN = arcgTurnN - 1
            ELSE
                i = i + 1
            END IF
        LOOP
    END IF
    x1 = w: y1 = h: x2 = -1: y2 = -1
    ' the pixels in an array: POINT takes much longer
    wide = _WIDTH(img)
    REDIM dots(wide * h - 1) AS _UNSIGNED LONG
    sheet = _MEMIMAGE(img): m = _MEM(dots())
    _MEMCOPY sheet, sheet.OFFSET, wide * h * 4 TO m, m.OFFSET
    _MEMFREE sheet: _MEMFREE m
    FOR y = 0 TO h - 1
        FOR f = 0 TO frames - 1
            FOR x = 0 TO w - 1
                IF dots(y * wide + f * w + x) > &H3CFFFFFF~& THEN
                    IF x < x1 THEN x1 = x
                    IF x > x2 THEN x2 = x
                    IF y < y1 THEN y1 = y
                    y2 = y
                END IF
            NEXT
        NEXT
    NEXT
    IF x2 < 0 THEN x1 = 0: y1 = 0: x2 = w - 1: y2 = h - 1
    arcgpName(p) = name$: arcgpImg(p) = img: arcgpFast(p) = _COPYIMAGE(img, 33)
    arcgpW(p) = w: arcgpH(p) = h: arcgpFrames(p) = frames: arcgpRate(p) = speed
    arcgpX1(p) = x1: arcgpY1(p) = y1: arcgpX2(p) = x2 + 1: arcgpY2(p) = y2 + 1
END SUB

' Draws frame f of a picture with its top left corner at x, y of the window.
SUB arcPaint (p AS LONG, f AS LONG, x AS LONG, y AS LONG, w AS LONG, h AS LONG, flip AS LONG)
    DIM sx AS LONG
    IF x >= arcgW OR y >= arcgH OR x + w <= 0 OR y + h <= 0 OR w < 1 OR h < 1 THEN EXIT SUB
    sx = (f - 1) * arcgpW(p)
    IF flip THEN
        _PUTIMAGE (x + w - 1, y)-(x, y + h - 1), arcgpFast(p), , (sx, 0)-(sx + arcgpW(p) - 1, arcgpH(p) - 1)
    ELSE
        _PUTIMAGE (x, y)-(x + w - 1, y + h - 1), arcgpFast(p), , (sx, 0)-(sx + arcgpW(p) - 1, arcgpH(p) - 1)
    END IF
END SUB

' A frame turned by way 64ths of a circle. The last 400 are kept.
FUNCTION arcTurned& (p AS LONG, f AS LONG, way AS LONG)
    DIM i AS LONG, best AS LONG, d AS LONG, img AS LONG, x AS LONG, y AS LONG, was AS LONG, from AS LONG
    DIM ca AS SINGLE, sa AS SINGLE, mx AS SINGLE, my AS SINGLE, sx AS LONG, sy AS LONG, c AS _UNSIGNED LONG, slot AS LONG
    ' where it was the last time
    slot = (p * 64 + way + f * 1021) AND 4095
    i = arcgtAt(slot)
    IF i > 0 AND i <= arcgTurnN THEN
        IF arcgtPic(i) = p AND arcgtStep(i) = way AND arcgtFrame(i) = f THEN arcgtUsed(i) = arcgFrame: arcTurned& = i: EXIT FUNCTION
    END IF
    FOR i = 1 TO arcgTurnN
        IF arcgtPic(i) = p AND arcgtStep(i) = way AND arcgtFrame(i) = f THEN arcgtUsed(i) = arcgFrame: arcgtAt(slot) = i: arcTurned& = i: EXIT FUNCTION
    NEXT
    IF arcgTurnN < arcgMaxTurned THEN
        arcgTurnN = arcgTurnN + 1: best = arcgTurnN
    ELSE
        best = 1
        FOR i = 2 TO arcgTurnN
            IF arcgtUsed(i) < arcgtUsed(best) THEN best = i
        NEXT
        _FREEIMAGE arcgtImg(best)
    END IF
    d = INT(_HYPOT(arcgpW(p), arcgpH(p))) + 1
    IF (d AND 1) <> (arcgpW(p) AND 1) THEN d = d + 1
    img = _NEWIMAGE(d, d, 32)
    ca = COS(way * 6.2831853 / 64): sa = SIN(way * 6.2831853 / 64)
    was = _DEST: from = _SOURCE
    _DEST img: _SOURCE arcgpImg(p)
    FOR y = 0 TO d - 1
        my = y + .5 - d / 2
        FOR x = 0 TO d - 1
            mx = x + .5 - d / 2
            sx = INT(mx * ca + my * sa + arcgpW(p) / 2)
            sy = INT(my * ca - mx * sa + arcgpH(p) / 2)
            IF sx >= 0 AND sy >= 0 AND sx < arcgpW(p) AND sy < arcgpH(p) THEN
                c = POINT((f - 1) * arcgpW(p) + sx, sy)
                IF _ALPHA32(c) THEN PSET (x, y), c
            END IF
        NEXT
    NEXT
    _DEST was: _SOURCE from
    arcgtImg(best) = _COPYIMAGE(img, 33)
    _FREEIMAGE img
    arcgtPic(best) = p: arcgtFrame(best) = f: arcgtStep(best) = way: arcgtUsed(best) = arcgFrame: arcgtAt(slot) = best
    arcTurned& = best
END FUNCTION

'--- sprites and the map ---

' What runs for every sprite in every frame has only numbers in it, and gives its results
' in SHARED variables: the compiler makes machine code of such a SUB. A text in it, CLNG, or
' a variable of its own that it hands on to another SUB makes it ten times as slow. So the
' picture is looked up first, by arcLook; what is handed on is SHARED or STATIC.

' The box of a sprite in the world that touches things, in arcgX1 to arcgY2.
SUB arcBox (s AS Sprite)
    arcLook s
    arcBoxOf s
END SUB

' The same after arcLook.
SUB arcBoxOf (s AS Sprite)
    DIM p AS LONG, big AS SINGLE, a AS SINGLE, b AS SINGLE
    p = s.arcPic
    IF p > 0 THEN
        big = s.size
        IF big = 0 THEN big = 1
        a = (arcgpX1(p) - arcgpW(p) / 2#) * big: b = (arcgpX2(p) - arcgpW(p) / 2#) * big
        IF s.flip THEN arcgX1 = s.x - b: arcgX2 = s.x - a ELSE arcgX1 = s.x + a: arcgX2 = s.x + b
        arcgY1 = s.y + (arcgpY1(p) - arcgpH(p) / 2#) * big: arcgY2 = s.y + (arcgpY2(p) - arcgpH(p) / 2#) * big
    ELSE
        arcgX1 = s.x: arcgX2 = s.x: arcgY1 = s.y: arcgY2 = s.y
    END IF
    ' w and h are centred, with the foot where it was
    IF s.w > 0 THEN arcgX1 = s.x - s.w / 2: arcgX2 = s.x + s.w / 2
    IF s.h > 0 THEN arcgY1 = arcgY2 - s.h
END SUB

SUB arcBounce (s AS Sprite)
    s.x = s.x + s.vx: s.y = s.y + s.vy
    arcBoxOf s
    IF arcgX1 < 0 THEN s.vx = ABS(s.vx)
    IF arcgX2 > arcWorldW! THEN s.vx = -ABS(s.vx)
    IF arcgY1 < 0 THEN s.vy = ABS(s.vy)
    IF arcgY2 > arcWorldH! THEN s.vy = -ABS(s.vy)
    arcKeepIn s
END SUB

SUB arcKeepIn (s AS Sprite)
    arcBoxOf s
    IF arcgX2 > arcWorldW! THEN s.x = s.x - (arcgX2 - arcWorldW!): arcgX1 = arcgX1 - (arcgX2 - arcWorldW!)
    IF arcgX1 < 0 THEN s.x = s.x - arcgX1
    IF arcgY2 > arcWorldH! THEN s.y = s.y - (arcgY2 - arcWorldH!): arcgY1 = arcgY1 - (arcgY2 - arcWorldH!)
    IF arcgY1 < 0 THEN s.y = s.y - arcgY1
END SUB

' Whether two sprites in the game touch.
FUNCTION arcTouch% (s AS Sprite, other AS Sprite)
    DIM x1 AS SINGLE, y1 AS SINGLE, x2 AS SINGLE, y2 AS SINGLE
    STATIC one AS LONG, two AS LONG
    IF s.isRound <> 0 OR s.isTilted <> 0 OR other.isRound <> 0 OR other.isTilted <> 0 THEN
        one = 1: two = 2
        arcShape s, one: arcShape other, two
        arcTouch% = arcMeet%
        EXIT FUNCTION
    END IF
    arcBoxOf s
    x1 = arcgX1: y1 = arcgY1: x2 = arcgX2: y2 = arcgY2
    arcBoxOf other
    arcTouch% = (x1 < arcgX2 AND arcgX1 < x2 AND y1 < arcgY2 AND arcgY1 < y2)
END FUNCTION

' Room for the boxes of n sprites, of which none is known yet.
SUB arcRoomForBoxes (n AS LONG)
    IF n > UBOUND(arcgbCall) THEN REDIM arcgbCall(n) AS LONG, arcgbKind(n) AS LONG, arcgbX1(n) AS SINGLE, arcgbY1(n) AS SINGLE, arcgbX2(n) AS SINGLE, arcgbY2(n) AS SINGLE
    arcgBoxCall = arcgBoxCall + 1
END SUB

' Keeps the box of a sprite as number k: kind 1 a box, 2 a circle or a turned box.
SUB arcKeepBox (s AS Sprite, k AS LONG)
    arcBoxOf s
    arcgbX1(k) = arcgX1: arcgbY1(k) = arcgY1: arcgbX2(k) = arcgX2: arcgbY2(k) = arcgY2
    arcgbKind(k) = 1
    IF s.isRound <> 0 OR s.isTilted <> 0 THEN arcgbKind(k) = 2
END SUB

FUNCTION arcWorldW!
    IF arcgRows > 0 THEN arcWorldW! = arcgCols * arcgCell ELSE arcWorldW! = arcgW
END FUNCTION

FUNCTION arcWorldH!
    IF arcgRows > 0 THEN arcWorldH! = arcgRows * arcgCell ELSE arcWorldH! = arcgH
END FUNCTION

FUNCTION arcUpTo! (v AS SINGLE, most AS SINGLE)
    arcUpTo! = v
    IF v > most THEN arcUpTo! = most
    IF v < -most THEN arcUpTo! = -most
END FUNCTION

' The letters of the map as numbers, row after row: 256 where a row is shorter. MapPut
' keeps them right; after any other change of the map they are made again.
SUB arcMakeGround
    DIM r AS LONG, c AS LONG, at AS LONG, n AS LONG
    IF arcgRows * arcgCols > UBOUND(arcgGround) THEN REDIM arcgGround(arcgRows * arcgCols) AS INTEGER
    FOR r = 0 TO arcgRows - 1
        n = LEN(arcgMap(r))
        FOR c = 0 TO arcgCols - 1
            IF c < n THEN arcgGround(at + c) = ASC(arcgMap(r), c + 1) ELSE arcgGround(at + c) = 256
        NEXT
        at = at + arcgCols
    NEXT
    arcgGroundAge = arcgMapAge
END SUB

' The kind of a tile: 1 solid, 2 ledge. Beyond the sides of the map is solid.
FUNCTION arcKindAt& (c AS LONG, r AS LONG)
    IF c < 0 OR c >= arcgCols THEN arcKindAt& = 1: EXIT FUNCTION
    IF r < 0 OR r >= arcgRows THEN EXIT FUNCTION
    arcKindAt& = arcgTileKind(arcgGround(r * arcgCols + c))
END FUNCTION

' Makes a sprite and the map ready for arcSlide.
SUB arcReady (s AS Sprite)
    IF arcgRows = 0 OR arcgCell = 0 THEN EXIT SUB
    arcLook s
    IF arcgGroundAge <> arcgMapAge THEN arcMakeGround
END SUB

' Moves a sprite by dx, dy in front of the tiles.
SUB arcGo (s AS Sprite, dx AS SINGLE, dy AS SINGLE, ledges AS LONG)
    arcReady s
    arcSlide s, dx, dy, ledges
END SUB

' Move and Fall, after arcReady.
SUB arcMoveOn (s AS Sprite)
    STATIC ledges AS LONG
    ledges = -1
    arcSlide s, s.vx, s.vy, ledges
    IF s.hitWall THEN s.vx = 0
    IF s.hitTop <> 0 AND s.vy < 0 THEN s.vy = 0
    IF s.onGround <> 0 AND s.vy > 0 THEN s.vy = 0
END SUB

SUB arcFallOn (s AS Sprite, gravity AS SINGLE, bounce AS SINGLE, friction AS SINGLE)
    DIM part AS SINGLE
    STATIC ledges AS LONG
    ledges = -1
    s.vy = s.vy + gravity
    IF s.vy > 12 THEN s.vy = 12
    arcSlide s, s.vx, s.vy, ledges
    IF s.hitWall THEN s.vx = -s.vx * bounce
    IF s.hitTop <> 0 AND s.vy < 0 THEN s.vy = -s.vy * bounce
    IF s.onGround <> 0 THEN
        ' a bounce that is no more than the pull of a few frames is rest
        IF s.vy * bounce > gravity * 3 THEN s.vy = -s.vy * bounce ELSE s.vy = 0
        part = friction
        IF part < 0 THEN part = 0
        IF part > 1 THEN part = 1
        s.vx = s.vx * (1 - part)
        IF friction > 0 AND ABS(s.vx) < .02 THEN s.vx = 0
    END IF
END SUB

' The same after arcReady: first across and then down. Ledges
' and slopes are only for what falls: they are nothing to a sprite that is seen from above.
SUB arcSlide (s AS Sprite, dx AS SINGLE, dy AS SINGLE, ledges AS LONG)
    DIM n AS LONG, i AS LONG, r1 AS LONG, r2 AS LONG, k AS LONG, sx AS SINGLE, sy AS SINGLE, foot AS SINGLE, stopped AS LONG, cell AS DOUBLE
    STATIC c AS LONG, r AS LONG, c1 AS LONG, c2 AS LONG
    ' as DOUBLE, because a LONG divides much slower
    cell = arcgCell
    IF arcgSlopes <> 0 AND ledges <> 0 AND arcgRows > 0 AND arcgCell > 0 THEN arcSlideOver s, dx, dy: EXIT SUB
    s.hitWall = 0: s.hitTop = 0: s.onGround = 0
    IF arcgRows = 0 OR arcgCell = 0 THEN s.x = s.x + dx: s.y = s.y + dy: EXIT SUB
    ' a sprite that was mirrored since may have its box in a wall: it goes back out
    arcBoxOf s
    r1 = INT((arcgY1 + .01) / cell): r2 = INT((arcgY2 - .01) / cell)
    c1 = INT((arcgX1 + .01) / cell): c2 = INT((arcgX2 - .01) / cell)
    IF c2 > c1 THEN
        FOR r = r1 TO r2
            IF arcKindAt&(c2, r) = 1 AND arcKindAt&(c1, r) <> 1 THEN s.x = s.x - (arcgX2 - c2 * arcgCell): EXIT FOR
            IF arcKindAt&(c1, r) = 1 AND arcKindAt&(c2, r) <> 1 THEN s.x = s.x + ((c1 + 1) * arcgCell - arcgX1): EXIT FOR
        NEXT
    END IF
    n = INT(ABS(dx) / (cell / 2))
    IF INT(ABS(dy) / (cell / 2)) > n THEN n = INT(ABS(dy) / (cell / 2))
    n = n + 1
    sx = dx / CDBL(n): sy = dy / CDBL(n)
    FOR i = 1 TO n
        IF sx <> 0 THEN
            s.x = s.x + sx
            arcBoxOf s
            r1 = INT((arcgY1 + .01) / cell): r2 = INT((arcgY2 - .01) / cell)
            IF sx > 0 THEN c = INT((arcgX2 - .001) / cell) ELSE c = INT(arcgX1 / cell)
            FOR r = r1 TO r2
                IF arcKindAt&(c, r) = 1 THEN
                    IF sx > 0 THEN s.x = s.x - (arcgX2 - c * arcgCell): s.hitWall = 1 ELSE s.x = s.x + ((c + 1) * arcgCell - arcgX1): s.hitWall = -1
                    sx = 0
                    EXIT FOR
                END IF
            NEXT
        END IF
        IF sy <> 0 THEN
            arcBoxOf s
            foot = arcgY2
            s.y = s.y + sy: arcgY1 = arcgY1 + sy: arcgY2 = arcgY2 + sy
            c1 = INT((arcgX1 + .01) / cell): c2 = INT((arcgX2 - .01) / cell)
            IF sy > 0 THEN r = INT((arcgY2 - .001) / cell) ELSE r = INT(arcgY1 / cell)
            stopped = 0
            FOR c = c1 TO c2
                k = arcKindAt&(c, r)
                IF c >= 0 AND c < arcgCols THEN
                    IF k = 1 THEN stopped = -1
                    IF k = 2 AND ledges <> 0 AND sy > 0 AND foot <= r * arcgCell + .01 THEN stopped = -1
                END IF
            NEXT
            IF stopped THEN
                IF sy > 0 THEN s.y = s.y - (arcgY2 - r * arcgCell): s.onGround = -1 ELSE s.y = s.y + ((r + 1) * arcgCell - arcgY1): s.hitTop = -1
                sy = 0
            END IF
        END IF
    NEXT
END SUB

' Whether a sprite is on a tile with one of the letters, and which tile that is.
FUNCTION arcTileUnder% (s AS Sprite, letters AS STRING, r AS LONG, c AS LONG)
    DIM k AS LONG
    IF s.hidden <> 0 OR arcgRows = 0 THEN EXIT FUNCTION
    IF arcgGroundAge <> arcgMapAge THEN arcMakeGround
    arcBox s
    FOR r = INT(arcgY1 / arcgCell) TO INT((arcgY2 - .01) / arcgCell)
        IF r >= 0 AND r < arcgRows THEN
            FOR c = INT(arcgX1 / arcgCell) TO INT((arcgX2 - .01) / arcgCell)
                IF c >= 0 AND c < arcgCols THEN
                    k = arcgGround(r * arcgCols + c)
                    IF k < 256 THEN IF INSTR(letters, CHR$(k)) THEN arcTileUnder% = -1: EXIT FUNCTION
                END IF
            NEXT
        END IF
    NEXT
END FUNCTION

' Draws an array of sprites from the one whose foot is highest to the lowest.
SUB arcDrawByFoot (all() AS Sprite)
    DIM i AS LONG, j AS LONG, n AS LONG, k AS LONG, room AS LONG, f AS SINGLE, a AS LONG
    IF UBOUND(all) < LBOUND(all) THEN EXIT SUB
    REDIM at(1 TO UBOUND(all) - LBOUND(all) + 1) AS LONG, foot(1 TO UBOUND(all) - LBOUND(all) + 1) AS SINGLE
    FOR i = LBOUND(all) TO UBOUND(all)
        IF all(i).hidden = 0 THEN
            IF all(i).pic <> "" THEN
                IF all(i).arcPic > 0 THEN IF arcgpName(all(i).arcPic) <> all(i).pic THEN all(i).arcPic = 0
                IF all(i).arcPic = 0 THEN arcLook all(i)
                arcBoxOf all(i)
                n = n + 1: at(n) = i: foot(n) = arcgY2
            END IF
        END IF
    NEXT
    room = n \ 2
    DO WHILE room > 0
        FOR i = room + 1 TO n
            j = i: f = foot(i): a = at(i)
            DO WHILE j > room
                k = j - room
                IF foot(k) < f OR (foot(k) = f AND at(k) < a) THEN EXIT DO
                foot(j) = foot(k): at(j) = at(k)
                j = k
            LOOP
            foot(j) = f: at(j) = a
        NEXT
        room = room \ 2
    LOOP
    FOR i = 1 TO n: Sprite_Draw all(at(i)): NEXT
END SUB

' For every tile, the number of steps to the tile c, r; -1 without a way. Gives where
' they start in arcgWay. Tiles with a letter of avoid are walls too. The ways to the last
' 16 places are kept.
FUNCTION arcWayTo& (c AS LONG, r AS LONG, OPTIONAL avoid AS STRING = "")
    DIM i AS LONG, best AS LONG, n AS LONG, at AS LONG, head AS LONG, tail AS LONG, t AS LONG, d AS LONG, j AS LONG, tc AS LONG, shut(0 TO 256) AS LONG
    IF avoid <> "" THEN arcgAvoids = -1
    n = arcgRows * arcgCols
    IF n <> arcgWaySize THEN
        REDIM arcgWay(n) AS LONG, arcgQueue(n) AS LONG
        arcgWaySize = n
        FOR i = 1 TO 16: arcgWayAge(i) = -1: NEXT
    END IF
    best = 1
    FOR i = 1 TO 16
        IF arcgWayAge(i) = arcgMapAge AND arcgWayTo(i) = r * arcgCols + c AND arcgWayNot(i) = avoid THEN
            arcgWayUsed(i) = arcgFrame
            arcWayTo& = (i - 1) * n
            EXIT FUNCTION
        END IF
        IF arcgWayAge(i) <> arcgMapAge THEN arcgWayUsed(i) = -1 ' of a map that has changed
        IF arcgWayUsed(i) < arcgWayUsed(best) THEN best = i
    NEXT
    arcgWayAge(best) = arcgMapAge: arcgWayTo(best) = r * arcgCols + c: arcgWayNot(best) = avoid: arcgWayUsed(best) = arcgFrame
    at = (best - 1) * n
    IF UBOUND(arcgWay) < at + n THEN REDIM _PRESERVE arcgWay(at + n) AS LONG
    FOR i = at TO at + n - 1: arcgWay(i) = -1: NEXT
    ' what is no way: solid tiles and the letters of avoid
    IF arcgGroundAge <> arcgMapAge THEN arcMakeGround
    FOR i = 0 TO 255: shut(i) = (arcgTileKind(i) = 1): NEXT
    FOR i = 1 TO LEN(avoid): shut(ASC(avoid, i)) = -1: NEXT
    arcgQueue(0) = r * arcgCols + c: tail = 1
    arcgWay(at + arcgQueue(0)) = 0
    DO WHILE head < tail
        t = arcgQueue(head): head = head + 1
        d = arcgWay(at + t) + 1
        tc = t MOD arcgCols
        FOR i = 1 TO 4
            j = -1
            SELECT CASE i
                CASE 1: IF tc > 0 THEN j = t - 1
                CASE 2: IF tc < arcgCols - 1 THEN j = t + 1
                CASE 3: j = t - arcgCols
                CASE 4: j = t + arcgCols
            END SELECT
            IF j >= 0 AND j < n THEN
                IF arcgWay(at + j) < 0 THEN
                    IF shut(arcgGround(j)) = 0 THEN
                        arcgWay(at + j) = d
                        arcgQueue(tail) = j: tail = tail + 1
                    END IF
                END IF
            END IF
        NEXT
    LOOP
    arcWayTo& = at
END FUNCTION

'--- sounds ---

FUNCTION arcUnit! (v AS SINGLE)
    arcUnit! = v
    IF v < 0 THEN arcUnit! = 0
    IF v > 1 THEN arcUnit! = 1
END FUNCTION

' Sound files, opened at their first use and kept.
FUNCTION arcSoundOf& (file AS STRING)
    DIM i AS LONG
    FOR i = 1 TO arcgSoundN
        IF arcgSoundFile(i) = file THEN arcSoundOf& = arcgSoundAt(i): EXIT FUNCTION
    NEXT
    IF arcgSoundN = 64 THEN EXIT FUNCTION
    arcgSoundN = arcgSoundN + 1
    arcgSoundFile(arcgSoundN) = file
    IF _FILEEXISTS(file) THEN arcgSoundAt(arcgSoundN) = _SNDOPEN(file)
    arcSoundOf& = arcgSoundAt(arcgSoundN)
END FUNCTION

' A tone: wave 0 square, 1 noise, 2 sine; its pitch slides; it starts after a wait.
SUB arcVoice (wave AS LONG, from AS SINGLE, upTo AS SINGLE, loud AS SINGLE, seconds AS SINGLE, wait AS SINGLE)
    DIM i AS LONG, best AS LONG, rate AS LONG
    rate = _SNDRATE
    IF rate <= 0 THEN EXIT SUB
    best = 1
    FOR i = 1 TO arcgMaxVoices
        IF arcgvLeft(i) = 0 THEN best = i: EXIT FOR
        IF arcgvLeft(i) + arcgvWait(i) < arcgvLeft(best) + arcgvWait(best) THEN best = i
    NEXT
    arcgvWave(best) = wave: arcgvFrom(best) = from / rate: arcgvTo(best) = upTo / rate: arcgvLoud(best) = loud
    arcgvLong(best) = seconds * rate: arcgvLeft(best) = arcgvLong(best): arcgvWait(best) = wait * rate
    arcgvPhase(best) = 0: arcgvNoise(best) = 0: arcgvPan(best) = arcgPan
    arcgVoices = -1
END SUB

' Works out the tones sample by sample, a few frames ahead. Nothing is done while no
' tone sounds.
SUB arcFeedSound
    DIM n AS LONG, i AS LONG, v AS LONG, o AS SINGLE, part AS SINGLE, alive AS LONG, x AS SINGLE
    IF arcgVoices = 0 THEN EXIT SUB
    n = CLNG((.06 - _SNDRAWLEN) * _SNDRATE)
    IF n > 6000 THEN n = 6000
    FOR i = 1 TO n
        o = 0: alive = 0: arcgLeftOff = 0: arcgRightOff = 0
        FOR v = 1 TO arcgMaxVoices
            IF arcgvLeft(v) > 0 THEN
                alive = -1
                IF arcgvWait(v) > 0 THEN
                    arcgvWait(v) = arcgvWait(v) - 1
                ELSE
                    part = arcgvLeft(v) / arcgvLong(v)
                    arcgvPhase(v) = arcgvPhase(v) + arcgvTo(v) + (arcgvFrom(v) - arcgvTo(v)) * part
                    IF arcgvPhase(v) >= 1 THEN arcgvPhase(v) = arcgvPhase(v) - INT(arcgvPhase(v)): arcgvNoise(v) = RND * 2 - 1
                    SELECT CASE arcgvWave(v)
                        CASE 0: IF arcgvPhase(v) < .5 THEN x = arcgvLoud(v) * part ELSE x = -arcgvLoud(v) * part
                        CASE 1: x = arcgvNoise(v) * arcgvLoud(v) * part
                        CASE 2: x = SIN(arcgvPhase(v) * 6.2831853) * arcgvLoud(v) * part
                    END SELECT
                    o = o + x
                    IF arcgvPan(v) > 0 THEN arcgLeftOff = arcgLeftOff + x * arcgvPan(v) ELSE arcgRightOff = arcgRightOff - x * arcgvPan(v)
                    arcgvLeft(v) = arcgvLeft(v) - 1
                END IF
            END IF
        NEXT
        IF alive = 0 THEN arcgVoices = 0: EXIT FOR
        IF arcgPanned THEN
            _SNDRAW arcWithin!(o - arcgLeftOff, -1, 1), arcWithin!(o - arcgRightOff, -1, 1)
        ELSE
            IF o > 1 THEN o = 1
            IF o < -1 THEN o = -1
            _SNDRAW o
        END IF
    NEXT
END SUB

'--- songs ---

FUNCTION arcSongAt& (name$)
    DIM i AS LONG
    FOR i = 1 TO arcgSongN
        IF arcgnName(i) = name$ THEN arcSongAt& = i: EXIT FUNCTION
    NEXT
END FUNCTION

' Forgets the sound of a song that has changed.
SUB arcDropSong (song AS LONG)
    IF song = arcgSong THEN GameMusicOff
    IF arcgnSound(song) > 0 THEN _SNDCLOSE arcgnSound(song)
    arcgnSound(song) = 0
END SUB

' Reads what is at byte p of a line of notes and moves p behind it; 0 at the end.
' what is 0 a silence, 1 a note, 2 the note before goes on, 3 a bass drum, 4 a snare
' drum, 5 a hi-hat. key counts half tones, A4 is 69. octave is that of the note before.
FUNCTION arcNextNote% (s AS STRING, p AS LONG, octave AS LONG, what AS LONG, key AS LONG, steps AS SINGLE)
    DIM c AS LONG, v AS STRING
    DO WHILE arcIsGap%(s, p)
        p = p + 1
    LOOP
    IF p > LEN(s) THEN EXIT FUNCTION
    arcNextNote% = -1
    what = 0: steps = 1
    c = arcSmall&(s, p)
    p = p + 1
    SELECT CASE c
        CASE 97 TO 103 ' a to g
            what = 1
            key = INSTR("c d ef g a b", CHR$(c)) - 1
            IF arcSmall&(s, p) = 35 THEN key = key + 1: p = p + 1
            IF arcSmall&(s, p) = 98 THEN key = key - 1: p = p + 1
            c = arcSmall&(s, p) - 48
            IF c >= 0 AND c <= 9 THEN octave = c: p = p + 1
            IF octave > 8 THEN octave = 8
            key = key + 12 * (octave + 1)
        CASE 45: what = 2 ' -
        CASE 46 ' .
        CASE 107: what = 3 ' k
        CASE 115: what = 4 ' s
        CASE 104: what = 5 ' h
        CASE ELSE
            DO UNTIL p > LEN(s) OR arcIsGap%(s, p)
                p = p + 1
            LOOP
    END SELECT
    IF arcSmall&(s, p) <> 58 THEN EXIT FUNCTION ' :
    DO
        p = p + 1
        c = arcSmall&(s, p)
        ' a point belongs to the number only before a digit: C4:2. ends in a silence
        IF c = 46 THEN IF INSTR(v, ".") > 0 OR arcSmall&(s, p + 1) < 48 OR arcSmall&(s, p + 1) > 57 THEN EXIT DO
        IF c <> 46 AND (c < 48 OR c > 57) THEN EXIT DO
        IF LEN(v) < 9 THEN v = v + CHR$(c)
    LOOP
    IF VAL(v) > 0 THEN steps = VAL(v)
    IF steps < .125 THEN steps = .125
    IF steps > 64 THEN steps = 64
END FUNCTION

' The byte at p as a small letter; 0 behind the end.
FUNCTION arcSmall& (s AS STRING, p AS LONG)
    DIM c AS LONG
    IF p > LEN(s) THEN EXIT FUNCTION
    c = ASC(s, p)
    IF c >= 65 AND c <= 90 THEN c = c + 32
    arcSmall& = c
END FUNCTION

' Whether what is at p only parts the notes: spaces, | and commas.
FUNCTION arcIsGap% (s AS STRING, p AS LONG)
    DIM c AS LONG
    IF p > LEN(s) THEN EXIT FUNCTION
    c = ASC(s, p)
    arcIsGap% = (c <= 32 OR c = 124 OR c = 44)
END FUNCTION

' How long a line of notes is, in half beats.
FUNCTION arcTrackLong# (notes AS STRING)
    DIM p AS LONG, octave AS LONG, what AS LONG, key AS LONG, steps AS SINGLE, total AS DOUBLE
    p = 1
    DO WHILE arcNextNote%(notes, p, octave, what, key, steps)
        total = total + steps
    LOOP
    arcTrackLong# = total
END FUNCTION

' Works a song out in arcgMix, 44100 samples a second, and gives how many there are.
' Five minutes are the most.
FUNCTION arcMixSong& (song AS LONG, tempo AS SINGLE)
    DIM t AS LONG, p AS LONG, n AS LONG, octave AS LONG, what AS LONG, key AS LONG, steps AS SINGLE
    DIM total AS DOUBLE, at AS DOUBLE, half AS DOUBLE, now AS LONG, nowKey AS LONG, from AS LONG
    FOR t = 1 TO arcgTrackN
        IF arcgkSong(t) = song THEN
            at = arcTrackLong#(arcgkNotes(t))
            IF at > total THEN total = at
        END IF
    NEXT
    half = 44100# * 30 / tempo
    IF total * half > 13230000 THEN total = INT(13230000 / half)
    n = CLNG(total * half)
    arcMixSong& = n
    IF n = 0 THEN EXIT FUNCTION
    REDIM arcgMix(n) AS SINGLE
    FOR t = 1 TO arcgTrackN
        IF arcgkSong(t) = song THEN
            IF arcTrackLong#(arcgkNotes(t)) > 0 THEN
                p = 1: octave = 4: now = 0: from = 0: at = 0
                DO WHILE at < total
                    IF arcNextNote%(arcgkNotes(t), p, octave, what, key, steps) THEN
                        IF what <> 2 THEN
                            arcMixNote arcgkWave(t), now, nowKey, arcgkLoud(t), from, CLNG(at * half)
                            now = what: nowKey = key: from = CLNG(at * half)
                        END IF
                        at = at + steps
                    ELSE
                        p = 1: octave = 4
                    END IF
                LOOP
                arcMixNote arcgkWave(t), now, nowKey, arcgkLoud(t), from, n
            END IF
        END IF
    NEXT
END FUNCTION

' Adds a note or a drum to arcgMix, from one sample up to another.
SUB arcMixNote (wave AS STRING, what AS LONG, key AS LONG, loud AS SINGLE, from AS LONG, upTo AS LONG)
    DIM i AS LONG, n AS LONG, shape AS LONG, bits AS LONG
    DIM turn AS SINGLE, bend AS SINGLE, phase AS SINGLE, o AS SINGLE, v AS SINGLE, rest AS SINGLE, high AS SINGLE, fade AS SINGLE, hiss AS SINGLE
    n = upTo - from
    IF what = 0 OR n < 1 OR loud <= 0 THEN EXIT SUB
    bend = 1
    SELECT CASE what
        CASE 1
            turn = 440 * 2 ^ ((key - 69) / 12) / 44100
            rest = .5: fade = .9999 ' it starts strong and stays at half
            SELECT CASE wave
                CASE "pulse": shape = 4: v = .24
                CASE "triangle": shape = 3: v = .42
                CASE "sine": shape = 2: v = .42
                CASE "noise", "drums": shape = 1: v = .4: turn = turn * 8: rest = 0: fade = .9998
                CASE ELSE: v = .2 ' square
            END SELECT
        CASE 3: shape = 2: v = .8: turn = 160 / 44100: bend = .9997: fade = .9997
        CASE 4: shape = 1: v = .4: turn = 8000 / 44100: fade = .9996
        CASE 5: shape = 1: v = .2: turn = 1: fade = .9985
    END SELECT
    IF what > 1 AND n > 13230 THEN n = 13230 ' a drum has died away by then
    v = v * loud
    rest = rest * v: high = v - rest
    bits = 1: hiss = 1
    FOR i = 0 TO n - 1
        phase = phase + turn
        IF phase >= 1 THEN
            phase = phase - INT(phase)
            IF shape = 1 THEN
                bits = (bits \ 2) OR (((bits XOR (bits \ 2)) AND 1) * 16384)
                hiss = (bits AND 1) * 2 - 1
            END IF
        END IF
        SELECT CASE shape
            CASE 0: IF phase < .5 THEN o = 1 ELSE o = -1
            CASE 1: o = hiss
            CASE 2: o = SIN(phase * 6.2831853)
            CASE 3: o = 4 * ABS(phase - .5) - 1
            CASE 4: IF phase < .25 THEN o = 1.2 ELSE o = -.4
        END SELECT
        o = o * (rest + high)
        high = high * fade
        turn = turn * bend
        ' soft ends, so that nothing clicks
        IF i < 60 THEN o = o * i / 60
        IF n - i < 250 THEN o = o * (n - i) / 250
        arcgMix(from + i) = arcgMix(from + i) + o
    NEXT
END SUB

' A song as a sound of the system, by way of a WAV file that is there only while it is
' opened; -1 when it could not be.
FUNCTION arcSongSound& (song AS LONG, tempo AS SINGLE)
    DIM n AS LONG, i AS LONG, file AS STRING
    arcSongSound& = -1
    IF _SNDRATE <= 0 THEN EXIT FUNCTION
    n = arcMixSong&(song, tempo)
    IF n = 0 THEN EXIT FUNCTION
    file = arcTempFile$(".wav")
    ' a disk that cannot be written to only means no music
    IF arcMixToWav%(file, n) THEN
        i = _SNDOPEN(file)
        IF i > 0 THEN arcSongSound& = i
    END IF
    REDIM arcgMix(0) AS SINGLE
    IF _FILEEXISTS(file) THEN KILL file
END FUNCTION

' An empty file of a moment, with a name that no other program has, also one that asks at
' the same time.
FUNCTION arcTempFile$ (ending AS STRING)
    DIM i AS LONG, e AS LONG, f AS LONG, mine AS LONG, claim AS STRING, file AS STRING
    FOR i = 1 TO 1000
        claim = _DIR$("temp") + "arcadebox" + HEX$(CLNG(TIMER * 100)) + "-" + HEX$(i)
        file = claim + ending: mine = 0
        TRY
            MKDIR claim ' only one program can: another one gets an error here
            mine = -1
            IF _FILEEXISTS(file) THEN
                mine = 1
            ELSE
                f = FREEFILE
                OPEN file FOR OUTPUT AS #f: CLOSE #f
            END IF
            RMDIR claim
        CATCH e
            ' the name of another program, or a disk that cannot be written to
        END TRY
        IF mine = -1 THEN EXIT FOR
    NEXT
    arcTempFile$ = file
END FUNCTION

' A song worked out in arcgMix as a WAV file of 44100 samples a second, as loud as it
' can be without being cut. 0 when the file could not be written.
FUNCTION arcMixToWav% (file AS STRING, n AS LONG)
    DIM i AS LONG, f AS LONG, e AS LONG, b AS STRING, most AS SINGLE
    most = 1
    FOR i = 0 TO n - 1
        IF ABS(arcgMix(i)) > most THEN most = ABS(arcgMix(i))
    NEXT
    REDIM wav(1 TO n) AS INTEGER
    FOR i = 1 TO n
        wav(i) = arcgMix(i - 1) * 32767 / most
    NEXT
    b = arcWavHead$(n, 44100)
    f = FREEFILE
    TRY
        OPEN file FOR OUTPUT AS #f: CLOSE #f
        OPEN file FOR BINARY AS #f
        PUT #f, 1, b
        PUT #f, , wav()
        CLOSE #f
        arcMixToWav% = -1
    CATCH e
        ' a disk that cannot be written to
        CLOSE #f
    END TRY
END FUNCTION

' The 44 bytes before the samples of a WAV file: n samples of 16 bits, one channel.
FUNCTION arcWavHead$ (n AS LONG, rate AS LONG)
    arcWavHead$ = "RIFF" + MKL$(36 + 2 * n) + "WAVEfmt " + MKL$(16) + MKI$(1) + MKI$(1) + MKL$(rate) + MKL$(rate * 2) + MKI$(2) + MKI$(16) + "data" + MKL$(2 * n)
END FUNCTION

'--- the synthesizer ---

' The instrument of a name; with make = -1 one that is there without Instrument is
' made at its first use. 0 when there is none.
FUNCTION arcInstrumentAt& (name$, make AS LONG)
    DIM i AS LONG, s AS STRING, t AS STRING
    s = LCASE$(LTRIM$(RTRIM$(name$)))
    FOR i = 1 TO arcgInsN
        IF arcgeName(i) = s THEN arcInstrumentAt& = i: EXIT FUNCTION
    NEXT
    IF make = 0 THEN EXIT FUNCTION
    t = arcBuiltin$(s)
    IF t = "" THEN EXIT FUNCTION
    arcgInsN = arcgInsN + 1
    arcgeName(arcgInsN) = s: arcgeMine(arcgInsN) = 0
    arcSetInstrument arcgInsN, t
    arcInstrumentAt& = arcgInsN
END FUNCTION

' An instrument that the program made, which GameSound plays; 0 when there is none.
FUNCTION arcMadeAt& (name$)
    DIM i AS LONG
    i = arcInstrumentAt&(name$, 0)
    IF i THEN
        IF arcgeMine(i) THEN arcMadeAt& = i
    END IF
END FUNCTION

' The words of the instruments that are there without Instrument.
FUNCTION arcBuiltin$ (s AS STRING)
    SELECT CASE s
        CASE "square", "pulse", "triangle", "saw", "sine", "noise": arcBuiltin$ = s
        CASE "kick": arcBuiltin$ = "sine attack 0 decay .3 sustain 0 release 0 slide -60 note 50 volume .7 length .3"
        CASE "snare": arcBuiltin$ = "noise + triangle tune -24 mix .5 attack 0 decay .18 sustain 0 release 0 filter 7000 note 84 volume .45 length .2"
        CASE "hat": arcBuiltin$ = "noise attack 0 decay .05 sustain 0 release 0 note 120 volume .3 length .05"
    END SELECT
END FUNCTION

' Reads the words of an instrument (see Instrument).
SUB arcSetInstrument (i AS LONG, text AS STRING)
    DIM p AS LONG, q AS LONG, k AS LONG, w AS STRING
    arcgeAttack(i) = .005: arcgeDecay(i) = 0: arcgeSustain(i) = 1: arcgeRelease(i) = .05
    arcgeVibrato(i) = 0: arcgeVibSpeed(i) = 6: arcgeSlide(i) = 0: arcgeCurve(i) = 0
    arcgeArpN(i) = 0: arcgeArpSpeed(i) = 20: arcgeJump(i) = 0: arcgeJumpAt(i) = 0: arcgeRepeat(i) = 0
    arcgeSweep(i) = 0: arcgeFilter(i) = 0: arcgeLowest(i) = 0: arcgeVolume(i) = .5
    arcgeNote(i) = 69: arcgeLength(i) = .25
    p = 1
    DO
        w = LCASE$(arcTake$(text, p))
        IF w = "" THEN EXIT DO
        SELECT CASE w
            CASE "square", "pulse", "triangle", "saw", "sawtooth", "sine", "noise"
                IF k < 4 THEN
                    k = k + 1
                    SELECT CASE w
                        CASE "triangle": arcgeWave(i, k) = 1
                        CASE "saw", "sawtooth": arcgeWave(i, k) = 2
                        CASE "sine": arcgeWave(i, k) = 3
                        CASE "noise": arcgeWave(i, k) = 4
                        CASE ELSE: arcgeWave(i, k) = 0
                    END SELECT
                    arcgeDuty(i, k) = .5
                    IF w = "pulse" THEN arcgeDuty(i, k) = .25
                    arcgeTune(i, k) = 0: arcgeMix(i, k) = 1
                END IF
            CASE "duty": IF k THEN arcgeDuty(i, k) = arcWithin!(arcNumber!(text, p, .5), .01, .99)
            CASE "tune": IF k THEN arcgeTune(i, k) = arcWithin!(arcNumber!(text, p, 0), -96, 96)
            CASE "mix": IF k THEN arcgeMix(i, k) = arcWithin!(arcNumber!(text, p, 1), 0, 4)
            CASE "attack": arcgeAttack(i) = arcWithin!(arcNumber!(text, p, 0), 0, 60)
            CASE "decay": arcgeDecay(i) = arcWithin!(arcNumber!(text, p, 0), 0, 60)
            CASE "sustain": arcgeSustain(i) = arcWithin!(arcNumber!(text, p, 1), 0, 1)
            CASE "release": arcgeRelease(i) = arcWithin!(arcNumber!(text, p, 0), 0, 60)
            CASE "vibrato"
                arcgeVibrato(i) = arcWithin!(arcNumber!(text, p, 0), -48, 48)
                arcgeVibSpeed(i) = arcWithin!(arcNumber!(text, p, 6), 0, 100)
            CASE "slide": arcgeSlide(i) = arcWithin!(arcNumber!(text, p, 0), -1000, 1000)
            CASE "curve": arcgeCurve(i) = arcWithin!(arcNumber!(text, p, 0), -1000, 1000)
            CASE "arp"
                arcgeArpN(i) = 0
                DO WHILE arcgeArpN(i) < 8
                    q = p
                    w = arcTake$(text, q)
                    IF arcIsNumber%(w) = 0 THEN EXIT DO
                    p = q
                    arcgeArpN(i) = arcgeArpN(i) + 1
                    arcgeArp(i, arcgeArpN(i)) = arcWithin!(VAL(w), -48, 48)
                LOOP
            CASE "arpspeed": arcgeArpSpeed(i) = arcWithin!(arcNumber!(text, p, 20), .1, 1000)
            CASE "jump"
                arcgeJump(i) = arcWithin!(arcNumber!(text, p, 0), -48, 48)
                arcgeJumpAt(i) = arcWithin!(arcNumber!(text, p, 0), 0, 60)
            CASE "repeat": arcgeRepeat(i) = arcWithin!(arcNumber!(text, p, 0), 0, 60)
            CASE "sweep": arcgeSweep(i) = arcWithin!(arcNumber!(text, p, 0), -10, 10)
            CASE "filter": arcgeFilter(i) = arcWithin!(arcNumber!(text, p, 0), 0, 20000)
            CASE "lowest": arcgeLowest(i) = arcWithin!(arcNumber!(text, p, 0), 0, 20000)
            CASE "volume": arcgeVolume(i) = arcWithin!(arcNumber!(text, p, .5), 0, 1)
            CASE "note"
                q = p
                w = arcTake$(text, q)
                IF arcKeyOf!(w, -1) >= 0 THEN arcgeNote(i) = arcKeyOf!(w, -1): p = q
            CASE "length": arcgeLength(i) = arcWithin!(arcNumber!(text, p, .25), 0, 60)
        END SELECT
    LOOP
    IF k = 0 THEN k = 1: arcgeWave(i, 1) = 0: arcgeDuty(i, 1) = .5: arcgeTune(i, 1) = 0: arcgeMix(i, 1) = 1
    arcgeOscN(i) = k
END SUB

' The words of an instrument: all that is not as it is without them.
FUNCTION arcInstrumentWords$ (i AS LONG)
    DIM k AS LONG, s AS STRING
    FOR k = 1 TO arcgeOscN(i)
        IF k > 1 THEN s = s + " + "
        s = s + RTRIM$(MID$("square   triangle saw      sine     noise    ", arcgeWave(i, k) * 9 + 1, 9))
        IF arcgeWave(i, k) = 0 AND arcNum$(arcgeDuty(i, k)) <> ".5" THEN s = s + " duty " + arcNum$(arcgeDuty(i, k))
        IF arcgeTune(i, k) <> 0 THEN s = s + " tune " + arcNum$(arcgeTune(i, k))
        IF arcNum$(arcgeMix(i, k)) <> "1" THEN s = s + " mix " + arcNum$(arcgeMix(i, k))
    NEXT
    IF arcNum$(arcgeAttack(i)) <> ".005" THEN s = s + " attack " + arcNum$(arcgeAttack(i))
    IF arcgeDecay(i) <> 0 THEN s = s + " decay " + arcNum$(arcgeDecay(i))
    IF arcNum$(arcgeSustain(i)) <> "1" THEN s = s + " sustain " + arcNum$(arcgeSustain(i))
    IF arcNum$(arcgeRelease(i)) <> ".05" THEN s = s + " release " + arcNum$(arcgeRelease(i))
    IF arcgeVibrato(i) <> 0 THEN s = s + " vibrato " + arcNum$(arcgeVibrato(i)) + " " + arcNum$(arcgeVibSpeed(i))
    IF arcgeSlide(i) <> 0 THEN s = s + " slide " + arcNum$(arcgeSlide(i))
    IF arcgeCurve(i) <> 0 THEN s = s + " curve " + arcNum$(arcgeCurve(i))
    IF arcgeArpN(i) > 0 THEN
        s = s + " arp"
        FOR k = 1 TO arcgeArpN(i)
            s = s + " " + arcNum$(arcgeArp(i, k))
        NEXT
        IF arcNum$(arcgeArpSpeed(i)) <> "20" THEN s = s + " arpspeed " + arcNum$(arcgeArpSpeed(i))
    END IF
    IF arcgeJump(i) <> 0 THEN s = s + " jump " + arcNum$(arcgeJump(i)) + " " + arcNum$(arcgeJumpAt(i))
    IF arcgeRepeat(i) <> 0 THEN s = s + " repeat " + arcNum$(arcgeRepeat(i))
    IF arcgeSweep(i) <> 0 THEN s = s + " sweep " + arcNum$(arcgeSweep(i))
    IF arcgeFilter(i) <> 0 THEN s = s + " filter " + arcNum$(arcgeFilter(i))
    IF arcgeLowest(i) <> 0 THEN s = s + " lowest " + arcNum$(arcgeLowest(i))
    IF arcNum$(arcgeVolume(i)) <> ".5" THEN s = s + " volume " + arcNum$(arcgeVolume(i))
    IF arcgeNote(i) <> 69 THEN s = s + " note " + arcNum$(arcgeNote(i))
    IF arcNum$(arcgeLength(i)) <> ".25" THEN s = s + " length " + arcNum$(arcgeLength(i))
    arcInstrumentWords$ = s
END FUNCTION

' A number as words take it: at most three places after the point, ".25", "-3".
FUNCTION arcNum$ (x AS SINGLE)
    DIM v AS DOUBLE, s AS STRING, f AS STRING
    v = INT(ABS(x) * 1000 + .5)
    s = _TOSTR$(INT(v / 1000))
    f = RIGHT$("00" + _TOSTR$(v - INT(v / 1000) * 1000), 3)
    DO WHILE RIGHT$(f, 1) = "0"
        f = LEFT$(f, LEN(f) - 1)
    LOOP
    IF f <> "" THEN
        IF s = "0" THEN s = "." + f ELSE s = s + "." + f
    END IF
    IF x < 0 AND v > 0 THEN s = "-" + s
    arcNum$ = s
END FUNCTION

' A number from lowest to highest for SoundMake, the same ones again for the same
' seed (arcgSeed): seed = seed * 16807 MOD (2^31 - 1). Seed 0 gives the middle.
FUNCTION arcRandom! (lowest AS SINGLE, highest AS SINGLE)
    IF arcgSeed = 0 THEN arcRandom! = (lowest + highest) / 2: EXIT FUNCTION
    arcgSeed = arcgSeed * 16807# - 2147483647# * INT(arcgSeed * 16807# / 2147483647#)
    IF arcgSeed < 1 THEN arcgSeed = arcgSeed + 2147483647#
    IF arcgSeed >= 2147483647# THEN arcgSeed = arcgSeed - 2147483647#
    arcRandom! = lowest + (highest - lowest) * (arcgSeed / 2147483647#)
END FUNCTION

FUNCTION arcRoll$ (lowest AS SINGLE, highest AS SINGLE)
    arcRoll$ = arcNum$(arcRandom!(lowest, highest))
END FUNCTION

' One of n, from 1.
FUNCTION arcPick& (n AS LONG)
    DIM k AS LONG
    k = INT(arcRandom!(1, n + .999))
    IF k > n THEN k = n
    arcPick& = k
END FUNCTION

' The next word of s from byte p on, and p behind it; "" at the end.
FUNCTION arcTake$ (s AS STRING, p AS LONG)
    DIM q AS LONG
    DO WHILE p <= LEN(s)
        IF ASC(s, p) > 32 THEN EXIT DO
        p = p + 1
    LOOP
    q = p
    DO WHILE p <= LEN(s)
        IF ASC(s, p) <= 32 THEN EXIT DO
        p = p + 1
    LOOP
    arcTake$ = MID$(s, q, p - q)
END FUNCTION

' The next word as a number, which is then taken; otherwise when it is none.
FUNCTION arcNumber! (s AS STRING, p AS LONG, otherwise AS SINGLE)
    DIM q AS LONG, w AS STRING
    q = p
    w = arcTake$(s, q)
    arcNumber! = otherwise
    IF arcIsNumber%(w) THEN arcNumber! = VAL(w): p = q
END FUNCTION

' Whether a word is a number: digits, a point and a sign.
FUNCTION arcIsNumber% (w AS STRING)
    DIM i AS LONG, c AS LONG, digits AS LONG
    IF w = "" THEN EXIT FUNCTION
    FOR i = 1 TO LEN(w)
        c = ASC(w, i)
        IF c >= 48 AND c <= 57 THEN
            digits = -1
        ELSEIF c <> 46 AND c <> 45 AND c <> 43 THEN
            EXIT FUNCTION
        END IF
    NEXT
    arcIsNumber% = digits
END FUNCTION

FUNCTION arcWithin! (v AS SINGLE, lowest AS SINGLE, highest AS SINGLE)
    arcWithin! = v
    IF v < lowest THEN arcWithin! = lowest
    IF v > highest THEN arcWithin! = highest
END FUNCTION

' A text without the CHR$(13) of Windows line ends.
FUNCTION arcNoReturn$ (s AS STRING)
    DIM i AS LONG, t AS STRING
    t = s
    DO
        i = INSTR(t, CHR$(13))
        IF i = 0 THEN EXIT DO
        t = LEFT$(t, i - 1) + MID$(t, i + 1)
    LOOP
    arcNoReturn$ = t
END FUNCTION

' The half tones of a note: C4 F#3 Bb2, or with numbers = -1 also a number (69 is
' A4). -1 when it is not a note.
FUNCTION arcKeyOf! (note$, numbers AS LONG)
    DIM p AS LONG, octave AS LONG, what AS LONG, key AS LONG, steps AS SINGLE, s AS STRING
    arcKeyOf! = -1
    s = LTRIM$(RTRIM$(note$))
    IF numbers <> 0 AND arcIsNumber%(s) <> 0 THEN arcKeyOf! = arcWithin!(VAL(s), 0, 127): EXIT FUNCTION
    p = 1: octave = 4
    IF arcNextNote%(s, p, octave, what, key, steps) THEN
        IF what = 1 THEN arcKeyOf! = key
    END IF
END FUNCTION

' Player 1 is heard from its first sound on, through a stream of its own.
SUB arcLive
    IF arcgyRate(1) = 0 THEN
        arcgyRate(1) = _SNDRATE
        IF arcgyRate(1) > 0 THEN arcgPipe = _SNDOPENRAW
        IF arcgyRate(1) <= 0 THEN arcgyRate(1) = 44100
    END IF
    arcgSynthBusy = -1
END SUB

' Plays an instrument as a sound, on the voice that is free or has sounded longest.
SUB arcPlaySound (i AS LONG, loud AS SINGLE)
    DIM v AS LONG, best AS LONG
    arcLive
    best = 17
    FOR v = 17 TO 24
        IF arcgmOn(v) = 0 THEN best = v: EXIT FOR
        IF arcgmAge(v) > arcgmAge(best) THEN best = v
    NEXT
    arcStartVoice best, i, arcgeNote(i), loud, arcHeld&(i, arcgyRate(1)), arcgyRate(1)
    arcgmPan(best) = arcgPan
END SUB

' Ends all that a player plays at once.
SUB arcSilence (pl AS LONG)
    DIM v AS LONG
    FOR v = (pl - 1) * 24 + 1 TO pl * 24
        arcgmOn(v) = 0
    NEXT
    arcgyOn(pl) = 0
END SUB

' Starts a note on a voice: instrument i, key in half tones, loud from 0 to 1, held
' that many samples (-1 until it is let go), rate samples a second.
SUB arcStartVoice (v AS LONG, i AS LONG, key AS SINGLE, loud AS SINGLE, held AS LONG, rate AS SINGLE)
    DIM k AS LONG
    IF i < 1 OR rate <= 0 THEN EXIT SUB
    arcgmOn(v) = -1: arcgmIns(v) = i: arcgmKey(v) = key: arcgmVol(v) = loud
    arcgmAge(v) = 0: arcgmGate(v) = held: arcgmRel(v) = -1: arcgmLvl(v) = 0: arcgmRate(v) = rate
    arcgmBend(v) = 0: arcgmBendBy(v) = 0: arcgmGlide(v) = 0: arcgmGlideBy(v) = 0
    arcgmArpA(v) = 0: arcgmArpB(v) = 0: arcgmVib(v) = 0: arcgmLow(v) = 0: arcgmDuty(v) = 0
    arcgmLowK(v) = 0
    IF arcgeFilter(i) > 0 THEN arcgmLowK(v) = 1 - EXP(-6.2831853 * arcgeFilter(i) / rate)
    FOR k = 1 TO 4
        arcgmPhase(v, k) = 0: arcgmStep(v, k) = 0: arcgmBits(v, k) = 1 + 4099 * (k - 1): arcgmHiss(v, k) = 1
    NEXT
    IF v <= 24 THEN arcgSynthBusy = -1
END SUB

' How many samples an instrument is held when it plays as a sound: its length, and
' with sustain 0 at least until its decay has ended.
FUNCTION arcHeld& (i AS LONG, rate AS SINGLE)
    DIM t AS SINGLE
    t = arcgeLength(i)
    IF arcgeSustain(i) <= 0 AND arcgeAttack(i) + arcgeDecay(i) > t THEN t = arcgeAttack(i) + arcgeDecay(i)
    arcHeld& = CLNG(t * rate)
END FUNCTION

' Lets a note go: the release of its envelope begins.
SUB arcReleaseVoice (v AS LONG)
    IF arcgmOn(v) <> 0 AND arcgmRel(v) < 0 THEN arcgmRel(v) = arcgmAge(v): arcgmRelLvl(v) = arcgmLvl(v)
END SUB

' Adds n samples of a voice to arcgRun, from the sample at on. Its pitch is worked out
' every 32 samples.
SUB arcVoiceRun (v AS LONG, at AS LONG, n AS LONG, loud AS SINGLE, panned AS LONG)
    DIM j AS LONG, volume AS SINGLE, vol AS SINGLE, pan AS SINGLE, lowK AS SINGLE, i AS LONG, k AS LONG, t AS SINGLE, lvl AS SINGLE, o AS SINGLE, x AS SINGLE, ph AS SINGLE, d AS SINGLE, b AS LONG
    i = arcgmIns(v)
    volume = arcgeVolume(i): vol = arcgmVol(v): pan = arcgmPan(v): lowK = arcgmLowK(v)
    FOR j = at TO at + n - 1
        o = 0
        IF arcgmRel(v) < 0 AND arcgmGate(v) >= 0 AND arcgmAge(v) >= arcgmGate(v) THEN arcgmRel(v) = arcgmAge(v): arcgmRelLvl(v) = arcgmLvl(v)
        t = arcgmAge(v) / arcgmRate(v)
        IF arcgmRel(v) >= 0 THEN
            d = arcgeRelease(i) * arcgmRate(v)
            IF d < 1 THEN lvl = 0 ELSE lvl = arcgmRelLvl(v) * (1 - (arcgmAge(v) - arcgmRel(v)) / d)
            IF lvl <= 0 THEN arcgmOn(v) = 0: EXIT FOR
        ELSEIF t < arcgeAttack(i) THEN
            lvl = t / arcgeAttack(i)
        ELSEIF t < arcgeAttack(i) + arcgeDecay(i) THEN
            lvl = 1 - (1 - arcgeSustain(i)) * (t - arcgeAttack(i)) / arcgeDecay(i)
        ELSE
            lvl = arcgeSustain(i)
            IF lvl <= 0 THEN arcgmOn(v) = 0: EXIT FOR
        END IF
        arcgmLvl(v) = lvl
        IF (arcgmAge(v) AND 31) = 0 THEN
            arcPitch v
            IF arcgmOn(v) = 0 THEN EXIT FOR
        END IF
        FOR k = 1 TO arcgeOscN(i)
            ph = arcgmPhase(v, k) + arcgmStep(v, k)
            IF ph >= 1 THEN
                ph = ph - INT(ph)
                IF arcgeWave(i, k) = 4 THEN
                    b = arcgmBits(v, k)
                    b = (b \ 2) OR (((b XOR (b \ 2)) AND 1) * 16384)
                    arcgmBits(v, k) = b
                    arcgmHiss(v, k) = (b AND 1) * 2 - 1
                END IF
            END IF
            arcgmPhase(v, k) = ph
            SELECT CASE arcgeWave(i, k)
                CASE 0
                    d = arcgeDuty(i, k) + arcgmDuty(v)
                    IF d < .01 THEN d = .01
                    IF d > .99 THEN d = .99
                    IF ph < d THEN x = 1 ELSE x = -1
                CASE 1: IF ph < .5 THEN x = 1 - ABS(4 * ph - 1) ELSE x = ABS(4 * ph - 3) - 1
                CASE 2: IF ph < .5 THEN x = 2 * ph ELSE x = 2 * ph - 2
                CASE 3: x = SIN(6.2831853 * ph)
                CASE ELSE: x = arcgmHiss(v, k)
            END SELECT
            o = o + x * arcgeMix(i, k)
        NEXT
        IF lowK > 0 THEN arcgmLow(v) = arcgmLow(v) + lowK * (o - arcgmLow(v)): o = arcgmLow(v)
        arcgmAge(v) = arcgmAge(v) + 1
        x = o * lvl * volume * vol
        arcgRun(j) = arcgRun(j) + x * loud
        IF panned THEN IF pan > 0 THEN arcgRunLeft(j) = arcgRunLeft(j) + x * pan ELSE arcgRunRight(j) = arcgRunRight(j) - x * pan
    NEXT
    IF arcgmOn(v) = 0 AND j > arcgRunEnd THEN arcgRunEnd = j
END SUB

' The pitch of a voice now: its note, what moves it, and the steps of its oscillators.
SUB arcPitch (v AS LONG)
    DIM i AS LONG, k AS LONG, t AS SINGLE, tr AS SINGLE, p AS SINGLE, f AS SINGLE, s AS SINGLE
    i = arcgmIns(v)
    t = arcgmAge(v) / arcgmRate(v)
    ' the slides of a tune
    arcgmBend(v) = arcgmBend(v) + arcgmBendBy(v) * 32
    IF arcgmGlideBy(v) > 0 THEN
        IF arcgmBend(v) < arcgmGlide(v) THEN
            arcgmBend(v) = arcgmBend(v) + arcgmGlideBy(v) * 32
            IF arcgmBend(v) > arcgmGlide(v) THEN arcgmBend(v) = arcgmGlide(v)
        ELSE
            arcgmBend(v) = arcgmBend(v) - arcgmGlideBy(v) * 32
            IF arcgmBend(v) < arcgmGlide(v) THEN arcgmBend(v) = arcgmGlide(v)
        END IF
    END IF
    tr = t
    IF arcgeRepeat(i) > 0 THEN tr = t - arcgeRepeat(i) * INT(t / arcgeRepeat(i))
    p = arcgmKey(v) + arcgmBend(v) + arcgeSlide(i) * tr + arcgeCurve(i) * tr * tr / 2
    IF arcgeJump(i) <> 0 AND tr >= arcgeJumpAt(i) THEN p = p + arcgeJump(i)
    IF arcgeArpN(i) > 0 THEN p = p + arcgeArp(i, INT(tr * arcgeArpSpeed(i)) MOD arcgeArpN(i) + 1)
    IF arcgeVibrato(i) <> 0 THEN p = p + arcgeVibrato(i) * SIN(6.2831853 * arcgeVibSpeed(i) * t)
    ' the arpeggio of a tune, 60 steps a second, and its vibrato, 6 times a second
    k = INT(t * 60) MOD 3
    IF k = 1 THEN p = p + arcgmArpA(v)
    IF k = 2 THEN p = p + arcgmArpB(v)
    IF arcgmVib(v) <> 0 THEN p = p + arcgmVib(v) * SIN(37.699112 * t)
    f = 440 * 2 ^ ((p - 69) / 12)
    IF arcgeLowest(i) > 0 AND f < arcgeLowest(i) THEN arcgmOn(v) = 0: EXIT SUB
    arcgmDuty(v) = arcgeSweep(i) * t
    FOR k = 1 TO arcgeOscN(i)
        s = f / arcgmRate(v)
        IF arcgeTune(i, k) <> 0 THEN s = s * 2 ^ (arcgeTune(i, k) / 12)
        IF arcgeWave(i, k) = 4 THEN
            s = s * 16 ' noise changes 16 times in a wave
            IF s > 1 THEN s = 1
        ELSEIF s > .45 THEN
            s = .45
        END IF
        arcgmStep(v, k) = s
    NEXT
END SUB

' Works out the next n samples of a player in arcgRun, 8192 at most: its tune goes on, and
' its voices sound together. Each voice does all samples up to the next row of the tune at
' once, which is much faster than one sample of every voice after the other.
SUB arcMixRun (pl AS LONG, n AS LONG)
    DIM v AS LONG, first AS LONG, i AS LONG, tune AS LONG
    STATIC at AS LONG, m AS LONG, loud AS SINGLE, panned AS LONG
    first = (pl - 1) * 24
    FOR i = 0 TO n - 1: arcgRun(i) = 0: arcgRunLeft(i) = 0: arcgRunRight(i) = 0: NEXT
    arcgRunEnd = 0
    at = 0
    DO WHILE at < n
        m = n - at
        IF arcgyOn(pl) <> 0 AND arcgyPaused(pl) = 0 THEN
            DO WHILE arcgyLeft(pl) <= 0 AND arcgyOn(pl) <> 0
                arcTuneRow pl
            LOOP
            IF arcgyOn(pl) = 0 THEN arcgRunEnd = at
            IF arcgyLeft(pl) > 0 AND arcgyLeft(pl) < m THEN m = -INT(-arcgyLeft(pl))
            arcgyLeft(pl) = arcgyLeft(pl) - m
        END IF
        FOR v = first + 1 TO first + 24
            tune = (v > first + 8 AND v <= first + 16)
            ' the voices of the tune are held while it pauses
            IF arcgmOn(v) <> 0 AND (tune = 0 OR arcgyPaused(pl) = 0) THEN
                loud = 1
                IF tune THEN loud = arcgyLoud(pl)
                panned = (arcgPanned <> 0 AND v > 16 AND v <= 24)
                arcVoiceRun v, at, m, loud, panned
            END IF
        NEXT
        at = at + m
    LOOP
END SUB

' The next sample of a player alone; the tests follow a tune with it.
FUNCTION arcMixOne! (pl AS LONG)
    arcMixRun pl, 1
    arcMixOne! = arcgRun(0)
END FUNCTION

' Works out what player 1 plays, sample by sample, a few frames ahead. Without a
' sound device the tune still goes on, a frame at a time.
SUB arcFeedSynth
    DIM n AS LONG, i AS LONG, v AS LONG, o AS SINGLE
    IF arcgSynthBusy = 0 THEN EXIT SUB
    IF arcgPipe > 0 THEN n = CLNG((.07 - _SNDRAWLEN(arcgPipe)) * arcgyRate(1)) ELSE n = CLNG(arcgyRate(1) / 60)
    IF n > 8000 THEN n = 8000
    IF n < 1 THEN EXIT SUB
    arcMixRun 1, n
    FOR i = 0 TO n - 1
        o = arcgRun(i) * arcgVolume
        IF o > 1 THEN o = 1
        IF o < -1 THEN o = -1
        IF arcgPipe > 0 THEN
            IF arcgPanned THEN _SNDRAW arcWithin!(o - arcgRunLeft(i) * arcgVolume, -1, 1), arcWithin!(o - arcgRunRight(i) * arcgVolume, -1, 1), arcgPipe ELSE _SNDRAW o, o, arcgPipe
        END IF
    NEXT
    IF arcgyOn(1) = 0 THEN
        arcgSynthBusy = 0
        FOR v = 1 TO 24
            IF arcgmOn(v) THEN arcgSynthBusy = -1: EXIT FOR
        NEXT
    END IF
END SUB

' Writes what player 2 plays to a WAV file until it has ended: with tune = -1 also
' until its tune has ended. Ten minutes are the most.
SUB arcRender (file AS STRING, tune AS LONG)
    DIM f AS LONG, e AS LONG, n AS LONG, k AS LONG, v AS LONG, i AS LONG, alive AS LONG, o AS SINGLE, b AS STRING
    REDIM chunk(1 TO 4096) AS INTEGER
    f = FREEFILE
    TRY
        OPEN file FOR OUTPUT AS #f: CLOSE #f
        OPEN file FOR BINARY AS #f
        b = arcWavHead$(0, 44100)
        PUT #f, 1, b
        DO
            alive = (tune <> 0 AND arcgyOn(2) <> 0)
            IF alive = 0 THEN
                FOR v = 25 TO 48
                    IF arcgmOn(v) THEN alive = -1: EXIT FOR
                NEXT
            END IF
            IF alive = 0 OR n >= 26460000 THEN EXIT DO
            k = 4096
            IF 26460000 - n < k THEN k = 26460000 - n
            arcMixRun 2, k
            ' the sample in which the last voice ends is not one of them
            alive = arcgyOn(2)
            FOR v = 25 TO 48
                IF arcgmOn(v) THEN alive = -1: EXIT FOR
            NEXT
            IF alive = 0 THEN k = arcgRunEnd
            FOR i = 0 TO k - 1
                o = arcgRun(i)
                IF o > 1 THEN o = 1
                IF o < -1 THEN o = -1
                chunk(i + 1) = INT(o * 32767 + .5)
            NEXT
            n = n + k
            IF k < 4096 THEN EXIT DO
            PUT #f, , chunk()
        LOOP
        IF k > 0 AND k < 4096 THEN
            REDIM rest(1 TO k) AS INTEGER
            FOR i = 1 TO k: rest(i) = chunk(i): NEXT
            PUT #f, , rest()
        END IF
        b = arcWavHead$(n, 44100)
        PUT #f, 1, b
        CLOSE #f
    CATCH e
        ' a disk that cannot be written to
        CLOSE #f
    END TRY
    arcSilence 2
END SUB

'--- tunes ---

FUNCTION arcTuneAt& (tune$, make AS LONG)
    DIM u AS LONG
    FOR u = 1 TO arcgTuneN
        IF arcguName(u) = tune$ THEN
            IF make THEN arcguCleared(u) = 0
            arcTuneAt& = u
            EXIT FUNCTION
        END IF
    NEXT
    IF make = 0 THEN EXIT FUNCTION
    FOR u = 1 TO arcgTuneN ' the place of a tune that was cleared
        IF arcguCleared(u) THEN EXIT FOR
    NEXT
    IF u > 16 THEN EXIT FUNCTION
    IF u > arcgTuneN THEN arcgTuneN = u
    arcguName(u) = tune$: arcguCleared(u) = 0: arcguTempo(u) = 120: arcguSpeed(u) = 4
    arcguOrder(u) = "": arcguLoop(u) = 1: arcguChans(u) = 0
    arcTuneAt& = u
END FUNCTION

' A pattern of a tune by its number; with make = -1 it is made. 0 when there is none.
FUNCTION arcPatternAt& (u AS LONG, pattern AS LONG, make AS LONG)
    DIM q AS LONG
    FOR q = 1 TO arcgPatN
        IF arcgqTune(q) = u AND arcgqNum(q) = pattern THEN arcPatternAt& = q: EXIT FUNCTION
    NEXT
    IF make = 0 OR arcgPatN = 256 OR pattern < 1 OR pattern > 32767 THEN EXIT FUNCTION
    arcgPatN = arcgPatN + 1: q = arcgPatN
    arcgqTune(q) = u: arcgqNum(q) = pattern: arcgqRows(q) = 0: arcgqCells(q) = ""
    arcPatternAt& = q
END FUNCTION

' The order of a tune as INTEGERs (MKI$): the one of TuneOrder, or else its patterns
' in the order they were made.
FUNCTION arcOrderOf$ (u AS LONG)
    DIM q AS LONG, s AS STRING
    IF arcguOrder(u) <> "" THEN arcOrderOf$ = arcguOrder(u): EXIT FUNCTION
    FOR q = 1 TO arcgPatN
        IF arcgqTune(q) = u THEN s = s + MKI$(arcgqNum(q))
    NEXT
    arcOrderOf$ = s
END FUNCTION

' A channel of a row: note (0 nothing, -1 off, -3 to -5 kick, snare, hat), instrument
' (0 none), volume (-1 none), effect (a letter's code, 0 none) and its number.
FUNCTION arcCell$ (note AS LONG, ins AS LONG, vol AS LONG, fx AS LONG, arg AS SINGLE)
    arcCell$ = MKI$(note) + MKI$(ins) + MKI$(vol) + MKI$(fx) + MKS$(arg)
END FUNCTION

' Reads a row of TunePattern and adds it to pattern q of tune u.
SUB arcAddRow (u AS LONG, q AS LONG, row AS STRING)
    DIM cells AS STRING, part AS STRING, w AS STRING, ch AS LONG, p AS LONG, c AS LONG, k AS LONG, j AS LONG
    DIM note AS LONG, ins AS LONG, vol AS LONG, fx AS LONG, arg AS SINGLE, octave AS LONG, what AS LONG, key AS LONG, steps AS SINGLE
    IF arcgqRows(q) >= 20000 THEN EXIT SUB
    p = 1
    DO
        c = INSTR(p, row, "|")
        IF c = 0 THEN c = LEN(row) + 1
        part = MID$(row, p, c - p)
        p = c + 1
        ch = ch + 1
        IF ch <= 8 THEN
            note = 0: ins = 0: vol = -1: fx = 0: arg = 0
            k = 1
            w = arcTake$(part, k)
            IF arcIsNumber%(w) THEN k = 1: w = "" ' no note, only a volume
            IF w <> "" AND w <> "-" THEN
                j = 1: octave = 4
                IF arcNextNote%(w, j, octave, what, key, steps) THEN
                    SELECT CASE what
                        CASE 0: note = -1
                        CASE 1: note = key
                        CASE 3 TO 5: note = -what
                    END SELECT
                END IF
            END IF
            DO
                w = arcTake$(part, k)
                IF w = "" THEN EXIT DO
                IF w = "." OR w = "-" THEN
                    ' nothing in this column
                ELSEIF arcIsNumber%(w) THEN
                    vol = arcWithin!(VAL(w), 0, 100)
                ELSEIF INSTR("audgvtsj", LCASE$(LEFT$(w, 1))) > 0 AND arcIsNumber%(MID$(w, 2)) <> 0 THEN
                    fx = ASC(LCASE$(w)): arg = VAL(MID$(w, 2))
                ELSE
                    ins = arcInstrumentAt&(w, -1)
                    IF ins = 0 THEN arcWarn "instrument", w
                END IF
            LOOP
            cells = cells + arcCell$(note, ins, vol, fx, arg)
        END IF
    LOOP WHILE c <= LEN(row)
    IF ch > 8 THEN ch = 8
    IF ch > arcguChans(u) THEN arcguChans(u) = ch
    FOR k = ch + 1 TO 8
        cells = cells + arcCell$(0, 0, -1, 0, 0)
    NEXT
    arcgqCells(q) = arcgqCells(q) + cells
    arcgqRows(q) = arcgqRows(q) + 1
END SUB

' A player starts a tune from its beginning.
SUB arcTuneStart (pl AS LONG, u AS LONG, again AS LONG)
    DIM v AS LONG, ch AS LONG
    FOR v = (pl - 1) * 24 + 9 TO (pl - 1) * 24 + 16
        arcgmOn(v) = 0
    NEXT
    arcgyTune(pl) = u: arcgyOn(pl) = -1: arcgyPaused(pl) = 0: arcgyAgain(pl) = again: arcgyDone(pl) = 0
    arcgyPos(pl) = 1: arcgyRow(pl) = 0: arcgyLeft(pl) = 0
    arcgyTempo(pl) = arcguTempo(u): arcgySpeed(pl) = arcguSpeed(u)
    FOR ch = 1 TO 8
        arcgyIns(pl, ch) = 0: arcgyVol(pl, ch) = 1
    NEXT
    IF arcOrderOf$(u) = "" THEN arcgyOn(pl) = 0
END SUB

' The tune of a player has ended: its notes die away.
SUB arcTuneEnd (pl AS LONG)
    DIM v AS LONG
    arcgyOn(pl) = 0
    FOR v = (pl - 1) * 24 + 9 TO (pl - 1) * 24 + 16
        arcReleaseVoice v
    NEXT
END SUB

' Plays the next row of the tune of a player, and finds the one after it.
SUB arcTuneRow (pl AS LONG)
    DIM u AS LONG, q AS LONG, ch AS LONG, at AS LONG, v AS LONG, rows AS LONG, jumpTo AS LONG, order AS STRING, cells AS STRING
    DIM note AS LONG, ins AS LONG, vol AS LONG, fx AS LONG, arg AS SINGLE, beat AS SINGLE, rate AS SINGLE
    u = arcgyTune(pl): rate = arcgyRate(pl)
    order = arcOrderOf$(u)
    IF arcgyPos(pl) < 1 OR order = "" THEN arcTuneEnd pl: EXIT SUB
    IF arcgyPos(pl) > LEN(order) \ 2 THEN arcgyPos(pl) = 1: arcgyRow(pl) = 0 ' the order is shorter now
    q = arcPatternAt&(u, CVI(MID$(order, arcgyPos(pl) * 2 - 1, 2)), 0)
    rows = 1
    IF q THEN
        IF arcgqRows(q) > 0 THEN rows = arcgqRows(q)
    END IF
    beat = rate * 60 / arcgyTempo(pl)
    ' the row alone: every MID$ of a long pattern would take the time of all of it
    IF q THEN cells = MID$(arcgqCells(q), arcgyRow(pl) * 96 + 1, 96)
    FOR ch = 1 TO 8
        v = (pl - 1) * 24 + 8 + ch
        arcgmBendBy(v) = 0: arcgmGlideBy(v) = 0: arcgmArpA(v) = 0: arcgmArpB(v) = 0: arcgmVib(v) = 0
        note = 0: ins = 0: vol = -1: fx = 0: arg = 0
        IF q THEN
            IF arcgyRow(pl) < arcgqRows(q) THEN
                at = (ch - 1) * 12 + 1
                note = CVI(MID$(cells, at, 2)): ins = CVI(MID$(cells, at + 2, 2))
                vol = CVI(MID$(cells, at + 4, 2)): fx = CVI(MID$(cells, at + 6, 2))
                arg = CVS(MID$(cells, at + 8, 4))
            END IF
        END IF
        IF vol >= 0 THEN arcgyVol(pl, ch) = vol / 100: arcgmVol(v) = vol / 100
        SELECT CASE fx
            CASE 116: arcgyTempo(pl) = arcWithin!(arg, 20, 999): beat = rate * 60 / arcgyTempo(pl) ' t
            CASE 115: arcgySpeed(pl) = arcWithin!(arg, .25, 64) ' s
            CASE 106: IF arg >= 1 THEN jumpTo = arg ' j
        END SELECT
        IF note > 0 THEN
            IF ins > 0 THEN arcgyIns(pl, ch) = ins
            IF fx = 103 AND arcgmOn(v) <> 0 AND arcgmRel(v) < 0 THEN
                ' g: the note that sounds glides to this one
                arcgmGlide(v) = note - arcgmKey(v)
                arcgmGlideBy(v) = ABS(arg) / beat
            ELSE
                ins = arcgyIns(pl, ch)
                IF ins = 0 THEN ins = arcInstrumentAt&("square", -1): arcgyIns(pl, ch) = ins
                arcStartVoice v, ins, note, arcgyVol(pl, ch), -1, rate
            END IF
        ELSEIF note = -1 THEN
            arcReleaseVoice v
        ELSEIF note < -1 THEN
            ' a drum, unless the row names another instrument for it
            IF ins = 0 THEN ins = arcInstrumentAt&(RTRIM$(MID$("kick snarehat  ", (-note - 3) * 5 + 1, 5)), -1)
            arcStartVoice v, ins, arcgeNote(ins), arcgyVol(pl, ch), arcHeld&(ins, rate), rate
        ELSEIF ins > 0 THEN
            arcgyIns(pl, ch) = ins
        END IF
        SELECT CASE fx
            CASE 97: arcgmArpA(v) = INT(arg / 10): arcgmArpB(v) = arg - 10 * INT(arg / 10) ' a
            CASE 117: arcgmBendBy(v) = arg / beat ' u
            CASE 100: arcgmBendBy(v) = -arg / beat ' d
            CASE 118: arcgmVib(v) = arg / 10 ' v
        END SELECT
    NEXT
    arcgyLeft(pl) = arcgyLeft(pl) + rate * 60 / (arcgyTempo(pl) * arcgySpeed(pl))
    arcgyRow(pl) = arcgyRow(pl) + 1
    IF jumpTo > 0 OR arcgyRow(pl) >= rows THEN
        arcgyRow(pl) = 0
        IF jumpTo > 0 THEN
            IF jumpTo <= arcgyPos(pl) THEN arcgyDone(pl) = -1 ' back: a loop
            arcgyPos(pl) = jumpTo
        ELSE
            arcgyPos(pl) = arcgyPos(pl) + 1
        END IF
        IF arcgyPos(pl) > LEN(order) \ 2 THEN arcgyDone(pl) = -1: arcgyPos(pl) = arcguLoop(u)
        ' a tune that plays once ends with the row that would loop
        IF arcgyDone(pl) <> 0 AND arcgyAgain(pl) = 0 THEN arcgyPos(pl) = 0
    END IF
END SUB

' Writes a tune in MML (see TuneMML) as pattern 1 of tune u. Lengths are counted in
' 192ths of a whole note; a row is the largest length that all of them are made of.
SUB arcMML (u AS LONG, mml$)
    DIM part AS STRING, p AS LONG, c AS LONG, i AS LONG, k AS LONG, n AS LONG, ch AS LONG, g AS LONG, a AS LONG, b AS LONG
    DIM octave AS LONG, deflen AS LONG, tick AS LONG, key AS LONG, d AS LONG, vol AS LONG, ins AS LONG
    DIM tie AS LONG, last AS LONG, sounding AS LONG, ends AS LONG, rows AS LONG, q AS LONG, r AS LONG, at AS LONG, first AS LONG, turns AS LONG
    DIM cells AS STRING, empty AS STRING
    REDIM eTick(1 TO 20000) AS LONG, eCh(1 TO 20000) AS LONG, eNote(1 TO 20000) AS LONG, eIns(1 TO 20000) AS LONG
    REDIM eVol(1 TO 20000) AS LONG, eFx(1 TO 20000) AS LONG, eArg(1 TO 20000) AS SINGLE
    p = 1
    DO
        c = INSTR(p, mml$, ",")
        IF c = 0 THEN c = LEN(mml$) + 1
        part = LCASE$(MID$(mml$, p, c - p))
        p = c + 1
        IF ch = 8 THEN EXIT DO
        ch = ch + 1
        octave = 4: deflen = 48: tick = 0: vol = 100: ins = 0: tie = 0: last = -1: sounding = 0: first = 0
        i = 1
        DO WHILE i <= LEN(part)
            k = ASC(part, i)
            i = i + 1
            SELECT CASE k
                CASE 97 TO 103 ' a to g
                    key = 12 * (octave + 1) + INSTR("c d ef g a b", CHR$(k)) - 1
                    DO WHILE i <= LEN(part)
                        a = ASC(part, i)
                        IF a = 43 OR a = 35 THEN
                            key = key + 1
                        ELSEIF a = 45 THEN
                            key = key - 1
                        ELSE
                            EXIT DO
                        END IF
                        i = i + 1
                    LOOP
                    d = arcMMLLength&(part, i, deflen)
                    IF tie = 0 OR key <> last OR sounding = 0 THEN
                        IF n < 20000 THEN n = n + 1: eTick(n) = tick: eCh(n) = ch: eNote(n) = key: eIns(n) = ins: eVol(n) = vol: eFx(n) = 0: eArg(n) = 0
                        IF first = 0 THEN first = n
                    END IF
                    tie = 0: last = key: sounding = -1
                    tick = tick + d
                CASE 114, 112 ' r p
                    d = arcMMLLength&(part, i, deflen)
                    IF sounding THEN
                        IF n < 20000 THEN n = n + 1: eTick(n) = tick: eCh(n) = ch: eNote(n) = -1: eIns(n) = 0: eVol(n) = -1: eFx(n) = 0: eArg(n) = 0
                    END IF
                    tie = 0: last = -1: sounding = 0
                    tick = tick + d
                CASE 111: octave = arcWithin!(arcMMLNumber&(part, i, 4), 0, 8) ' o
                CASE 62: IF octave < 8 THEN octave = octave + 1 ' >
                CASE 60: IF octave > 0 THEN octave = octave - 1 ' <
                CASE 108: deflen = arcMMLLength&(part, i, deflen) ' l
                CASE 116 ' t
                    a = arcWithin!(arcMMLNumber&(part, i, 120), 20, 999)
                    IF tick = 0 THEN
                        arcguTempo(u) = a
                    ELSEIF n < 20000 THEN
                        n = n + 1: eTick(n) = tick: eCh(n) = ch: eNote(n) = 0: eIns(n) = 0: eVol(n) = -1: eFx(n) = 116: eArg(n) = a
                        turns = -1
                    END IF
                CASE 118: vol = arcWithin!(arcMMLNumber&(part, i, 15) * 100 / 15, 0, 100) ' v
                CASE 64 ' @name
                    a = i
                    DO WHILE i <= LEN(part)
                        IF ASC(part, i) <= 32 THEN EXIT DO
                        i = i + 1
                    LOOP
                    ' when the tune loops, the notes before it are a square again
                    IF ins = 0 AND first > 0 THEN eIns(first) = arcInstrumentAt&("square", -1)
                    ins = arcInstrumentAt&(MID$(part, a, i - a), -1)
                CASE 38: tie = -1 ' &
            END SELECT
        LOOP
        IF sounding <> 0 AND n < 20000 THEN n = n + 1: eTick(n) = tick: eCh(n) = ch: eNote(n) = -1: eIns(n) = 0: eVol(n) = -1: eFx(n) = 0: eArg(n) = 0
        IF tick > ends THEN ends = tick
    LOOP WHILE c <= LEN(mml$)
    IF ends = 0 THEN EXIT SUB
    ' a row: the greatest common divisor of a beat (48) and of every time
    g = 48
    FOR k = 0 TO n
        IF k = 0 THEN a = ends ELSE a = eTick(k)
        b = g
        DO WHILE a > 0
            r = b MOD a: b = a: a = r
        LOOP
        g = b
    NEXT
    rows = ends \ g
    IF rows > 20000 THEN rows = 20000
    arcguSpeed(u) = 48 / g
    arcguChans(u) = ch
    FOR k = 1 TO 8
        empty = empty + arcCell$(0, 0, -1, 0, 0)
    NEXT
    cells = SPACE$(rows * 96)
    FOR r = 0 TO rows - 1
        MID$(cells, r * 96 + 1, 96) = empty
    NEXT
    FOR k = 1 TO n
        r = eTick(k) \ g
        IF r < rows THEN
            at = (r * 8 + eCh(k) - 1) * 12 + 1
            IF eNote(k) <> 0 THEN MID$(cells, at, 2) = MKI$(eNote(k))
            IF eIns(k) > 0 THEN MID$(cells, at + 2, 2) = MKI$(eIns(k))
            IF eVol(k) >= 0 THEN MID$(cells, at + 4, 2) = MKI$(eVol(k))
            IF eFx(k) > 0 THEN MID$(cells, at + 6, 2) = MKI$(eFx(k)): MID$(cells, at + 8, 4) = MKS$(eArg(k))
        END IF
    NEXT
    ' a tempo that changes on the way starts again with the tune
    IF turns THEN MID$(cells, 7, 2) = MKI$(116): MID$(cells, 9, 4) = MKS$(arcguTempo(u))
    q = arcPatternAt&(u, 1, -1)
    IF q = 0 THEN EXIT SUB
    arcgqCells(q) = cells: arcgqRows(q) = rows
END SUB

' A length of MML at byte i, and i behind it, in 192ths of a whole note: that of its
' number (4 is a quarter, 192 / 4), or otherwise, and every point half as much again.
FUNCTION arcMMLLength& (s AS STRING, i AS LONG, otherwise AS LONG)
    DIM n AS LONG, d AS LONG, more AS LONG
    n = arcMMLNumber&(s, i, 0)
    d = otherwise
    IF n > 0 THEN d = CLNG(192 / n)
    more = d
    DO WHILE i <= LEN(s)
        IF ASC(s, i) <> 46 THEN EXIT DO
        more = more \ 2: d = d + more
        i = i + 1
    LOOP
    IF d < 1 THEN d = 1
    arcMMLLength& = d
END FUNCTION

' The digits of MML at byte i as a number, and i behind them; otherwise when there
' are none.
FUNCTION arcMMLNumber& (s AS STRING, i AS LONG, otherwise AS LONG)
    DIM v AS STRING
    DO WHILE i <= LEN(s)
        IF ASC(s, i) < 48 OR ASC(s, i) > 57 THEN EXIT DO
        IF LEN(v) < 6 THEN v = v + CHR$(ASC(s, i))
        i = i + 1
    LOOP
    IF v = "" THEN arcMMLNumber& = otherwise ELSE arcMMLNumber& = VAL(v)
END FUNCTION

'--- saved values ---

' The file of GameSave, in the user's folder for such files; make = -1 makes the
' folder. "" when there is none.
FUNCTION arcSaveFile$ (make AS LONG)
    DIM folder AS STRING, e AS LONG, parts AS STRING, p AS LONG
    IF INSTR(_OS$, "WINDOWS") THEN
        folder = ENVIRON$("APPDATA")
        parts = "arcadebox|"
    ELSEIF INSTR(_OS$, "MACOSX") THEN
        folder = ENVIRON$("HOME")
        parts = "Library|Application Support|arcadebox|"
    ELSE
        folder = ENVIRON$("XDG_DATA_HOME")
        IF folder <> "" THEN
            parts = "arcadebox|"
        ELSE
            folder = ENVIRON$("HOME")
            parts = ".local|share|arcadebox|"
        END IF
    END IF
    IF folder = "" THEN EXIT FUNCTION
    DO WHILE parts <> ""
        p = INSTR(parts, "|")
        folder = folder + "/" + LEFT$(parts, p - 1)
        parts = MID$(parts, p + 1)
        IF make <> 0 AND _DIREXISTS(folder) = 0 THEN
            TRY
                MKDIR folder
            CATCH e
                folder = ""
            END TRY
            IF folder = "" THEN EXIT FUNCTION
        END IF
    LOOP
    arcSaveFile$ = folder + "/" + arcSaveName$ + arcSaveMark$ + ".save"
END FUNCTION

' The title without what a file name may not hold, 80 bytes at most.
FUNCTION arcSaveName$
    DIM s AS STRING, i AS LONG, c AS LONG
    FOR i = 1 TO LEN(arcgTitle)
        c = ASC(arcgTitle, i)
        IF c < 32 OR INSTR("\/:*?" + CHR$(34) + "<>|.", CHR$(c)) > 0 THEN s = s + "_" ELSE s = s + CHR$(c)
    NEXT
    s = RTRIM$(LEFT$(s, 80))
    IF s = "" THEN s = "game"
    arcSaveName$ = s
END FUNCTION

' What sets the file of a title that could not be its name as it is apart from the
' files of titles that look the same then; "" for the others.
FUNCTION arcSaveMark$
    DIM i AS LONG, h AS LONG
    IF arcgTitle = "" OR arcSaveName$ = arcgTitle THEN EXIT FUNCTION
    FOR i = 1 TO LEN(arcgTitle)
        h = (h * 31 + ASC(arcgTitle, i)) MOD 16777213
    NEXT
    arcSaveMark$ = "-" + RIGHT$("00000" + HEX$(h), 6)
END FUNCTION

' Where the values are now: up to 0.3.0 the file had no mark in its name.
FUNCTION arcSavedIn$ (file AS STRING)
    arcSavedIn$ = file
    IF _FILEEXISTS(file) = 0 THEN arcSavedIn$ = LEFT$(file, LEN(file) - 5 - LEN(arcSaveMark$)) + ".save"
END FUNCTION

' A key as it stands in the file: = and line ends, which part keys and rows there, are
' written as CHR$(1) and a letter.
FUNCTION arcSaveKey$ (key AS STRING)
    DIM i AS LONG, s AS STRING
    FOR i = 1 TO LEN(key)
        SELECT CASE ASC(key, i)
            CASE 1: s = s + CHR$(1) + "A"
            CASE 10: s = s + CHR$(1) + "J"
            CASE 13: s = s + CHR$(1) + "M"
            CASE 61: s = s + CHR$(1) + "E"
            CASE ELSE: s = s + MID$(key, i, 1)
        END SELECT
    NEXT
    arcSaveKey$ = s
END FUNCTION

' Whether a row of the file is the one of this key. Up to 0.3.0 a key with = stood
' there as it is: behind the = of the row there is only a number.
FUNCTION arcIsRowOf% (row AS STRING, key AS STRING)
    DIM s AS STRING
    s = arcgMark + arcSaveKey$(key) + "="
    IF arcgMark = "" AND INSTR(key, "=") > 0 AND LEFT$(row, LEN(key) + 1) = key + "=" THEN s = key + "="
    arcIsRowOf% = (LEFT$(row, LEN(s)) = s AND INSTR(LEN(s) + 1, row, "=") = 0)
END FUNCTION

'--- text ---

' Whether a text is drawn with the 8x8 letters.
FUNCTION arcIsPlain% (s AS STRING)
    DIM i AS LONG
    IF arcgFontAsked <> "" THEN EXIT FUNCTION
    FOR i = 1 TO LEN(s)
        IF ASC(s, i) > 126 THEN EXIT FUNCTION
    NEXT
    arcIsPlain% = -1
END FUNCTION

SUB arcLetterText (x AS LONG, y AS LONG, s AS STRING, ink AS _UNSIGNED LONG, size AS SINGLE)
    DIM n AS LONG, i AS LONG, c AS LONG, d AS LONG, at AS LONG, sx AS LONG, sy AS LONG
    d = CLNG(8 * size)
    IF d < 1 OR y >= arcgH OR y + d <= 0 THEN EXIT SUB
    n = arcgSheet(arcSheet&(ink))
    at = x
    FOR i = 1 TO LEN(s)
        c = ASC(s, i)
        IF c > 32 AND at + d > 0 AND at < arcgW THEN
            sx = (c AND 15) * 8: sy = (c \ 16) * 8
            _PUTIMAGE (at, y)-(at + d - 1, y + d - 1), n, , (sx, sy)-(sx + 7, sy + 7)
        END IF
        at = at + d
    NEXT
END SUB

' The 8x8 letters in a colour. The last 16 colours are kept.
FUNCTION arcSheet& (ink AS _UNSIGNED LONG)
    DIM i AS LONG, best AS LONG, img AS LONG, was AS LONG
    best = 1
    FOR i = 1 TO 16
        IF arcgSheet(i) < -1 THEN IF arcgSheetInk(i) = ink THEN arcgSheetUsed(i) = arcgFrame: arcSheet& = i: EXIT FUNCTION
        IF arcgSheetUsed(i) < arcgSheetUsed(best) THEN best = i
    NEXT
    IF arcgSheet(best) < -1 THEN _FREEIMAGE arcgSheet(best)
    img = _NEWIMAGE(128, 128, 32)
    was = _DEST
    _DEST img
    _FONT 8
    _PRINTMODE _KEEPBACKGROUND
    COLOR ink
    FOR i = 33 TO 126
        _PRINTSTRING ((i AND 15) * 8, (i \ 16) * 8), CHR$(i)
    NEXT
    _DEST was
    arcgSheet(best) = _COPYIMAGE(img, 33)
    _FREEIMAGE img
    arcgSheetInk(best) = ink: arcgSheetUsed(best) = arcgFrame
    arcSheet& = best
END FUNCTION

' The size of the TrueType letters in pixels of the window for a size of GameText.
FUNCTION arcTextPx& (size AS SINGLE)
    DIM px AS LONG
    px = CLNG(11 * size * arcScale!)
    IF px < 8 THEN px = 8
    IF px > 300 THEN px = 300
    arcTextPx& = px
END FUNCTION

SUB arcDropFonts
    DIM i AS LONG
    FOR i = 1 TO arcgStripN
        _FREEIMAGE arcgiImg(i)
    NEXT
    arcgStripN = 0
    FOR i = 1 TO arcgFontN
        arcFreeFont i
    NEXT
    arcgFontN = 0: arcgFontLooked = 0
END SUB

SUB arcFreeFont (n AS LONG)
    IF arcgfMain(n) >= 32 THEN _FREEFONT arcgfMain(n)
    IF arcgfThai(n) >= 32 THEN _FREEFONT arcgfThai(n)
END SUB

' A text as an image of its own, at px pixels. The last 64 are kept, and up to 256 while
' more than that are drawn in a frame.
FUNCTION arcStrip& (s AS STRING, px AS LONG, ink AS _UNSIGNED LONG)
    DIM i AS LONG, best AS LONG
    FOR i = 1 TO arcgStripN
        IF arcgiPx(i) = px AND arcgiInk(i) = ink THEN
            IF arcgiText(i) = s THEN arcgiUsed(i) = arcgFrame: arcStrip& = i: EXIT FUNCTION
        END IF
    NEXT
    best = 1
    FOR i = 2 TO arcgStripN
        IF arcgiUsed(i) < arcgiUsed(best) THEN best = i
    NEXT
    IF arcgStripN < 64 OR (arcgStripN < 256 AND arcgiUsed(best) >= arcgFrame - 1) THEN
        arcgStripN = arcgStripN + 1: best = arcgStripN
    ELSE
        _FREEIMAGE arcgiImg(best)
    END IF
    arcgiText(best) = s: arcgiPx(best) = px: arcgiInk(best) = ink: arcgiUsed(best) = arcgFrame
    arcgiFont(best) = arcFontAt&(px): arcgiBase(best) = arcgfBase(arcgiFont(best))
    arcDrawStrip best
    arcStrip& = best
END FUNCTION

' The font at px pixels: one for Latin letters and one for Thai. 8 sizes are kept.
FUNCTION arcFontAt& (px AS LONG)
    DIM i AS LONG, best AS LONG
    best = 1
    FOR i = 1 TO arcgFontN
        IF arcgfPx(i) = px THEN arcgfUsed(i) = arcgFrame: arcFontAt& = i: EXIT FUNCTION
        IF arcgfUsed(i) < arcgfUsed(best) THEN best = i
    NEXT
    IF arcgFontLooked = 0 THEN arcFindFonts
    IF arcgFontN = 8 THEN
        i = best
        arcFreeFont i
    ELSE
        arcgFontN = arcgFontN + 1
        i = arcgFontN
    END IF
    arcgfUsed(i) = arcgFrame
    arcgfPx(i) = px: arcgfThai(i) = 0
    arcOpenFont arcgFontFile, px, arcgfMain(i), arcgfCell(i)
    IF arcgfMain(i) < 32 THEN
        arcgfMain(i) = 16: arcgfCell(i) = 16
    ELSEIF arcgThaiFile <> "" THEN
        DIM spare AS LONG
        arcOpenFont arcgThaiFile, px, arcgfThai(i), spare
    END IF
    arcMeasure i
    arcFontAt& = i
END FUNCTION

' Fonts that Windows, macOS and Linux have, Thai letters included.
SUB arcFindFonts
    DIM d AS STRING, t AS STRING
    arcgFontLooked = -1
    IF INSTR(_OS$, "WINDOWS") THEN
        d = ENVIRON$("WINDIR")
        IF d = "" THEN d = "C:\Windows"
        d = d + "\Fonts"
        arcgFontFile = arcFirst$(d, "LeelaUIb.ttf|tahomabd.ttf|segoeuib.ttf|arialbd.ttf")
        arcgThaiFile = arcFirst$(d, "LeelaUIb.ttf|tahomabd.ttf")
    ELSEIF INSTR(_OS$, "MACOSX") THEN
        d = "/System/Library/Fonts/Supplemental|/Library/Fonts|/System/Library/Fonts"
        arcgFontFile = arcFirst$(d, "Tahoma Bold.ttf|Arial Bold.ttf|Arial Unicode.ttf|Arial.ttf")
        arcgThaiFile = arcFirst$(d, "Tahoma Bold.ttf|Arial Unicode.ttf|Ayuthaya.ttf")
    ELSE
        t = "/usr/share/fonts/"
        d = t + "truetype/noto|" + t + "noto|" + t + "google-noto|" + t + "truetype/dejavu|" + t + "dejavu|" + t + "dejavu-sans-fonts|" + t + "TTF"
        d = d + "|" + t + "truetype/liberation|" + t + "liberation|" + t + "liberation-sans|" + t + "truetype/freefont|" + t + "truetype/tlwg|" + t + "tlwg"
        arcgFontFile = arcFirst$(d, "NotoSans-Bold.ttf|DejaVuSans-Bold.ttf|LiberationSans-Bold.ttf|FreeSansBold.ttf")
        arcgThaiFile = arcFirst$(d, "NotoSansThai-Bold.ttf|Garuda-Bold.ttf|Loma-Bold.ttf|Waree-Bold.ttf|FreeSerifBold.ttf")
    END IF
    IF arcgFontAsked <> "" THEN arcgFontFile = arcgFontAsked
    IF arcgThaiFile = arcgFontFile THEN arcgThaiFile = ""
END SUB

' The first of the names that is in one of the folders.
FUNCTION arcFirst$ (folders AS STRING, names AS STRING)
    DIM p AS LONG, q AS LONG, i AS LONG, j AS LONG, file AS STRING
    p = 1
    DO WHILE p <= LEN(names)
        q = INSTR(p, names + "|", "|")
        i = 1
        DO WHILE i <= LEN(folders)
            j = INSTR(i, folders + "|", "|")
            file = MID$(folders, i, j - i) + "/" + MID$(names, p, q - p)
            IF _FILEEXISTS(file) THEN arcFirst$ = file: EXIT FUNCTION
            i = j + 1
        LOOP
        p = q + 1
    LOOP
END FUNCTION

' _LOADFONT gives a letter a cell only as high as the size of the font, which cuts off
' the marks of Thai. This opens a copy of the font that says its letters are half as
' big in their cell, at twice the size.
SUB arcOpenFont (file AS STRING, px AS LONG, font AS LONG, cell AS LONG)
    DIM f AS LONG, b AS STRING, i AS LONG, n AS LONG, p AS LONG, em AS LONG, at AS LONG, tag AS STRING, twin AS STRING, head AS LONG, hhea AS LONG, e AS LONG
    font = 0: cell = px
    IF file = "" THEN EXIT SUB
    IF arcReadFile%(file, b) = 0 THEN EXIT SUB
    IF LEN(b) > 100 THEN
        IF LEFT$(b, 4) = CHR$(0) + CHR$(1) + CHR$(0) + CHR$(0) OR LEFT$(b, 4) = "true" THEN
            n = arcWord&(b, 5)
            FOR i = 0 TO n - 1
                p = 13 + i * 16
                IF p + 15 > LEN(b) THEN EXIT FOR
                tag = MID$(b, p, 4)
                at = arcWord&(b, p + 8) * 65536 + arcWord&(b, p + 10) + 1
                IF tag = "head" THEN head = at
                IF tag = "hhea" THEN hhea = at
                ' widths for fixed sizes, which are not the sizes the letters have now
                IF tag = "hdmx" THEN MID$(b, p, 4) = "hdmw"
            NEXT
            IF head > 0 AND hhea > 0 AND head + 54 <= LEN(b) AND hhea + 36 <= LEN(b) THEN em = arcWord&(b, head + 18)
        END IF
    END IF
    IF em >= 16 AND em <= 8192 THEN
        arcPutWord b, head + 18, em * 2
        arcPutWord b, hhea + 4, (em * 5) \ 4
        arcPutWord b, hhea + 6, 65536 - (em * 3) \ 4
        arcPutWord b, hhea + 8, 0
        twin = arcTempFile$(".ttf")
        f = FREEFILE
        TRY
            OPEN twin FOR BINARY AS #f
            PUT #f, 1, b
            CLOSE #f
            font = _LOADFONT(twin, px * 2)
            cell = px * 2
            KILL twin
        CATCH e
            CLOSE #f
        END TRY
    END IF
    IF font < 32 THEN font = _LOADFONT(file, px): cell = px
END SUB

FUNCTION arcWord& (b AS STRING, p AS LONG)
    arcWord& = ASC(b, p) * 256& + ASC(b, p + 1)
END FUNCTION

SUB arcPutWord (b AS STRING, p AS LONG, v AS LONG)
    MID$(b, p, 2) = CHR$(v \ 256) + CHR$(v AND 255)
END SUB

' Where capitals stand in their cell, and how far a tone mark goes up over a vowel.
SUB arcMeasure (n AS LONG)
    DIM top AS LONG, bottom AS LONG, high AS LONG, low AS LONG
    arcInkRows n, 72, top, bottom
    arcgfBase(n) = bottom + 1: arcgfLift(n) = 0
    IF arcgfMain(n) < 32 THEN EXIT SUB
    arcInkRows n, &HE48, top, bottom
    arcInkRows n, &HE35, high, low
    IF bottom >= high AND low > high THEN arcgfLift(n) = bottom + 1 - high
    IF arcgfLift(n) > arcgfPx(n) \ 3 THEN arcgfLift(n) = arcgfPx(n) \ 3
END SUB

SUB arcInkRows (n AS LONG, c AS LONG, top AS LONG, bottom AS LONG)
    DIM img AS LONG, was AS LONG, x AS LONG, y AS LONG
    img = _NEWIMAGE(arcgfPx(n) * 4 + 64, arcgfCell(n), 32)
    was = _DEST
    _DEST img
    CLS , _RGB32(0, 0, 0)
    COLOR _RGB32(255, 255, 255)
    _PRINTMODE _KEEPBACKGROUND
    IF c >= &HE00 AND arcgfThai(n) >= 32 THEN _FONT arcgfThai(n) ELSE _FONT arcgfMain(n)
    _DEST was
    arcGlyph img, c, arcgfPx(n) * 2, 0
    was = _SOURCE
    _SOURCE img
    top = -1: bottom = -1
    FOR y = 0 TO _HEIGHT(img) - 1
        FOR x = 0 TO _WIDTH(img) - 1
            IF _GREEN32(POINT(x, y)) > 70 THEN
                IF top < 0 THEN top = y
                bottom = y
                EXIT FOR
            END IF
        NEXT
    NEXT
    _SOURCE was
    IF top < 0 THEN top = 0: bottom = _HEIGHT(img) - 1
    _FREEIMAGE img
END SUB

' Draws one character. A mark over or under a letter reaches back from x, and after
' spaces it has the room to.
SUB arcGlyph (img AS LONG, c AS LONG, x AS LONG, y AS LONG)
    DIM was AS LONG, g AS STRING
    IF c < 32 OR c = 127 THEN EXIT SUB
    IF c < 127 THEN
        _PRINTSTRING (x, y), CHR$(c), img
    ELSEIF _FONT(img) < 32 THEN
        _PRINTSTRING (x, y), "?", img
    ELSE
        was = _MAPUNICODE(254)
        _MAPUNICODE c TO 254
        IF arcIsMark%(c) THEN
            g = SPACE$(6)
            _PRINTSTRING (x - _PRINTWIDTH(g, img), y), g + CHR$(254), img
        ELSE
            _PRINTSTRING (x, y), CHR$(254), img
        END IF
        _MAPUNICODE was TO 254
    END IF
END SUB

' How far a character moves the next one.
FUNCTION arcAdvance& (img AS LONG, c AS LONG)
    DIM was AS LONG
    IF c < 32 OR c = 127 OR arcIsMark%(c) <> 0 THEN EXIT FUNCTION
    IF c < 127 THEN
        arcAdvance& = _PRINTWIDTH(CHR$(c), img)
    ELSEIF _FONT(img) < 32 THEN
        arcAdvance& = 8
    ELSE
        was = _MAPUNICODE(254)
        _MAPUNICODE c TO 254
        arcAdvance& = _PRINTWIDTH(CHR$(254), img)
        _MAPUNICODE was TO 254
    END IF
END FUNCTION

FUNCTION arcIsMark% (c AS LONG)
    IF c < 768 THEN EXIT FUNCTION
    IF c = &HE31 OR (c >= &HE34 AND c <= &HE3A) OR (c >= &HE47 AND c <= &HE4E) THEN arcIsMark% = -1: EXIT FUNCTION
    IF c = &HEB1 OR (c >= &HEB4 AND c <= &HEBC) OR (c >= &HEC8 AND c <= &HECE) THEN arcIsMark% = -1: EXIT FUNCTION
    IF c <= 879 OR (c >= &H200B AND c <= &H200F) OR c = &HFE0F THEN arcIsMark% = -1
END FUNCTION

' The character of a UTF-8 text at byte p; arcgCpLen is its number of bytes.
FUNCTION arcChar& (s AS STRING, p AS LONG)
    DIM a AS LONG, n AS LONG, i AS LONG, c AS LONG, b AS LONG
    a = ASC(s, p)
    arcgCpLen = 1
    arcChar& = a
    IF a < &HC2 THEN EXIT FUNCTION
    IF a < &HE0 THEN
        n = 1: c = a AND 31
    ELSEIF a < &HF0 THEN
        n = 2: c = a AND 15
    ELSEIF a < &HF5 THEN
        n = 3: c = a AND 7
    ELSE
        EXIT FUNCTION
    END IF
    IF p + n > LEN(s) THEN EXIT FUNCTION
    FOR i = 1 TO n
        b = ASC(s, p + i)
        IF (b AND &HC0) <> &H80 THEN EXIT FUNCTION
        c = c * 64 + (b AND 63)
    NEXT
    arcgCpLen = n + 1
    arcChar& = c
END FUNCTION

' Draws a text on an image of its own: pass 1 finds its width, pass 2 draws.
SUB arcDrawStrip (n AS LONG)
    DIM s AS STRING, font AS LONG, p AS LONG, c AS LONG, x AS LONG, w AS LONG, img AS LONG, m AS LONG, was AS LONG, pass AS LONG
    DIM high AS LONG, shift AS LONG, after AS LONG, dy AS LONG, inThai AS LONG, thai AS LONG, bytes AS LONG
    s = arcgiText(n): font = arcgiFont(n)
    m = arcgfPx(font) \ 2
    w = 1
    FOR pass = 1 TO 2
        IF pass = 2 THEN
            w = x + m
            IF w > 8000 THEN w = 8000
            arcgiW(n) = w - 2 * m
        END IF
        img = _NEWIMAGE(w, arcgfCell(font), 32)
        was = _DEST
        _DEST img
        ' clear, but already in the colour of the text: smooth edges blend to nothing
        CLS , arcgiInk(n) AND &HFFFFFF~&
        COLOR arcgiInk(n)
        _PRINTMODE _KEEPBACKGROUND
        _FONT arcgfMain(font)
        _DEST was
        x = m: p = 1: inThai = 0: high = 0: shift = 0
        DO WHILE p <= LEN(s)
            c = arcChar&(s, p): bytes = arcgCpLen
            p = p + bytes
            IF c > 65535 THEN c = &H25A1
            thai = (c >= &HE00 AND c <= &HE7F AND arcgfThai(font) >= 32)
            IF thai <> inThai THEN
                IF thai THEN _FONT arcgfThai(font), img ELSE _FONT arcgfMain(font), img
                inThai = thai
            END IF
            IF pass = 2 THEN
                IF arcgfMain(font) < 32 THEN
                    IF arcIsMark%(c) = 0 THEN arcGlyph img, c, x, 0
                ELSE
                    SELECT CASE c
                        CASE &HE31, &HE34 TO &HE37, &HE47, &HE4D ' over the letter
                            arcGlyph img, c, x - shift, 0
                            high = -1
                        CASE &HE48 TO &HE4C ' a tone mark, over the vowel if there is one
                            after = 0
                            IF p <= LEN(s) THEN after = arcChar&(s, p)
                            dy = 0
                            IF high <> 0 OR after = &HE33 THEN dy = arcgfLift(font)
                            arcGlyph img, c, x - shift, -dy
                        CASE &HE38 TO &HE3A, &HE4E ' under it
                            arcGlyph img, c, x, 0
                        CASE &HE33 ' sara am: its ring belongs over the letter before it
                            arcGlyph img, &HE4D, x - shift, 0
                            arcGlyph img, &HE32, x, 0
                            high = 0: shift = 0
                        CASE ELSE
                            arcGlyph img, c, x, 0
                            high = 0: shift = 0
                            ' the tail of these letters is where the marks would be
                            IF c = &HE1B OR c = &HE1D OR c = &HE1F THEN shift = arcgfPx(font) \ 8
                    END SELECT
                END IF
            END IF
            IF c = &HE33 THEN x = x + arcAdvance&(img, &HE32) ELSE x = x + arcAdvance&(img, c)
        LOOP
        IF pass = 1 THEN _FREEIMAGE img
    NEXT
    _FONT 16, img ' the copy would hold on to the font, which could not be freed
    arcgiImg(n) = _COPYIMAGE(img, 33)
    _FREEIMAGE img
END SUB

'--- time and scenes ---

FUNCTION arcTimerAt& (name$)
    DIM i AS LONG
    FOR i = 1 TO arcgTimeN
        IF arcgxName(i) = name$ THEN arcTimerAt& = i: EXIT FUNCTION
    NEXT
END FUNCTION

FUNCTION arcTweenAt& (name$)
    DIM i AS LONG
    FOR i = 1 TO arcgTweenN
        IF arcgzName(i) = name$ THEN arcTweenAt& = i: EXIT FUNCTION
    NEXT
END FUNCTION

' The clock of the game, its timers and its scene, at the start of a frame.
SUB arcTick
    DIM i AS LONG
    arcgTicked = (arcgPaused = 0)
    IF arcgTicked THEN arcgClock = arcgClock + 1
    FOR i = 1 TO arcgTimeN
        arcgxHit(i) = 0
        IF arcgTicked <> 0 AND arcgxDue(i) = arcgClock THEN
            arcgxHit(i) = -1
            IF arcgxEvery(i) > 0 THEN arcgxDue(i) = arcgClock + arcgxEvery(i)
        END IF
    NEXT
    arcgSceneNew = 0
    IF arcgCoverAt < arcgCoverLong THEN arcgCoverAt = arcgCoverAt + 1
    IF arcgSceneWait <> 0 AND arcgCoverAt >= arcgCoverLong \ 2 THEN
        arcgScene = arcgNextScene: arcgSceneWait = 0: arcgSceneNew = -1: arcgSceneSince = arcgFrame
    END IF
END SUB

' Covers the window between two scenes: nothing at first, all of it in the middle.
SUB arcDrawCover
    DIM part AS SINGLE, half AS LONG, y AS LONG, dx AS LONG, r AS SINGLE, k AS LONG, x1 AS LONG, x2 AS LONG, cx AS SINGLE, cy AS SINGLE, d AS SINGLE
    half = arcgCoverLong \ 2
    IF arcgCoverAt <= half THEN part = arcgCoverAt / half ELSE part = (arcgCoverLong - arcgCoverAt) / (arcgCoverLong - half)
    IF part <= 0 THEN EXIT SUB
    x1 = arcgPutX: x2 = arcgPutX + arcgPutW - 1
    SELECT CASE arcgCoverHow
        CASE "wipe"
            IF arcgCoverAt <= half THEN x2 = x1 + CLNG(arcgPutW * part) - 1 ELSE x1 = x2 - CLNG(arcgPutW * part) + 1
            IF x2 >= x1 THEN LINE (x1, arcgPutY)-(x2, arcgPutY + arcgPutH - 1), &HFF000000~&, BF
        CASE "circle"
            cx = arcgPutX + arcgPutW / 2: cy = arcgPutY + arcgPutH / 2
            r = _HYPOT(arcgPutW, arcgPutH) / 2 * (1 - part)
            k = CLNG(arcScale!)
            IF k < 1 THEN k = 1
            FOR y = arcgPutY TO arcgPutY + arcgPutH - 1 STEP k
                d = r * r - (y + k / 2 - cy) * (y + k / 2 - cy)
                IF d <= 0 THEN
                    LINE (x1, y)-(x2, y + k - 1), &HFF000000~&, BF
                ELSE
                    dx = CLNG(SQR(d))
                    IF cx - dx > x1 THEN LINE (x1, y)-(cx - dx, y + k - 1), &HFF000000~&, BF
                    IF cx + dx < x2 THEN LINE (cx + dx, y)-(x2, y + k - 1), &HFF000000~&, BF
                END IF
            NEXT
        CASE ELSE
            LINE (x1, arcgPutY)-(x2, arcgPutY + arcgPutH - 1), CLNG(255 * part) * 16777216~&, BF
    END SELECT
END SUB

'--- sprites that touch ---

' Whether PlayOnce has come to the end of its picture, and what is shown then.
SUB arcOnceStep (s AS Sprite)
    IF s.arcOnce <> 1 THEN EXIT SUB
    IF arcgpName(s.arcPic) <> s.pic THEN s.arcOnce = 0: EXIT SUB
    IF arcgpRate(s.arcPic) > 0 THEN
        IF INT((arcgClock - s.arcSince) * arcgpRate(s.arcPic) / 60) < arcgpFrames(s.arcPic) THEN EXIT SUB
    END IF
    s.arcOver = arcgFrame
    s.arcOnce = 2
    IF s.arcThen <> "" THEN s.pic = s.arcThen: s.arcOnce = 0
END SUB

' The frame of picture p that a sprite shows, or showed ago frames before.
FUNCTION arcFrameOf& (s AS Sprite, p AS LONG, ago AS LONG)
    DIM f AS LONG
    IF s.arcOnce THEN
        f = INT((arcgClock - ago - s.arcSince) * arcgpRate(p) / 60) + 1
        IF f > arcgpFrames(p) THEN f = arcgpFrames(p)
        arcFrameOf& = f
    ELSE
        arcFrameOf& = arcFrameNow&(p, s.arcSince + ago, s.frame)
    END IF
END FUNCTION

' Takes a sprite as shape k: a circle, or a box with its middle, half its size and the
' way it is turned. After arcLook.
SUB arcShape (s AS Sprite, k AS LONG)
    DIM dx AS SINGLE, dy AS SINGLE, a AS SINGLE
    arcBoxOf s
    arcgaX(k) = (arcgX1 + arcgX2) / 2: arcgaY(k) = (arcgY1 + arcgY2) / 2
    arcgaW(k) = (arcgX2 - arcgX1) / 2: arcgaH(k) = (arcgY2 - arcgY1) / 2
    arcgaRound(k) = 0: arcgaCos(k) = 1: arcgaSin(k) = 0
    IF s.isTilted <> 0 AND s.turn <> 0 THEN
        a = s.turn * .01745329
        arcgaCos(k) = COS(a): arcgaSin(k) = SIN(a)
        dx = arcgaX(k) - s.x: dy = arcgaY(k) - s.y
        arcgaX(k) = s.x + dx * arcgaCos(k) - dy * arcgaSin(k)
        arcgaY(k) = s.y + dx * arcgaSin(k) + dy * arcgaCos(k)
    END IF
    IF s.isRound THEN
        arcgaRound(k) = -1: arcgaCos(k) = 1: arcgaSin(k) = 0
        arcgaW(k) = (arcgaW(k) + arcgaH(k)) / 2: arcgaH(k) = arcgaW(k)
    END IF
END SUB

' Whether shapes 1 and 2 touch. arcgNx, arcgNy is the direction from 1 to 2 in which they
' are parted soonest, and arcgDeep how far.
FUNCTION arcMeet%
    DIM dx AS SINGLE, dy AS SINGLE, d AS SINGLE, i AS LONG, b AS LONG, o AS LONG, lx AS SINGLE, ly AS SINGLE, px AS SINGLE, py AS SINGLE
    DIM ax AS SINGLE, ay AS SINGLE, r AS SINGLE, over AS SINGLE, nx AS SINGLE, ny AS SINGLE
    dx = arcgaX(2) - arcgaX(1): dy = arcgaY(2) - arcgaY(1)
    IF arcgaRound(1) <> 0 AND arcgaRound(2) <> 0 THEN
        d = SQR(CDBL(dx) * dx + CDBL(dy) * dy)
        arcgDeep = arcgaW(1) + arcgaW(2) - d
        IF arcgDeep <= 0 THEN EXIT FUNCTION
        IF d > 0 THEN arcgNx = dx / d: arcgNy = dy / d ELSE arcgNx = 0: arcgNy = 1
    ELSEIF arcgaRound(1) <> 0 OR arcgaRound(2) <> 0 THEN
        IF arcgaRound(1) THEN o = 1: b = 2 ELSE o = 2: b = 1
        ' the middle of the circle as the box sees it
        dx = arcgaX(o) - arcgaX(b): dy = arcgaY(o) - arcgaY(b)
        lx = dx * arcgaCos(b) + dy * arcgaSin(b): ly = dy * arcgaCos(b) - dx * arcgaSin(b)
        px = lx: py = ly
        IF lx > arcgaW(b) THEN px = arcgaW(b)
        IF lx < -arcgaW(b) THEN px = -arcgaW(b)
        IF ly > arcgaH(b) THEN py = arcgaH(b)
        IF ly < -arcgaH(b) THEN py = -arcgaH(b)
        IF px = lx AND py = ly THEN
            IF arcgaW(b) - ABS(lx) < arcgaH(b) - ABS(ly) THEN
                arcgDeep = arcgaW(b) - ABS(lx) + arcgaW(o): nx = 1: ny = 0
                IF lx < 0 THEN nx = -1
            ELSE
                arcgDeep = arcgaH(b) - ABS(ly) + arcgaW(o): nx = 0: ny = 1
                IF ly < 0 THEN ny = -1
            END IF
        ELSE
            d = SQR(CDBL(lx - px) * (lx - px) + CDBL(ly - py) * (ly - py))
            arcgDeep = arcgaW(o) - d
            IF arcgDeep <= 0 THEN EXIT FUNCTION
            nx = (lx - px) / d: ny = (ly - py) / d
        END IF
        arcgNx = nx * arcgaCos(b) - ny * arcgaSin(b): arcgNy = nx * arcgaSin(b) + ny * arcgaCos(b)
        IF o = 1 THEN arcgNx = -arcgNx: arcgNy = -arcgNy
    ELSE
        ' two boxes: a line along a side of one of them parts them, or nothing does
        arcgDeep = 1E+30
        FOR i = 0 TO 3
            b = 1 + i \ 2
            IF i AND 1 THEN ax = -arcgaSin(b): ay = arcgaCos(b) ELSE ax = arcgaCos(b): ay = arcgaSin(b)
            d = dx * ax + dy * ay
            ' how far each one reaches from its middle in this direction
            px = arcgaW(1) * ABS(ax * arcgaCos(1) + ay * arcgaSin(1)) + arcgaH(1) * ABS(ay * arcgaCos(1) - ax * arcgaSin(1))
            py = arcgaW(2) * ABS(ax * arcgaCos(2) + ay * arcgaSin(2)) + arcgaH(2) * ABS(ay * arcgaCos(2) - ax * arcgaSin(2))
            r = px + py
            over = r - ABS(d)
            IF over <= 0 THEN EXIT FUNCTION
            IF over < arcgDeep - .001 THEN
                arcgDeep = over: arcgNx = ax: arcgNy = ay
                IF d < 0 THEN arcgNx = -ax: arcgNy = -ay
            END IF
        NEXT
    END IF
    arcMeet% = -1
END FUNCTION

' Where a line meets shape 1, as a part of it from 0 to 1; 2 when it does not.
FUNCTION arcLineTo! (x1 AS SINGLE, y1 AS SINGLE, x2 AS SINGLE, y2 AS SINGLE)
    DIM px AS SINGLE, py AS SINGLE, vx AS SINGLE, vy AS SINGLE, a AS SINGLE, b AS SINGLE, c AS SINGLE, t1 AS SINGLE, t2 AS SINGLE
    arcLineTo! = 2
    a = x1 - arcgaX(1): b = y1 - arcgaY(1)
    px = a * arcgaCos(1) + b * arcgaSin(1): py = b * arcgaCos(1) - a * arcgaSin(1)
    a = x2 - x1: b = y2 - y1
    vx = a * arcgaCos(1) + b * arcgaSin(1): vy = b * arcgaCos(1) - a * arcgaSin(1)
    IF arcgaRound(1) THEN
        a = vx * vx + vy * vy: b = px * vx + py * vy: c = px * px + py * py - arcgaW(1) * arcgaW(1)
        IF c <= 0 THEN arcLineTo! = 0: EXIT FUNCTION
        IF a = 0 OR b * b - a * c < 0 THEN EXIT FUNCTION
        a = (-b - SQR(b * b - a * c)) / a
        IF a >= 0 AND a <= 1 THEN arcLineTo! = a
        EXIT FUNCTION
    END IF
    t1 = 0: t2 = 1
    IF vx = 0 THEN
        IF ABS(px) >= arcgaW(1) THEN EXIT FUNCTION
    ELSE
        a = (-arcgaW(1) - px) / vx: b = (arcgaW(1) - px) / vx
        IF a > b THEN SWAP a, b
        IF a > t1 THEN t1 = a
        IF b < t2 THEN t2 = b
    END IF
    IF vy = 0 THEN
        IF ABS(py) >= arcgaH(1) THEN EXIT FUNCTION
    ELSE
        a = (-arcgaH(1) - py) / vy: b = (arcgaH(1) - py) / vy
        IF a > b THEN SWAP a, b
        IF a > t1 THEN t1 = a
        IF b < t2 THEN t2 = b
    END IF
    IF t1 <= t2 THEN arcLineTo! = t1
END FUNCTION

'--- slopes, lines and ways on the map ---

' Gives a letter its kind: solid, ledge, "slope up" (higher on the right), "slope down",
' or "slope 0 50" with the height of the ground on the left and the right, 0 to 100.
' Anything else is only seen.
SUB arcSetKind (c AS LONG, kind AS STRING)
    DIM s AS STRING, p AS LONG
    s = LCASE$(LTRIM$(RTRIM$(kind)))
    arcgTileKind(c) = 0
    IF s = "solid" THEN arcgTileKind(c) = 1
    IF s = "ledge" THEN arcgTileKind(c) = 2
    IF LEFT$(s, 6) = "slope " THEN
        arcgTileKind(c) = 3: arcgSlopes = -1
        p = 7
        IF MID$(s, 7) = "up" THEN
            arcgSlopeL(c) = 0: arcgSlopeR(c) = 100
        ELSEIF MID$(s, 7) = "down" THEN
            arcgSlopeL(c) = 100: arcgSlopeR(c) = 0
        ELSE
            arcgSlopeL(c) = arcWithin!(arcNumber!(s, p, 0), 0, 100)
            arcgSlopeR(c) = arcWithin!(arcNumber!(s, p, 100), 0, 100)
        END IF
    END IF
END SUB

' The ground of a slope at x in row r, or -1 when the tile there is none.
FUNCTION arcSlopeAt! (x AS SINGLE, r AS LONG)
    DIM k AS LONG, part AS SINGLE
    STATIC c AS LONG
    arcSlopeAt! = -1
    c = INT(x / CDBL(arcgCell))
    IF arcKindAt&(c, r) <> 3 THEN EXIT FUNCTION
    k = arcgGround(r * arcgCols + c)
    part = x / CDBL(arcgCell) - c
    arcSlopeAt! = (r + 1) * arcgCell - (arcgSlopeL(k) + (arcgSlopeR(k) - arcgSlopeL(k)) * part) * CDBL(arcgCell) / 100
END FUNCTION

' As arcSlide with ledges, on a map with slopes: the middle of the foot stands on them.
SUB arcSlideOver (s AS Sprite, dx AS SINGLE, dy AS SINGLE)
    DIM n AS LONG, i AS LONG, c1 AS LONG, c2 AS LONG, r1 AS LONG, r2 AS LONG, k AS LONG, was AS LONG, onRow AS LONG, way AS LONG
    DIM sx AS SINGLE, sy AS SINGLE, g AS SINGLE, h AS SINGLE, stopped AS LONG, stood AS LONG, cell AS DOUBLE
    STATIC c AS LONG, r AS LONG, before AS LONG, foot AS SINGLE, middle AS SINGLE, near AS SINGLE
    ' as DOUBLE, because a LONG divides much slower
    cell = arcgCell
    stood = (s.onGround <> 0 AND dy >= 0)
    s.hitWall = 0: s.hitTop = 0: s.onGround = 0
    n = INT(ABS(dx) / (cell / 4))
    IF INT(ABS(dy) / (cell / 4)) > n THEN n = INT(ABS(dy) / (cell / 4))
    n = n + 1
    sx = dx / CDBL(n): sy = dy / CDBL(n)
    FOR i = 1 TO n
        IF sx <> 0 THEN
            arcBoxOf s
            foot = arcgY2
            ' the row of the slope it stands on, before or after this step
            middle = (arcgX1 + arcgX2) / 2: near = ABS(sx) + 1
            onRow = arcSlopeRow&(middle, foot, near)
            s.x = s.x + sx: arcgX1 = arcgX1 + sx: arcgX2 = arcgX2 + sx
            middle = (arcgX1 + arcgX2) / 2
            r = arcSlopeRow&(middle, foot, near)
            was = onRow
            IF onRow < 0 OR (r >= 0 AND r < onRow) THEN onRow = r
            r1 = INT((arcgY1 + .01) / cell): r2 = INT((arcgY2 - .01) / cell)
            IF onRow >= 0 AND r2 > onRow THEN r2 = onRow ' what is under a slope is no wall
            way = SGN(sx)
            IF way > 0 THEN c = INT((arcgX2 - .001) / cell): c1 = INT((arcgX2 - sx - .001) / cell) ELSE c = INT(arcgX1 / cell): c1 = INT((arcgX1 - sx) / cell)
            before = c - way
            FOR r = r1 TO r2
                k = arcKindAt&(c, r)
                IF k = 3 AND c <> c1 THEN
                    ' the high side of a slope is a wall
                    k = arcgGround(r * arcgCols + c)
                    IF way > 0 THEN h = arcgSlopeL(k) ELSE h = arcgSlopeR(k)
                    k = 3
                    IF foot > (r + 1) * arcgCell - h * cell / 100 + 4 AND arcKindAt&(before, r) <> 3 THEN k = 1
                END IF
                IF k = 1 AND r = onRow AND arcKindAt&(before, r) = 3 THEN
                    ' the tile a slope leads up to is no wall
                    IF way > 0 THEN h = arcgSlopeR(arcgGround(r * arcgCols + before)) ELSE h = arcgSlopeL(arcgGround(r * arcgCols + before))
                    IF h > 99 THEN k = 0
                END IF
                IF k = 1 THEN
                    IF way > 0 THEN s.x = s.x - (arcgX2 - c * arcgCell): s.hitWall = 1 ELSE s.x = s.x + ((c + 1) * arcgCell - arcgX1): s.hitWall = -1
                    sx = 0
                    EXIT FOR
                END IF
            NEXT
            ' what stood on the ground stays on it, up and down the slope and off its ends
            IF stood THEN
                arcBoxOf s
                middle = (arcgX1 + arcgX2) / 2
                near = ABS(dx / CDBL(n)) + 1
                r = arcSlopeRow&(middle, arcgY2, near)
                IF r >= 0 THEN
                    s.y = s.y + arcSlopeAt!(middle, r) - arcgY2
                    s.onGround = -1
                ELSEIF was >= 0 THEN
                    c = INT(middle / cell)
                    r = arcgY2 / cell ' rounded, as CLNG does: the edge of a row that is nearest to the foot
                    k = arcKindAt&(c, r)
                    IF ABS(r * arcgCell - arcgY2) <= ABS(dx / CDBL(n)) + 1 AND (k = 1 OR k = 2) THEN s.y = s.y + r * arcgCell - arcgY2: s.onGround = -1
                END IF
            END IF
        END IF
        IF sy <> 0 THEN
            arcBoxOf s
            foot = arcgY2: middle = (arcgX1 + arcgX2) / 2
            s.y = s.y + sy: arcgY1 = arcgY1 + sy: arcgY2 = arcgY2 + sy
            c1 = INT((arcgX1 + .01) / cell): c2 = INT((arcgX2 - .01) / cell)
            stopped = 0
            IF sy > 0 THEN
                onRow = -1
                FOR r = INT((foot - .01) / cell) TO INT(arcgY2 / cell)
                    g = arcSlopeAt!(middle, r)
                    IF g >= 0 THEN
                        onRow = r
                        IF arcgY2 >= g AND foot <= g + cell / 2 THEN s.y = s.y + g - arcgY2: s.onGround = -1: sy = 0: stopped = -1
                        EXIT FOR
                    END IF
                NEXT
                r = INT((arcgY2 - .001) / cell)
                ' beside a slope only what is under the middle holds it
                IF onRow >= 0 THEN c1 = INT(middle / cell): c2 = c1
            ELSE
                r = INT(arcgY1 / cell)
            END IF
            IF stopped = 0 THEN
                FOR c = c1 TO c2
                    k = arcKindAt&(c, r)
                    IF c >= 0 AND c < arcgCols THEN
                        IF k = 1 THEN stopped = -1
                        IF k = 2 AND sy > 0 AND foot <= r * arcgCell + .01 THEN stopped = -1
                    END IF
                NEXT
                IF stopped THEN
                    IF sy > 0 THEN s.y = s.y - (arcgY2 - r * arcgCell): s.onGround = -1 ELSE s.y = s.y + ((r + 1) * arcgCell - arcgY1): s.hitTop = -1
                    sy = 0
                END IF
            END IF
        END IF
    NEXT
END SUB

' The row of the slope that is under a foot at x, no farther than near; -1 without one.
FUNCTION arcSlopeRow& (x AS SINGLE, foot AS SINGLE, near AS SINGLE)
    DIM g AS SINGLE
    STATIC r AS LONG
    arcSlopeRow& = -1
    FOR r = INT((foot - near) / CDBL(arcgCell)) TO INT((foot + near) / CDBL(arcgCell))
        g = arcSlopeAt!(x, r)
        IF g >= 0 THEN IF ABS(g - foot) <= near THEN arcSlopeRow& = r: EXIT FUNCTION
    NEXT
END FUNCTION

' Whether a solid tile is on a line, and where the line meets it.
FUNCTION arcRay% (x1 AS SINGLE, y1 AS SINGLE, x2 AS SINGLE, y2 AS SINGLE)
    DIM c AS LONG, r AS LONG, toC AS LONG, toR AS LONG, sc AS LONG, sr AS LONG, i AS LONG, n AS LONG
    DIM tx AS DOUBLE, ty AS DOUBLE, ax AS DOUBLE, ay AS DOUBLE, t AS DOUBLE
    arcgRayX = x2: arcgRayY = y2
    IF arcgRows = 0 OR arcgCell = 0 THEN EXIT FUNCTION
    IF ABS(x1) > 1E+07 OR ABS(y1) > 1E+07 OR ABS(x2) > 1E+07 OR ABS(y2) > 1E+07 THEN EXIT FUNCTION
    IF arcgGroundAge <> arcgMapAge THEN arcMakeGround
    c = INT(x1 / arcgCell): r = INT(y1 / arcgCell): toC = INT(x2 / arcgCell): toR = INT(y2 / arcgCell)
    sc = SGN(x2 - x1): sr = SGN(y2 - y1)
    tx = 2: ty = 2
    IF sc THEN ax = arcgCell / ABS(x2 - x1): tx = ((c + (sc + 1) \ 2) * arcgCell - x1) / (x2 - x1)
    IF sr THEN ay = arcgCell / ABS(y2 - y1): ty = ((r + (sr + 1) \ 2) * arcgCell - y1) / (y2 - y1)
    n = ABS(toC - c) + ABS(toR - r)
    FOR i = 0 TO n
        IF c >= 0 AND r >= 0 AND c < arcgCols AND r < arcgRows THEN
            IF arcgTileKind(arcgGround(r * arcgCols + c)) = 1 THEN
                arcgRayX = x1 + (x2 - x1) * t: arcgRayY = y1 + (y2 - y1) * t
                arcRay% = -1
                EXIT FUNCTION
            END IF
        END IF
        IF tx < ty THEN t = tx: tx = tx + ax: c = c + sc ELSE t = ty: ty = ty + ay: r = r + sr
    NEXT
END FUNCTION

' A step of FindWay from tile c, r that also goes across where both sides are open. w is
' where the numbers of steps start in arcgWay.
SUB arcWayAcross (s AS Sprite, c AS LONG, r AS LONG, w AS LONG, speed AS SINGLE)
    DIM best AS LONG, i AS LONG, j AS LONG, d AS LONG, toC AS LONG, toR AS LONG, k AS SINGLE
    DIM ox AS SINGLE, oy AS SINGLE, along AS SINGLE, dx AS SINGLE, dy AS SINGLE
    best = arcgWay(w + r * arcgCols + c)
    FOR i = -1 TO 1 STEP 2
        FOR j = -1 TO 1 STEP 2
            IF arcStepsAt&(w, c + i, r + j) = best - 2 AND arcStepsAt&(w, c + i, r) = best - 1 AND arcStepsAt&(w, c, r + j) = best - 1 AND best > 1 THEN toC = i: toR = j
        NEXT
    NEXT
    IF toC = 0 THEN
        FOR i = 1 TO 4
            j = (i = 1) - (i = 2): d = (i = 3) - (i = 4)
            IF arcStepsAt&(w, c + j, r + d) = best - 1 THEN toC = j: toR = d: EXIT FOR
        NEXT
    END IF
    ' first onto the line through the middles of the two tiles, then along it
    ox = (c + .5) * arcgCell - s.x: oy = (r + .5) * arcgCell - s.y
    k = SQR(toC * toC + toR * toR)
    along = (ox * toC + oy * toR) / k
    dx = ox - along * toC / k: dy = oy - along * toR / k
    IF ABS(dx) + ABS(dy) < .02 THEN dx = ox + toC * arcgCell: dy = oy + toR * arcgCell
    k = SQR(dx * dx + dy * dy)
    IF k > speed THEN dx = dx * speed / k: dy = dy * speed / k
    IF dx < 0 THEN s.flip = -1
    IF dx > 0 THEN s.flip = 0
    s.vx = dx: s.vy = dy
    arcGo s, dx, dy, 0
END SUB

FUNCTION arcStepsAt& (w AS LONG, c AS LONG, r AS LONG)
    arcStepsAt& = -9
    IF c >= 0 AND r >= 0 AND c < arcgCols AND r < arcgRows THEN arcStepsAt& = arcgWay(w + r * arcgCols + c)
END FUNCTION

'--- layers of the map, and maps of Tiled ---

FUNCTION arcLayerAt& (name$)
    DIM i AS LONG
    FOR i = 1 TO arcgLayN
        IF arcgLayName(i) = name$ THEN arcLayerAt& = i: EXIT FUNCTION
    NEXT
END FUNCTION

FUNCTION arcNewLayer& (name$, kind AS LONG)
    DIM n AS LONG
    IF arcgLayN = 24 THEN EXIT FUNCTION
    arcgLayN = arcgLayN + 1: n = arcgLayN
    arcgLayName(n) = name$: arcgLayKind(n) = kind: arcgLayBase(n) = 0: arcgLayW(n) = 0: arcgLayH(n) = 0
    arcgLayX(n) = 0: arcgLayY(n) = 0: arcgLayParX(n) = 1: arcgLayParY(n) = 1: arcgLayFront(n) = 0: arcgLayHidden(n) = 0
    arcgLayPart(n) = 1: arcgLayImg(n) = 0: arcgLayTileX(n) = 0: arcgLayTileY(n) = 0: arcgLayLetter(n) = 0
    arcNewLayer& = n
END FUNCTION

' Takes all layers, tilesets and objects away.
SUB arcDropLayers
    DIM i AS LONG
    FOR i = 1 TO arcgLayN
        IF arcgLayImg(i) < -1 THEN _FREEIMAGE arcgLayImg(i): arcgLayImg(i) = 0
    NEXT
    arcgLayN = 0: arcgLayNow = 0
    FOR i = 1 TO arcgSetN
        IF arcgSetImg(i) < -1 THEN _FREEIMAGE arcgSetImg(i): arcgSetImg(i) = 0
    NEXT
    FOR i = 1 TO arcgOwnN
        IF arcgOwnImg(i) < -1 THEN _FREEIMAGE arcgOwnImg(i)
    NEXT
    FOR i = 1 TO arcgCopyN
        _FREEIMAGE arcgCopyImg(i)
    NEXT
    IF arcgSetN + arcgOwnN > 0 THEN arcgCell = arcgCellWas: arcgCellSet = arcgCellWasSet
    arcgSetN = 0: arcgOwnN = 0: arcgFilmN = 0: arcgCopyN = 0: arcgCellN = 0: arcgLastTile = 0: arcgMapFile = 0
    REDIM arcgCells(0) AS _UNSIGNED LONG, arcgOwnAt(0) AS LONG, arcgLayRow(1 TO 24, 0) AS STRING
END SUB

' How many places beyond its own the largest tile of the letters reaches: 0 for most games.
SUB arcLargestTile (w AS LONG, h AS LONG)
    DIM i AS LONG, p AS LONG, most AS LONG, high AS LONG
    FOR i = 0 TO 255
        p = arcgTilePic(i)
        IF p THEN
            IF arcgpW(p) > most THEN most = arcgpW(p)
            IF arcgpH(p) > high THEN high = arcgpH(p)
        END IF
    NEXT
    w = most \ arcgCell: h = high \ arcgCell
END SUB

' Draws the part of a layer that the camera sees.
SUB arcDrawLayer (n AS LONG)
    DIM x0 AS LONG, y0 AS LONG, r AS LONG, c AS LONG, r1 AS LONG, r2 AS LONG, c1 AS LONG, c2 AS LONG, p AS LONG, w AS LONG, h AS LONG, i AS LONG
    DIM g AS _UNSIGNED LONG
    x0 = INT(.5 + arcgLayX(n) - arcgCamX * arcgLayParX(n)): y0 = INT(.5 + arcgLayY(n) - arcgCamY * arcgLayParY(n))
    IF arcgLayKind(n) = 2 THEN
        IF arcgLayImg(n) >= -1 THEN EXIT SUB
        w = _WIDTH(arcgLayImg(n)): h = _HEIGHT(arcgLayImg(n))
        IF arcgLayTileX(n) THEN x0 = x0 - w * -INT(-x0 / w)
        IF arcgLayTileY(n) THEN y0 = y0 - h * -INT(-y0 / h)
        r = y0
        DO
            c = x0
            DO
                IF c < arcgW AND r < arcgH AND c + w > 0 AND r + h > 0 THEN _PUTIMAGE (c, r), arcgLayImg(n), _DEST
                c = c + w
            LOOP WHILE arcgLayTileX(n) <> 0 AND c < arcgW
            r = r + h
        LOOP WHILE arcgLayTileY(n) <> 0 AND r < arcgH
        EXIT SUB
    END IF
    IF arcgCell = 0 THEN EXIT SUB
    ' larger tiles reach into the window from beside and below it
    w = 0: h = 0
    IF arcgLayKind(n) = 3 THEN
        arcLargestTile w, h
    ELSE
        FOR i = 1 TO arcgSetN
            IF arcgSetW(i) + ABS(arcgSetX(i)) > w THEN w = arcgSetW(i) + ABS(arcgSetX(i))
            IF arcgSetH(i) + ABS(arcgSetY(i)) > h THEN h = arcgSetH(i) + ABS(arcgSetY(i))
        NEXT
        w = w \ arcgCell: h = h \ arcgCell
    END IF
    c1 = arcWithin!(INT(-x0 / arcgCell) - w, 0, arcgLayW(n)): c2 = arcWithin!(INT((arcgW - x0) / arcgCell) + w, -1, arcgLayW(n) - 1)
    r1 = arcWithin!(INT(-y0 / arcgCell) - h, 0, arcgLayH(n)): r2 = arcWithin!(INT((arcgH - y0) / arcgCell) + h, -1, arcgLayH(n) - 1)
    FOR r = r1 TO r2
        IF arcgLayKind(n) = 1 THEN
            FOR c = c1 TO c2
                g = arcgCells(arcgLayBase(n) + r * arcgLayW(n) + c)
                IF g THEN arcDrawTile g, x0 + c * arcgCell, y0 + (r + 1) * arcgCell, arcgLayPart(n)
            NEXT
        ELSE
            IF c2 >= LEN(arcgLayRow(n, r)) THEN i = LEN(arcgLayRow(n, r)) - 1 ELSE i = c2
            FOR c = c1 TO i
                p = arcgTilePic(ASC(arcgLayRow(n, r), c + 1))
                IF p THEN arcPaint p, arcFrameNow&(p, 0, 0), x0 + c * arcgCell + (arcgCell - arcgpW(p)) \ 2, y0 + (r + 1) * arcgCell - arcgpH(p), arcgpW(p), arcgpH(p), 0
            NEXT
        END IF
    NEXT
END SUB

' Draws a tile of Tiled with its lower left corner at x, y of the window. The upper
' four bits of its number say how it is turned.
SUB arcDrawTile (tile AS _UNSIGNED LONG, x AS LONG, y AS LONG, part AS SINGLE)
    DIM id AS LONG, s AS LONG, k AS LONG, w AS LONG, h AS LONG, sx AS LONG, sy AS LONG, img AS LONG, px AS LONG, py AS LONG, i AS LONG, t AS LONG
    id = tile AND &HFFFFFFF
    IF id < 1 OR id > arcgLastTile THEN EXIT SUB
    k = arcgOwnAt(id)
    IF k > 0 THEN
        IF arcgOwnFilms(k) > 0 THEN
            ' an animation: the times of its frames are thousandths of a second
            i = arcgOwnFilm(k) + arcgOwnFilms(k) - 1
            t = INT(arcgClock * 1000# / 60) MOD arcgFilmTill(i)
            i = arcgOwnFilm(k)
            DO WHILE t >= arcgFilmTill(i): i = i + 1: LOOP
            id = arcgFilmTile(i)
            k = arcgOwnAt(id)
        END IF
    END IF
    s = arcSetOf&(id)
    IF s = 0 THEN EXIT SUB
    ' turned or pale tiles are copies of their own
    IF part < 1 OR (tile AND &H20000000) <> 0 THEN
        i = arcTileCopy&(id, s, k, part, (tile AND &H20000000) <> 0)
        IF i = 0 THEN EXIT SUB
        img = arcgCopyImg(i): sx = 0: sy = 0: w = _WIDTH(img): h = _HEIGHT(img)
    ELSE
        arcTilePlace id, s, k, img, sx, sy, w, h
    END IF
    IF img >= -1 THEN EXIT SUB
    px = x + arcgSetX(s): py = y - h + arcgSetY(s)
    IF px >= arcgW OR py >= arcgH OR px + w <= 0 OR py + h <= 0 THEN EXIT SUB
    ' the places of the left and the right side change when it is mirrored, and so do
    ' those of the head and the foot
    IF tile AND &H80000000~& THEN
        IF tile AND &H40000000 THEN
            _PUTIMAGE (px + w - 1, py + h - 1)-(px, py), img, _DEST, (sx, sy)-(sx + w - 1, sy + h - 1)
        ELSE
            _PUTIMAGE (px + w - 1, py)-(px, py + h - 1), img, _DEST, (sx, sy)-(sx + w - 1, sy + h - 1)
        END IF
    ELSEIF tile AND &H40000000 THEN
        _PUTIMAGE (px, py + h - 1)-(px + w - 1, py), img, _DEST, (sx, sy)-(sx + w - 1, sy + h - 1)
    ELSE
        _PUTIMAGE (px, py), img, _DEST, (sx, sy)-(sx + w - 1, sy + h - 1)
    END IF
END SUB

' The tileset that a tile is of: the last one that starts at or before it.
FUNCTION arcSetOf& (id AS LONG)
    DIM i AS LONG
    FOR i = arcgSetN TO 1 STEP -1
        IF id >= arcgSetFirst(i) THEN
            IF id < arcgSetFirst(i) + arcgSetCount(i) THEN arcSetOf& = i
            EXIT FUNCTION
        END IF
    NEXT
END FUNCTION

' Where a tile is: its image, and the corner and size in it. img is 0 when it has none.
SUB arcTilePlace (id AS LONG, s AS LONG, k AS LONG, img AS LONG, sx AS LONG, sy AS LONG, w AS LONG, h AS LONG)
    DIM n AS LONG
    IF k > 0 THEN
        IF arcgOwnImg(k) < -1 THEN img = arcgOwnImg(k): sx = arcgOwnX(k): sy = arcgOwnY(k): w = arcgOwnW(k): h = arcgOwnH(k): EXIT SUB
    END IF
    img = arcgSetImg(s): w = arcgSetW(s): h = arcgSetH(s)
    n = id - arcgSetFirst(s)
    sx = arcgSetEdge(s) + (n MOD arcgSetCols(s)) * (w + arcgSetGap(s))
    sy = arcgSetEdge(s) + (n \ arcgSetCols(s)) * (h + arcgSetGap(s))
    IF img < -1 THEN IF sx + w > _WIDTH(img) OR sy + h > _HEIGHT(img) THEN img = 0
END SUB

' A copy of a tile that is pale, or whose rows are its columns. The first 600 are kept.
FUNCTION arcTileCopy& (id AS LONG, s AS LONG, k AS LONG, part AS SINGLE, across AS LONG)
    DIM key AS STRING, i AS LONG, img AS LONG, sx AS LONG, sy AS LONG, w AS LONG, h AS LONG, x AS LONG, y AS LONG, soft AS LONG, was AS LONG, from AS LONG
    DIM c AS _UNSIGNED LONG
    key = MKL$(id) + MKS$(part) + MKI$(across)
    FOR i = 1 TO arcgCopyN
        IF arcgCopyKey(i) = key THEN arcTileCopy& = i: EXIT FUNCTION
    NEXT
    arcTilePlace id, s, k, img, sx, sy, w, h
    IF img >= -1 OR arcgCopyN = 600 THEN EXIT FUNCTION
    IF across THEN soft = _NEWIMAGE(h, w, 32) ELSE soft = _NEWIMAGE(w, h, 32)
    was = _DEST: from = _SOURCE
    _DEST soft: _SOURCE img
    _DONTBLEND soft
    FOR y = 0 TO h - 1
        FOR x = 0 TO w - 1
            c = POINT(sx + x, sy + y)
            c = (c AND &HFFFFFF~&) OR CLNG(_ALPHA32(c) * part) * 16777216~&
            IF _ALPHA32(c) THEN IF across THEN PSET (y, x), c ELSE PSET (x, y), c
        NEXT
    NEXT
    _BLEND soft
    _DEST was: _SOURCE from
    arcgCopyN = arcgCopyN + 1
    arcgCopyKey(arcgCopyN) = key: arcgCopyImg(arcgCopyN) = soft
    arcTileCopy& = arcgCopyN
END FUNCTION

' The entry of a tile that has something of its own; 0 without one.
FUNCTION arcOwnOf& (id AS LONG)
    IF id > 0 AND id <= arcgLastTile THEN arcOwnOf& = arcgOwnAt(id)
END FUNCTION

' The letter of a tile of layer n, as its code; 0 when it has none.
FUNCTION arcLetterOf& (tile AS _UNSIGNED LONG, n AS LONG)
    DIM k AS LONG
    k = arcOwnOf&(tile AND &HFFFFFFF)
    IF k THEN arcLetterOf& = arcgOwnLetter(k)
    IF k = 0 THEN
        arcLetterOf& = arcgLayLetter(n)
    ELSEIF arcgOwnLetter(k) = 0 THEN
        arcLetterOf& = arcgLayLetter(n)
    END IF
END FUNCTION

' Takes the tile that gave the map its letter at c, r out of its layer.
SUB arcTakeCell (c AS LONG, r AS LONG)
    DIM n AS LONG, at AS LONG
    FOR n = arcgLayN TO 1 STEP -1
        IF arcgLayKind(n) = 1 THEN
            at = arcgLayBase(n) + r * arcgLayW(n) + c
            IF arcgCells(at) THEN IF arcLetterOf&(arcgCells(at), n) THEN arcgCells(at) = 0: EXIT SUB
        END IF
    NEXT
END SUB

' Draws the map in small on an image that is kept until the map changes.
SUB arcMakeMini (w AS LONG, h AS LONG, back AS _UNSIGNED LONG)
    DIM x AS LONG, y AS LONG, c AS LONG, r AS LONG, n AS LONG, k AS LONG, was AS LONG, ink AS _UNSIGNED LONG, g AS _UNSIGNED LONG, inks(0 TO 255) AS _UNSIGNED LONG
    REDIM tiles(arcgLastTile) AS _UNSIGNED LONG
    IF arcgMiniImg < -1 THEN _FREEIMAGE arcgMiniImg
    arcgMiniImg = _NEWIMAGE(w, h, 32)
    was = _DEST
    FOR k = 0 TO 255
        n = arcgTilePic(k)
        IF n THEN inks(k) = arcMeanInk~&(arcgpImg(n), 0, 0, arcgpW(n), arcgpH(n)) ELSE IF arcgTileKind(k) = 1 AND arcgSetN = 0 THEN inks(k) = &HFFA0A0A0~&
    NEXT
    _DEST arcgMiniImg
    LINE (0, 0)-(w - 1, h - 1), back, BF
    FOR y = 0 TO h - 1
        r = INT((y + .5) * arcgRows / h)
        FOR x = 0 TO w - 1
            c = INT((x + .5) * arcgCols / w)
            ink = 0
            FOR n = 1 TO arcgLayN
                IF arcgLayKind(n) = 1 AND arcgLayHidden(n) = 0 AND arcgLayParX(n) = 1 AND arcgLayParY(n) = 1 THEN
                    g = arcgCells(arcgLayBase(n) + r * arcgLayW(n) + c) AND &HFFFFFFF
                    IF g > 0 AND g <= arcgLastTile THEN
                        IF tiles(g) = 0 THEN tiles(g) = arcTileInk~&(CLNG(g))
                        IF _ALPHA32(tiles(g)) THEN ink = tiles(g)
                    END IF
                END IF
            NEXT
            IF c < LEN(arcgMap(r)) THEN IF inks(ASC(arcgMap(r), c + 1)) THEN ink = inks(ASC(arcgMap(r), c + 1))
            IF ink THEN PSET (x, y), ink
        NEXT
    NEXT
    _DEST was
END SUB

FUNCTION arcTileInk~& (id AS LONG)
    DIM s AS LONG, img AS LONG, sx AS LONG, sy AS LONG, w AS LONG, h AS LONG
    arcTileInk~& = 1 ' clear, and known
    s = arcSetOf&(id)
    IF s = 0 THEN EXIT FUNCTION
    arcTilePlace id, s, arcgOwnAt(id), img, sx, sy, w, h
    IF img < -1 THEN arcTileInk~& = arcMeanInk~&(img, sx, sy, w, h)
END FUNCTION

' The colour of a part of an image seen from far away; 1 when most of it is clear.
FUNCTION arcMeanInk~& (img AS LONG, sx AS LONG, sy AS LONG, w AS LONG, h AS LONG)
    DIM x AS LONG, y AS LONG, n AS LONG, r AS LONG, g AS LONG, b AS LONG, c AS _UNSIGNED LONG, was AS LONG, all AS LONG
    was = _SOURCE
    _SOURCE img
    FOR y = sy TO sy + h - 1 STEP 1 + h \ 16
        FOR x = sx TO sx + w - 1 STEP 1 + w \ 16
            c = POINT(x, y): all = all + 1
            IF _ALPHA32(c) > 127 THEN n = n + 1: r = r + _RED32(c): g = g + _GREEN32(c): b = b + _BLUE32(c)
        NEXT
    NEXT
    _SOURCE was
    arcMeanInk~& = 1
    IF n * 4 >= all THEN arcMeanInk~& = _RGB32(r \ n, g \ n, b \ n)
END FUNCTION

'--- JSON and XML ---

FUNCTION arcUtf8$ (c AS LONG)
    IF c < 128 THEN
        arcUtf8$ = CHR$(c)
    ELSEIF c < 2048 THEN
        arcUtf8$ = CHR$(192 + c \ 64) + CHR$(128 + (c AND 63))
    ELSEIF c < 65536 THEN
        arcUtf8$ = CHR$(224 + c \ 4096) + CHR$(128 + ((c \ 64) AND 63)) + CHR$(128 + (c AND 63))
    ELSEIF c < 1114112 THEN
        arcUtf8$ = CHR$(240 + c \ 262144) + CHR$(128 + ((c \ 4096) AND 63)) + CHR$(128 + ((c \ 64) AND 63)) + CHR$(128 + (c AND 63))
    END IF
END FUNCTION

'--- sparks, the box of a dialogue and the picture of the screen ---

' Moves and draws the sparks of SparkKind.
SUB arcDrawSparks
    DIM i AS LONG, k AS LONG, part AS SINGLE, size AS SINGLE, x AS LONG, y AS LONG, w AS LONG, h AS LONG, n AS LONG, p AS LONG, ink AS _UNSIGNED LONG
    i = 1
    DO WHILE i <= arcgSparkN
        k = arcgjKind(i)
        IF arcgPaused = 0 THEN
            arcgjX(i) = arcgjX(i) + arcgjVx(i): arcgjY(i) = arcgjY(i) + arcgjVy(i)
            arcgjVx(i) = arcgjVx(i) * (1 - arcghDrag(k)): arcgjVy(i) = arcgjVy(i) * (1 - arcghDrag(k)) + arcghPull(k)
            arcgjAge(i) = arcgjAge(i) + 1
        END IF
        IF arcgjAge(i) >= arcgjLong(i) THEN
            n = arcgSparkN
            arcgjKind(i) = arcgjKind(n): arcgjX(i) = arcgjX(n): arcgjY(i) = arcgjY(n): arcgjVx(i) = arcgjVx(n)
            arcgjVy(i) = arcgjVy(n): arcgjAge(i) = arcgjAge(n): arcgjLong(i) = arcgjLong(n)
            arcgSparkN = n - 1
        ELSE
            part = arcgjAge(i) / arcgjLong(i)
            size = arcghSizeA(k) + (arcghSizeB(k) - arcghSizeA(k)) * part
            p = 0
            IF arcghPic(k) <> "" THEN p = arcPicture&(arcghPic(k)): IF p = 0 THEN arcWarn "picture", arcghPic(k)
            IF p THEN
                n = INT(part * arcgpFrames(p)) + 1
                w = arcgpW(p): h = arcgpH(p)
                x = INT(arcgjX(i) - arcgCamX - w / 2# + .5): y = INT(arcgjY(i) - arcgCamY - h / 2# + .5)
                IF x < arcgW AND y < arcgH AND x + w > 0 AND y + h > 0 THEN
                    n = (n - 1) * w
                    _PUTIMAGE (x, y), arcgpFast(p), , (n, 0)-(n + w - 1, h - 1)
                END IF
            ELSE
                ink = arcghInk(k, INT(part * arcghInkN(k)) + 1)
                IF arcghFade(k) THEN ink = (ink AND &HFFFFFF~&) OR CLNG(_ALPHA32(ink) * (1 - part)) * 16777216~&
                w = CLNG(size)
                IF w < 1 THEN w = 1
                x = INT(arcgjX(i) - arcgCamX - w / 2# + .5): y = INT(arcgjY(i) - arcgCamY - w / 2# + .5)
                IF x + w > -100 AND y + w > -100 AND x < arcgW + 100 AND y < arcgH + 100 THEN
                    IF arcghTail(k) > 0 THEN LINE (x + w \ 2, y + w \ 2)-(INT(arcgjX(i) - arcgjVx(i) * arcghTail(k) - arcgCamX + .5), INT(arcgjY(i) - arcgjVy(i) * arcghTail(k) - arcgCamY + .5)), ink
                    LINE (x, y)-(x + w - 1, y + w - 1), ink, BF
                END IF
            END IF
            i = i + 1
        END IF
    LOOP
END SUB

SUB arcHeart (called$, ink AS _UNSIGNED LONG, shine AS _UNSIGNED LONG)
    DIM img AS LONG, was AS LONG, x AS LONG, y AS LONG
    img = _NEWIMAGE(7, 6, 32)
    was = _DEST
    _DEST img
    FOR y = 0 TO 5: FOR x = 0 TO 6
        SELECT CASE MID$(".##.##." + "#o#####" + "#######" + ".#####." + "..###.." + "...#...", y * 7 + x + 1, 1)
            CASE "#": PSET (x, y), ink
            CASE "o": PSET (x, y), shine
        END SELECT
    NEXT: NEXT
    _DEST was
    PictureImage called$, img
    _FREEIMAGE img
END SUB

' Whether Enter, Space or the A or Start button went down: they take a line of a menu
' and go on in a dialogue.
FUNCTION arcTakes%
    arcTakes% = (arcKey%("enter", -1) OR arcKey%("space", -1) OR arcKey%("pad a", -1) OR arcKey%("pad start", -1))
END FUNCTION

' The keys for the box of GameSay, at the start of a frame.
SUB arcSayKeys
    IF arcgSayN = 0 THEN EXIT SUB
    IF arcTakes% = 0 AND arcgMouseHit(1) = 0 THEN EXIT SUB
    IF arcgSayFull = 0 THEN
        arcgSayAge = 100000000
    ELSEIF arcgSayAt < arcgSayPages THEN
        arcgSayAt = arcgSayAt + 1: arcgSayAge = 0: arcgSayFull = 0
    ELSE
        ' it goes at the end of this frame, so that the key is not one of the game too
        arcgSayDone = -1
    END IF
END SUB

SUB arcDrawSay
    DIM i AS LONG, x AS SINGLE, y AS SINGLE, w AS SINGLE, h AS SINGLE, high AS SINGLE, rows AS LONG, p AS LONG, k AS SINGLE, pw AS LONG, ph AS LONG
    DIM s AS STRING, n AS LONG, shown AS LONG, q AS LONG, at AS LONG, wide AS SINGLE, row AS STRING, before AS LONG
    IF arcgSayDone THEN
        arcgSayDone = 0
        IF arcgSayN > 0 THEN arcgSayN = arcgSayN - 1
        FOR i = 1 TO arcgSayN
            arcgSayText(i) = arcgSayText(i + 1): arcgSayWho(i) = arcgSayWho(i + 1): arcgSayPic(i) = arcgSayPic(i + 1)
        NEXT
        arcgSayAt = 1: arcgSayAge = 0: arcgSayFull = 0
    END IF
    IF arcgSayN = 0 THEN EXIT SUB
    high = arcLineHigh!(arcgSayText(1) + arcgSayWho(1), 1)
    rows = 3
    IF arcgH < 120 THEN rows = 2
    h = rows * high + 8
    IF arcgSayWho(1) <> "" THEN h = h + high
    x = 3: w = arcgW - 6: y = arcgH - h - 3
    IF arcgSayTop THEN y = 3
    ' texts in a font lie over the picture: those under the box go
    arcHideWords y, y + h
    LINE (x, y)-(x + w - 1, y + h - 1), arcgSayBack, BF
    LINE (x, y)-(x + w - 1, y + h - 1), arcgSayInk, B
    x = x + 6: w = w - 12: y = y + 5
    p = 0
    IF arcgSayPic(1) <> "" THEN p = arcPicture&(arcgSayPic(1))
    IF p > 0 THEN
        k = 1
        IF arcgpH(p) > h - 8 THEN k = (h - 8) / arcgpH(p)
        IF arcgpW(p) * k > w / 3 THEN k = w / 3 / arcgpW(p)
        pw = CLNG(arcgpW(p) * k): ph = CLNG(arcgpH(p) * k)
        arcPaint p, arcFrameNow&(p, 0, 0), CLNG(x - 2), CLNG(y - 5 + (h - ph) / 2), pw, ph, 0
        x = x + pw + 4: w = w - pw - 4
    END IF
    IF arcgSayWho(1) <> "" THEN GameText x, y, arcgSayWho(1), &HFFFED64A~&: y = y + high
    s = arcWrap$(arcgSayText(1), w, 1) + CHR$(10)
    n = 0
    FOR i = 1 TO LEN(s)
        IF ASC(s, i) = 10 THEN n = n + 1
    NEXT
    arcgSayPages = (n + rows - 1) \ rows
    IF arcgSayAt > arcgSayPages THEN arcgSayAt = arcgSayPages
    p = 1
    FOR i = 1 TO (arcgSayAt - 1) * rows: p = INSTR(p, s, CHR$(10)) + 1: NEXT
    ' how many letters are to be seen
    IF arcgSaySpeed <= 0 OR arcgSayAge >= 100000000 THEN
        shown = 100000000: before = shown
    ELSE
        before = INT(arcgSayAge * arcgSaySpeed / 60)
        arcgSayAge = arcgSayAge + 1
        shown = INT(arcgSayAge * arcgSaySpeed / 60)
    END IF
    arcgSayFull = -1
    at = 0
    FOR i = 1 TO rows
        IF p > LEN(s) THEN EXIT FOR
        q = INSTR(p, s, CHR$(10))
        row = MID$(s, p, q - p)
        p = q + 1
        arcSteps row, 1
        IF at + arcgStepN <= shown THEN
            GameText x, y, row, arcgSayInk
        ELSE
            arcgSayFull = 0
            IF shown > at THEN
                wide = arcgStepX(shown - at)
                IF arcIsPlain%(row) THEN
                    GameText x, y, LEFT$(row, arcgStepAt(shown - at)), arcgSayInk
                ELSE
                    GameText x, y, row, arcgSayInk
                    arcgwPart(arcgWordN) = wide
                END IF
            END IF
        END IF
        at = at + arcgStepN
        y = y + high
    NEXT
    IF arcgSaySound <> "" AND shown > before AND before < at AND shown MOD 2 = 0 THEN GameSound arcgSaySound, .5
    ' a mark that it goes on
    IF arcgSayFull <> 0 AND (arcgFrame AND 16) <> 0 THEN
        FOR i = 0 TO 2
            LINE (arcgW - 14 + i, y - 3 + i)-(arcgW - 10 - i, y - 3 + i), arcgSayInk, BF
        NEXT
    END IF
END SUB

' Takes the texts in a font off that would lie between y1 and y2 of the window.
SUB arcHideWords (y1 AS SINGLE, y2 AS SINGLE)
    DIM i AS LONG, n AS LONG
    FOR i = 1 TO arcgWordN
        IF arcgwY(i) >= y2 OR arcgwY(i) + 9 * arcgwSize(i) <= y1 THEN
            n = n + 1
            arcgwX(n) = arcgwX(i): arcgwY(n) = arcgwY(i): arcgwText(n) = arcgwText(i)
            arcgwInk(n) = arcgwInk(i): arcgwSize(n) = arcgwSize(i): arcgwPart(n) = arcgwPart(i)
        END IF
    NEXT
    arcgWordN = n
END SUB

' How far apart the lines of a text are.
FUNCTION arcLineHigh! (text AS STRING, size AS SINGLE)
    IF arcIsPlain%(text) THEN arcLineHigh! = 12 * size ELSE arcLineHigh! = 14 * size
END FUNCTION

' Parts a text into letters with the marks that belong to them: where each ends in bytes
' and in pixels of the game, and whether a line may end after it (1 a space, 2 between two
' words or syllables).
SUB arcSteps (s AS STRING, size AS SINGLE)
    DIM p AS LONG, c AS LONG, w AS SINGLE, img AS LONG, was AS LONG, font AS LONG, k AS SINGLE, before AS LONG, x AS SINGLE, after AS LONG, bytes AS LONG, marked AS LONG
    arcgStepN = 0
    IF s = "" THEN EXIT SUB
    IF UBOUND(arcgStepAt) < LEN(s) THEN REDIM arcgStepAt(1 TO LEN(s)) AS LONG, arcgStepX(1 TO LEN(s)) AS SINGLE, arcgStepBreak(1 TO LEN(s)) AS LONG
    IF arcIsPlain%(s) THEN
        FOR p = 1 TO LEN(s)
            arcgStepAt(p) = p: arcgStepX(p) = p * CLNG(8 * size): arcgStepBreak(p) = 0
            IF ASC(s, p) = 32 THEN arcgStepBreak(p) = 1
            IF ASC(s, p) = 45 THEN arcgStepBreak(p) = 2
        NEXT
        arcgStepN = LEN(s)
        EXIT SUB
    END IF
    font = arcFontAt&(arcTextPx&(size)): k = arcScale!
    marked = INSTR(s, CHR$(226) + CHR$(128) + CHR$(139)) ' then the words are known
    img = _NEWIMAGE(1, 1, 32)
    was = _DEST
    _DEST img
    p = 1
    DO WHILE p <= LEN(s)
        c = arcChar&(s, p): bytes = arcgCpLen
        IF c > 65535 THEN c = &H25A1
        IF c >= &HE00 AND c <= &HE7F AND arcgfThai(font) >= 32 THEN _FONT arcgfThai(font) ELSE _FONT arcgfMain(font)
        IF c = &HE33 THEN w = arcAdvance&(img, &HE32) ELSE w = arcAdvance&(img, c)
        x = x + w / k
        IF arcgStepN > 0 AND (arcIsMark%(c) <> 0 OR c = &HE33) THEN
            IF c = &H200B AND arcgStepBreak(arcgStepN) <> 1 THEN arcgStepBreak(arcgStepN) = 2
        ELSE
            IF arcgStepN > 0 THEN
                after = 0
                IF p + bytes <= LEN(s) THEN after = arcChar&(s, p + bytes)
                IF arcgStepBreak(arcgStepN) = 0 AND (marked = 0 OR c < &HE00 OR c > &HE7F) THEN IF arcMayPart%(before, c, after) THEN arcgStepBreak(arcgStepN) = 2
            END IF
            arcgStepN = arcgStepN + 1
            arcgStepBreak(arcgStepN) = 0
            IF c = 32 THEN arcgStepBreak(arcgStepN) = 1
        END IF
        before = c
        p = p + bytes
        arcgStepAt(arcgStepN) = p - 1: arcgStepX(arcgStepN) = x
    LOOP
    _FONT 16
    _DEST was
    _FREEIMAGE img
END SUB

' Whether a line may end between two characters; after is the one behind them. Thai has no
' spaces between words: this finds where a syllable is sure to start. GameWords of the
' module arcadebox_thai finds the words.
FUNCTION arcMayPart% (before AS LONG, c AS LONG, after AS LONG)
    IF before = 45 THEN arcMayPart% = -1: EXIT FUNCTION
    ' Chinese and Japanese may part anywhere, but not before a sign that ends something
    IF c >= &H2E80 AND before >= &H2E80 THEN arcMayPart% = (c < &H3001 OR c > &H3002) AND c <> &HFF01 AND c <> &HFF0C AND c <> &HFF1F: EXIT FUNCTION
    IF before < &HE01 OR before > &HE4F THEN EXIT FUNCTION
    IF before >= &HE40 AND before <= &HE44 THEN EXIT FUNCTION ' a vowel that stands before its letter
    IF c >= &HE40 AND c <= &HE44 THEN arcMayPart% = -1: EXIT FUNCTION
    IF c < &HE01 OR c > &HE2E THEN EXIT FUNCTION
    IF (c = &HE23 OR c = &HE25 OR c = &HE27) AND before <= &HE2E THEN EXIT FUNCTION ' the second letter of two
    IF after = &HE30 OR after = &HE32 OR after = &HE33 OR after = &HE31 OR (after >= &HE34 AND after <= &HE39) OR after = &HE47 THEN arcMayPart% = -1
END FUNCTION

' A text with CHR$(10) where its lines end, none wider than w. The last 16 are kept.
FUNCTION arcWrap$ (text AS STRING, w AS SINGLE, size AS SINGLE)
    DIM key AS STRING, i AS LONG, p AS LONG, q AS LONG, all AS STRING, part AS STRING, from AS LONG, at AS LONG, x AS SINGLE, space AS LONG, good AS LONG, b AS LONG
    key = text + CHR$(0) + STR$(w) + STR$(size) + STR$(arcScale!) + arcgFontAsked
    FOR i = 1 TO 16
        IF arcgWrapKey(i) = key THEN arcWrap$ = arcgWrapped(i): EXIT FUNCTION
    NEXT
    p = 1
    DO
        q = p
        DO WHILE q <= LEN(text)
            IF ASC(text, q) = 124 OR ASC(text, q) = 10 THEN EXIT DO
            q = q + 1
        LOOP
        part = arcNoReturn$(MID$(text, p, q - p))
        arcSteps part, size
        from = 0: space = 0: good = 0: i = 1
        DO WHILE i <= arcgStepN
            x = 0
            IF from > 0 THEN x = arcgStepX(from)
            IF arcgStepX(i) - x > w AND i > from + 1 AND arcgStepBreak(i) <> 1 THEN
                b = i - 1
                IF good > from THEN b = good
                IF space > from THEN IF good <= from OR arcgStepX(space) - x > w * .6 THEN b = space
                at = 0
                IF from > 0 THEN at = arcgStepAt(from)
                all = all + RTRIM$(arcNoGaps$(MID$(part, at + 1, arcgStepAt(b) - at))) + CHR$(10)
                from = b: i = b
            ELSE
                IF arcgStepBreak(i) = 1 THEN space = i
                IF arcgStepBreak(i) = 2 THEN good = i
            END IF
            i = i + 1
        LOOP
        at = 0
        IF from > 0 THEN at = arcgStepAt(from)
        all = all + RTRIM$(arcNoGaps$(MID$(part, at + 1)))
        IF q > LEN(text) THEN EXIT DO
        all = all + CHR$(10)
        p = q + 1
    LOOP
    arcgWrapN = arcgWrapN MOD 16 + 1
    arcgWrapKey(arcgWrapN) = key: arcgWrapped(arcgWrapN) = all
    arcWrap$ = all
END FUNCTION

' A text without zero width spaces.
FUNCTION arcNoGaps$ (s AS STRING)
    DIM p AS LONG, t AS STRING
    t = s
    DO
        p = INSTR(t, CHR$(226) + CHR$(128) + CHR$(139))
        IF p = 0 THEN EXIT DO
        t = LEFT$(t, p - 1) + MID$(t, p + 3)
    LOOP
    arcNoGaps$ = t
END FUNCTION

' The box of a sprite, for GameDebug.
SUB arcDebugBox (s AS Sprite)
    DIM i AS LONG, x AS SINGLE, y AS SINGLE, px AS SINGLE, py AS SINGLE, a AS SINGLE, b AS SINGLE
    arcgSeen = arcgSeen + 1
    arcShape s, 1
    IF arcgaRound(1) THEN
        CIRCLE (arcgaX(1) - arcgCamX, arcgaY(1) - arcgCamY), arcgaW(1), &HFFFF40FF~&
        EXIT SUB
    END IF
    FOR i = 0 TO 4
        a = arcgaW(1): b = arcgaH(1)
        IF (i AND 3) = 1 OR (i AND 3) = 2 THEN a = -a
        IF (i AND 3) >= 2 THEN b = -b
        x = arcgaX(1) + a * arcgaCos(1) - b * arcgaSin(1) - arcgCamX: y = arcgaY(1) + a * arcgaSin(1) + b * arcgaCos(1) - arcgCamY
        IF i THEN LINE (px, py)-(x, y), &HFFFF40FF~&
        px = x: py = y
    NEXT
END SUB

SUB arcDrawDebug
    DIM s AS STRING, t AS DOUBLE
    t = TIMER(.001)
    IF arcgRateAt = 0 OR t < arcgRateAt THEN arcgRateAt = t: arcgRateN = 0
    arcgRateN = arcgRateN + 1
    IF t - arcgRateAt >= 1 THEN arcgRate = CLNG((arcgRateN - 1) / (t - arcgRateAt)): arcgRateAt = t: arcgRateN = 1
    s = _TOSTR$(arcgRate) + " fps " + _TOSTR$(arcgSeen) + " sprites " + _TOSTR$(arcgDotN + arcgSparkN) + " sparks"
    LINE (0, arcgH - 10)-(LEN(s) * 8 + 1, arcgH - 1), &HC0000000~&, BF
    arcLetterText 1, arcgH - 9, s, &HFFFF40FF~&, 1
    arcgSeenWas = arcgSeen: arcgSeen = 0
END SUB

' Writes a part of an image to a PNG file: eight bits each of red, green and blue.
SUB arcWritePng (file AS STRING, img AS LONG, x1 AS LONG, y1 AS LONG, w AS LONG, h AS LONG)
    DIM x AS LONG, y AS LONG, p AS LONG, c AS _UNSIGNED LONG, was AS LONG, f AS LONG, e AS LONG, b AS STRING
    ' bytes in an array: setting those of a long string one by one is slow
    REDIM raw(h * (w * 3 + 1) - 1) AS _UNSIGNED _BYTE
    was = _SOURCE
    _SOURCE img
    FOR y = 0 TO h - 1
        p = p + 1 ' the byte before a row: it is stored as it is
        FOR x = 0 TO w - 1
            c = POINT(x1 + x, y1 + y)
            raw(p) = _RED32(c): raw(p + 1) = _GREEN32(c): raw(p + 2) = _BLUE32(c)
            p = p + 3
        NEXT
    NEXT
    _SOURCE was
    b = CHR$(137) + "PNG" + CHR$(13) + CHR$(10) + CHR$(26) + CHR$(10)
    b = b + arcPngPart$("IHDR", arcBigEnd$(w) + arcBigEnd$(h) + CHR$(8) + CHR$(2) + STRING$(3, 0)) + arcPngPart$("IDAT", _DEFLATE$(arcBytes$(raw(), p))) + arcPngPart$("IEND", "")
    e = 0
    f = FREEFILE
    TRY
        OPEN file FOR OUTPUT AS #f: CLOSE #f
        OPEN file FOR BINARY AS #f
        PUT #f, 1, b
        CLOSE #f
    CATCH e
        CLOSE #f
    END TRY
    IF e THEN IF arcgWarn THEN arcKeepWarning "cannot write the file " + CHR$(34) + file + CHR$(34)
END SUB

' The first n bytes of an array as a text.
FUNCTION arcBytes$ (b() AS _UNSIGNED _BYTE, n AS LONG)
    DIM m AS _MEM, s AS STRING
    IF n < 1 THEN EXIT FUNCTION
    s = SPACE$(n)
    m = _MEM(b())
    _MEMGET m, m.OFFSET, s
    _MEMFREE m
    arcBytes$ = s
END FUNCTION

FUNCTION arcBigEnd$ (v AS _UNSIGNED LONG)
    arcBigEnd$ = CHR$(v \ 16777216) + CHR$((v \ 65536) AND 255) + CHR$((v \ 256) AND 255) + CHR$(v AND 255)
END FUNCTION

' A part of a PNG file: its length, its name and bytes, and their CRC-32.
FUNCTION arcPngPart$ (called$, bytes AS STRING)
    DIM i AS LONG, k AS LONG, c AS _UNSIGNED LONG, s AS STRING, t(0 TO 255) AS _UNSIGNED LONG
    FOR i = 0 TO 255
        c = i
        FOR k = 1 TO 8
            IF c AND 1 THEN c = (c \ 2) XOR &HEDB88320~& ELSE c = c \ 2
        NEXT
        t(i) = c
    NEXT
    s = called$ + bytes
    c = &HFFFFFFFF~&
    FOR i = 1 TO LEN(s)
        c = t((c XOR ASC(s, i)) AND 255) XOR (c \ 256)
    NEXT
    arcPngPart$ = arcBigEnd$(LEN(bytes)) + s + arcBigEnd$(c XOR &HFFFFFFFF~&)
END FUNCTION

'--- music that goes, sounds with a place ---

' A step of GameMusicFade, in every frame.
SUB arcFadeMusic
    DIM part AS SINGLE
    arcgFadeAt = arcgFadeAt + 1
    part = arcgFadeAt / arcgFadeLong
    IF part > 1 THEN part = 1
    IF arcgGoing > 0 THEN _SNDVOL arcgGoing, arcUnit!(arcgGoingLoud * arcgVolume * (1 - part))
    IF arcgTuneGoes THEN arcgyLoud(1) = arcgTuneLoud * (1 - part)
    IF arcgMusic > 0 THEN _SNDVOL arcgMusic, arcUnit!(arcgMusicLoud * arcgVolume * part)
    IF part >= 1 THEN arcGoingEnds
END SUB

' Ends the music that goes, and the fade with it.
SUB arcGoingEnds
    IF arcgGoing > 0 THEN
        _SNDSTOP arcgGoing
        IF arcgGoingFile THEN _SNDCLOSE arcgGoing
    END IF
    arcgGoing = 0
    IF arcgTuneGoes THEN arcgTuneGoes = 0: TuneStop
    IF arcgFadeLong > 0 AND arcgMusic > 0 THEN _SNDVOL arcgMusic, arcUnit!(arcgMusicLoud * arcgVolume)
    arcgFadeLong = 0
END SUB

' Plays a sound file on one side: a copy of its own, which is closed when it has ended.
SUB arcPlayBeside (h AS LONG, loud AS SINGLE)
    DIM i AS LONG, best AS LONG
    FOR i = 1 TO 16
        IF arcgCopies(i) > 0 THEN IF _SNDPLAYING(arcgCopies(i)) = 0 THEN _SNDCLOSE arcgCopies(i): arcgCopies(i) = 0
        IF arcgCopies(i) = 0 THEN best = i
    NEXT
    IF best = 0 THEN EXIT SUB
    arcgCopies(best) = _SNDCOPY(h)
    IF arcgCopies(best) < 1 THEN arcgCopies(best) = 0: EXIT SUB
    _SNDVOL arcgCopies(best), arcUnit!(loud)
    _SNDBAL arcgCopies(best), arcgPan
    _SNDPLAY arcgCopies(best)
END SUB

'--- chance ---

' From 0 to below 1: RND, or the numbers of RandomSeed.
FUNCTION arcRoll01#
    IF arcgRandomOn = 0 THEN arcRoll01# = RND: EXIT FUNCTION
    arcgRandomAt = arcgRandomAt * 48271# - 2147483647# * INT(arcgRandomAt * 48271# / 2147483647#)
    arcRoll01# = (arcgRandomAt - 1) / 2147483647#
END FUNCTION

FUNCTION arcNoise! (x AS DOUBLE, y AS DOUBLE, seed AS LONG)
    DIM ix AS _INTEGER64, iy AS _INTEGER64, a AS SINGLE, b AS SINGLE, u AS SINGLE, v AS SINGLE
    IF ABS(x) > 1E+09 OR ABS(y) > 1E+09 THEN EXIT FUNCTION
    ix = INT(x): iy = INT(y)
    u = x - ix: v = y - iy
    u = u * u * (3 - 2 * u): v = v * v * (3 - 2 * v)
    a = arcGrid!(ix, iy, seed): a = a + (arcGrid!(ix + 1, iy, seed) - a) * u
    b = arcGrid!(ix, iy + 1, seed): b = b + (arcGrid!(ix + 1, iy + 1, seed) - b) * u
    arcNoise! = a + (b - a) * v
END FUNCTION

' A number from 0 to 1 that belongs to a point of the grid.
FUNCTION arcGrid! (ix AS _INTEGER64, iy AS _INTEGER64, seed AS LONG)
    DIM h AS _INTEGER64
    h = (ix * 374761393 + iy * 668265263 + seed * 144269&&) AND &H7FFFFFFF
    h = ((h XOR (h \ 8192)) * 1274126177) AND &H7FFFFFFF
    h = ((h XOR (h \ 65536)) * 1103515245) AND &H7FFFFFFF
    arcGrid! = (h XOR (h \ 32768)) / 2147483647#
END FUNCTION

'--- what is kept ---

' Writes the text of a key into the file of the game, instead of the one it had.
SUB arcKeep (key AS STRING, text AS STRING)
    DIM f AS LONG, all AS STRING, row AS STRING, file AS STRING, was AS STRING, e AS LONG
    arcgTableKnown = 0
    file = arcSaveFile$(-1)
    IF file = "" THEN EXIT SUB
    was = arcSavedIn$(file)
    TRY
        IF _FILEEXISTS(was) THEN
            f = FREEFILE
            OPEN was FOR INPUT AS #f
            DO UNTIL EOF(f)
                LINE INPUT #f, row
                IF arcIsRowOf%(row, key) = 0 AND row <> "" THEN all = all + row + CHR$(10)
            LOOP
            CLOSE #f
        END IF
        f = FREEFILE
        OPEN file FOR OUTPUT AS #f
        PRINT #f, all + arcgMark + arcSaveKey$(key) + "=" + arcSaveKey$(text)
        CLOSE #f
    CATCH e
        ' a disk that cannot be written to does not stop the game
        CLOSE #f
    END TRY
END SUB

' The text of a key in the file of the game, and whether there is one.
FUNCTION arcKept$ (key AS STRING, found AS LONG)
    DIM f AS LONG, row AS STRING, file AS STRING, s AS STRING, i AS LONG, t AS STRING, e AS LONG
    found = 0
    file = arcSaveFile$(0)
    IF file = "" THEN EXIT FUNCTION
    file = arcSavedIn$(file)
    IF _FILEEXISTS(file) = 0 THEN EXIT FUNCTION
    f = FREEFILE
    TRY
        OPEN file FOR INPUT AS #f
        DO UNTIL EOF(f)
            LINE INPUT #f, row
            IF arcIsRowOf%(row, key) THEN s = MID$(row, _INSTRREV(row, "=") + 1): found = -1
        LOOP
        CLOSE #f
    CATCH e
        ' a file that cannot be read counts as none
        found = 0
        CLOSE #f
    END TRY
    IF found = 0 THEN EXIT FUNCTION
    ' the signs that arcSaveKey$ writes in another way
    DO
        i = INSTR(s, CHR$(1))
        IF i = 0 THEN EXIT DO
        t = t + LEFT$(s, i - 1)
        SELECT CASE MID$(s, i + 1, 1)
            CASE "A": t = t + CHR$(1)
            CASE "J": t = t + CHR$(10)
            CASE "M": t = t + CHR$(13)
            CASE "E": t = t + "="
        END SELECT
        s = MID$(s, i + 2)
    LOOP
    arcKept$ = t + s
END FUNCTION

' What stands before the keys of a slot in the file: no key of a program starts so.
FUNCTION arcSlotMark$ (slot AS LONG)
    IF slot > 0 THEN arcSlotMark$ = CHR$(1) + "S" + _TOSTR$(slot) + CHR$(1) + "_"
END FUNCTION

' Whether a slot has rows in the file; with drop = -1 they are taken out.
FUNCTION arcSlotRows% (slot AS LONG, drop AS LONG)
    DIM f AS LONG, row AS STRING, file AS STRING, s AS STRING, all AS STRING, mine AS LONG, e AS LONG
    IF slot < 0 THEN EXIT FUNCTION
    file = arcSaveFile$(0)
    IF file = "" THEN EXIT FUNCTION
    s = arcSavedIn$(file)
    IF _FILEEXISTS(s) = 0 THEN EXIT FUNCTION
    f = FREEFILE
    TRY
        OPEN s FOR INPUT AS #f
        s = arcSlotMark$(slot)
        DO UNTIL EOF(f)
            LINE INPUT #f, row
            IF slot > 0 THEN mine = (LEFT$(row, LEN(s)) = s) ELSE mine = (row <> "" AND (LEFT$(row, 1) <> CHR$(1) OR INSTR("AJME", MID$(row, 2, 1)) > 0))
            IF mine THEN arcSlotRows% = -1 ELSE IF row <> "" THEN all = all + row + CHR$(10)
        LOOP
        CLOSE #f
        IF drop THEN
            OPEN file FOR OUTPUT AS #f
            PRINT #f, all;
            CLOSE #f
        END IF
    CATCH e
        CLOSE #f
    END TRY
END FUNCTION

' The rows of a table of the best, "score name" with CHR$(9) between; it is read from the
' file once.
FUNCTION arcTable$ (table$)
    DIM found AS LONG, key AS STRING
    key = arcgTitle + CHR$(0) + table$
    IF arcgTableKnown = 0 OR arcgTableOf <> key THEN
        arcgMark = CHR$(1) + "H"
        arcgTableText = arcKept$(table$, found)
        arcgMark = ""
        arcgTableOf = key: arcgTableKnown = -1
    END IF
    arcTable$ = arcgTableText
END FUNCTION

FUNCTION arcTableRow$ (s AS STRING, place AS LONG)
    DIM p AS LONG, q AS LONG, i AS LONG
    IF place < 1 OR place > 10 THEN EXIT FUNCTION
    p = 1
    FOR i = 1 TO place
        q = INSTR(p, s, CHR$(10))
        IF q = 0 THEN EXIT FUNCTION
        IF i = place THEN arcTableRow$ = MID$(s, p, q - p)
        p = q + 1
    NEXT
END FUNCTION
