' A tune in MML that starts again as it started, a tune file with the mark of UTF-8,
' and the numbers patterns may have.
'$IMPORT:'arcadebox'
$CONSOLE
TuneMML "loop", "t120 c4 d4 v5 @saw t60 e4 f4, o3 c1"
Rows arcTuneAt&("loop", 0), 8
' the start of a tune without t is 120 beats, and TuneTempo still changes a tune that
' keeps its tempo
TuneMML "later", "c4 t240 d4"
Rows arcTuneAt&("later", 0), 4
TuneMML "steady", "t100 c4 d4": TuneTempo "steady", 200, 1
Rows arcTuneAt&("steady", 0), 3

OPEN "arcadebox_loops.txt" FOR OUTPUT AS #1
PRINT #1, CHR$(239) + CHR$(187) + CHR$(191) + "tempo 60": PRINT #1, "C4 / D4": CLOSE #1
f = TuneFile("file", "arcadebox_loops.txt"): KILL "arcadebox_loops.txt"
u = arcTuneAt&("file", 0)
_ECHO "file" + STR$(arcguTempo(u)) + STR$(arcgqRows(arcPatternAt&(u, 1, 0)))

TunePattern "high", 32767, "C4": TunePattern "high", 32768, "C4": TunePattern "high", 70000, "C4"
TuneOrder "high", "32767 40000 0 70000 32767"
u = arcTuneAt&("high", 0)
_ECHO "patterns" + STR$(arcPatternAt&(u, 32767, 0) > 0) + STR$(arcPatternAt&(u, 32768, 0)) + STR$(arcPatternAt&(u, 70000, 0)) + " order" + STR$(LEN(arcguOrder(u)) \ 2)
SYSTEM

' What plays on the first channel in the first n rows, on the player of WAV files.
SUB Rows (u AS LONG, n AS LONG)
    DIM i AS LONG, r AS LONG, s AS STRING
    arcgyRate(2) = 44100: arcTuneStart 2, u, -1
    FOR i = 1 TO n
        r = arcgyRow(2): arcTuneRow 2
        s = s + STR$(r) + ":" + _TOSTR$(CLNG(arcgyTempo(2))) + " " + arcgeName(arcgmIns(33)) + STR$(CLNG(arcgmVol(33) * 100)) + ","
    NEXT
    arcSilence 2
    _ECHO arcguName(u) + s
END SUB
