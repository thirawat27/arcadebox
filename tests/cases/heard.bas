' Sounds with a place and music that goes over into other music. Nothing is heard here:
' the two sides are read before they go to the sound card.
'$IMPORT:'arcadebox'
$CONSOLE
Game "heard", 100, 60
CameraAt 50, 30
IF GameOpen THEN GameSoundAt "coin", 100, 30
_ECHO "right" + STR$(CLNG(arcgvPan(Voice&) * 100)) + STR$(arcgPan) + STR$(arcgPanned)
Quiet: GameSoundAt "coin", 0, 30: _ECHO "left" + STR$(CLNG(arcgvPan(Voice&) * 100))
near! = 0
Quiet: GameSoundAt "coin", 50, 30: near! = arcgvLoud(Voice&): _ECHO "middle" + STR$(arcgvPan(Voice&))
Quiet: GameSoundAt "coin", 150, 30: _ECHO "outside" + STR$(CLNG(100 * arcgvLoud(Voice&) / near!))
Quiet: GameSoundAt "coin", 5000, 30: _ECHO "far" + STR$(Voice&)
Quiet: GameSound "coin": _ECHO "as ever" + STR$(arcgvPan(Voice&))

' two songs: one goes down while the other comes up
SongTrack "one", "square", "c4 d4 e4 f4": SongTrack "two", "sine", "g4 a4"
GameSong "one", 120, .5
FOR i = 1 TO 5: ok = GameOpen: NEXT
first = arcgMusic
GameMusicFade "two", 20, .8
_ECHO "starts" + STR$(arcgGoing = first) + STR$(arcgMusic <> first) + STR$(arcgFadeLong)
FOR i = 1 TO 10: ok = GameOpen: NEXT
_ECHO "halfway" + STR$(arcgFadeAt)
again = arcgMusic: GameMusicFade "two", 20: _ECHO "the same" + STR$(arcgMusic = again) + STR$(arcgFadeAt)
GamePause: FOR i = 1 TO 5: ok = GameOpen: NEXT: _ECHO "held" + STR$(arcgFadeAt): GamePause 0
FOR i = 1 TO 12: ok = GameOpen: NEXT
_ECHO "over" + STR$(arcgFadeLong) + STR$(arcgGoing) + STR$(arcgMusic = again)
GameMusicFade "", 5: FOR i = 1 TO 8: ok = GameOpen: NEXT
_ECHO "silence" + STR$(arcgMusic) + STR$(arcgGoing)
GameSong "one", 120, .5: ok = GameOpen: GameMusicFade "two", 50: ok = GameOpen: GameMusicOff
_ECHO "off" + STR$(arcgMusic) + STR$(arcgGoing) + STR$(arcgFadeLong)
GameMusicFade "arcadebox_none.wav", 5: FOR i = 1 TO 8: ok = GameOpen: NEXT: _ECHO "no file" + STR$(arcgMusic)
SYSTEM

' The last voice that sounds, or 0.
FUNCTION Voice&
    FOR i = 1 TO arcgMaxVoices
        IF arcgvLeft(i) > 0 THEN v = i
    NEXT
    Voice& = v
END FUNCTION

SUB Quiet
    FOR i = 1 TO arcgMaxVoices: arcgvLeft(i) = 0: NEXT
END SUB
