' The synthesizer: instruments as words, the waves, the envelope, what moves the pitch,
' the sounds of SoundMake, and the WAV files of SoundSave, read back sample by sample.
'$IMPORT:'arcadebox'
$CONSOLE
REDIM SHARED w(0) AS INTEGER

Instrument "lead", "PULSE + saw tune -12 mix .5 attack .01 vibrato .3 arp 0 4 7 arpspeed 30 filter 3000 note C5 length 1 what 9"
_ECHO "lead: " + InstrumentText$("lead")
Instrument "lead", "triangle sustain .25 release 2 jump -12 .5 repeat 1 sweep .1 slide -3.5 curve 1 lowest 20 volume .8 note 60.5"
_ECHO "lead: " + InstrumentText$("LEAD")
Instrument "plain", ""
_ECHO "plain: " + InstrumentText$("plain") + " | kick: " + InstrumentText$("kick") + " | none: [" + InstrumentText$("none") + "]"

' A4 is 440 waves a second: 440 times up through 0 in 44100 samples
Instrument "a4", "square attack 0 release 0 volume .5 length 1"
n = Saved("a4")
_ECHO "a4" + STR$(n) + STR$(Ups(1, n)) + STR$(w(1)) + STR$(w(51)) + STR$(Highest(1, n)) + STR$(Lowest(1, n)) + STR$(Positive(1, n)) + STR$(Hz(1, n))
_ECHO "a4 file" + STR$(Checksum("synth.wav"))
FOR k = 1 TO 4
    Instrument "a4", RTRIM$(MID$("sine    triangleSaw     noise   ", k * 8 - 7, 8)) + " attack 0 release 0 volume 1 length 1"
    n = Saved("a4")
    _ECHO InstrumentText$("a4") + STR$(n) + STR$(Ups(1, n)) + STR$(Highest(1, n) > 32000)
NEXT
Instrument "a4", "noise attack 0 release 0 volume .5 length .5": n = Saved("a4"): _ECHO "noise" + STR$(Positive(1, n)) + STR$(Highest(1, n))
Instrument "a4", "square duty .25 attack 0 release 0 length .5": n = Saved("a4"): _ECHO "duty" + STR$(Positive(1, n)) + STR$(Hz(1, n))
Instrument "a4", "square tune 12 attack 0 release 0 length .5": n = Saved("a4"): _ECHO "tune" + STR$(Hz(1, n))
Instrument "a4", "square note C5 attack 0 release 0 length .5": n = Saved("a4"): _ECHO "c5" + STR$(Hz(1, n))
Instrument "a4", "square note 57 attack 0 release 0 length .5": n = Saved("a4"): _ECHO "a3" + STR$(Hz(1, n))

' the envelope: up in .1 seconds, down to half in .1, held until .5, gone at .7
Instrument "env", "sine attack .1 decay .1 sustain .5 release .2 volume 1 length .5"
n = Saved("env")
_ECHO "envelope" + STR$(n) + " " + Level$(5) + Level$(10) + Level$(15) + Level$(30) + Level$(45) + Level$(55) + Level$(60) + Level$(69)
Instrument "env", "sine attack 0 decay .2 sustain 0 release 1 length 9"
_ECHO "decays" + STR$(Saved("env"))

' what moves the pitch
Instrument "m", "square slide 12 attack 0 release 0 length 1"
n = Saved("m"): _ECHO "slide" + STR$(Hz(100, 2200)) + STR$(Hz(41900, 44100))
Instrument "m", "square arp 0 12 7 arpspeed 10 attack 0 release 0 length .3"
n = Saved("m"): _ECHO "arp" + STR$(Hz(300, 4300)) + STR$(Hz(4700, 8700)) + STR$(Hz(9100, 13100))
Instrument "m", "square jump 12 .1 repeat .2 attack 0 release 0 length .4"
n = Saved("m"): _ECHO "jump" + STR$(Hz(300, 4300)) + STR$(Hz(4700, 8700)) + STR$(Hz(9100, 13100)) + STR$(Hz(13500, 17500))
Instrument "m", "sine vibrato 1 5 attack 0 release 0 length .4"
n = Saved("m"): f1 = Hz(1765, 2645): f2 = Hz(6175, 7055)
_ECHO "vibrato" + STR$(f1 > 458 AND f1 < 470) + STR$(f2 > 410 AND f2 < 422) + STR$(Ups(1, n) > 170 AND Ups(1, n) < 182)
Instrument "m", "saw slide -24 lowest 220 attack 0 release 0 length 9"
n = Saved("m"): _ECHO "lowest" + STR$(n > 22000 AND n < 22200)
Instrument "m", "square sweep -.8 attack 0 release 0 length .5"
n = Saved("m"): _ECHO "sweep" + STR$(Positive(1, 2205) > 1000) + STR$(Positive(19845, 22050) < 400)
Instrument "m", "square attack 0 release 0 length .5"
n = Saved("m"): a = Loudness(1, n)
Instrument "m", "square filter 300 attack 0 release 0 length .5"
n = Saved("m"): _ECHO "filter" + STR$(Loudness(1, n) < a * .6) + STR$(Ups(1, n))

' sounds made from a seed: seed 0 is the plain one, a seed always gives the same
FOR k = 1 TO 7
    kind$ = RTRIM$(MID$("jump     coin     laser    explosionhit      powerup  random   ", k * 9 - 8, 9))
    SoundMake "fx", kind$
    n = Saved("fx")
    _ECHO kind$ + STR$(n) + STR$(Highest(1, n) > 3000) + ": " + InstrumentText$("fx")
