' Maps of the editor Tiled: JSON and XML, all ways to write the tiles, turned tiles, kinds,
' animations, groups, objects, and files that are wrong. The files are written here; the
' packed layers were made with zlib and gzip of Python.
'$IMPORT:'arcadebox'
'$IMPORT:'arcadebox_tiled'
$CONSOLE
DIM SHARED r$
GameScale 1
Game "tiled", 48, 32
' four tiles of 8 pixels: a corner is red in the first; the others are green, white, black
img& = _NEWIMAGE(16, 16, 32): _DEST img&
LINE (0, 0)-(15, 15), GameColor("blue"), BF: LINE (0, 0)-(3, 1), GameColor("red"), BF
LINE (8, 0)-(15, 7), GameColor("green"), BF: LINE (0, 8)-(7, 15), &HFFFFFFFF~&, BF: LINE (8, 8)-(15, 15), &HFF000000~&, BF
_DEST 0
arcWritePng "arcadebox_tiled.png", img&, 0, 0, 16, 16

set$ = "<?xml version='1.0' encoding='UTF-8'?><!-- a & b --><tileset version='1.10' name='t' tilewidth='8' tileheight='8' tilecount='4' columns='2'>"
set$ = set$ + "<image source='arcadebox_tiled.png' width='16' height='16'/><tile id='0' type='solid'/><tile id='2' class='gem'><properties><property name='letter' value='g'/><property name='worth' type='int' value='7'/></properties></tile>"
set$ = set$ + "<tile id='3' type='slope down'><animation><frame tileid='3' duration='100'/><frame tileid='1' duration='100'/></animation></tile></tileset>"
File "arcadebox_tiled.tsx", set$

zlib$ = "eJxjYMAPmNH4jGiYBSrOhAMDAALwABg="
gzip$ = "H4sIAAAAAAACCmNgwA+Y0fiMaJgFKs6EAwMAn1O/PGAAAAA="
raw$ = "AQAAgAEAAEABAAAgAQAAoAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
csv$ = "2147483649,1073741825,536870913,2684354561,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0"
plain$ = "0,0,0,0,0,0,0,0,3,0,0,0,1,1,1,1,4,0,2,2,2,2,2,2"

head$ = "{'type':'map','orientation':'orthogonal','infinite':false,'width':6,'height':4,'tilewidth':8,'tileheight':8,'properties':[{'name':'title','type':'string','value':'\u0e1b\u0e48\u0e32 \ud83d\ude00\n\'x\''}],"
sets$ = "'tilesets':[{'firstgid':1,'source':'arcadebox_tiled.tsx'}],'layers':["
objects$ = "{'type':'objectgroup','name':'things','offsetx':2,'offsety':0,'objects':[{'id':1,'name':'hero','type':'','x':8,'y':8,'width':0,'height':0,'rotation':0,'point':true,'visible':true},"
objects$ = objects$ + "{'id':2,'name':'door','type':'exit','x':30,'y':8,'width':10,'height':6,'rotation':0,'visible':false,'properties':[{'name':'to','type':'string','value':'level 2'},{'name':'open','type':'bool','value':true}]},"
objects$ = objects$ + "{'id':3,'name':'way','type':'','x':10,'y':10,'width':0,'height':0,'rotation':90,'polyline':[{'x':0,'y':0},{'x':5,'y':0},{'x':5,'y':-2.5}]},"
objects$ = objects$ + "{'id':4,'name':'','type':'','gid':3,'x':16,'y':16,'width':8,'height':8,'rotation':0},{'id':5,'name':'round','type':'exit','ellipse':true,'x':0,'y':0,'width':4,'height':4,'rotation':0},"
objects$ = objects$ + "{'id':6,'name':'sign','type':'','x':0,'y':0,'width':40,'height':8,'text':{'text':'ไป\/ซ้าย','wrap':true}}]}"
turned$ = "{'type':'tilelayer','name':'turned','width':6,'height':4,'encoding':'base64','compression':'','data':'" + raw$ + "'}"

