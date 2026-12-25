'===============================================================================
' arcadebox_thai ('$IMPORT:'arcadebox_thai')
'===============================================================================
' Lines that end between Thai words, with the word list of the package siamtext:
'
'   '$IMPORT:'arcadebox'
'   '$IMPORT:'arcadebox_thai'
'   GameSay GameWords("ข้อความยาวที่ต้องขึ้นบรรทัดใหม่")
'
' Without it GameSay and GameTextBox end a line between two syllables, which may be in
' the middle of a word. A module of its own because of the word list: only games with
' long Thai texts carry it.
'
' Names that start with arct are the module's own and may change.
'===============================================================================

'$IMPORT:'arcadebox'
'$IMPORT:'siamtext_words'

' The last texts, so that it may be called in every frame
DIM SHARED arctText(1 TO 16) AS STRING, arctWords(1 TO 16) AS STRING, arctLast AS LONG

' A text with a zero width space after every word: GameSay, GameTextBox and GameTextLines
' end its lines only there, at spaces and at |. ThaiAddWord of siamtext_words teaches a
' name before the text is first asked for.
FUNCTION GameWords$ (text AS STRING)
    DIM i AS LONG, n AS LONG, was AS LONG, s AS STRING
    IF text = "" THEN EXIT FUNCTION
    FOR i = 1 TO 16
        IF arctText(i) = text THEN GameWords$ = arctWords(i): EXIT FUNCTION
    NEXT
    REDIM places(1 TO 1) AS LONG
    n = ThaiBreaks(text, places())
    FOR i = 1 TO n
        s = s + MID$(text, was + 1, places(i) - was)
        IF i < n THEN s = s + CHR$(226) + CHR$(128) + CHR$(139)
        was = places(i)
    NEXT
    arctLast = arctLast MOD 16 + 1
    arctText(arctLast) = text: arctWords(arctLast) = s
    GameWords$ = s
END FUNCTION
