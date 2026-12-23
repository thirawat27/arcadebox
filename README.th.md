# arcadebox

ทำเกม 2 มิติด้วยคำสั่ง BASIC ธรรมดาของ [QBNex](https://github.com/thirawat27/QBNex) มีทั้งสไปรต์ แอนิเมชัน
แผนที่แบบช่อง กล้อง ปุ่มกดและจอยเกม เสียง เพลง ซินธิไซเซอร์และเพลงแบบแทร็กเกอร์ เอฟเฟกต์ และการเก็บคะแนน
เขียนด้วยภาษา QBNex ล้วน ไฟล์เดียว ไม่มีไลบรารีภายนอก ใช้ได้เหมือนกันบน Windows, Linux และ macOS

[English](README.md)

<p align="center"><img src="docs/images/showcase.gif" width="640" alt="ฉากต่าง ๆ ในตัวอย่าง showcase"></p>

```basic
'$IMPORT:'arcadebox'

Game "เก็บเหรียญ", 160, 120
PictureArt "cat", "o....o..|oo..oo..|oooooo..|okokoo.o|oooooo.o|.ooooooo|.oooooo.|.o.oo.o."
PictureArt "coin", ".yyyy.|yywyyy|ywyyyY|yyyyyY|yyyyYY|.yyYY."

DIM cat AS Sprite, coin AS Sprite
cat.Place 80, 60, "cat"
coin.Place 30, 30, "coin"

DO WHILE GameOpen
    cat.MoveByKeys 1.5
    IF cat.Touches(coin) THEN
        score = score + 1
        GameSound "coin"
        coin.Place RandomFrom(10, 150), RandomFrom(20, 110)
    END IF
    coin.Draw
    cat.Draw
    GameText 4, 4, "เหรียญ" + STR$(score)
LOOP
SYSTEM
```

ครบทั้งเกมแล้ว ไม่ต้องมีไฟล์ภาพ ไม่ต้องมีไฟล์เสียง ไม่ต้องตั้งค่าอะไร ลูปทำงานวินาทีละ 60 รอบ
แมวเดินด้วยปุ่มลูกศร W A S D หรือจอยเกมก็ได้ หน้าต่างขยายภาพให้เองพอดีจอ และกด F11 เพื่อเล่นเต็มจอ

## ติดตั้ง

```sh
qbit install arcadebox          # จากทะเบียนกลาง
qbit install ./arcadebox        # หรือจากสำเนาของ repo นี้
```

`qbit update arcadebox` อัปเดตเป็นรุ่นใหม่ ดูแพ็กเกจอื่นได้ที่ [ทะเบียนของ qbit](https://github.com/thirawat27/qbit-registry)

## Showcase

[`examples/showcase.bas`](examples/showcase.bas) รวมทุกอย่างที่ทำได้ไว้ทีละฉากและเล่นเองอัตโนมัติ
กดซ้ายขวาเพื่อเปลี่ยนฉาก และใช้เมาส์เข้าไปเล่นด้วยได้

```sh
qb run examples/showcase.bas
```

<table align="center">
  <tr>
    <td width="50%" align="center"><img src="docs/images/sprites.png" width="100%" alt="สไปรต์หลายร้อยตัว"><br><b>สไปรต์</b><br>หลายร้อยตัวพร้อมกัน</td>
    <td width="50%" align="center"><img src="docs/images/rockets.png" width="100%" alt="จรวดไล่ตามเป้า"><br><b>หมุนและไล่ตาม</b><br>ทุกมุม ทุกขนาด</td>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="docs/images/worlds.png" width="100%" alt="โลกแบบช่องมีเนินเขาด้านหลัง"><br><b>โลกกว้าง</b><br>แผนที่ กล้อง และการกระโดด</td>
    <td width="50%" align="center"><img src="docs/images/way.png" width="100%" alt="ผีในเขาวงกต"><br><b>ทางที่สั้นที่สุด</b><br>ศัตรูเดินอ้อมกำแพงเองได้</td>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="docs/images/effects.png" width="100%" alt="ดอกไม้ไฟ"><br><b>เอฟเฟกต์</b><br>ประกาย แสงวาบ ข้อความลอย จอสั่น</td>
    <td width="50%" align="center"><img src="docs/images/sounds.png" width="100%" alt="เสียงในตัว"><br><b>เสียง</b><br>มีให้ 9 เสียงโดยไม่ต้องใช้ไฟล์</td>
  </tr>
</table>

## เกมตัวอย่าง

<table align="center">
  <tr>
    <td width="33%" align="center"><img src="docs/images/platform.png" width="100%" alt="platform"><br><b><a href="examples/platform.bas">platform</a></b><br>วิ่ง กระโดด เก็บเหรียญ</td>
    <td width="33%" align="center"><img src="docs/images/shooter.png" width="100%" alt="shooter"><br><b><a href="examples/shooter.bas">shooter</a></b><br>ศัตรูเป็นระลอก ชีวิต และคะแนนสูงสุด</td>
    <td width="33%" align="center"><img src="docs/images/maze.png" width="100%" alt="maze"><br><b><a href="examples/maze.bas">maze</a></b><br>ผู้เล่นสองคนหนีผีสองตัว</td>
  </tr>
  <tr>
    <td width="33%" align="center"><img src="docs/images/music.png" width="100%" alt="music"><br><b><a href="examples/music.bas">music</a></b><br>เพลงประกอบ เสียงที่สร้างจากตัวเลข และเปียโนบนคีย์บอร์ด</td>
    <td width="33%" align="center"><img src="docs/images/songs.png" width="100%" alt="songs"><br><b><a href="examples/songs.bas">songs</a></b><br>เพลงสามเพลง เกมช้าลงแต่เพลงไม่ช้าตาม</td>
  </tr>
</table>

## คำสั่ง

คำสั่งที่เกมใช้บ่อยที่สุด ดูทั้งหมดได้ที่ [docs/reference.md](docs/reference.md)

| | |
|---|---|
| `Game "ชื่อเกม", 320, 180` | เปิดหน้าต่าง ขนาดเป็นพิกเซลของเกม |
| `DO WHILE GameOpen` ... `LOOP` | หนึ่งรอบต่อหนึ่งเฟรม |
| `PictureArt "heart", ".r.r.\|rrrrr\|.rrr.\|..r.."` | วาดภาพด้วยตัวอักษร ใช้ `/` ขึ้นเฟรมถัดไป |
| `PictureFile "hero", "hero.png", 4` | ภาพจากไฟล์ ในที่นี้มี 4 เฟรม |
| `DIM hero AS Sprite` | สิ่งหนึ่งในเกม มี `x`, `y`, `vx`, `vy`, `pic`, `turn`, `size`, `flip` ... |
| `hero.Place 80, 60, "hero"` · `hero.Draw` · `hero.Hide` | วาง วาด ซ่อน |
| `hero.MoveByKeys 2` | เดินได้ทุกทิศ สำหรับเกมมุมมองจากด้านบน |
| `hero.WalkAndJump 1.6, 5` | ตัวเอกเกมกระโดด มีแรงโน้มถ่วงให้ |
| `ghost.FindWay hero.x, hero.y, 1` | เดินทางที่สั้นที่สุด อ้อมกำแพงเอง |
| `hero.Touches(ghost)` · `hero.TouchesAny(ghost())` | แตะกันหรือไม่ |
| `MapTile "#", "wall", "solid"` · `MapRow "#..#"` · `MapDraw` | โลกแบบช่อง |
| `hero.TakesTile("o")` | เก็บเหรียญออกจากแผนที่ |
| `CameraFollow hero` · `CameraShake 10` | กล้องตามตัว และจอสั่น |
| `KeyHeld("left")` · `KeyPressed("fire")` · `MousePressed` | ปุ่มและเมาส์ |
| `GameText 4, 4, "คะแนน"` · `CenterText 60, "พร้อม"` | เขียนภาษาไทยได้ตรง ๆ |
| `GameSound "jump"` · `GameMusic "song.ogg"` | เสียงและเพลง |
| `SongTrack "level", "square", "C4 E4 G4 C5"` · `GameSong "level", 120` | เพลงที่เขียนเป็นโน้ต |
| `SoundMake "zap", "laser", 7` · `GameSound "zap"` | เสียงเอฟเฟกต์ที่สร้างจากตัวเลข |
| `TunePattern "level", 1, "E5 lead \| C3 bass \| k"` · `TunePlay "level"` | เพลงแบบแทร็กเกอร์ เล่นอยู่เบื้องหลัง |
| `Burst x, y, GameColor("red")` · `PopText x, y, "+10"` | ประกายและข้อความลอย |
| `GameSave "best", score` · `best = GameLoad("best")` | เก็บไว้ใช้ครั้งหน้า |

### ของหลายชิ้นพร้อมกัน

```basic
DIM shot(1 TO 20) AS Sprite

i = SpareSprite(shot())                                   ' หาตัวที่ยังว่าง
IF i THEN shot(i).Place ship.x, ship.y, "shot": shot(i).vy = -5

FlySprites shot()                                         ' เคลื่อนทุกตัว ออกนอกจอแล้วหายไป
DrawSprites shot()
```

### เพลงที่ไม่ต้องใช้ไฟล์

```basic
SongTrack "level", "square", "E5 . G5 . C6 - B5 G5 | A5 - F5 - D5 - . ."
SongTrack "level", "triangle", "C3 - G3 - C3 - G3 - | F3 - C4 - D3 - A3 -"
SongTrack "level", "drums", "k . h . s . h ."      ' แทร็กที่สั้นกว่าจะเล่นซ้ำเอง

GameSong "level", 130                              ' 130 จังหวะต่อนาที เล่นวนไปเรื่อย ๆ
```

โน้ตหนึ่งตัวยาวครึ่งจังหวะ `-` คือลากเสียงต่อ และ `.` คือเงียบ เสียงจาก `GameSound` เล่นทับเพลงได้
และถึงเกมจะช้าลง เพลงก็ไม่สะดุด อ่านวิธีเขียนทั้งหมดได้ใน[คู่มือคำสั่ง](docs/reference.md#songs)
และฟังสามเพลงได้จาก [`examples/songs.bas`](examples/songs.bas)

### ซินธิไซเซอร์และแทร็กเกอร์

```basic
Instrument "lead", "pulse attack .01 decay .1 sustain .6 release .2 vibrato .2 5"
Instrument "bass", "triangle + square tune 12 mix .2"

' แต่ละแถวมีได้ถึง 8 แชนเนล: โน้ต เครื่องดนตรี ความดัง และเอฟเฟกต์
TuneTempo "level", 132, 4                          ' จังหวะต่อนาที และจำนวนแถวต่อจังหวะ
TunePattern "level", 1, "E5 lead | C3 bass | k / - | . | h / G5 g6 | C3 | s / - | . | h"
TunePattern "level", 2, "A5 | A2 | k / - | . | h / C6 | F2 | s / . | . | h"
TuneOrder "level", "1 1 2"
TunePlay "level"                                   ' เล่นอยู่เบื้องหลัง วนไปเรื่อย ๆ

TuneMML "theme", "t140 @lead o5 l8 e g >c4 <b a g4, @bass o3 l4 c g a"   ' หรือเขียนเป็น MML
SynthNote 1, "C5", "lead"                          ' เล่นโน้ตทันทีที่แชนเนล 1

SoundMake "zap", "laser", 7                        ' เสียงจากตัวเลข: jump, coin, laser,
GameSound "zap"                                    '   explosion, hit, powerup หรือ random
TuneSave "level", "level.wav"                      ' ได้ไฟล์เดิมทุกครั้ง
```

เครื่องดนตรีหนึ่งชิ้นมีออสซิลเลเตอร์ได้ถึงสี่ตัว (square, triangle, saw, sine, noise) มีเอนเวโลป
ไวบราโต การไล่ระดับเสียง อาร์เปจโจ และฟิลเตอร์ตัดเสียงสูง เพลงถูกคำนวณทีละนิดในทุกเฟรมขณะที่เกมทำงาน
`SoundSave` และ `TuneSave` บันทึกเสียงหรือเพลงใดก็ได้เป็นไฟล์ WAV และโหลดเพลงจากไฟล์ข้อความได้ด้วย
คำทั้งหมดอยู่ใน[คู่มือคำสั่ง](docs/reference.md#the-synthesizer) และ [`examples/music.bas`](examples/music.bas)
เล่นเพลงพร้อมเสียงเอฟเฟกต์และเปียโนบนแป้นพิมพ์

### เล่นสองคน

`"left2"`, `"fire2"` และชื่ออื่นที่ลงท้ายด้วย 2 คือผู้เล่นคนที่สอง ซึ่งใช้ W A S D และจอยตัวที่สอง
สั่งด้วย `hero.MoveByKeys 2, 2` หรือ `hero.WalkAndJump 1.6, 5, .25, 2`

### ปรับแต่งเอง

```basic
GameBack GameColor("#203040")          ' สีพื้นหลัง
GameScale 4                            ' ใส่ก่อน Game: หน้าต่างใหญ่ 4 เท่า
SetKeys "bomb", "b, shift, pad y"      ' ปุ่มที่ตั้งเอง
PictureInk "r", _RGB32(200, 30, 60)    ' เปลี่ยนสีของตัวอักษร r
GameFont "pixel.ttf"                   ' ฟอนต์อื่นสำหรับข้อความทั้งหมด
```

ภาพไม่ขึ้นหรือเสียงไม่ดัง? ใส่ `GameWarnings` ไว้ต้นโปรแกรมตอนเขียนเกม ชื่อที่พิมพ์ผิดจะขึ้นที่ขอบล่างของหน้าต่าง
เช่น `no picture "heor"`

ในลูปยังใช้คำสั่งวาดของภาษาได้ทุกคำสั่ง (`LINE`, `PSET`, `CIRCLE`, `_PUTIMAGE`) โดยนับเป็นพิกเซลของเกม

## โครงของ repo

| ที่อยู่ | |
|---|---|
| `bas/arcadebox.bas` | ตัวโมดูล ทุกคำสั่งมีคำอธิบายอยู่ในนั้น |
| `docs/` | คู่มือคำสั่งและภาพ |
| `examples/` | `hello`, `platform`, `shooter`, `maze`, `songs`, `music` และ `showcase` (รวมทุกอย่าง) |
| `tests/cases/` | โปรแกรมทดสอบที่จำลองปุ่ม เมาส์ และจอย พร้อมผลที่ต้องได้ |

## สัญญาอนุญาต

[MIT](LICENSE) ใช้ แก้ไข และขายเกมที่ทำด้วย arcadebox ได้
ขอเพียงให้ประกาศลิขสิทธิ์และข้อความสัญญาอนุญาตอยู่กับสำเนาของ arcadebox
