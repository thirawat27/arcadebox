'===============================================================================
' arcadebox_tiled ('$IMPORT:'arcadebox_tiled')
'===============================================================================
' Maps of the editor Tiled (.tmj, .json or .tmx) for arcadebox: their layers, tilesets,
' animations and objects.
'
'   '$IMPORT:'arcadebox'
'   '$IMPORT:'arcadebox_tiled'
'   IF MapTiled("cave.tmj") = 0 THEN PRINT MapProblem$: END
'   hero.StartAtObject "start", 1, "hero"
'
' MapDraw and MapDrawFront draw them, and everything else of a map works as with MapRow.
' A module of its own, so that only the games that need it compile it.
'
' Names that start with arc are the module's own and may change. An array of arcadebox
' has a REDIM _PRESERVE of its own: the compiler takes others for new arrays of the SUB.
'===============================================================================

'$IMPORT:'arcadebox'

DIM SHARED arcgProblem AS STRING, arcgMapLoads AS LONG, arcgTilesOf AS LONG, arcgTilesMade AS STRING
REDIM SHARED arcgOwnNode(0) AS LONG

' the objects
DIM SHARED arcgObjN AS LONG
REDIM SHARED arcgObjNode(0) AS LONG, arcgObjX(0) AS SINGLE, arcgObjY(0) AS SINGLE, arcgObjLayer(0) AS STRING, arcgObjHidden(0) AS LONG

' a JSON or XML file as a tree: every node has a name, a text, its first child and the
' node after it
DIM SHARED arcgSrc AS STRING, arcgNodeN AS LONG, arcgBad AS LONG
REDIM SHARED arcgNodeName(0) AS STRING, arcgNodeText(0) AS STRING, arcgNodeKid(0) AS LONG, arcgNodeNext(0) AS LONG

' An object of a map of Tiled, which Find fills in.
TYPE MapObject
    name AS STRING
    kind AS STRING ' its class, or that of its tile
    x AS SINGLE ' its upper left corner in the world
    y AS SINGLE
    w AS SINGLE
    h AS SINGLE
    turn AS SINGLE ' degrees clockwise
    shape AS STRING ' box, ellipse, point, polygon, line, text or tile
    pic AS STRING ' the picture of a tile
    text AS STRING ' of a text object
    points AS STRING ' x,y of a polygon or a line in the world, with spaces between
    layer AS STRING
    hidden AS LONG ' -1: not to be seen in the editor
    arcAt AS LONG
END TYPE

' Puts the sprite in the middle of the nth object of this name (or class) in a map of
' Tiled, turned as it is, and shows it. A tile put in as an object gives its picture too.
SUB Sprite_StartAtObject (s AS Sprite, name$, OPTIONAL nth AS LONG = 1, OPTIONAL picture AS STRING = "")
    DIM o AS MapObject, a AS SINGLE, w AS SINGLE, h AS SINGLE
    IF picture <> "" THEN s.pic = picture
    s.hidden = -1
    IF MapObject_Find%(o, name$, nth) = 0 THEN EXIT SUB
    IF picture = "" AND o.pic <> "" THEN s.pic = o.pic
    ' an object turns around its corner: a tile the lower one, all others the upper one
    a = o.turn * .01745329: w = o.w / 2: h = o.h / 2
    IF o.shape = "tile" THEN
        s.x = o.x + w * COS(a) + h * SIN(a): s.y = o.y + o.h + w * SIN(a) - h * COS(a)
    ELSE
        s.x = o.x + w * COS(a) - h * SIN(a): s.y = o.y + w * SIN(a) + h * COS(a)
    END IF
    s.turn = o.turn
    s.hidden = 0
END SUB

' -1 when the sprite touches the box of an object of the map.
FUNCTION Sprite_IsIn% (s AS Sprite, o AS MapObject)
    IF s.hidden <> 0 OR s.pic = "" OR o.arcAt = 0 THEN EXIT FUNCTION
    arcBox s
    IF o.w = 0 AND o.h = 0 THEN
        Sprite_IsIn% = (o.x >= arcgX1 AND o.x < arcgX2 AND o.y >= arcgY1 AND o.y < arcgY2)
    ELSE
        Sprite_IsIn% = (arcgX1 < o.x + o.w AND o.x < arcgX2 AND arcgY1 < o.y + o.h AND o.y < arcgY2)
    END IF
END FUNCTION

' Reads a map of the editor Tiled (.tmj, .json or .tmx) instead of the one there is, with
' its layers, tilesets and objects: orthogonal, square tiles, not infinite. -1 when it
' could; MapProblem$ says why not. A tile of a tileset with the class "solid", "ledge" or
' "slope up" is that kind of MapTile, or all of a layer with that class; a property letter
' gives it a letter for TouchesTile, TakesTile and MapAt$. A layer with the class "front"
' or the property front is for MapDrawFront.
FUNCTION MapTiled% (file AS STRING)
    MapClear
    arcDropObjects
    arcgProblem = ""
    arcReadTiled file
    IF arcgProblem = "" THEN arcgMapFile = -1: MapTiled% = -1: EXIT FUNCTION
    MapTiled% = 0
    MapClear
    arcDropObjects
    IF arcgWarn THEN arcKeepWarning "map " + CHR$(34) + file + CHR$(34) + ": " + arcgProblem
END FUNCTION

' Why the last MapTiled could not read its file; "" when it could.
FUNCTION MapProblem$
    MapProblem$ = arcgProblem
END FUNCTION

' A custom property that the map of Tiled has; "" without one.
FUNCTION MapProperty$ (name$)
    IF arcgMapFile THEN MapProperty$ = arcProp$(1, name$)
END FUNCTION

' How many objects of the map have this name or class; "" counts all. MapClear takes them
' away too: arcgMapFile is 0 then.
FUNCTION MapObjects& (OPTIONAL name$ = "")
    DIM i AS LONG, n AS LONG
    IF arcgMapFile = 0 THEN EXIT FUNCTION
    FOR i = 1 TO arcgObjN
        IF arcObjectIs%(i, name$) THEN n = n + 1
    NEXT
    MapObjects& = n
END FUNCTION

' Fills in the nth object of the map with this name or class; -1 when there is one.
'   DIM door AS MapObject
'   i = 1: DO WHILE door.Find("door", i): ... : i = i + 1: LOOP
FUNCTION MapObject_Find% (o AS MapObject, name$, OPTIONAL nth AS LONG = 1)
    DIM i AS LONG, n AS LONG
    IF arcgMapFile = 0 THEN EXIT FUNCTION
    FOR i = 1 TO arcgObjN
        IF arcObjectIs%(i, name$) THEN
            n = n + 1
            IF n = nth THEN arcTakeObject o, i: MapObject_Find% = -1: EXIT FUNCTION
        END IF
    NEXT
END FUNCTION

' A custom property of the object, or of the tile it shows; "" without one.
FUNCTION MapObject_Value$ (o AS MapObject, property$)
    DIM s AS STRING, k AS LONG
    IF arcgMapFile = 0 OR o.arcAt < 1 OR o.arcAt > arcgObjN THEN EXIT FUNCTION
    s = arcProp$(arcgObjNode(o.arcAt), property$)
    IF s = "" THEN
        k = arcOwnOf&(arcGidOf&(arcgObjNode(o.arcAt)))
        IF k THEN s = arcProp$(arcgOwnNode(k), property$)
    END IF
    MapObject_Value$ = s