NEXT
SoundMake "fx", "coin", 5: a$ = InstrumentText$("fx"): n = Saved("fx"): c = Checksum("synth.wav")
SoundMake "fx", "COIN", 5: n = Saved("fx")
_ECHO "seed 5: " + a$
_ECHO "again" + STR$(InstrumentText$("fx") = a$) + STR$(Checksum("synth.wav") = c)
SoundMake "fx", "coin", 6: _ECHO "seed 6 " + STR$(InstrumentText$("fx") <> a$)
SoundMake "fx", "laser", 123456789: _ECHO "seed 123456789: " + InstrumentText$("fx")
SoundMake "fx", "anything", -42: _ECHO "seed -42: " + InstrumentText$("fx")
_ECHO "made" + STR$(arcMadeAt&("fx") > 0) + STR$(arcMadeAt&("kick")) + STR$(arcMadeAt&("coin"))
KILL "synth.wav"

' notes played now, on channels
SynthNote 1, "A4", "lead": SynthNote 2, "60": SynthNote 3, "C#5", "", -1: SynthNote 9, "A4": SynthNote 4, "what"
_ECHO "channels" + STR$(arcgmOn(1)) + STR$(arcgmKey(1)) + STR$(arcgmKey(2)) + STR$(arcgmKey(3)) + STR$(arcgmGate(3)) + STR$(arcgmOn(4))
_ECHO "instruments " + arcgeName(arcgmIns(1)) + " " + arcgeName(arcgmIns(2))
SynthNote 1, "B4": _ECHO "same instrument " + arcgeName(arcgmIns(1)) + STR$(arcgmKey(1))
SynthOff 3: _ECHO "off" + STR$(arcgmRel(3) >= 0) + STR$(arcgmRel(1) >= 0)
SynthOff: _ECHO "all off" + STR$(arcgmRel(1) >= 0) + STR$(arcgmRel(2) >= 0)
SYSTEM

' Saves a sound as synth.wav and reads its samples into w(); gives how many there are.
FUNCTION Saved& (s AS STRING)
    DIM h AS STRING, n AS LONG
    SoundSave s, "synth.wav"
    OPEN "synth.wav" FOR BINARY AS #1
    h = SPACE$(44)
    GET #1, 1, h
    n = CVL(MID$(h, 41, 4)) \ 2
    IF LEFT$(h, 4) <> "RIFF" OR MID$(h, 9, 8) <> "WAVEfmt " OR CVL(MID$(h, 5, 4)) <> 36 + 2 * n OR LOF(1) <> 44 + 2 * n THEN _ECHO "not a WAV file"
    IF CVI(MID$(h, 21, 2)) <> 1 OR CVI(MID$(h, 23, 2)) <> 1 OR CVL(MID$(h, 25, 4)) <> 44100 OR CVL(MID$(h, 29, 4)) <> 88200 OR CVI(MID$(h, 35, 2)) <> 16 THEN _ECHO "not 16 bits, one channel, 44100"
    REDIM w(1 TO n + 1) AS INTEGER
    IF n > 0 THEN GET #1, 45, w()
    w(n + 1) = 0
    CLOSE #1
    Saved& = n
END FUNCTION

FUNCTION Ups& (from AS LONG, upto AS LONG)
    DIM i AS LONG, n AS LONG
    FOR i = from + 1 TO upto
        IF w(i - 1) <= 0 AND w(i) > 0 THEN n = n + 1
    NEXT
    Ups& = n
END FUNCTION

' The pitch between two samples: from the first to the last time up through 0.
FUNCTION Hz& (from AS LONG, upto AS LONG)
    DIM i AS LONG, n AS LONG, first AS LONG, last AS LONG
    FOR i = from + 1 TO upto
        IF w(i - 1) <= 0 AND w(i) > 0 THEN
            IF n = 0 THEN first = i
            last = i: n = n + 1
        END IF
    NEXT
    IF n > 1 THEN Hz& = CLNG(44100 * (n - 1) / (last - first))
END FUNCTION

FUNCTION Highest& (from AS LONG, upto AS LONG)
    DIM i AS LONG, v AS LONG
    v = -32768
    FOR i = from TO upto
        IF w(i) > v THEN v = w(i)
    NEXT
    Highest& = v
END FUNCTION

FUNCTION Lowest& (from AS LONG, upto AS LONG)
    DIM i AS LONG, v AS LONG
    v = 32767
    FOR i = from TO upto
        IF w(i) < v THEN v = w(i)
    NEXT
    Lowest& = v
END FUNCTION

FUNCTION Positive& (from AS LONG, upto AS LONG)
    DIM i AS LONG, n AS LONG
    FOR i = from TO upto
        IF w(i) > 0 THEN n = n + 1
    NEXT
    Positive& = n
END FUNCTION

FUNCTION Loudness# (from AS LONG, upto AS LONG)
    DIM i AS LONG, v AS DOUBLE
    FOR i = from TO upto
        v = v + ABS(w(i))
    NEXT
    Loudness# = v / (upto - from + 1)
END FUNCTION

' How loud the sound is in the tenth of a tenth of a second k, as part of the loudest.
FUNCTION Level$ (k AS LONG)
    DIM i AS LONG, v AS LONG
    FOR i = k * 441 + 1 TO k * 441 + 441
        IF ABS(w(i)) > v THEN v = ABS(w(i))
    NEXT
    Level$ = " " + _TOSTR$(CLNG(v / 327.67))
END FUNCTION

' The bytes of a file added up, each times its place.
FUNCTION Checksum# (file AS STRING)
    DIM s AS STRING, i AS LONG, v AS DOUBLE
    OPEN file FOR BINARY AS #1
    s = SPACE$(LOF(1))
    GET #1, 1, s
    CLOSE #1
    FOR i = 1 TO LEN(s)
        v = v + ASC(s, i) * (i MOD 1000)
    NEXT
    Checksum# = v
END FUNCTION
