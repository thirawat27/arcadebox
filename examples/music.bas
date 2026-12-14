' A tune of the tracker plays while the game goes on, and sounds made from numbers play
' over it: 1 to 6 are sounds, 7 makes a new one by chance, A S D F G H J K are a piano.
' Space holds the tune, T changes it, the arrows up and down make it louder or softer,
' and F2 writes the tune and the last sound to WAV files.
'$IMPORT:'arcadebox'

Game "Music", 240, 136
GameBack GameColor("#182028")

Instrument "lead", "pulse attack .01 decay .15 sustain .6 release .15 vibrato .15 5 volume .4"
Instrument "bass", "triangle + square tune 12 mix .15 release .06 volume .5"
Instrument "chord", "saw attack .01 decay .2 sustain .3 release .1 filter 2500 volume .2"
Instrument "piano", "triangle + sine tune 12 mix .4 decay .6 sustain 0 release .2 volume .6"

' 132 beats a minute, 4 rows a beat. The channels: lead | bass | chords | drums.
' - goes on, . stops, a47 plays the chord quickly, g6 glides to the note.
TuneTempo "meadow", 132, 4
TunePattern "meadow", 1, "E5 lead | C3 bass | C4 chord 70 a47 | k / - | . | - a47 | h / G5 | C3 | - a47 | s / - | . | - a47 | h"
TunePattern "meadow", 1, "C6 | G2 | G3 a47 | k / - | . | - a47 | h / - | G2 | - a47 | s / B5 | . | - a47 | h"
TunePattern "meadow", 1, "A5 | A2 | A3 a37 | k / - | . | - a37 | k / G5 | A2 | - a37 | s / - | . | - a37 | h"
TunePattern "meadow", 1, "E5 | F2 | F3 a47 | k / - | . | - a47 | h / - | G2 | G3 a47 | s / . | . | - a47 | s"
TunePattern "meadow", 2, "F5 | F2 | F3 a47 | k / - | . | - a47 | h / A5 | F2 | - a47 | s / - | . | - a47 | h"
TunePattern "meadow", 2, "C6 | E2 | C4 a47 | k / - | . | - a47 | h / B5 | E2 | - a47 | s / A5 | . | - a47 | h"
TunePattern "meadow", 2, "G5 | D2 | D3 a37 | k / - | . | - a37 | k / E5 | G2 | G3 a47 | s / D5 | . | - a47 | h"
TunePattern "meadow", 2, "D5 | G2 | - a47 | k / C5 g6 | . | - a47 | k / - | C3 | C4 a47 | s / . | . | . | s"
TuneOrder "meadow", "1 2 1 2"

' the same can be written in MML, a channel for every part between commas
TuneMML "theme", "t140 @lead o5 l8 e g >c4 <b a g4 e d e f e d c2, @bass o3 l4 c g a e f c g c"

' sounds made from numbers, which GameSound plays instead of its own of the same name
FOR i = 1 TO 6
    SoundMake Kind$(i), Kind$(i)
NEXT
tune$ = "meadow": loud = .6: seed = 0: last$ = "coin"
TunePlay tune$, loud

DO WHILE GameOpen
    FOR i = 1 TO 6
        IF KeyPressed(_TOSTR$(i)) THEN last$ = Kind$(i): GameSound last$
    NEXT
    IF KeyPressed("7") THEN
        seed = seed + 1
        SoundMake "chance", "random", seed
        last$ = "chance": GameSound last$
    END IF
    FOR i = 1 TO 8
        IF KeyPressed(MID$("asdfghjk", i, 1)) THEN SynthNote 1, MID$("C4D4E4F4G4A4B4C5", i * 2 - 1, 2), "piano"
    NEXT
    IF KeyPressed("space") THEN TunePause TunePlaying
    IF KeyPressed("t") THEN
        IF tune$ = "meadow" THEN tune$ = "theme" ELSE tune$ = "meadow"
        TunePlay tune$, loud
    END IF
    IF KeyPressed("arrowup") AND loud < 1 THEN loud = loud + .1: TuneVolume loud
    IF KeyPressed("arrowdown") AND loud > 0 THEN loud = loud - .1: TuneVolume loud
    IF KeyPressed("f2") THEN
        TuneSave tune$, tune$ + ".wav"
        SoundSave last$, last$ + ".wav"
        PopText 120, 70, "saved " + tune$ + ".wav and " + last$ + ".wav", GameColor("yellow")
    END IF

    CenterText 6, "MUSIC", GameColor("yellow"), 2
    IF TunePlaying THEN s$ = "plays" ELSE s$ = "held"
    CenterText 26, tune$ + " " + s$ + ", volume" + STR$(CINT(loud * 10))
    ' the words of the last sound
    words$ = last$ + ": " + InstrumentText$(last$)
    y = 40
    DO WHILE words$ <> "" AND y < 80
        n = 29
        IF LEN(words$) > n THEN
            DO WHILE n > 1 AND MID$(words$, n + 1, 1) <> " ": n = n - 1: LOOP
        END IF
        GameText 4, y, LEFT$(words$, n), GameColor("silver")
        words$ = LTRIM$(MID$(words$, n + 1))
        y = y + 9
    LOOP
    ' the piano
    FOR i = 1 TO 8
        IF KeyHeld(MID$("asdfghjk", i, 1)) THEN ink~& = GameColor("yellow") ELSE ink~& = GameColor("white")
        GameBox 40 + i * 18, 86, 16, 26, ink~&
        GameText 45 + i * 18, 102, UCASE$(MID$("asdfghjk", i, 1)), GameColor("dark grey")
    NEXT
    CenterText 118, "1-6 sound  7 new  SPACE T F2", GameColor("grey")
    CenterText 127, "A-K piano  ARROWS volume", GameColor("grey")
LOOP
SYSTEM

FUNCTION Kind$ (i AS LONG)
    Kind$ = RTRIM$(MID$("jump     coin     laser    explosionhit      powerup  ", i * 9 - 8, 9))
END FUNCTION