File "arcadebox_a.tmj", head$ + sets$ + Ground$(plain$, "") + "," + turned$ + "," + objects$ + "]}"
File "arcadebox_b.tmj", head$ + sets$ + Ground$(zlib$, "zlib") + "," + turned$ + "," + objects$ + "]}"
File "arcadebox_c.tmj", head$ + sets$ + Ground$(gzip$, "gzip") + "," + turned$ + "," + objects$ + "]}"
xml$ = "<?xml version='1.0'?><map version='1.10' orientation='orthogonal' width='6' height='4' tilewidth='8' tileheight='8' infinite='0'><properties><property name='title'>&#xE1B;&#3656;า &#x1F600;" + CHR$(10) + "&quot;x&quot;</property></properties>"
xml$ = xml$ + "<tileset firstgid='1' source='arcadebox_tiled.tsx'/><layer id='1' name='ground' width='6' height='4'><data encoding='csv'>" + CHR$(10) + plain$ + "</data></layer>"
xml$ = xml$ + "<layer name='turned' width='6' height='4'><data encoding='csv'>" + csv$ + "</data></layer><objectgroup name='things' offsetx='2'><object id='1' name='hero' x='8' y='8'><point/></object>"
xml$ = xml$ + "<object id='2' name='door' type='exit' x='30' y='8' width='10' height='6' visible='0'><properties><property name='to' value='level 2'/><property name='open' type='bool' value='true'/></properties></object>"
xml$ = xml$ + "<object id='3' name='way' x='10' y='10' rotation='90'><polyline points='0,0 5,0 5,-2.5'/></object><object id='4' gid='3' x='16' y='16' width='8' height='8'/><object id='5' name='round' class='exit' x='0' y='0' width='4' height='4'><ellipse/></object>"
xml$ = xml$ + "<object id='6' name='sign' x='0' y='0' width='40' height='8'><text wrap='1'><![CDATA[ไป/ซ้าย]]></text></object></objectgroup></map>"
File "arcadebox_d.tmx", xml$

DIM o AS MapObject, s AS Sprite
PictureArt "ten", "r"
FOR f = 1 TO 4
    from$ = "arcadebox_" + MID$("abcd", f, 1) + MID$(".tmj.tmj.tmj.tmx", f * 4 - 3, 4)
    r$ = STR$(MapTiled(from$)) + " " + MapProblem$ + STR$(MapWidth) + STR$(MapHeight) + STR$(MapObjects) + STR$(MapObjects("exit")) + STR$(MapObjects("gem")) + STR$(LEN(MapProperty$("title"))) + " " + HEX$(ASC(MapProperty$("title"), 15)) + MID$(MapProperty$("title"), 16)
    r$ = r$ + " kinds"
    FOR i = 0 TO 5: r$ = r$ + STR$(arcKindAt&(i, 2)): NEXT
    r$ = r$ + " " + MapAt$(20, 12)
    IF GameOpen THEN
        CameraAt 24, 16: MapDraw: _SOURCE _DEST
        ' where the red corner of the turned tiles is: right, foot, along the left side, and both
        FOR i = 0 TO 3
            r$ = r$ + " "
            FOR y = 0 TO 7 STEP 7: FOR x = 0 TO 7 STEP 7
                IF POINT(i * 8 + x, y) = GameColor("red") THEN r$ = r$ + _TOSTR$(x) + _TOSTR$(y)
            NEXT: NEXT
            IF POINT(i * 8, 3) = GameColor("red") THEN r$ = r$ + "|"
            IF POINT(i * 8 + 7, 3) = GameColor("red") THEN r$ = r$ + "|"
        NEXT
        IF POINT(0, 16) = GameColor("red") AND POINT(16, 8) = &HFFFFFFFF~& AND POINT(1, 30) = GameColor("green") THEN r$ = r$ + " drawn"
    END IF
    i = 1
    DO WHILE o.Find("", i)
        r$ = r$ + "/" + o.name + "," + o.kind + "," + o.shape + STR$(o.x) + STR$(o.y) + STR$(o.w) + STR$(o.h) + STR$(o.hidden) + " " + o.Value("to") + o.Value("worth") + o.Value("open") + o.text
        i = i + 1
    LOOP
    n = o.Find("way"): r$ = r$ + "/" + STR$(o.PointCount)
    FOR i = 0 TO 4: r$ = r$ + STR$(CLNG(o.PointX(i) * 2) / 2) + STR$(CLNG(o.PointY(i) * 2) / 2): NEXT
    s.StartAtObject "gem": r$ = r$ + "/" + s.pic + STR$(s.x) + STR$(s.y) + STR$(PictureWidth(s.pic)) + STR$(s.IsShown)
    n = o.Find("door"): s.Place 33, 9, "ten": r$ = r$ + STR$(s.IsIn(o)): s.x = 31: r$ = r$ + STR$(s.IsIn(o)) + STR$(o.Find("door", 2))
    s.StartAtObject "nobody": r$ = r$ + STR$(s.IsShown)
    IF f = 1 THEN first$ = r$: r$ = r$ + "/": DO: i = INSTR(r$, "/"): _ECHO LEFT$(r$, i - 1): r$ = MID$(r$, i + 1): LOOP WHILE r$ <> "" ELSE _ECHO from$ + " same" + STR$(r$ = first$)
