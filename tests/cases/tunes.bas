' Tunes of the tracker: rows of channels, volumes, effects, the order and its loop, tunes
' as text and as MML, the WAV files of TuneSave read back, and a tune that plays while
' the game goes on.
'$IMPORT:'arcadebox'
$CONSOLE
REDIM SHARED w(0) AS INTEGER

' four channels that start one row after the other. 120 beats a minute and 4 rows a
' beat: a row is 5512.5 samples. A square of volume .125 is 4096 at its top.
Instrument "flat", "square attack 0 release 0 volume .125"
TunePattern "four", 1, "A4 flat | | | "
TunePattern "four", 1, "- | E5 flat / - | - | C#5 flat / - | - | - | A5 flat"
TunePattern "four", 1, ". | - | - | - / . | . | - | 50 / . | . | . | ."
u = arcTuneAt&("four", 0)
n = Saved("four")
FOR r = 0 TO 6: tops$ = tops$ + STR$(Highest(Row(r, 5512.5) + 1, Row(r + 1, 5512.5))): NEXT
_ECHO "four" + STR$(n) + STR$(Row(7, 5512.5)) + " tops" + tops$ + " channels" + STR$(arcguChans(u)) + " rows" + STR$(arcgqRows(1))
_ECHO "pitch" + STR$(Hz(100, 5500)) + STR$(Ups(1, 5512))

' the effects of a row, at 60 beats a minute and a row a beat: a row is a second
TuneTempo "fx", 60, 1
TunePattern "fx", 1, "A4 flat 100 u12 / - . . d12 / A4 . . a47 / A4 . . v10 / E4 / A4 . . g12 / ."
n = Saved("fx")
_ECHO "fx" + STR$(n) + " up" + STR$(Hz(100, 2200)) + STR$(Hz(41900, 44100)) + " down" + STR$(Hz(44200, 46300)) + STR$(Hz(86000, 88200))
a = Ups(88201, 132300): b = Ups(132301, 176400)
_ECHO "arpeggio" + STR$(a > 545 AND a < 558) + " vibrato" + STR$(b > 434 AND b < 446) + " e4" + STR$(Hz(176500, 220400))
_ECHO "glide" + STR$(Hz(220600, 222600)) + STR$(Hz(240000, 264500)) + " silent" + STR$(Highest(264601, 308700)) + STR$(Lowest(264601, 308700))

' the order: drums, a tempo of 240 from a row on, and a jump back, which ends a tune that
' plays once. Without an instrument a channel is a square.
TunePattern "order", 1, "C4"
TunePattern "order", 2, "k / s / h"
TunePattern "order", 3, "E4 . . t240 / G4 / C5 . . j2"
TuneOrder "order", "1 2 3 1"
n = Saved("order")
_ECHO "order" + STR$(n) + STR$(Hz(200, 5400)) + " drums" + STR$(Highest(5514, 11025) > 5000) + STR$(Highest(11026, 16538) > 5000) + STR$(Highest(16539, 22050) > 3000)
_ECHO "faster" + STR$(Hz(22200, 24800)) + STR$(Hz(24900, 27500)) + STR$(Hz(27700, 30300)) + " dies away" + STR$(Highest(30320, 30400)) + STR$(Highest(32300, 32524))
' played again and again it goes back to place 2 of the order
u = arcTuneAt&("order", 0)
arcgyRate(2) = 44100: arcTuneStart 2, u, -1
was = arcgyPos(2): places$ = STR$(was)
FOR i = 1 TO 80000
    x = arcMixOne!(2)
    IF arcgyPos(2) <> was THEN was = arcgyPos(2): places$ = places$ + STR$(was)
NEXT
arcSilence 2
' with the loop at 0 it ends all the same
TuneOrder "four", "1", 0
arcTuneStart 2, arcTuneAt&("four", 0), -1
FOR i = 1 TO 38588: x = arcMixOne!(2): NEXT
a = arcgyOn(2): x = arcMixOne!(2)
_ECHO "places" + places$ + " loop 0" + STR$(a) + STR$(arcgyOn(2))
arcSilence 2

' a tune as text, with the line ends of Windows
t$ = "' bass and drums" + CHR$(13) + CHR$(10) + "tempo 150 2" + CHR$(10) + "instrument bass triangle release 0 volume .5" + CHR$(10)
t$ = t$ + "pattern 2" + CHR$(10) + "C3 bass | k" + CHR$(10) + "- | h / G2 | s" + CHR$(10) + CHR$(10) + "pattern 1" + CHR$(10)
t$ = t$ + "  C4 | . | . / ." + CHR$(10) + "order 1 2 2" + CHR$(10) + "loop 2"
TuneLoad "text", t$
u = arcTuneAt&("text", 0)
_ECHO "text" + STR$(arcguTempo(u)) + STR$(arcguSpeed(u)) + STR$(LEN(arcguOrder(u)) \ 2) + STR$(arcguLoop(u)) + STR$(arcguChans(u)) + " " + InstrumentText$("bass")
n = Saved("text"): c = Checksum("tunes.wav")
_ECHO "text" + STR$(n) + STR$(Hz(200, 8700)) + STR$(Hz(28800, 35280)) + STR$(Hz(55000, 61700)) + " drums" + STR$(Highest(17641, 18000) > 10000) + STR$(Highest(35281, 36000) > 5000)
OPEN "arcadebox_tune.txt" FOR OUTPUT AS #1: PRINT #1, t$: CLOSE #1
_ECHO "file" + STR$(TuneFile("file", "arcadebox_tune.txt")) + STR$(TuneFile("lost", "no-such-file.txt"))
KILL "arcadebox_tune.txt"
n = Saved("file"): _ECHO "same" + STR$(Checksum("tunes.wav") = c)
TuneClear "file": _ECHO "cleared" + STR$(arcOrderOf$(arcTuneAt&("file", 0)) = "") + STR$(arcgPatN)