END FUNCTION

' The points of a polygon or a line, in the world: a way for an enemy to go.
FUNCTION MapObject_PointCount& (o AS MapObject)
    DIM p AS LONG, n AS LONG
    p = 1
    DO WHILE arcTake$(o.points, p) <> ""
        n = n + 1
    LOOP
    MapObject_PointCount& = n
END FUNCTION

FUNCTION MapObject_PointX! (o AS MapObject, n AS LONG)
    MapObject_PointX! = arcPoint!(o, n, 0)
END FUNCTION

FUNCTION MapObject_PointY! (o AS MapObject, n AS LONG)
    MapObject_PointY! = arcPoint!(o, n, -1)
END FUNCTION

'--- files of Tiled ---

' Forgets the objects and what was read.
SUB arcDropObjects
    arcgNodeN = 0: arcgObjN = 0
    REDIM arcgObjNode(0) AS LONG, arcgObjX(0) AS SINGLE, arcgObjY(0) AS SINGLE, arcgObjLayer(0) AS STRING, arcgObjHidden(0) AS LONG
    REDIM arcgNodeName(0) AS STRING, arcgNodeText(0) AS STRING, arcgNodeKid(0) AS LONG, arcgNodeNext(0) AS LONG
END SUB

' The number of the tile that an object shows, or 0.
FUNCTION arcGidOf& (node AS LONG)
    arcGidOf& = arcTileNumber~&(arcField$(node, "gid")) AND &HFFFFFFF
END FUNCTION

' A number of a tile, which may be larger than a LONG; 0 when it is none.
FUNCTION arcTileNumber~& (s AS STRING)
    DIM v AS DOUBLE
    v = arcFileNum#(s)
    IF v >= 1 AND v <= 4294967295# THEN arcTileNumber~& = v
END FUNCTION

' Reads a file of Tiled into the map. arcgProblem says what is wrong with it.
SUB arcReadTiled (file AS STRING)
    DIM root AS LONG, i AS LONG, w AS LONG, h AS LONG, r AS LONG, c AS LONG, n AS LONG, k AS LONG, folder AS STRING, at AS LONG
    root = arcReadTree&(file)
    IF root = 0 THEN EXIT SUB
    IF arcgNodeName(root) <> "map" AND arcKid&(root, "layers") = 0 THEN arcgProblem = "it is not a map of Tiled": EXIT SUB
    IF arcField$(root, "orientation") <> "orthogonal" THEN arcgProblem = "only orthogonal maps can be read": EXIT SUB
    IF arcIsOn%(arcField$(root, "infinite"), 0) THEN arcgProblem = "it is infinite: turn that off in the properties of the map": EXIT SUB
    w = arcWhole&(arcField$(root, "width"), 0): h = arcWhole&(arcField$(root, "height"), 0)
    n = arcWhole&(arcField$(root, "tilewidth"), 0)
    IF w < 1 OR h < 1 OR w > 30000 OR h > 30000 THEN arcgProblem = "its size is wrong": EXIT SUB
    IF CDBL(w) * h > 4000000 THEN arcgProblem = "it is too large": EXIT SUB
    IF n < 1 OR n > 1024 OR n <> arcWhole&(arcField$(root, "tileheight"), 0) THEN arcgProblem = "its tiles are not square": EXIT SUB
    arcgCellWas = arcgCell: arcgCellWasSet = arcgCellSet
    arcgCell = n: arcgCellSet = -1
    folder = arcFolder$(file)
    i = arcFirstOf&(root, "tileset", "tilesets")
    DO WHILE i > 0 AND arcgProblem = ""
        arcReadSet i, folder
        i = arcNextOf&(i, "tileset")
    LOOP
    ' at least one tileset is kept in mind, so that arcDropLayers puts the size back
    IF arcgSetN = 0 THEN arcgSetN = 1: arcgSetFirst(1) = 1: arcgSetCount(1) = 0: arcgSetImg(1) = 0: arcgSetW(1) = 1: arcgSetH(1) = 1: arcgSetX(1) = 0: arcgSetY(1) = 0
    IF arcgProblem = "" THEN arcReadLayers root, folder, w, h, 0, 0, 1, 1, 1, 0, 0, "", 0
    IF arcgProblem <> "" THEN EXIT SUB
    ' what stops sprites, and the letters: of the uppermost tile that has some
    REDIM _PRESERVE arcgMap(h - 1) AS STRING
    FOR r = 0 TO h - 1: arcgMap(r) = SPACE$(w): NEXT
    FOR n = 1 TO arcgLayN
        IF arcgLayKind(n) = 1 THEN
            FOR r = 0 TO h - 1
                at = arcgLayBase(n) + r * w
                FOR c = 0 TO w - 1
                    IF arcgCells(at + c) THEN
                        ' as arcLetterOf& does, whose call takes ten times as long
                        i = arcgCells(at + c) AND &HFFFFFFF: k = 0
                        IF i > 0 AND i <= arcgLastTile THEN k = arcgOwnAt(i)
                        IF k THEN k = arcgOwnLetter(k)
                        IF k = 0 THEN k = arcgLayLetter(n)
                        IF k THEN ASC(arcgMap(r), c + 1) = k
                    END IF
                NEXT
            NEXT
        END IF
    NEXT
    arcgRows = h: arcgCols = w: arcgMapLoads = arcgMapLoads + 1
    arcgMapAge = arcgMapAge + 1: arcgEdits = arcgEdits + 1
    arcMakeGround
END SUB

' The code that stands for a kind on the map: one below 32, which no program writes.
' 0 when the text is no kind.
FUNCTION arcKindLetter& (kind AS STRING)
    DIM s AS STRING, c AS LONG
    s = LCASE$(LTRIM$(RTRIM$(kind)))
    IF s <> "solid" AND s <> "ledge" AND LEFT$(s, 6) <> "slope " THEN EXIT FUNCTION
    IF s = "solid" THEN c = 1
    IF s = "ledge" THEN c = 2
    IF c = 0 THEN
        arcSetKind 0, s
        FOR c = 14 TO 31
            IF arcgTileKind(c) <> 3 THEN EXIT FOR
            IF arcgSlopeL(c) = arcgSlopeL(0) AND arcgSlopeR(c) = arcgSlopeR(0) THEN EXIT FOR
        NEXT
        arcgTileKind(0) = 0
        IF c > 31 THEN EXIT FUNCTION
    END IF
    arcSetKind c, s
    arcgTilePic(c) = 0
    arcKindLetter& = c
END FUNCTION

' The class of a layer, tile or object: files of Tiled 1.9 have it as class, others as type.
FUNCTION arcClass$ (node AS LONG)
    DIM s AS STRING
    s = arcField$(node, "class")
    IF s = "" THEN s = arcField$(node, "type")
    arcClass$ = s
END FUNCTION