NEXT

' an animated tile, a tile that is taken, a layer in a group: moved, half to be seen, in front
r$ = "": n = MapTiled("arcadebox_a.tmj"): CameraAt 24, 16
FOR i = 1 TO 18
    IF GameOpen THEN MapDraw: IF POINT(33, 23) <> was~& THEN was~& = POINT(33, 23): r$ = r$ + STR$(i) + ":" + HEX$(was~&)
    IF i = 1 THEN r$ = "": was~& = POINT(33, 23)
NEXT
s.Place 20, 12, "ten": _ECHO "film" + STR$(LEN(r$) > 0) + " takes" + STR$(s.TakesTile("g")) + STR$(s.TakesTile("g")) + STR$(arcgCells(8))
group$ = "{'type':'group','name':'g','offsetx':8,'opacity':0.5,'parallaxx':0.5,'class':'front','layers':[" + Ground$(plain$, "") + ",{'type':'imagelayer','name':'sky','image':'arcadebox_tiled.png','repeatx':true,'x':0,'y':0}]}"
File "arcadebox_a.tmj", head$ + sets$ + group$ + "]}"
r$ = "group" + STR$(MapTiled("arcadebox_a.tmj")) + " " + MapProblem$ + STR$(arcgLayN) + STR$(arcgLayX(1)) + STR$(arcgLayPart(1)) + STR$(arcgLayParX(1)) + STR$(arcgLayFront(1)) + STR$(arcgLayImg(2) < -1)
IF GameOpen THEN MapDraw: r$ = r$ + " " + HEX$(POINT(9, 30)): MapDrawFront: r$ = r$ + " " + HEX$(POINT(9, 30)) + " " + HEX$(POINT(0, 0)) + " " + HEX$(POINT(8, 0)) + " " + HEX$(POINT(24, 0))
_ECHO r$