' MML: eight eighths at 120 are 2 rows a beat, 11025 samples each
TuneMML "scale", "t120 o4 l8 cdefgab>c"
u = arcTuneAt&("scale", 0)
n = Saved("scale")
FOR k = 0 TO 7: pitches$ = pitches$ + STR$(Hz(k * 11025 + 300, k * 11025 + 10800)): NEXT
_ECHO "scale" + STR$(n) + STR$(arcguTempo(u)) + STR$(arcguSpeed(u)) + STR$(arcgqRows(arcPatternAt&(u, 1, 0))) + " hz" + pitches$
' points, a sixteenth, a silence, a tie, octaves, a volume, an instrument and two channels
TuneMML "more", "T100 L4 c8. d16 r8 e&e g2 , O3 v8 @bass c1"
u = arcTuneAt&("more", 0): q = arcPatternAt&(u, 1, 0)
_ECHO "more" + STR$(arcguTempo(u)) + STR$(arcguSpeed(u)) + STR$(arcgqRows(q)) + STR$(arcguChans(u)) + " notes" + Cells$(q, 1) + " |" + Cells$(q, 2)
_ECHO "bass" + STR$(CVI(MID$(arcgqCells(q), 3, 2)) = 0) + STR$(arcgeName(CVI(MID$(arcgqCells(q), 15, 2))) = "bass") + STR$(CVI(MID$(arcgqCells(q), 17, 2)))
n = Saved("more"): _ECHO "more" + STR$(n) + STR$(Hz(29000, 39000)) + STR$(Hz(106000, 145000))
TuneMML "tempo", "l4 c t240 c"
n = Saved("tempo"): _ECHO "tempo" + STR$(n)
TuneMML "nothing", "": TuneMML "rest", "r1"
_ECHO "nothing" + STR$(arcOrderOf$(arcTuneAt&("nothing", 0)) = "") + STR$(Saved("nothing")) + STR$(Saved("rest")) + STR$(Saved("no such tune"))
IF _FILEEXISTS("tunes.wav") THEN KILL "tunes.wav"

' a tune plays while the game goes on, a little in every frame
Game "tunes", 64, 48
TuneMML "short", "t240 l16 c e g"
DO WHILE GameOpen
    SELECT CASE GameFrame
        CASE 1
            TunePlay "short", .5, 0
            _ECHO "plays" + STR$(TunePlaying) + STR$(arcgyLoud(1))
            TunePause: _ECHO "paused" + STR$(TunePlaying)
            TunePause 0: TuneVolume 2: _ECHO "goes on" + STR$(TunePlaying) + STR$(arcgyLoud(1))
        CASE 90
            _ECHO "once" + STR$(TunePlaying)
            TunePlay "four": _ECHO "again" + STR$(TunePlaying) + STR$(arcgyAgain(1))
            GameMusic "no-such-file.ogg": _ECHO "music instead" + STR$(TunePlaying)
            TunePlay "four": GameMusicOff: _ECHO "music off" + STR$(TunePlaying)
            TunePlay "four": TuneStop: _ECHO "stopped" + STR$(TunePlaying)
            TunePlay "no such tune": _ECHO "no tune" + STR$(TunePlaying)
            SoundMake "zap", "laser": GameSound "zap": GameSound "zap", .5: GameSound "coin"
            FOR v = 17 TO 24: count = count - arcgmOn(v): NEXT
            _ECHO "sounds" + STR$(count) + " " + arcgeName(arcgmIns(17)) + STR$(arcgmVol(18))
            GameClose
    END SELECT
LOOP
SYSTEM

' Where row r starts, in samples.
FUNCTION Row& (r AS LONG, each AS DOUBLE)
    Row& = -INT(-r * each)
END FUNCTION

' The notes of a channel of pattern q: n and its key, . a stop, t a tempo.
FUNCTION Cells$ (q AS LONG, ch AS LONG)
    DIM r AS LONG, at AS LONG, s AS STRING, v AS LONG
    FOR r = 0 TO arcgqRows(q) - 1
        at = (r * 8 + ch - 1) * 12 + 1
        v = CVI(MID$(arcgqCells(q), at, 2))
        IF v > 0 THEN s = s + STR$(r) + ":" + _TOSTR$(v)
        IF v = -1 THEN s = s + STR$(r) + ":."
    NEXT
    Cells$ = s
END FUNCTION

' Saves a tune as tunes.wav and reads its samples into w(); gives how many there are.
FUNCTION Saved& (s AS STRING)
    DIM h AS STRING, n AS LONG
    IF _FILEEXISTS("tunes.wav") THEN KILL "tunes.wav"
    TuneSave s, "tunes.wav", 1
    IF _FILEEXISTS("tunes.wav") = 0 THEN Saved& = -1: EXIT FUNCTION
    OPEN "tunes.wav" FOR BINARY AS #1
    h = SPACE$(44)
    GET #1, 1, h
    n = CVL(MID$(h, 41, 4)) \ 2
    IF LEFT$(h, 4) <> "RIFF" OR CVL(MID$(h, 5, 4)) <> 36 + 2 * n OR LOF(1) <> 44 + 2 * n OR CVL(MID$(h, 25, 4)) <> 44100 THEN _ECHO "not a WAV file"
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