' Reads a tileset, from a file of its own if it has one.
SUB arcReadSet (at AS LONG, folder AS STRING)
    DIM n AS LONG, first AS LONG, node AS LONG, file AS STRING, base AS STRING, i AS LONG, k AS LONG, id AS LONG, img AS LONG, count AS LONG, j AS LONG, s AS STRING, till AS DOUBLE
    IF arcgSetN = 64 THEN arcgProblem = "it has more than 64 tilesets": EXIT SUB
    first = arcWhole&(arcField$(at, "firstgid"), 0)
    node = at: base = folder
    file = arcField$(at, "source")
    IF file <> "" THEN
        file = arcBeside$(folder, file)
        IF file = "" THEN arcgProblem = "the file of a tileset is not beside the map": EXIT SUB
        node = arcReadTree&(file)
        IF node = 0 THEN EXIT SUB
        base = arcFolder$(file)
    END IF
    n = arcgSetN + 1
    arcgSetFirst(n) = first
    arcgSetW(n) = arcWhole&(arcField$(node, "tilewidth"), 0): arcgSetH(n) = arcWhole&(arcField$(node, "tileheight"), 0)
    arcgSetEdge(n) = arcWhole&(arcField$(node, "margin"), 0): arcgSetGap(n) = arcWhole&(arcField$(node, "spacing"), 0)
    arcgSetX(n) = 0: arcgSetY(n) = 0: arcgSetImg(n) = 0
    k = arcKid&(node, "tileoffset")
    IF k THEN arcgSetX(n) = arcWithin!(arcFileNum#(arcField$(k, "x")), -4096, 4096): arcgSetY(n) = arcWithin!(arcFileNum#(arcField$(k, "y")), -4096, 4096)
    count = arcWhole&(arcField$(node, "tilecount"), 0)
    IF first < 1 OR first > 1000000 OR arcgSetW(n) < 1 OR arcgSetH(n) < 1 OR arcgSetW(n) > 8192 OR arcgSetH(n) > 8192 OR arcgSetEdge(n) < 0 OR arcgSetGap(n) < 0 OR arcgSetEdge(n) > 8192 OR arcgSetGap(n) > 8192 OR count < 0 OR count > 1000000 THEN
        arcgProblem = "the numbers of a tileset are wrong": EXIT SUB
    END IF
    IF n > 1 THEN IF first < arcgSetFirst(n - 1) THEN arcgProblem = "the numbers of a tileset are wrong": EXIT SUB
    arcgSetN = n
    arcgSetCols(n) = arcWhole&(arcField$(node, "columns"), 0)
    file = arcImageFile$(node)
    IF file <> "" THEN
        arcgSetImg(n) = arcTiledImage&(node, base, 0, 0)
        img = arcgSetImg(n)
        IF img < -1 THEN
            IF arcgSetCols(n) < 1 THEN arcgSetCols(n) = (_WIDTH(img) - 2 * arcgSetEdge(n) + arcgSetGap(n)) \ (arcgSetW(n) + arcgSetGap(n))
            i = (_HEIGHT(img) - 2 * arcgSetEdge(n) + arcgSetGap(n)) \ (arcgSetH(n) + arcgSetGap(n))
            IF count = 0 AND i > 0 AND arcgSetCols(n) > 0 THEN count = i * arcgSetCols(n)
        END IF
    END IF
    IF arcgSetCols(n) < 1 THEN arcgSetCols(n) = 1
    ' a collection of images may have numbers beyond its count
    i = arcFirstOf&(node, "tile", "tiles")
    DO WHILE i
        id = arcWhole&(arcField$(i, "id"), -1)
        IF id < 0 OR id > 1000000 THEN arcgProblem = "the numbers of a tileset are wrong": EXIT SUB
        IF id >= count THEN count = id + 1
        i = arcNextOf&(i, "tile")
    LOOP
    arcgSetCount(n) = count
    IF first + count > arcgLastTile THEN
        arcgLastTile = first + count
        REDIM _PRESERVE arcgOwnAt(arcgLastTile) AS LONG
    END IF
    i = arcFirstOf&(node, "tile", "tiles")
    DO WHILE i
        id = first + arcWhole&(arcField$(i, "id"), 0)
        arcgOwnN = arcgOwnN + 1: k = arcgOwnN
        IF k > UBOUND(arcgOwnNode) THEN
            j = k * 2 + 30
            REDIM _PRESERVE arcgOwnNode(j) AS LONG
            REDIM _PRESERVE arcgOwnLetter(j) AS LONG
            REDIM _PRESERVE arcgOwnImg(j) AS LONG
            REDIM _PRESERVE arcgOwnFilm(j) AS LONG
            REDIM _PRESERVE arcgOwnFilms(j) AS LONG
            REDIM _PRESERVE arcgOwnX(j) AS LONG
            REDIM _PRESERVE arcgOwnY(j) AS LONG
            REDIM _PRESERVE arcgOwnW(j) AS LONG
            REDIM _PRESERVE arcgOwnH(j) AS LONG
        END IF
        arcgOwnAt(id) = k: arcgOwnNode(k) = i: arcgOwnImg(k) = 0: arcgOwnFilms(k) = 0
        s = arcProp$(i, "kind")
        IF s = "" THEN s = arcClass$(i)
        arcgOwnLetter(k) = arcKindLetter&(s)
        file = arcProp$(i, "letter")
        IF file <> "" THEN
            arcgOwnLetter(k) = ASC(file)
            IF arcKindLetter&(s) THEN arcSetKind ASC(file), s
        END IF
        IF arcImageFile$(i) <> "" THEN
            img = arcTiledImage&(i, base, arcgSetW(n), arcgSetH(n))
            arcgOwnImg(k) = img
            arcgOwnX(k) = arcWhole&(arcField$(i, "x"), 0): arcgOwnY(k) = arcWhole&(arcField$(i, "y"), 0)
            arcgOwnW(k) = arcWhole&(arcField$(i, "width"), _WIDTH(img)): arcgOwnH(k) = arcWhole&(arcField$(i, "height"), _HEIGHT(img))
            IF arcgOwnX(k) < 0 OR arcgOwnY(k) < 0 OR arcgOwnW(k) < 1 OR arcgOwnH(k) < 1 OR arcgOwnX(k) > _WIDTH(img) - arcgOwnW(k) OR arcgOwnY(k) > _HEIGHT(img) - arcgOwnH(k) THEN
                arcgOwnX(k) = 0: arcgOwnY(k) = 0: arcgOwnW(k) = _WIDTH(img): arcgOwnH(k) = _HEIGHT(img)
            END IF
        END IF
        ' an animation is a list in JSON, and an element with frames in XML
        j = arcKid&(i, "animation")
        IF j THEN j = arcgNodeKid(j)
        till = 0
        arcgOwnFilm(k) = arcgFilmN + 1
        DO WHILE j
            id = arcWhole&(arcField$(j, "tileid"), -1)
            IF id >= 0 AND id < count AND arcFileNum#(arcField$(j, "duration")) >= 1 AND till < 1E+08 THEN
                till = till + arcWithin!(INT(arcFileNum#(arcField$(j, "duration"))), 1, 1E+07)
                arcgFilmN = arcgFilmN + 1
                IF arcgFilmN > UBOUND(arcgFilmTile) THEN
                    REDIM _PRESERVE arcgFilmTile(arcgFilmN * 2 + 30) AS LONG
                    REDIM _PRESERVE arcgFilmTill(arcgFilmN * 2 + 30) AS LONG
                END IF
                arcgFilmTile(arcgFilmN) = first + id: arcgFilmTill(arcgFilmN) = till
                arcgOwnFilms(k) = arcgOwnFilms(k) + 1
            END IF
            j = arcgNodeNext(j)
        LOOP
        i = arcNextOf&(i, "tile")
    LOOP
END SUB

' Reads the layers in a node, and those in its groups: ox, oy, px, py, part, front and
' hidden are those of the groups around it.
SUB arcReadLayers (node AS LONG, folder AS STRING, w AS LONG, h AS LONG, ox AS SINGLE, oy AS SINGLE, px AS SINGLE, py AS SINGLE, part AS SINGLE, front AS LONG, hidden AS LONG, kind AS STRING, deep AS LONG)
    DIM i AS LONG, n AS LONG, what AS STRING, called AS STRING, lx AS SINGLE, ly AS SINGLE, lpx AS SINGLE, lpy AS SINGLE, p AS SINGLE, f AS LONG, hide AS LONG, k AS STRING, j AS LONG, m AS LONG, json AS LONG
    IF deep > 20 THEN arcgProblem = "its groups are too deep": EXIT SUB
    json = arcKid&(node, "layers")
    IF json THEN i = arcgNodeKid(json) ELSE i = arcgNodeKid(node)
    DO WHILE i > 0 AND arcgProblem = ""
        what = arcgNodeName(i)
        IF json THEN what = arcField$(i, "type")
        IF what = "layer" THEN what = "tilelayer"
        IF what = "tilelayer" OR what = "objectgroup" OR what = "imagelayer" OR what = "group" THEN
            called = arcField$(i, "name")
            lx = ox + arcFileNum#(arcField$(i, "offsetx")): ly = oy + arcFileNum#(arcField$(i, "offsety"))
            lpx = px * arcOr!(arcField$(i, "parallaxx"), 1): lpy = py * arcOr!(arcField$(i, "parallaxy"), 1)
            p = part * arcUnit!(arcOr!(arcField$(i, "opacity"), 1))
            hide = hidden OR (arcIsOn%(arcField$(i, "visible"), -1) = 0)
            k = arcProp$(i, "kind")
            ' in JSON the field type says what the layer is, and only class is its class
            IF k = "" THEN k = arcField$(i, "class")
            IF k = "" THEN k = kind
            f = front OR arcIsOn%(arcProp$(i, "front"), 0) OR (LCASE$(k) = "front")
            IF ABS(lx) > 1E+07 OR ABS(ly) > 1E+07 OR ABS(lpx) > 1000 OR ABS(lpy) > 1000 THEN arcgProblem = "the numbers of a layer are wrong": EXIT SUB
            SELECT CASE what
                CASE "group": arcReadLayers i, folder, w, h, lx, ly, lpx, lpy, p, f, hide, k, deep + 1
                CASE "objectgroup"
                    j = arcFirstOf&(i, "object", "objects")
                    DO WHILE j
                        IF arcgObjN = 100000 THEN arcgProblem = "it has too many objects": EXIT SUB
                        arcgObjN = arcgObjN + 1
                        IF arcgObjN > UBOUND(arcgObjNode) THEN
                            m = arcgObjN * 2 + 30
                            REDIM _PRESERVE arcgObjNode(m) AS LONG
                            REDIM _PRESERVE arcgObjX(m) AS SINGLE
                            REDIM _PRESERVE arcgObjY(m) AS SINGLE
                            REDIM _PRESERVE arcgObjLayer(m) AS STRING
                            REDIM _PRESERVE arcgObjHidden(m) AS LONG
                        END IF
                        arcgObjNode(arcgObjN) = j: arcgObjX(arcgObjN) = lx: arcgObjY(arcgObjN) = ly: arcgObjLayer(arcgObjN) = called
                        arcgObjHidden(arcgObjN) = hide OR (arcIsOn%(arcField$(j, "visible"), -1) = 0)
                        IF arcField$(j, "template") <> "" THEN arcgProblem = "an object is made from a template: detach it in Tiled": EXIT SUB
                        j = arcNextOf&(j, "object")
                    LOOP
                CASE ELSE
                    IF what = "tilelayer" THEN n = arcNewLayer&(called, 1) ELSE n = arcNewLayer&(called, 2)
                    IF n = 0 THEN arcgProblem = "it has more than 24 layers": EXIT SUB
                    arcgLayX(n) = lx: arcgLayY(n) = ly: arcgLayParX(n) = lpx: arcgLayParY(n) = lpy
                    arcgLayFront(n) = f: arcgLayHidden(n) = hide: arcgLayPart(n) = p
                    IF what = "tilelayer" THEN
                        arcgLayLetter(n) = arcKindLetter&(k)
                        arcgLayW(n) = w: arcgLayH(n) = h: arcgLayBase(n) = arcgCellN
                        IF CDBL(arcgCellN) + w * h > 16000000 THEN arcgProblem = "it is too large": EXIT SUB
                        arcgCellN = arcgCellN + w * h
                        REDIM _PRESERVE arcgCells(arcgCellN) AS _UNSIGNED LONG
                        arcReadCells i, arcgLayBase(n), w * h
                    ELSEIF arcImageFile$(i) <> "" THEN
                        arcgLayImg(n) = arcTiledImage&(i, folder, arcgCell, arcgCell)
                        IF p < 1 THEN arcMakePale arcgLayImg(n), p
                        arcgLayTileX(n) = arcIsOn%(arcField$(i, "repeatx"), 0): arcgLayTileY(n) = arcIsOn%(arcField$(i, "repeaty"), 0)
                    END IF
            END SELECT
        END IF
        i = arcgNodeNext(i)
    LOOP
END SUB

' Reads the n tiles of a layer into arcgCells from at on.
SUB arcReadCells (layer AS LONG, at AS LONG, n AS LONG)
    DIM node AS LONG, s AS STRING, how AS STRING, pack AS STRING, i AS LONG, k AS LONG, c AS LONG, digits AS LONG, v AS DOUBLE
    node = arcKid&(layer, "data")
    IF node = 0 THEN arcgProblem = "a layer has no tiles": EXIT SUB
    how = arcField$(layer, "encoding"): pack = arcField$(layer, "compression")
    IF arcgNodeName(layer) = "layer" THEN how = arcField$(node, "encoding"): pack = arcField$(node, "compression")
    s = arcgNodeText(node): arcgNodeText(node) = ""
    IF how = "" AND arcgNodeName(layer) = "layer" THEN
        ' the oldest files have an element for each tile
        node = arcKid&(node, "tile")
        DO WHILE node > 0 AND k < n
            arcgCells(at + k) = arcTileNumber~&(arcField$(node, "gid")): k = k + 1
            node = arcNextOf&(node, "tile")
        LOOP
        IF k <> n OR node > 0 THEN arcgProblem = "a layer has not as many tiles as the map"
        EXIT SUB
    END IF
    IF how = "" OR how = "csv" THEN
        FOR i = 1 TO LEN(s) + 1
            IF i > LEN(s) THEN c = 44 ELSE c = ASC(s, i)
            IF c >= 48 AND c <= 57 THEN
                v = v * 10 + c - 48: digits = digits + 1
                IF digits > 10 THEN arcgProblem = "a layer has a tile that is no number": EXIT SUB
            ELSEIF c = 44 THEN
                IF digits = 0 OR v > 4294967295# THEN arcgProblem = "a layer has a tile that is no number": EXIT SUB
                IF k < n THEN arcgCells(at + k) = v
                k = k + 1: v = 0: digits = 0
            ELSEIF c > 32 THEN
                arcgProblem = "a layer has a tile that is no number": EXIT SUB
            END IF
        NEXT
        IF k <> n THEN arcgProblem = "a layer has not as many tiles as the map"
        EXIT SUB
    END IF
    IF how <> "base64" THEN arcgProblem = "the encoding of a layer is not known": EXIT SUB
    s = arcFrom64$(s)
    SELECT CASE pack
        CASE ""
        CASE "zlib": s = _INFLATE$(s, n * 4 + 4)
        CASE "gzip": s = arcGunzip$(s, n * 4 + 4)
        CASE ELSE: arcgProblem = "the layers are packed with " + pack + ": choose zlib or CSV in the properties of the map": EXIT SUB
    END SELECT
    IF LEN(s) <> n * 4 THEN arcgProblem = "a layer has not as many tiles as the map": EXIT SUB
    FOR i = 0 TO n - 1
        arcgCells(at + i) = CVL(MID$(s, i * 4 + 1, 4))
    NEXT
END SUB

' The bytes of a base64 text; spaces and line ends are passed over.
FUNCTION arcFrom64$ (s AS STRING)
    DIM i AS LONG, c AS LONG, n AS LONG, bits AS LONG, held AS LONG
    REDIM b(LEN(s) * 3 \ 4 + 3) AS _UNSIGNED _BYTE
    FOR i = 1 TO LEN(s)
        c = ASC(s, i)
        SELECT CASE c
            CASE 65 TO 90: c = c - 65
            CASE 97 TO 122: c = c - 71
            CASE 48 TO 57: c = c + 4
            CASE 43: c = 62
            CASE 47: c = 63
            CASE 61: EXIT FOR
            CASE ELSE: c = -1
        END SELECT
        IF c >= 0 THEN
            bits = ((bits AND 65535) * 64) OR c: held = held + 6
            IF held >= 8 THEN held = held - 8: b(n) = (bits \ 2 ^ held) AND 255: n = n + 1
        END IF
    NEXT
    arcFrom64$ = arcBytes$(b(), n)
END FUNCTION

' Unpacks gzip, most bytes at the most. _INFLATE$ wants the two bytes of zlib before the
' packed ones instead of the head of gzip.
FUNCTION arcGunzip$ (s AS STRING, most AS LONG)
    DIM p AS LONG, flags AS LONG
    IF LEN(s) < 18 THEN EXIT FUNCTION
    IF LEFT$(s, 3) <> CHR$(31) + CHR$(139) + CHR$(8) THEN EXIT FUNCTION
    flags = ASC(s, 4): p = 11
    IF flags AND 4 THEN p = p + 2 + ASC(s, 11) + ASC(s, 12) * 256&
    IF flags AND 8 THEN p = INSTR(p, s, CHR$(0)) + 1: IF p = 1 THEN EXIT FUNCTION
    IF flags AND 16 THEN p = INSTR(p, s, CHR$(0)) + 1: IF p = 1 THEN EXIT FUNCTION
    IF flags AND 2 THEN p = p + 2
    IF p < LEN(s) THEN arcGunzip$ = _INFLATE$(CHR$(120) + CHR$(1) + MID$(s, p), most)
END FUNCTION

' The file of the image of a tileset, tile or image layer: a text in JSON, an element
' with a source in XML.
FUNCTION arcImageFile$ (node AS LONG)
    DIM k AS LONG
    k = arcKid&(node, "image")
    IF k = 0 THEN EXIT FUNCTION
    arcImageFile$ = arcgNodeText(k)
    IF arcgNodeKid(k) THEN arcImageFile$ = arcField$(k, "source")
END FUNCTION

' That image. One that is not there is a pink box of w and h, so that the game still
' runs; 0 without a size.
FUNCTION arcTiledImage& (node AS LONG, folder AS STRING, w AS LONG, h AS LONG)
    DIM file AS STRING, img AS LONG, s AS STRING, was AS LONG, k AS LONG
    file = arcBeside$(folder, arcImageFile$(node))
    IF file <> "" THEN img = arcLoadImage&(file)
    IF img < -1 THEN
        ' a colour that is to be clear
        k = arcKid&(node, "image")
        s = arcField$(node, "transparentcolor")
        IF s = "" THEN s = arcField$(k, "trans")
        IF LEFT$(s, 1) = "#" THEN s = MID$(s, 2)
        IF LEN(s) = 6 THEN _CLEARCOLOR &HFF000000~& OR VAL("&H" + s + "&"), img
    ELSE
        img = 0
        arcWarnFile arcImageFile$(node)
        IF w > 0 THEN
            img = _NEWIMAGE(w, h, 32)
            was = _DEST
            _DEST img
            LINE (0, 0)-(w - 1, h - 1), _RGB32(255, 0, 255), BF
            _DEST was
        END IF
    END IF
    arcTiledImage& = img
END FUNCTION

SUB arcMakePale (img AS LONG, part AS SINGLE)
    DIM x AS LONG, y AS LONG, c AS _UNSIGNED LONG, was AS LONG, from AS LONG
    IF img >= -1 THEN EXIT SUB
    was = _DEST: from = _SOURCE
    _DEST img: _SOURCE img
    _DONTBLEND img
    FOR y = 0 TO _HEIGHT(img) - 1
        FOR x = 0 TO _WIDTH(img) - 1
            c = POINT(x, y)
            PSET (x, y), (c AND &HFFFFFF~&) OR CLNG(_ALPHA32(c) * part) * 16777216~&
        NEXT
    NEXT
    _BLEND img
    _DEST was: _SOURCE from
END SUB

' The folder of a file, with / at its end, or "".
FUNCTION arcFolder$ (file AS STRING)
    DIM i AS LONG
    FOR i = LEN(file) TO 1 STEP -1
        IF ASC(file, i) = 47 OR ASC(file, i) = 92 THEN arcFolder$ = LEFT$(file, i): EXIT FUNCTION
    NEXT
END FUNCTION

' A file that a map names, as seen from the folder of the map. A map may not name a drive,
' the root of the disk, another computer or a web address: then it is "".
FUNCTION arcBeside$ (folder AS STRING, file AS STRING)
    IF file = "" OR INSTR(file, ":") > 0 OR INSTR(file, CHR$(0)) > 0 THEN EXIT FUNCTION
    IF LEFT$(file, 1) = "/" OR LEFT$(file, 1) = "\" THEN EXIT FUNCTION
    arcBeside$ = folder + file
END FUNCTION

FUNCTION arcObjectIs% (i AS LONG, name$)
    DIM k AS LONG
    IF name$ = "" THEN arcObjectIs% = -1: EXIT FUNCTION
    IF arcField$(arcgObjNode(i), "name") = name$ OR arcClass$(arcgObjNode(i)) = name$ THEN arcObjectIs% = -1: EXIT FUNCTION
    k = arcOwnOf&(arcGidOf&(arcgObjNode(i)))
    IF k THEN arcObjectIs% = (arcClass$(arcgOwnNode(k)) = name$)
END FUNCTION

' Fills in object i of the map.
SUB arcTakeObject (o AS MapObject, i AS LONG)
    DIM n AS LONG, k AS LONG, id AS LONG, p AS LONG, s AS STRING, w AS STRING, q AS LONG
    n = arcgObjNode(i)
    o.arcAt = i: o.name = arcField$(n, "name"): o.kind = arcClass$(n)
    o.x = arcgObjX(i) + arcFileNum#(arcField$(n, "x")): o.y = arcgObjY(i) + arcFileNum#(arcField$(n, "y"))
    o.w = arcFileNum#(arcField$(n, "width")): o.h = arcFileNum#(arcField$(n, "height")): o.turn = arcFileNum#(arcField$(n, "rotation"))
    o.layer = arcgObjLayer(i): o.hidden = arcgObjHidden(i)
    o.shape = "box": o.pic = "": o.text = "": o.points = ""
    IF arcHas%(n, "ellipse") THEN o.shape = "ellipse"
    IF arcHas%(n, "point") THEN o.shape = "point"
    k = arcKid&(n, "text")
    IF k THEN
        o.shape = "text": o.text = arcgNodeText(k)
        IF arcKid&(k, "text") THEN o.text = arcField$(k, "text")
    END IF
    k = arcKid&(n, "polygon")
    IF k THEN o.shape = "polygon" ELSE k = arcKid&(n, "polyline"): IF k THEN o.shape = "line"
    IF k THEN
        ' a list of x and y in JSON, a text of pairs in XML
        IF arcKid&(k, "points") THEN
            s = arcField$(k, "points"): p = 1
            DO
                w = arcTake$(s, p)
                q = INSTR(w, ",")
                IF q = 0 THEN EXIT DO
                arcAddPoint o, arcFileNum#(LEFT$(w, q - 1)), arcFileNum#(MID$(w, q + 1))
            LOOP
        ELSE
            p = arcgNodeKid(k)
            DO WHILE p
                arcAddPoint o, arcFileNum#(arcField$(p, "x")), arcFileNum#(arcField$(p, "y"))
                p = arcgNodeNext(p)
            LOOP
        END IF
    END IF
    id = arcGidOf&(n)
    IF id THEN
        o.shape = "tile": o.y = o.y - o.h ' a tile stands on its place
        k = arcOwnOf&(id)
        IF o.kind = "" AND k > 0 THEN o.kind = arcClass$(arcgOwnNode(k))
        o.pic = arcTilePicture$(id)
    END IF
END SUB

SUB arcAddPoint (o AS MapObject, x AS DOUBLE, y AS DOUBLE)
    DIM a AS DOUBLE
    a = o.turn * .0174532925#
    IF o.points <> "" THEN o.points = o.points + " "
    o.points = o.points + LTRIM$(STR$(CSNG(o.x + x * COS(a) - y * SIN(a)))) + "," + LTRIM$(STR$(CSNG(o.y + x * SIN(a) + y * COS(a))))
END SUB

' x, or y, of the nth point of an object.
FUNCTION arcPoint! (o AS MapObject, n AS LONG, second AS LONG)
    DIM p AS LONG, i AS LONG, w AS STRING
    p = 1
    FOR i = 1 TO n
        w = arcTake$(o.points, p)
        IF w = "" THEN EXIT FUNCTION
    NEXT
    IF second THEN arcPoint! = VAL(MID$(w, INSTR(w, ",") + 1)) ELSE arcPoint! = VAL(w)
END FUNCTION

' The picture of a tile, made when it is first asked for.
FUNCTION arcTilePicture$ (id AS LONG)
    DIM s AS LONG, img AS LONG, sx AS LONG, sy AS LONG, w AS LONG, h AS LONG, copy AS LONG, called AS STRING
    s = arcSetOf&(id)
    IF s = 0 THEN EXIT FUNCTION
    arcTilePlace id, s, arcOwnOf&(id), img, sx, sy, w, h
    IF img >= -1 THEN EXIT FUNCTION
    called = "tile" + STR$(id)
    IF arcgTilesOf <> arcgMapLoads THEN arcgTilesOf = arcgMapLoads: arcgTilesMade = "|"
    IF INSTR(arcgTilesMade, "|" + called + "|") = 0 THEN
        copy = _NEWIMAGE(w, h, 32)
        _PUTIMAGE (0, 0), img, copy, (sx, sy)-(sx + w - 1, sy + h - 1)
        PictureImage called, copy
        _FREEIMAGE copy
        arcgTilesMade = arcgTilesMade + called + "|"
    END IF
    arcTilePicture$ = called
END FUNCTION

' Reads a file as a tree, after the nodes there are, and gives its first node; 0 and
' arcgProblem when it cannot be read.
FUNCTION arcReadTree& (file AS STRING)
    DIM f AS LONG, e AS LONG, p AS LONG, root AS LONG
    IF _FILEEXISTS(file) = 0 THEN arcgProblem = "there is no file " + CHR$(34) + file + CHR$(34): EXIT FUNCTION
    arcgSrc = "": e = 0
    f = FREEFILE
    TRY
        OPEN file FOR BINARY ACCESS READ AS #f
        IF LOF(f) <= 64000000 THEN arcgSrc = SPACE$(LOF(f)): GET #f, 1, arcgSrc
        CLOSE #f
    CATCH e
        arcgSrc = ""
        CLOSE #f
    END TRY
    arcgBad = 0
    p = 1
    IF LEFT$(arcgSrc, 3) = CHR$(239) + CHR$(187) + CHR$(191) THEN p = 4
    arcSkip p
    IF p > LEN(arcgSrc) THEN
        arcgBad = -1
    ELSEIF ASC(arcgSrc, p) = 123 THEN
        root = arcJson&(p, "", 0)
    ELSEIF ASC(arcgSrc, p) = 60 THEN
        ' what stands before the first element: <?xml ... ?>, <!-- ... --> and <!DOCTYPE ...>
        DO WHILE MID$(arcgSrc, p, 2) = "<?" OR MID$(arcgSrc, p, 2) = "<!"
            IF MID$(arcgSrc, p, 4) = "<!--" THEN p = INSTR(p, arcgSrc, "-->") + 2 ELSE p = INSTR(p, arcgSrc, ">")
            IF p < 3 THEN arcgBad = -1: EXIT DO
            p = p + 1
            arcSkip p
        LOOP
        IF arcgBad = 0 THEN root = arcXml&(p, 0)
    ELSE
        arcgBad = -1
    END IF
    arcgSrc = ""
    IF arcgBad THEN arcgProblem = CHR$(34) + file + CHR$(34) + " cannot be read": EXIT FUNCTION
    arcReadTree& = root
END FUNCTION

SUB arcSkip (p AS LONG)
    DO WHILE p <= LEN(arcgSrc)
        IF ASC(arcgSrc, p) > 32 THEN EXIT DO
        p = p + 1
    LOOP
END SUB

' A new node, the last child of up, after its child last; 0 and arcgBad when there are
' too many.
FUNCTION arcNode& (name$, up AS LONG, last AS LONG)
    DIM n AS LONG
    IF arcgNodeN >= 1000000 THEN arcgBad = -1: EXIT FUNCTION
    arcgNodeN = arcgNodeN + 1
    IF arcgNodeN > UBOUND(arcgNodeName) THEN
        n = arcgNodeN * 2 + 200
        REDIM _PRESERVE arcgNodeName(n) AS STRING
        REDIM _PRESERVE arcgNodeText(n) AS STRING
        REDIM _PRESERVE arcgNodeKid(n) AS LONG
        REDIM _PRESERVE arcgNodeNext(n) AS LONG
    END IF
    n = arcgNodeN
    arcgNodeName(n) = name$: arcgNodeText(n) = "": arcgNodeKid(n) = 0: arcgNodeNext(n) = 0
    IF last THEN arcgNodeNext(last) = n ELSE IF up THEN arcgNodeKid(up) = n
    arcNode& = n
END FUNCTION

' Reads the JSON value at p as a node. A list of numbers is a text, as it stands.
FUNCTION arcJson& (p AS LONG, name$, deep AS LONG)
    arcJson& = arcJsonIn&(p, name$, 0, 0, deep)
END FUNCTION

FUNCTION arcJsonIn& (p AS LONG, name$, up AS LONG, before AS LONG, deep AS LONG)
    DIM n AS LONG, last AS LONG, c AS LONG, q AS LONG, key AS STRING, ends AS LONG
    IF deep > 100 THEN arcgBad = -1: EXIT FUNCTION
    n = arcNode&(name$, up, before)
    arcSkip p
    IF n = 0 OR p > LEN(arcgSrc) THEN arcgBad = -1: EXIT FUNCTION
    arcJsonIn& = n
    c = ASC(arcgSrc, p)
    IF c = 34 THEN
        arcgNodeText(n) = arcJsonText$(p)
    ELSEIF c = 123 OR c = 91 THEN
        ends = c + 2
        p = p + 1
        arcSkip p
        IF p > LEN(arcgSrc) THEN arcgBad = -1: EXIT FUNCTION
        IF c = 91 AND INSTR("-0123456789", CHR$(ASC(arcgSrc, p))) > 0 THEN
            q = INSTR(p, arcgSrc, "]")
            IF q = 0 THEN arcgBad = -1: EXIT FUNCTION
            arcgNodeText(n) = MID$(arcgSrc, p, q - p)
            p = q + 1
            EXIT FUNCTION
        END IF
        IF ASC(arcgSrc, p) = ends THEN p = p + 1: EXIT FUNCTION
        DO
            key = ""
            IF c = 123 THEN
                arcSkip p
                key = arcJsonText$(p)
                arcSkip p
                IF arcgBad <> 0 OR MID$(arcgSrc, p, 1) <> ":" THEN arcgBad = -1: EXIT FUNCTION
                p = p + 1
            END IF
            last = arcJsonIn&(p, key, n, last, deep + 1)
            IF arcgBad THEN EXIT FUNCTION
            arcSkip p
            IF p > LEN(arcgSrc) THEN arcgBad = -1: EXIT FUNCTION
            q = ASC(arcgSrc, p)
            p = p + 1
            IF q = ends THEN EXIT DO
            IF q <> 44 THEN arcgBad = -1: EXIT FUNCTION
        LOOP
    ELSE
        ' a number, true, false or null
        q = p
        DO WHILE p <= LEN(arcgSrc)
            c = ASC(arcgSrc, p)
            IF c <= 32 OR c = 44 OR c = 93 OR c = 125 THEN EXIT DO
            p = p + 1
        LOOP
        key = MID$(arcgSrc, q, p - q)
        IF key = "" OR (INSTR("-0123456789", LEFT$(key, 1)) = 0 AND key <> "true" AND key <> "false" AND key <> "null") THEN arcgBad = -1: EXIT FUNCTION
        IF key <> "null" THEN arcgNodeText(n) = key
    END IF
END FUNCTION

' The JSON text at p, whose quotation mark is there.
FUNCTION arcJsonText$ (p AS LONG)
    DIM q AS LONG, s AS STRING, c AS LONG, from AS LONG, d AS LONG
    IF MID$(arcgSrc, p, 1) <> CHR$(34) THEN arcgBad = -1: EXIT FUNCTION
    p = p + 1
    from = p
    DO
        q = INSTR(p, arcgSrc, CHR$(34))
        IF q = 0 THEN arcgBad = -1: EXIT FUNCTION
        c = arcBackslash&(p, q)
        IF c = 0 THEN s = s + MID$(arcgSrc, p, q - p): p = q + 1: EXIT DO
        s = s + MID$(arcgSrc, p, c - p)
        p = c + 2
        SELECT CASE MID$(arcgSrc, c + 1, 1)
            CASE "n": s = s + CHR$(10)
            CASE "t": s = s + CHR$(9)
            CASE "r": s = s + CHR$(13)
            CASE "b": s = s + CHR$(8)
            CASE "f": s = s + CHR$(12)
            CASE "u"
                d = arcHex&(MID$(arcgSrc, c + 2, 4)): p = c + 6
                ' two of them are one character beyond &HFFFF
                IF d >= &HD800& AND d <= &HDBFF& AND MID$(arcgSrc, p, 2) = "\u" THEN
                    q = arcHex&(MID$(arcgSrc, p + 2, 4))
                    IF q >= &HDC00& AND q <= &HDFFF& THEN d = 65536 + (d - &HD800&) * 1024 + q - &HDC00&: p = p + 6
                END IF
                IF d < 0 THEN arcgBad = -1: EXIT FUNCTION
                s = s + arcUtf8$(d)
            CASE CHR$(34), "\", "/": s = s + MID$(arcgSrc, c + 1, 1)
            CASE ELSE: arcgBad = -1: EXIT FUNCTION
        END SELECT
    LOOP
    arcJsonText$ = s
END FUNCTION

' The first \ from p up to q, or 0.
FUNCTION arcBackslash& (p AS LONG, q AS LONG)
    DIM i AS LONG
    FOR i = p TO q - 1
        IF ASC(arcgSrc, i) = 92 THEN arcBackslash& = i: EXIT FUNCTION
    NEXT
END FUNCTION

' The number of four hexadecimal digits; -1 when they are none.
FUNCTION arcHex& (s AS STRING)
    DIM i AS LONG, v AS LONG, c AS LONG
    arcHex& = -1
    IF LEN(s) <> 4 THEN EXIT FUNCTION
    FOR i = 1 TO 4
        c = INSTR("0123456789ABCDEF", UCASE$(MID$(s, i, 1)))
        IF c = 0 THEN EXIT FUNCTION
        v = v * 16 + c - 1
    NEXT
    arcHex& = v
END FUNCTION

' Reads the XML element at p as a node: its attributes and the elements in it are its
' children, and the text between them is its text.
FUNCTION arcXml& (p AS LONG, deep AS LONG)
    arcXml& = arcXmlIn&(p, 0, 0, deep)
END FUNCTION

FUNCTION arcXmlIn& (p AS LONG, up AS LONG, before AS LONG, deep AS LONG)
    DIM n AS LONG, last AS LONG, q AS LONG, called AS STRING, mark AS STRING, k AS LONG
    IF deep > 100 OR MID$(arcgSrc, p, 1) <> "<" THEN arcgBad = -1: EXIT FUNCTION
    p = p + 1
    called = arcXmlName$(p)
    IF called = "" THEN arcgBad = -1: EXIT FUNCTION
    n = arcNode&(called, up, before)
    IF n = 0 THEN EXIT FUNCTION
    arcXmlIn& = n
    DO ' the attributes
        arcSkip p
        mark = MID$(arcgSrc, p, 1)
        IF mark = ">" THEN p = p + 1: EXIT DO
        IF mark = "/" AND MID$(arcgSrc, p + 1, 1) = ">" THEN p = p + 2: EXIT FUNCTION
        called = arcXmlName$(p)
        arcSkip p
        IF called = "" OR MID$(arcgSrc, p, 1) <> "=" THEN arcgBad = -1: EXIT FUNCTION
        p = p + 1
        arcSkip p
        mark = MID$(arcgSrc, p, 1)
        IF mark <> CHR$(34) AND mark <> "'" THEN arcgBad = -1: EXIT FUNCTION
        q = INSTR(p + 1, arcgSrc, mark)
        IF q = 0 THEN arcgBad = -1: EXIT FUNCTION
        last = arcNode&(called, n, last)
        IF last = 0 THEN EXIT FUNCTION
        arcgNodeText(last) = arcUnXml$(MID$(arcgSrc, p + 1, q - p - 1))
        p = q + 1
    LOOP
    DO ' what is between its tags
        q = INSTR(p, arcgSrc, "<")
        IF q = 0 THEN arcgBad = -1: EXIT FUNCTION
        IF q > p THEN arcgNodeText(n) = arcgNodeText(n) + arcUnXml$(MID$(arcgSrc, p, q - p))
        p = q
        IF MID$(arcgSrc, p, 2) = "</" THEN
            p = p + 2
            IF arcXmlName$(p) <> arcgNodeName(n) THEN arcgBad = -1: EXIT FUNCTION
            arcSkip p
            IF MID$(arcgSrc, p, 1) <> ">" THEN arcgBad = -1: EXIT FUNCTION
            p = p + 1
            EXIT FUNCTION
        ELSEIF MID$(arcgSrc, p, 4) = "<!--" THEN
            q = INSTR(p + 4, arcgSrc, "-->")
            IF q = 0 THEN arcgBad = -1: EXIT FUNCTION
            p = q + 3
        ELSEIF MID$(arcgSrc, p, 9) = "<![CDATA[" THEN
            q = INSTR(p, arcgSrc, "]]>")
            IF q = 0 THEN arcgBad = -1: EXIT FUNCTION
            arcgNodeText(n) = arcgNodeText(n) + MID$(arcgSrc, p + 9, q - p - 9)
            p = q + 3
        ELSE
            k = arcXmlIn&(p, n, last, deep + 1)
            IF arcgBad THEN EXIT FUNCTION
            last = k
        END IF
    LOOP
END FUNCTION

FUNCTION arcXmlName$ (p AS LONG)
    DIM q AS LONG
    q = p
    DO WHILE p <= LEN(arcgSrc)
        SELECT CASE ASC(arcgSrc, p)
            CASE 0 TO 32, 34, 39, 47, 60, 61, 62: EXIT DO
        END SELECT
        p = p + 1
    LOOP
    arcXmlName$ = MID$(arcgSrc, q, p - q)
END FUNCTION

' A text of XML with its &amp; and the like as the characters they are.
FUNCTION arcUnXml$ (s AS STRING)
    DIM p AS LONG, q AS LONG, i AS LONG, t AS STRING, w AS STRING, c AS LONG
    p = 1
    DO
        q = INSTR(p, s, "&")
        IF q = 0 THEN EXIT DO
        t = t + MID$(s, p, q - p)
        i = INSTR(q, s, ";")
        IF i = 0 OR i > q + 10 THEN t = t + "&": p = q + 1: _CONTINUE
        w = MID$(s, q + 1, i - q - 1): p = i + 1
        SELECT CASE w
            CASE "amp": t = t + "&"
            CASE "lt": t = t + "<"
            CASE "gt": t = t + ">"
            CASE "quot": t = t + CHR$(34)
            CASE "apos": t = t + "'"
            CASE ELSE
                IF LEFT$(w, 2) = "#x" THEN c = VAL("&H" + MID$(w, 3) + "&") ELSE c = VAL(MID$(w, 2))
                IF LEFT$(w, 1) = "#" AND c > 0 THEN t = t + arcUtf8$(c)
        END SELECT
    LOOP
    IF p = 1 THEN arcUnXml$ = s ELSE arcUnXml$ = t + MID$(s, p)
END FUNCTION

' The child of a node with this name, or 0.
FUNCTION arcKid& (node AS LONG, name$)
    DIM i AS LONG
    IF node < 1 OR node > arcgNodeN THEN EXIT FUNCTION
    i = arcgNodeKid(node)
    DO WHILE i
        IF arcgNodeName(i) = name$ THEN arcKid& = i: EXIT FUNCTION
        i = arcgNodeNext(i)
    LOOP
END FUNCTION

' The text of that child, or "".
FUNCTION arcField$ (node AS LONG, name$)
    DIM i AS LONG
    i = arcKid&(node, name$)
    IF i THEN arcField$ = arcgNodeText(i)
END FUNCTION

' Whether it is there and not false.
FUNCTION arcHas% (node AS LONG, name$)
    DIM i AS LONG
    i = arcKid&(node, name$)
    IF i THEN arcHas% = (arcgNodeText(i) <> "false")
END FUNCTION

' The first of many: a list called many$ in JSON, elements called one$ in XML.
FUNCTION arcFirstOf& (node AS LONG, one$, many$)
    DIM i AS LONG
    i = arcKid&(node, many$)
    IF i THEN arcFirstOf& = arcgNodeKid(i) ELSE arcFirstOf& = arcKid&(node, one$)
END FUNCTION

FUNCTION arcNextOf& (node AS LONG, one$)
    DIM i AS LONG
    i = arcgNodeNext(node)
    IF arcgNodeName(node) <> "" THEN
        DO WHILE i
            IF arcgNodeName(i) = one$ THEN EXIT DO
            i = arcgNodeNext(i)
        LOOP
    END IF
    arcNextOf& = i
END FUNCTION

' A custom property of a node.
FUNCTION arcProp$ (node AS LONG, name$)
    DIM i AS LONG, k AS LONG
    i = arcKid&(node, "properties")
    IF i THEN i = arcgNodeKid(i)
    DO WHILE i
        IF arcField$(i, "name") = name$ THEN
            k = arcKid&(i, "value")
            ' XML has a text of several lines between the tags
            IF k THEN arcProp$ = arcgNodeText(k) ELSE arcProp$ = arcgNodeText(i)
            EXIT FUNCTION
        END IF
        i = arcgNodeNext(i)
    LOOP
END FUNCTION

' The number in a text of the file; 0 for a &H number too long for a whole number, which
' stops the game with error 6 in VAL.
FUNCTION arcFileNum# (s AS STRING)
    DIM i AS LONG
    IF LEN(s) > 18 THEN
        i = 1
        DO WHILE i < LEN(s) AND (ASC(s, i) = 32 OR ASC(s, i) = 9): i = i + 1: LOOP
        IF ASC(s, i) = 38 THEN EXIT FUNCTION
    END IF
    arcFileNum# = VAL(s)
END FUNCTION

FUNCTION arcWhole& (s AS STRING, otherwise AS LONG)
    DIM v AS DOUBLE
    arcWhole& = otherwise
    IF s = "" THEN EXIT FUNCTION
    v = arcFileNum#(s)
    IF ABS(v) < 1000000000# THEN arcWhole& = v
END FUNCTION

FUNCTION arcOr! (s AS STRING, otherwise AS SINGLE)
    IF s = "" THEN arcOr! = otherwise ELSE arcOr! = arcFileNum#(s)
END FUNCTION

FUNCTION arcIsOn% (s AS STRING, otherwise AS LONG)
    IF s = "" THEN arcIsOn% = otherwise ELSE arcIsOn% = (LCASE$(s) = "true" OR s = "1")
END FUNCTION