' what cannot be read says why, and leaves an empty map
size$ = "'width':6,'height':4"
Wrong "isometric", Swap2$(head$ + sets$, "orthogonal", "isometric") + "]}"
Wrong "infinite", Swap2$(head$ + sets$, "false", "true") + "]}"
Wrong "zstd", head$ + sets$ + Ground$(raw$, "zstd") + "]}"
Wrong "short", head$ + sets$ + Ground$("1,2,3", "") + "]}"
Wrong "letters", head$ + sets$ + Ground$("1,2,x", "") + "]}"
Wrong "packed wrongly", head$ + sets$ + Ground$("AAAA" + zlib$, "zlib") + "]}"
Wrong "huge", Swap2$(head$ + sets$, size$, "'width':30000,'height':30000") + "]}"
Wrong "negative", Swap2$(head$ + sets$, size$, "'width':-6,'height':4") + "]}"
Wrong "no tileset", Swap2$(head$ + sets$, "arcadebox_tiled.tsx", "arcadebox_no.tsx") + "]}"
Wrong "a drive", Swap2$(head$ + sets$, "arcadebox_tiled.tsx", "C:/arcadebox_tiled.tsx") + "]}"
Wrong "cut", LEFT$(head$ + sets$, 200)
Wrong "text", "hello"
Wrong "empty", ""
Wrong "another file", "{'a':[1,2]}"
Wrong "deep", STRING$(100000, "[")
Wrong "xml cut", LEFT$(xml$, 700)
Wrong "xml crossed", "<map><a></map></a>"
Wrong "xml comment", "<!-- <map/>"
_ECHO "no file" + STR$(MapTiled("arcadebox_none.tmj")) + " " + MapProblem$
' tiles that are in no tileset are not drawn
File "arcadebox_a.tmj", head$ + "'tilesets':[],'layers':[" + Ground$(plain$, "") + "]}"
_ECHO "no tiles" + STR$(MapTiled("arcadebox_a.tmj")) + " " + MapProblem$ + STR$(MapWidth)
IF GameOpen THEN MapDraw: MapMini 0, 0, 10, 10
MapClear: MapRow "xx": MapTile "x", "ten": _ECHO "after" + STR$(MapWidth)
' numbers that are too long for VAL count as 0 and do not stop the game
long$ = "&H11111111111111111"
s$ = "<map orientation='orthogonal' width='1' height='1' tilewidth='8' tileheight='8'><tileset firstgid='1' tilewidth='8' tileheight='8' tilecount='1' columns='1'><tileoffset x='" + long$ + "' y='" + long$ + "'/><image source='arcadebox_tiled.png' width='16' height='16'/><tile id='0'><animation><frame tileid='0' duration='" + long$ + "'/></animation></tile></tileset>"
s$ = s$ + "<objectgroup offsetx='" + long$ + "' offsety='" + long$ + "'><object id='1' name='long' x='3' y='4'><polygon points='0,0 " + long$ + ",4 1," + long$ + "'/></object></objectgroup></map>"
File "arcadebox_d.tmx", s$
_ECHO "long numbers" + STR$(MapTiled("arcadebox_d.tmx")) + " " + MapProblem$ + STR$(o.Find("long")) + STR$(o.x) + STR$(o.y) + " " + o.points
KILL "arcadebox_a.tmj": KILL "arcadebox_b.tmj": KILL "arcadebox_c.tmj": KILL "arcadebox_d.tmx": KILL "arcadebox_tiled.tsx": KILL "arcadebox_tiled.png"
SYSTEM

FUNCTION Ground$ (tiles$, pack$)
    IF pack$ = "" THEN
        Ground$ = "{'type':'tilelayer','name':'ground','width':6,'height':4,'data':[" + tiles$ + "]}"
    ELSE
        Ground$ = "{'type':'tilelayer','name':'ground','width':6,'height':4,'encoding':'base64','compression':'" + pack$ + "','data':'" + tiles$ + "'}"
    END IF
END FUNCTION

FUNCTION Swap2$ (s$, a$, b$)
    i = INSTR(s$, a$)
    Swap2$ = LEFT$(s$, i - 1) + b$ + MID$(s$, i + LEN(a$))
END FUNCTION

SUB Wrong (what$, text$)
    File "arcadebox_a.tmj", text$
    _ECHO what$ + STR$(MapTiled("arcadebox_a.tmj")) + STR$(MapWidth) + STR$(MapObjects) + " " + MapProblem$
END SUB

' A file with " for every ' of JSON; XML takes both.
SUB File (called$, text$)
    s$ = text$
    IF LEFT$(s$, 1) <> "<" THEN
        FOR i = 1 TO LEN(s$)
            IF ASC(s$, i) = 39 THEN ASC(s$, i) = 34
        NEXT
    END IF
    IF _FILEEXISTS(called$) THEN KILL called$
    OPEN called$ FOR BINARY AS #1
    PUT #1, 1, s$
    CLOSE #1
END SUB
