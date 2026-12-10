' Songs: how notes are read, when each of them sounds, and the music that plays.
'$IMPORT:'arcadebox'
$CONSOLE
Game "songs", 120, 60

' what, key and length of every note
ReadNotes "C4 E G#4 Bb3 - . b"
ReadNotes "c5:2 d:.5 - : 3 .:4|k.s.H:2.,K"
ReadNotes "C4E4G4 B#3 Cb5 A9 ?x C4: C4:999 C4:0 R C"
ReadNotes ""
_ECHO "long" + STR$(arcTrackLong#("C4 - . E4:2 C4:.5")) + STR$(arcTrackLong#(" | "))

' 120 beats a minute: a note is a quarter of a second, 11025 samples
SongTrack "time", "square", "A4 . A5 - . . . ."
_ECHO "samples" + STR$(arcMixSong&(1, 120)) + STR$(arcMixSong&(1, 60)) + STR$(arcMixSong&(1, 240))
n = arcMixSong&(1, 120)
Sounding n
_ECHO "waves" + STR$(Waves(0, 11024)) + STR$(Waves(22050, 44099))
' at a tempo that does not divide evenly the last note is still where it belongs
SongClear "time"
SongTrack "time", "triangle", ".:64 .:64 .:64 A4"
n = arcMixSong&(1, 133)
Sounding n
_ECHO "should start" + STR$(CLNG(192 * 30000 / 133))
' a short track starts again until the longest has ended, and a hold may start it
SongClear "time"
SongTrack "time", "drums", "k ."
SongTrack "time", "sine", ".:5"
n = arcMixSong&(1, 120)
Sounding n
FOR i = 1 TO 6
    SongClear "time"
    SongTrack "time", MID$("square  pulse   trianglesine    noise   what?   ", i * 8 - 7, 8), "A4 A4 -"
    n = arcMixSong&(1, 120)
    _ECHO "wave" + STR$(i) + STR$(n) + STR$(Loudest(n) > .1 AND Loudest(n) <= .5)
NEXT
SongClear "time": SongTrack "time", "sine", "C0:64 C0:64 C0:64 C0:64 C0:64 C0:64"
_ECHO "longest" + STR$(arcMixSong&(1, 20))
SongClear "time"
_ECHO "cleared" + STR$(arcMixSong&(1, 120)) + STR$(arcgTrackN)

SongTrack "level", "square", "C5 E5 G5 -"
SongTrack "level", "drums", "k h", .5
SongTrack "win", "pulse", "C6:.5"
SongTrack "nothing", "square", "| |"
DO WHILE GameOpen
    SELECT CASE GameFrame
        CASE 1
            GameSong "nothing": GameSong "no such song"
            _ECHO "silent" + STR$(arcgMusic)
            GameSong "level", 120
            h = arcgMusic
            _ECHO "plays" + STR$(_SNDPLAYING(h)) + STR$(_SNDLEN(h))
        CASE 20
            GameSong "level", 120, .3: GameVolume .5
            _ECHO "goes on" + STR$(arcgMusic = h) + STR$(_SNDGETPOS(h) > 0)
            GameSound "coin"
            GameMusic "no-such-file.ogg"
            _ECHO "a file instead" + STR$(arcgMusic) + STR$(_SNDPLAYING(h))
            GameSong "level", 120
            _ECHO "kept" + STR$(arcgMusic = h)
            GameSong "level", 1E+9
            _ECHO "fastest" + STR$(_SNDLEN(arcgMusic))
            GameSong "level", -5, 99
            _ECHO "slowest" + STR$(_SNDLEN(arcgMusic))
            SongTrack "level", "sine", "C3"
            _ECHO "changed" + STR$(arcgMusic)
            GameSong "win", 600, 1, 0
        CASE 70
            _ECHO "once" + STR$(_SNDPLAYING(arcgMusic))
            GameSong "win", 20
            GameMusicOff
            _ECHO "off" + STR$(arcgMusic)
            FOR i = 1 TO 300: SongTrack "song" + STR$(i MOD 50), "square", "C": NEXT
            _ECHO "full" + STR$(arcgSongN) + STR$(arcgTrackN)
            GameClose
    END SELECT
LOOP
SYSTEM

SUB ReadNotes (s AS STRING)
    DIM p AS LONG, octave AS LONG, what AS LONG, tone AS LONG, steps AS SINGLE, row AS STRING
    p = 1: octave = 4
    DO WHILE arcNextNote%(s, p, octave, what, tone, steps)
        row = row + " " + MID$(".n-ksh", what + 1, 1)
        IF what = 1 THEN row = row + _TOSTR$(tone)
        IF steps <> 1 THEN row = row + ":" + _TOSTR$(steps)
    LOOP
    _ECHO "notes" + row
END SUB

' Where it sounds in the first n samples, in milliseconds: from, to, and again
' after a silence.
SUB Sounding (n AS LONG)
    DIM i AS LONG, from AS LONG, last AS LONG, row AS STRING
    from = -1
    FOR i = 0 TO n - 1
        IF ABS(arcgMix(i)) > .0001 THEN
            IF from >= 0 AND i - last > 1000 THEN row = row + Span$(from, last): from = -1
            IF from < 0 THEN from = i
            last = i
        END IF
    NEXT
    _ECHO "sounds" + row + Span$(from, last) + " of" + STR$(CLNG(n / 44.1))
END SUB

FUNCTION Span$ (from AS LONG, last AS LONG)
    Span$ = STR$(CLNG(from / 44.1)) + " to" + STR$(CLNG(last / 44.1)) + ","
END FUNCTION

' How many times the wave goes up through 0.
FUNCTION Waves& (from AS LONG, last AS LONG)
    DIM i AS LONG, n AS LONG
    FOR i = from + 1 TO last
        IF arcgMix(i - 1) <= 0 AND arcgMix(i) > 0 THEN n = n + 1
    NEXT
    Waves& = n
END FUNCTION

FUNCTION Loudest! (n AS LONG)
    DIM i AS LONG, v AS SINGLE
    FOR i = 0 TO n - 1
        IF ABS(arcgMix(i)) > v THEN v = ABS(arcgMix(i))
    NEXT
    Loudest! = v
END FUNCTION
