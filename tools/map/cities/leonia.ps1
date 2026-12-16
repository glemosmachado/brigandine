# Leonia, the holy capital of Queen Lyonesse. Colour: white (docs/design/kingdoms.md).
# Dot-sourced by make-continent.ps1. Local 0,0 is 31338,31185; the city is 63x61
# tiles inside a white marble wall, the river runs past its east gate and the
# farms lie outside the south gate.
#
# A peaceful, pious city: the Queen's castle and the cathedral face each other
# over a garden plaza; candles and lamps burn everywhere, flowers grow in every
# spare patch of grass, and the townsfolk live by the bakery, the chandlery,
# the vintner, the apothecary and the inn on the avenue.
#
#   north      the Queen's castle (floors 4-7 above, 8-10 below); priests' house,
#              scriptorium, churchyard (west); house of healing, knights' hall (east)
#   centre     garden plaza: four flower beds, marble fountain, the first queen's
#              statue, market tents; cathedral (west), temple of light (east)
#   south      the avenue between the west and east gates: shops and the inn
#   outside    south: wheat, carrot and sunflower fields, an orchard, a farmstead and
#              the mill (wheat -> flour -> the bakery's ovens); west: the road, post
#              house, smithy and the queen's stable; east: the pilgrims' maze and the
#              knights' training hall. Each gate flies Leonia's white-and-blue banner.
#
# Multi-tile furniture comes from the map editor's own doodad brushes (Doodad,
# TableRow, BigTable in city-kit.ps1) so every piece is complete.

Set-CityOrigin 31338 31185
$W = 62; $H = 60

$Fx = @{
	Chest = 2480; TreasureChest = 2478; Barrel = 2523; Crate = 2471; Trough = 2524
	Candelabrum = 2912; Candlestick = 2918; CoalBasin = 2110; AngelStatue = 2031
	Throne = 2356; Harp = 2963; Carpet = 23454; ShrineStone = 1841; Tapestry = 2665; TapestryE = 2666
	SquareTable = 2315; SmallTable = 2319; FancyTable = 23418; WoodTable = 23698
	ChairS = 2360; ChairE = 2359; ChairN = 2358; ChairW = 2361          # facing south/east/north/west
	RedChairS = 2374; RedChairE = 2376; RedChairN = 2375; RedChairW = 2377
	GreenChairS = 2378; GreenChairN = 2379; RockingS = 2382; SofaS = 2366
	RockingN = 2383; RockingW = 2385
	# Facing rule: a piece's back goes to the wall, its front to the room. There is no
	# north-facing bench or wardrobe, so pews that look north to an altar are heavy
	# wooden chairs, and wardrobes/horizontal bookcases stand only on north walls.
	PewN = 8522; DrawerS = 2433; DrawerN = 2431; DrawerE = 2434; FlashyDrawerN = 2443
	Vase = 2876; FlowerBowl = 2983; IndoorPlant = 2982; PottedPlant = 30621
	Hay = 5493; HayLow = 5494; Straw = 5484; Wheat = 3653; WheatGreen = 3652; WheatYoung = 3651
	Sunflowers = 3666; Sunflower = 3667; CarrotTops = 15638; CarrotLeaves = 15637
	GraveFlowers = 22873; CherryTree = 9225; Dirt = 103
}
$Flowers = 6225, 6226, 6227, 6228, 6229, 6230, 2981, 25691, 38025, 38026, 38027, 38028, 3667, 102
$FlowerBeds = 108, 109              # whole tiles of low flowering bushes, yellow and purple
function Rnd($x, $y, $n) { [Math]::Abs((($x + 977) * 73856093) -bxor (($y + 331) * 19349663)) % $n }

# Lit lamps and candles. Wall pieces hang on the inner face: a north wall takes the
# south-facing piece (alt 0), a west wall the east-facing one (alt 1).
function Lamp($x, $y) { Doodad 7 $x $y 'yalahar street lamp - on' }
function WallLamp($z, $x, $y, $alt) { Doodad $z $x $y 'wall lamp - lit' $alt }
function WallCandle($z, $x, $y, $alt) { Doodad $z $x $y 'wall candle - lit' $alt }
function Bench($z, $x, $y) { Doodad $z $x $y 'bench' }                     # two tiles, x and x+1
function BenchV($z, $x, $y) { Doodad $z $x $y 'bench' 1 }                  # two tiles, y and y+1
function Bed($z, $x, $y, $kind = 'normal bed') { Doodad $z $x $y $kind }  # two tiles, y and y+1
function Wardrobe($z, $x, $y) { Doodad $z $x $y 'normal wardrobe' }        # two tiles, x and x+1
function Oven($z, $x, $y) { Doodad $z $x $y 'oven - on' }
function Coffin($z, $x, $y, $rose) { Doodad $z $x $y "stone coffin ($rose rose)" }   # two tiles, y and y+1

# A house shell: walls on every floor, the roof, the street door, windows and the
# stairs. Furniture is laid by hand for each house.
function House([int]$l, [int]$t, [int]$r, [int]$b, [int]$doorX, [int]$doorY, [int]$floors, $floor = $Ids.Wood) {
	foreach ($i in 0..($floors - 1)) { Walls (7 - $i) $l $t $r $b $Marble $floor }
	Roof (7 - $floors) $l $t $r $b
	Door 7 $doorX $doorY $Marble
	$inX = [Math]::Min([Math]::Max($doorX, $l + 1), $r - 1); $inY = [Math]::Min([Math]::Max($doorY, $t + 1), $b - 1)
	KeepFree 7 $inX $inY
}

# --- ground: grass inside the wall, streets, plaza --------------------------------
for ($x = 0; $x -le $W; $x++) { for ($y = 0; $y -le $H; $y++) {
	G 7 $x $y ([Continent]::Ground('L', $script:CityX + $x, $script:CityY + $y))
} }
Area 7 1 47 ($W - 1) 50 $Ids.Street            # the avenue, west gate to east gate
Area 7 30 21 32 ($H - 1) $Ids.Street           # castle to south gate
Area 7 13 2 17 22 $Ids.Street                  # west lane
Area 7 45 2 48 22 $Ids.Street                  # east lane
Area 7 13 21 48 22 $Ids.Street                 # castle forecourt
Area 7 18 23 44 46 $Ids.WhiteMarble            # the plaza
Area 7 9 46 11 46 $Ids.Street                  # cathedral steps
Area 7 2 20 11 23 11711                        # the churchyard

# --- the city wall and its three gates --------------------------------------------
for ($x = 0; $x -le $W; $x++) { foreach ($y in 0, $H) { P 7 $x $y $Marble.h } }
for ($y = 1; $y -lt $H; $y++) { foreach ($x in 0, $W) { P 7 $x $y $Marble.v } }
Strip 7 0 0; P 7 0 0 $Marble.pole
Strip 7 $W $H; P 7 $W $H $Marble.corner
Strip 7 0 $H; P 7 0 $H $Marble.v
foreach ($y in 47..49) { foreach ($x in 0, $W) { G 7 $x $y $Ids.Street } }   # west and east gates
foreach ($x in 30..32) { G 7 $x $H $Ids.Street }                             # south gate

# --- the Queen's castle: x 18..44, y 2..20 ------------------------------------------
# Floor 7: throne hall (north), guard room, entrance hall, kitchen (south).
Walls 7 18 2 44 20 $Marble $Ids.WhiteMarble
WallH 7 13 19 43 $Marble
WallV 7 26 14 19 $Marble
WallV 7 36 14 19 $Marble
Door 7 31 20 $Marble; Door 7 31 13 $Marble; Door 7 26 16 $Marble; Door 7 36 16 $Marble
KeepFree 7 31 19; KeepFree 7 31 12; KeepFree 7 31 14; KeepFree 7 27 16; KeepFree 7 35 16; KeepFree 7 25 16; KeepFree 7 37 16
foreach ($x in 22, 40) { Window 7 $x 20 $Marble }
foreach ($y in 6, 10) { Window 7 18 $y $Marble; Window 7 44 $y $Marble }
# The throne hall: a white aisle to the throne, knights of stone along it, angels
# behind the throne, and light from candelabra and lamps on the walls.
foreach ($y in 5..12 + 14..19) { foreach ($x in 30..32) { P 7 $x $y $Fx.Carpet } }
F 7 31 4 $Fx.Throne
foreach ($x in 29, 33) { F 7 $x 4 $Fx.FlowerBowl }
foreach ($x in 25, 37) { F 7 $x 3 $Fx.AngelStatue }
foreach ($x in 28, 34) { F 7 $x 3 $Fx.Candelabrum }
foreach ($y in 7, 10) { Doodad 7 28 $y 'knight statue'; Doodad 7 34 $y 'knight statue' 0 1 }
foreach ($p in @(@(20, 4), @(42, 4), @(20, 11), @(42, 11))) { F 7 $p[0] $p[1] $Fx.Candelabrum }
foreach ($x in 22, 26, 36, 40) { P 7 $x 2 $Fx.Tapestry }
foreach ($x in 20, 24, 38, 42) { WallLamp 7 $x 2 0 }
foreach ($y in 4, 8, 12) { WallLamp 7 18 $y 1 }
foreach ($p in @(@(21, 7), @(41, 7))) { F 7 $p[0] $p[1] $Fx.IndoorPlant }
foreach ($x in 28, 34) { P 7 $x 13 $Fx.Tapestry }
# Guard room (west of the entrance), with the stairs up to the royal floor.
Stair 20 16 6
F 7 23 17 $Fx.SquareTable; F 7 22 17 $Fx.ChairE; F 7 24 17 $Fx.ChairW; F 7 23 16 $Fx.ChairS
Doodad 7 24 14 'large trunk'; F 7 19 19 $Fx.Barrel; F 7 25 19 $Fx.Chest
WallLamp 7 22 13 0
# Entrance hall: benches for those waiting on the Queen.
Bench 7 28 15; Bench 7 33 15
foreach ($x in 28, 29, 33, 34) { F 7 $x 18 $Fx.PewN }     # the back row looks north, to the throne
WallCandle 7 29 13 0; WallCandle 7 33 13 0
# Kitchen (east), with the stairs down to the cellar.
Stair 42 16 7
Oven 7 43 14; Oven 7 43 18
Doodad 7 38 14 'large cauldron'
TableRow 7 38 41 19 'wooden counter'
F 7 40 17 $Fx.SquareTable; F 7 39 17 $Fx.ChairE
F 7 37 19 $Fx.Barrel; F 7 41 14 $Fx.Barrel; F 7 40 14 $Fx.Crate
WallLamp 7 39 13 0

# Floor 6: the royal quarters.
Walls 6 18 2 44 20 $Marble $Ids.WhiteMarble
WallH 6 12 19 43 $Marble
WallV 6 31 3 11 $Marble
WallV 6 26 13 19 $Marble
WallV 6 36 13 19 $Marble
Door 6 25 12 $Marble; Door 6 37 12 $Marble; Door 6 26 16 $Marble; Door 6 36 16 $Marble
KeepFree 6 25 11; KeepFree 6 25 13; KeepFree 6 37 11; KeepFree 6 37 13; KeepFree 6 25 16; KeepFree 6 27 16; KeepFree 6 35 16; KeepFree 6 37 16
foreach ($x in 25, 37) { Window 6 $x 2 $Marble }
foreach ($y in 6, 16) { Window 6 18 $y $Marble; Window 6 44 $y $Marble }
# The Queen's bedchamber: a double bed, wardrobe, dresser and mirror, a fur rug.
Bed 6 21 4; Bed 6 22 4
Wardrobe 6 24 3; Doodad 6 27 3 'flashy drawer'; Doodad 6 28 3 'mirror stand'; F 6 30 3 $Fx.Candelabrum
foreach ($x in 21..24) { foreach ($y in 7..9) { F 6 $x $y $Fx.Carpet } }
F 6 28 8 $Fx.SofaS; F 6 29 9 $Fx.SmallTable; F 6 29 9 $Fx.Vase; F 6 20 10 $Fx.IndoorPlant
foreach ($x in 20, 26) { P 6 $x 2 $Fx.Tapestry }
WallCandle 6 18 9 1; WallCandle 6 23 2 0
# The library.
TableRow 6 32 36 3 'bookcase'; TableRow 6 38 42 3 'bookcase'
F 6 37 7 $Fx.FancyTable; F 6 38 7 $Fx.FancyTable; F 6 37 6 $Fx.RedChairS; F 6 38 8 $Fx.RedChairN; F 6 37 7 $Fx.Candlestick
F 6 33 10 $Fx.RockingN; F 6 43 10 $Fx.PottedPlant
WallLamp 6 34 2 0; WallLamp 6 41 2 0
# Sitting room with the stairs up; the Queen's private chapel to the east.
Stair 34 16 5
Doodad 6 28 14 'redwhite sofa'; F 6 31 14 $Fx.SmallTable; F 6 31 14 $Fx.FlowerBowl; F 6 33 14 $Fx.Harp; F 6 27 18 $Fx.IndoorPlant
WallCandle 6 30 12 0
TableRow 6 40 42 14 'decorative altar'; F 6 40 14 $Fx.Candlestick; F 6 42 14 $Fx.Candlestick
F 6 39 14 $Fx.Candelabrum; F 6 43 14 $Fx.Candelabrum
foreach ($x in 39..42) { F 6 $x 17 $Fx.PewN }
P 6 41 12 $Fx.Tapestry
# The guards' rest room over the guard room.
F 6 22 16 $Fx.SquareTable; F 6 21 16 $Fx.ChairE; F 6 23 16 $Fx.ChairW; F 6 22 16 $Fx.Candlestick
Bed 6 24 17 'red bed'; F 6 19 14 $Fx.Chest; WallCandle 6 18 17 1

# Floor 5: the council hall in the keep; roof over the rest of the castle.
Roof 5 18 2 44 20
Walls 5 24 6 38 18 $Marble $Ids.WhiteMarble
foreach ($x in 28, 34) { Window 5 $x 6 $Marble; Window 5 $x 18 $Marble }
BigTable 5 28 33 11
foreach ($x in 28..33) { F 5 $x 10 $Fx.RedChairS; F 5 $x 13 $Fx.RedChairN }
F 5 27 11 $Fx.RedChairE; F 5 34 11 $Fx.RedChairW
foreach ($x in 27, 35) { P 5 $x 6 $Fx.Tapestry }
foreach ($p in @(@(25, 7), @(37, 7), @(25, 17), @(37, 17))) { F 5 $p[0] $p[1] $Fx.Candelabrum }
foreach ($y in 9, 14) { WallLamp 5 24 $y 1 }
Stair 26 10 4

# Floor 4: the open terrace on top of the keep, a garden in the sky.
Area 4 24 6 38 18 $Ids.WhiteMarble
F 4 31 12 $Fx.AngelStatue
foreach ($p in @(@(24, 6), @(38, 6), @(24, 18), @(38, 18))) { F 4 $p[0] $p[1] $Fx.CoalBasin }
foreach ($p in @(@(28, 8), @(34, 8), @(28, 16), @(34, 16), @(31, 7), @(31, 17))) { F 4 $p[0] $p[1] $Fx.PottedPlant }
Bench 4 30 15

# Floor 8: cellar. Wine to the west, stores to the east.
Walls 8 18 2 44 20 $StoneWall $Ids.Cellar
WallV 8 31 3 19 $StoneWall
Door 8 31 10 $StoneWall; KeepFree 8 30 10; KeepFree 8 32 10
foreach ($x in 20..29) { foreach ($y in 4, 7) { F 8 $x $y $Fx.Barrel } }
foreach ($x in 21, 25, 29) { Doodad 8 $x 11 'rain barrel - closed' }
foreach ($p in @(@(33, 4), @(34, 4), @(35, 4), @(38, 4), @(39, 4), @(33, 8), @(34, 8), @(40, 8))) { F 8 $p[0] $p[1] $Fx.Crate }
Doodad 8 36 12 'large trunk' 0; F 8 39 12 $Fx.Chest
foreach ($p in @(@(19, 3), @(32, 3), @(43, 19))) { F 8 $p[0] $p[1] $Fx.Candlestick }
WallLamp 8 25 2 0; WallLamp 8 37 2 0
Stair 20 18 8

# Floor 9: the treasury.
Walls 9 18 10 34 20 $StoneWall $Ids.Cellar
WallV 9 27 11 19 $StoneWall
Door 9 27 15 $StoneWall; KeepFree 9 26 15; KeepFree 9 28 15
foreach ($p in @(@(29, 12), @(30, 12), @(31, 12))) { F 9 $p[0] $p[1] $Fx.TreasureChest }
F 9 29 18 $Fx.TreasureChest; F 9 33 18 $Fx.Candelabrum; F 9 19 11 $Fx.Candelabrum
Doodad 9 21 12 'large trunk'; Doodad 9 23 12 'large trunk'
Stair 32 15 9

# Floor 10: the crypt of the queens of Leonia.
Walls 10 26 8 38 20 $StoneWall $Ids.Cellar
foreach ($x in 28, 31, 34) { Doodad 10 $x 10 'sacrophagus - closed' }
foreach ($x in 28, 34) { Coffin 10 $x 14 'yellow' }
foreach ($x in 29, 33) { F 10 $x 11 $Fx.GraveFlowers }
F 10 31 18 $Fx.AngelStatue
foreach ($p in @(@(27, 9), @(37, 9), @(27, 19), @(37, 19))) { F 10 $p[0] $p[1] $Fx.Candelabrum }

# --- the cathedral: x 3..17, y 25..45 ------------------------------------------------
Walls 7 3 25 17 45 $Marble $Ids.WhiteMarble
Door 7 10 45 $Marble; Door 7 17 35 $Marble; KeepFree 7 10 44; KeepFree 7 16 35
foreach ($y in 30, 40) { Window 7 3 $y $Marble; Window 7 17 $y $Marble }
# The sanctuary: an altar three tiles long under the angels, candles and the organ.
TableRow 7 9 11 28 'decorative altar'
F 7 9 28 $Fx.Candlestick; F 7 11 28 $Fx.Candlestick; F 7 10 28 $Fx.FlowerBowl
foreach ($x in 5, 15) { F 7 $x 26 $Fx.AngelStatue }
foreach ($x in 7, 13) { F 7 $x 27 $Fx.Candelabrum }
Doodad 7 4 28 'piano'
F 7 16 28 $Fx.Harp
foreach ($x in 6, 14) { P 7 $x 25 $Fx.Tapestry }
foreach ($x in 8, 12) { WallLamp 7 $x 25 0 }
foreach ($y in 33, 37, 43) { WallCandle 7 3 $y 1 }
# The nave: rows of chairs either side of the aisle, all looking north to the altar.
foreach ($y in 31, 33, 35, 37, 39, 41) { foreach ($x in 5..8 + 12..15) { F 7 $x $y $Fx.PewN } }
foreach ($y in 30..44) { P 7 10 $y $Fx.Carpet }
foreach ($x in 8, 12) { F 7 $x 44 $Fx.FlowerBowl }
Stair 4 43 6                                    # up to the choir loft
Stair 16 43 7                                   # down to the crypt
# Floor 6: choir loft over the south end; roof over the nave.
Roof 6 3 25 17 37
Walls 6 3 38 17 45 $Marble $Ids.WhiteMarble
foreach ($x in 10, 14) { Window 6 $x 45 $Marble }
foreach ($x in 9..14) { F 6 $x 40 $Fx.PewN }
F 6 12 43 $Fx.Harp; F 6 15 39 $Fx.Candelabrum; F 6 8 43 $Fx.Candelabrum
WallCandle 6 3 41 1
Stair 6 43 5
# Floor 5: bell tower; roof over the loft.
Roof 5 9 38 17 45
Walls 5 3 40 8 45 $Marble $Ids.WhiteMarble
Window 5 3 42 $Marble; Window 5 8 42 $Marble; Window 5 5 45 $Marble
Stair 5 41 4
F 5 7 44 $Fx.Candelabrum
# Floor 4: the lookout on the tower.
Area 4 3 40 8 45 $Ids.WhiteMarble
F 4 7 44 $Fx.CoalBasin; F 4 4 44 $Fx.CoalBasin
# Floor 8: the crypt, coffins laid with roses.
Walls 8 3 25 17 45 $StoneWall $Ids.Cellar
$roses = 'red', 'yellow', 'blue'
foreach ($y in 28, 32, 36, 40) { $i = 0; foreach ($x in 6, 9, 12) { Coffin 8 $x $y $roses[($i + $y) % 3]; $i++ } }
foreach ($p in @(@(4, 26), @(16, 26), @(4, 44))) { F 8 $p[0] $p[1] $Fx.Candelabrum }
foreach ($x in 7, 10, 13) { F 8 $x 26 $Fx.GraveFlowers }
Stair 5 30 8
# Floor 9: the catacombs, narrow halls lined with the dead.
Walls 9 3 28 17 45 $StoneWall $Ids.Cellar
WallV 9 8 33 44 $StoneWall
WallV 9 12 29 40 $StoneWall
foreach ($y in 33, 36, 39, 42) { Coffin 9 4 $y 'red' }
foreach ($y in 30, 33, 36) { Coffin 9 16 $y 'blue' }
foreach ($p in @(@(10, 30), @(10, 38), @(14, 43), @(6, 30))) { F 9 $p[0] $p[1] $Fx.Candlestick }
Stair 12 43 9
# Floor 10: the reliquary of the Rune Stone priests.
Walls 10 6 38 15 47 $StoneWall $Ids.Cellar
TableRow 10 9 11 40 'decorative altar'; F 10 10 41 $Fx.ShrineStone
foreach ($x in 8, 13) { F 10 $x 39 $Fx.AngelStatue; F 10 $x 45 $Fx.Candelabrum }
foreach ($x in 9, 11) { F 10 $x 40 $Fx.Candlestick }

# --- the temple of light: x 45..59, y 25..41 ------------------------------------------
Walls 7 45 25 59 41 $Marble $Ids.WhiteMarble
Door 7 45 33 $Marble; KeepFree 7 46 33; KeepFree 7 44 33
foreach ($x in 49, 55) { Window 7 $x 25 $Marble; Window 7 $x 41 $Marble }
Doodad 7 52 32 'marble fountain - on'
foreach ($p in @(@(46, 26), @(58, 26), @(46, 40), @(57, 40))) { Doodad 7 $p[0] $p[1] 'female statue with flame' }
foreach ($p in @(@(49, 29), @(55, 29), @(49, 37), @(55, 37))) { F 7 $p[0] $p[1] $Fx.CoalBasin }
foreach ($y in 30, 36) { P 7 59 $y $Fx.TapestryE }   # east wall: the east-facing sprite
foreach ($x in 51, 53) { P 7 $x 25 $Fx.Tapestry }
foreach ($x in 47..51) { P 7 $x 33 $Fx.Carpet }
foreach ($p in @(@(51, 31), @(54, 31), @(51, 34), @(54, 34))) { F 7 $p[0] $p[1] $Fx.FlowerBowl }
BenchV 7 57 31; BenchV 7 57 34; BenchV 7 48 28; BenchV 7 48 37
foreach ($x in 47, 57) { WallLamp 7 $x 25 0 }
foreach ($y in 28, 38) { WallCandle 7 45 $y 1 }
Stair 58 39 6
# Floor 6: the sisters' dormitory and the head priestess's room; roof above.
Walls 6 45 25 59 41 $Marble $Ids.WhiteMarble
WallV 6 53 26 40 $Marble
Door 6 53 33 $Marble; KeepFree 6 52 33; KeepFree 6 54 33
foreach ($x in 49, 55) { Window 6 $x 25 $Marble }
foreach ($x in 46, 48, 50) { Bed 6 $x 27; Bed 6 $x 37 }
Wardrobe 6 51 26; F 6 46 32 $Fx.DrawerE; F 6 48 34 $Fx.SmallTable; F 6 48 33 $Fx.ChairS; F 6 48 34 $Fx.Candlestick
WallCandle 6 45 30 1; WallCandle 6 51 25 0
Bed 6 55 27 'venorean bed'; TableRow 6 56 58 26 'bookcase'; F 6 56 31 $Fx.WoodTable; F 6 56 30 $Fx.ChairS; F 6 56 31 $Fx.Candlestick
F 6 58 35 $Fx.PottedPlant; F 6 55 38 $Fx.RockingN; WallCandle 6 53 29 1
Roof 5 45 25 59 41

# --- the garden plaza -------------------------------------------------------------
# Four flower beds around a marble cross; the fountain at the centre and the first
# queen's statue holding her flame to the castle.
foreach ($bed in @(@(20, 25, 27, 31), @(35, 25, 42, 31), @(20, 35, 27, 41), @(35, 35, 42, 41))) {
	$l, $t, $r, $b = $bed
	for ($x = $l; $x -le $r; $x++) { for ($y = $t; $y -le $b; $y++) {
		$edge = ($x -eq $l -or $x -eq $r -or $y -eq $t -or $y -eq $b)
		G 7 $x $y 11711; if ($edge) { P 7 $x $y $FlowerBeds[($x + $y) % 2] } else { if ((Rnd $x $y 3) -eq 0) { P 7 $x $y $Flowers[(Rnd $y $x $Flowers.Count)] } }
	} }
	P 7 ([int](($l + $r) / 2)) ([int](($t + $b) / 2)) $Fx.CherryTree
}
Doodad 7 30 32 'marble fountain - on'
Doodad 7 31 27 'female statue with flame'
foreach ($p in @(@(29, 27), @(33, 27))) { F 7 $p[0] $p[1] $Fx.FlowerBowl }
foreach ($p in @(@(28, 31), @(33, 31), @(28, 35), @(33, 35))) { Bench 7 $p[0] $p[1] }
foreach ($p in @(@(19, 24), @(43, 24), @(19, 33), @(43, 33), @(28, 24), @(34, 24))) { Lamp $p[0] $p[1] }
# Market tents along the avenue: bread, candles, wine, flowers and cloth.
foreach ($x in 20, 24, 36, 40) { Doodad 7 $x 43 'gray striped tent' }
F 7 22 44 $Fx.Barrel; F 7 26 44 $Fx.Crate; F 7 38 44 $Fx.Crate; F 7 42 44 $Fx.FlowerBowl; F 7 42 43 $Fx.PottedPlant
Doodad 7 27 43 'empty sugar cart'
foreach ($x in 19, 43) { Lamp $x 45 }

# --- the churchyard, between the scriptorium and the cathedral ---------------------
$i = 0
foreach ($x in 3, 5, 7, 9) { Coffin 7 $x 21 $roses[$i % 3]; $i++ }
foreach ($x in 4, 6, 8, 10) { P 7 $x 22 $Fx.GraveFlowers }
F 7 11 21 $Fx.AngelStatue; F 7 2 23 $Fx.CherryTree
Lamp 12 23

# --- the avenue and the lanes: lit at night, flowers in the verges -------------------
foreach ($x in 6, 14, 22, 40, 48, 56) { Lamp $x 46 }
foreach ($x in 10, 19, 29, 33, 49, 59) { Lamp $x 51 }
foreach ($y in 4, 10, 16) { Lamp 13 $y; Lamp 48 $y }
foreach ($p in @(@(1, 46), @(1, 50), @(61, 46), @(61, 50), @(29, 59), @(33, 59))) { Lamp $p[0] $p[1] }

# --- the avenue shops ----------------------------------------------------------------
# The bakery: ovens burning before dawn, a counter by the door, flour and barrels.
House 2 51 9 57 5 51 1
Window 7 4 57 $Marble
TableRow 7 3 6 54 'wooden counter'; F 7 4 54 $Fx.FlowerBowl
Oven 7 3 56; Oven 7 5 56
F 7 8 56 $Fx.Barrel; F 7 7 56 $Fx.Crate; F 7 8 52 $Fx.Barrel
F 7 8 54 $Fx.SmallTable; F 7 8 55 $Fx.ChairN
Doodad 7 9 53 'food shop sign' 0
WallLamp 7 3 51 0; WallCandle 7 2 55 1
# The chandlery: candles for every altar in the city, the family upstairs.
House 11 51 18 57 14 51 2
Window 7 16 57 $Marble
TableRow 7 12 13 54 'wooden counter'; TableRow 7 15 16 54 'wooden counter'
foreach ($x in 12, 13, 15, 16) { F 7 $x 54 $Fx.Candlestick }
foreach ($x in 12, 17) { F 7 $x 56 $Fx.Candelabrum }
F 7 14 56 $Fx.Crate; F 7 15 56 $Fx.DrawerN
Doodad 7 18 53 'tool shop sign' 0
WallCandle 7 11 53 1; WallCandle 7 16 51 0
Stair 17 53 6
WallV 6 14 52 56 $Marble; Door 6 14 55 $Marble; KeepFree 6 13 55; KeepFree 6 15 55
Window 6 12 57 $Marble
Bed 6 12 52; Bed 6 13 52; F 6 12 56 $Fx.DrawerN
Bed 6 15 52 'yellow bed'; F 6 16 52 $Fx.DrawerS; F 6 17 54 $Fx.PottedPlant
WallCandle 6 11 54 1; WallCandle 6 16 51 0
# The vintner: wine barrels in the shop, more in the cellar below.
House 20 51 27 57 23 51 1
Window 7 25 57 $Marble
TableRow 7 21 22 54 'wooden counter'; TableRow 7 24 26 54 'wooden counter'
foreach ($x in 23..26) { F 7 $x 56 $Fx.Barrel }
Doodad 7 26 52 'rain barrel - closed'; F 7 21 56 $Fx.SquareTable; F 7 22 56 $Fx.ChairW
Doodad 7 27 53 'grape shop sign' 0
WallLamp 7 25 51 0; WallCandle 7 20 55 1
Stair 21 53 7
Walls 8 20 51 27 57 $StoneWall $Ids.Cellar
foreach ($x in 22..26) { foreach ($y in 52, 55) { F 8 $x $y $Fx.Barrel } }
F 8 26 56 $Fx.Candlestick; F 8 21 56 $Fx.Crate
# The apothecary: herbs, potions and a sister who tends the sick, family upstairs.
House 50 51 58 57 54 51 2
Window 7 56 57 $Marble
TableRow 7 51 53 54 'wooden counter'; TableRow 7 55 56 54 'wooden counter'
foreach ($x in 51, 56) { F 7 $x 54 $Fx.PottedPlant }
F 7 53 54 $Fx.FlowerBowl
TableRow 7 51 53 52 'bookcase'; F 7 55 56 $Fx.FlashyDrawerN
Doodad 7 58 53 'fluid shop sign' 0
WallCandle 7 50 53 1; WallLamp 7 52 51 0
Stair 57 53 6
WallV 6 54 52 56 $Marble; Door 6 54 55 $Marble; KeepFree 6 53 55; KeepFree 6 55 55
Window 6 52 57 $Marble
Bed 6 51 52 'green bed'; F 6 52 56 $Fx.DrawerN; F 6 53 52 $Fx.IndoorPlant
Bed 6 55 52 'yellow bed'; F 6 56 52 $Fx.DrawerS; F 6 57 55 $Fx.RockingW
WallCandle 6 50 54 1

# The inn: tavern below, guest rooms on two floors above.
Walls 7 35 51 47 58 $Marble $Ids.Wood
Door 7 41 51 $Marble; KeepFree 7 41 52
foreach ($x in 37, 45) { Window 7 $x 51 $Marble }
TableRow 7 38 42 56 'wooden counter'
F 7 37 57 $Fx.Barrel; F 7 38 57 $Fx.Barrel; F 7 39 57 $Fx.Barrel; Oven 7 43 57
BigTable 7 37 39 53; foreach ($x in 37..39) { F 7 $x 55 $Fx.ChairN }; F 7 36 53 $Fx.ChairE; F 7 36 54 $Fx.ChairE
F 7 44 54 $Fx.SquareTable; F 7 43 54 $Fx.ChairE; F 7 45 54 $Fx.ChairW; F 7 44 53 $Fx.ChairS
F 7 38 53 $Fx.Candlestick; F 7 44 54 $Fx.Candlestick; F 7 45 57 $Fx.Harp
Doodad 7 47 53 'tavern sign' 0
WallLamp 7 39 51 0; WallLamp 7 43 51 0; WallCandle 7 35 55 1
Stair 46 53 6
foreach ($z in 6, 5) {
	Walls $z 35 51 47 58 $Marble $Ids.Wood
	WallH $z 55 36 46 $Marble
	WallV $z 39 56 57 $Marble; WallV $z 43 56 57 $Marble
	foreach ($x in 37, 41, 45) { Door $z $x 55 $Marble; KeepFree $z $x 54; KeepFree $z $x 56; Bed $z ($x - 1) 56; F $z ($x + 1) 57 $Fx.SmallTable; F $z ($x + 1) 57 $Fx.Candlestick }
	foreach ($x in 37, 45) { Window $z $x 51 $Marble }
	F $z 38 52 $Fx.PottedPlant; WallLamp $z 41 51 0
}
Stair 36 53 5
Roof 4 35 51 47 58

# --- north-west: the priests' house, the scriptorium -------------------------------
House 2 3 12 9 12 6 2
Window 7 4 9 $Marble
F 7 4 7 $Fx.SquareTable; F 7 3 7 $Fx.ChairE; F 7 5 7 $Fx.ChairW; F 7 4 7 $Fx.Candlestick
Oven 7 3 4; TableRow 7 5 7 4 'wooden counter'; F 7 8 8 $Fx.Barrel; F 7 9 4 $Fx.IndoorPlant
WallCandle 7 2 6 1
Stair 11 5 6
WallV 6 7 4 8 $Marble; Door 6 7 7 $Marble; KeepFree 6 6 7; KeepFree 6 8 7
Window 6 4 9 $Marble
Bed 6 3 4 'yellow bed'; Bed 6 5 4 'yellow bed'; F 6 3 8 $Fx.DrawerN
Bed 6 8 4 'red bed'; TableRow 6 9 10 4 'bookcase'; F 6 10 8 $Fx.PottedPlant
WallCandle 6 2 6 1; WallCandle 6 9 3 0
# The scriptorium: copyists' desks, shelves of scripture, the archive below.
Walls 7 2 12 12 19 $Marble $Ids.WhiteMarble
Roof 6 2 12 12 19
Door 7 12 15 $Marble; KeepFree 7 11 15
Window 7 2 15 $Marble
TableRow 7 3 10 13 'bookcase'
foreach ($x in 4, 8) { F 7 $x 16 $Fx.WoodTable; F 7 $x 15 $Fx.ChairS; F 7 $x 16 $Fx.Candlestick }
F 7 6 18 $Fx.FlowerBowl; F 7 10 18 $Fx.IndoorPlant
Doodad 7 12 17 'book shop sign' 0
WallCandle 7 2 17 1; WallLamp 7 6 12 0
Stair 3 17 7
Walls 8 2 12 12 19 $StoneWall $Ids.Cellar
TableRow 8 5 11 13 'bookcase'; TableRow 8 6 10 16 'bookcase'
F 8 10 18 $Fx.Chest; F 8 11 17 $Fx.Candlestick

# --- north-east: the house of healing, the knights' hall -----------------------------
Walls 7 49 3 60 9 $Marble $Ids.WhiteMarble
Roof 6 49 3 60 9
Door 7 49 6 $Marble; KeepFree 7 50 6
foreach ($x in 52, 54, 56, 58) { Bed 7 $x 4 'green bed' }
F 7 59 8 $Fx.SquareTable; F 7 58 8 $Fx.ChairE; F 7 59 8 $Fx.Candlestick
F 7 55 8 $Fx.Barrel; F 7 51 8 $Fx.Candelabrum; F 7 53 8 $Fx.FlowerBowl; F 7 50 4 $Fx.PottedPlant
WallCandle 7 53 3 0; WallCandle 7 57 3 0
Walls 7 49 12 60 19 $Marble $Ids.WhiteMarble
Walls 6 49 12 60 19 $Marble $Ids.WhiteMarble
Roof 5 49 12 60 19
Door 7 49 15 $Marble; KeepFree 7 50 15
BigTable 7 52 57 15
foreach ($x in 52..57) { F 7 $x 14 $Fx.RedChairS; F 7 $x 17 $Fx.RedChairN }
Doodad 7 59 13 'knight statue'; P 7 55 12 $Fx.Tapestry; P 7 52 12 $Fx.Tapestry
WallLamp 7 58 12 0; WallLamp 7 50 12 0
Stair 59 17 6
foreach ($x in 51, 53, 55, 57) { Bed 6 $x 13; F 6 $x 17 $Fx.Chest }
WallCandle 6 49 15 1

# --- the temple yard: an herb garden and the well -------------------------------------
Area 7 46 43 57 45 $Fx.Dirt
foreach ($x in 46..57) { if ($x % 2 -eq 0) { P 7 $x 43 $Fx.CarrotLeaves; P 7 $x 45 $Fx.CarrotTops } }
Doodad 7 59 43 'draw well'
Bench 7 58 46

# --- touches from the queen's city of Carlin (TibiaWiki): an outdoor chess board on
# the plaza, a garden lake, a florist among the market stalls -----------------------
for ($x = 28; $x -le 34; $x++) { for ($y = 36; $y -le 41; $y++) { G 7 $x $y $(if (($x + $y) % 2) { 410 } else { $Ids.WhiteMarble }) } }
foreach ($x in 29..33) { P 7 $x 37 3541; P 7 $x 40 3535 }                       # pawns
P 7 29 36 3543; P 7 33 36 3543; P 7 31 36 3544; P 7 29 41 3537; P 7 33 41 3537; P 7 31 41 3538
Area 7 51 21 58 23 4597                                                         # the still pond
foreach ($p in @(@(50, 21), @(59, 23), @(50, 23), @(59, 21))) { P 7 $p[0] $p[1] $FlowerBeds[($p[0] + $p[1]) % 2] }
Bench 7 54 24; F 7 60 22 $Fx.CherryTree; Lamp 49 24
foreach ($p in @(@(39, 45), @(40, 45), @(41, 45), @(43, 43))) { F 7 $p[0] $p[1] $(if ($p[0] % 2) { $Fx.FlowerBowl } else { $Fx.PottedPlant }) }

# --- the pilgrims' maze outside the east gate (after Ab'Dendriel's garden maze with
# the great tree at its heart, TibiaWiki): three hedge rings, openings alternating
# south/north/south, a blossom tree and a shrine stone in the middle --------------------
Area 7 63 23 77 39 $Ids.Grass
Ring 7 64 24 76 38 $Hedge; Strip 7 70 38
Ring 7 66 26 74 36 $Hedge; Strip 7 70 26
Ring 7 68 28 72 34 $Hedge; Strip 7 70 34
F 7 70 31 $Fx.CherryTree; P 7 70 32 $Fx.ShrineStone; Bench 7 69 29
foreach ($p in @(@(71, 29), @(69, 31), @(71, 31))) { P 7 $p[0] $p[1] $FlowerBeds[($p[0] + $p[1]) % 2] }
for ($x = 65; $x -le 75; $x++) { for ($y = 25; $y -le 37; $y++) {
	$t = Tile 7 $x $y
	if ($t.Count -eq 1 -and (Rnd $x $y 4) -eq 0 -and -not ($x -eq 70)) { P 7 $x $y $Flowers[(Rnd $y $x $Flowers.Count)] } } }
Area 7 63 40 74 50 $Ids.Grass
Area 7 63 47 71 49 $Ids.Street; Area 7 69 39 71 46 $Ids.Street                 # paved pilgrims' path from the east gate
Lamp 68 44; Lamp 72 41; Lamp 66 46

# --- the knights' training hall, outside the wall beside the temple yard (laid out in
# the map editor first): sparring machines in four stalls, racks on the north wall,
# a bench to rest on, braziers for light ----------------------------------------------
Walls 7 64 52 74 60 $Marble 486
Roof 6 64 52 74 60
Door 7 69 52 $Marble; KeepFree 7 69 53
Area 7 68 50 70 51 $Ids.Street                                                   # path from the pilgrims' road (3 wide, or grass borders cover it)
P 7 66 53 6109; P 7 67 53 6110; P 7 71 53 6111; P 7 72 53 6112                 # weapon and armour racks
F 7 65 53 $Fx.CoalBasin; F 7 73 53 $Fx.CoalBasin
BenchV 7 65 56
F 7 65 59 $Fx.Trough; F 7 73 59 $Fx.Barrel; F 7 73 58 $Fx.Crate
P 7 68 59 15710; P 7 70 59 15710                                                # target dummies
foreach ($p in @(@(66, 55), @(66, 58), @(72, 55), @(72, 58))) { Spawn 7 $p[0] $p[1] 1 'Training Machine' }

# --- outside the west gate: the road out, the post house and the queen's stable -------
# Pilgrims arrive by the west road; letters leave by it, and the riders who carry them
# keep their horses in a paddock across the road.
Area 7 -17 33 -1 59 $Ids.Grass
Area 7 -17 47 -1 49 $Ids.Street                                                 # the west road
foreach ($x in -4, -12) { Lamp $x 46; Lamp $x 50 }
# The post house, south of the road: a counter, sorting desk, sacks of parcels.
House -14 51 -6 57 -10 51 1
Window 7 -14 54 $Marble; Window 7 -6 54 $Marble
P 7 -12 50 3501                                                                 # mailbox by the door
TableRow 7 -13 -11 53 'wooden counter'; TableRow 7 -9 -7 53 'wooden counter'
P 7 -12 53 3505; P 7 -8 53 3503; P 7 -7 53 140                                 # a letter and parcels waiting
F 7 -10 56 $Fx.SquareTable; F 7 -11 56 $Fx.ChairE; F 7 -10 56 $Fx.Candlestick; P 7 -10 56 3505
F 7 -13 56 $Fx.Crate; F 7 -12 56 $Fx.Crate; F 7 -7 56 $Fx.Chest; F 7 -8 56 $Fx.PottedPlant
WallCandle 7 -14 56 1; WallLamp 7 -8 51 0
# The stable, north of the road: a fenced paddock, a stone shed with hay, two troughs.
Ring 7 -17 34 -3 45 $Fence; Door 7 -10 45 $Fence; KeepFree 7 -10 44
Walls 7 -16 35 -11 39 $StoneWall $Ids.Wood
Roof 6 -16 35 -11 39
Door 7 -13 39 $StoneWall; KeepFree 7 -13 40; KeepFree 7 -13 38
foreach ($p in @(@(-15, 36), @(-14, 36), @(-15, 37), @(-12, 36), @(-12, 37))) { F 7 $p[0] $p[1] $(if (($p[0] + $p[1]) % 2) { $Fx.Hay } else { $Fx.HayLow }) }
F 7 -15 38 $Fx.Barrel; WallLamp 7 -14 35 0
foreach ($p in @(@(-7, 37), @(-5, 41))) { F 7 $p[0] $p[1] $Fx.Trough }
foreach ($p in @(@(-8, 43), @(-5, 38), @(-9, 41))) { F 7 $p[0] $p[1] $Fx.Straw }
Spawn 7 -7 41 2 'Stable Horse' 'Grey Stable Horse' 'Stable Horse'

# The smithy beside the gate, as Thais keeps its blacksmith by the west gate: a lit
# forge, an anvil, a whetstone and a barrel of water to quench the iron. In a land at
# peace it shoes the stable's horses and mends ploughs more than it makes swords.
House -5 52 -1 57 -3 52 1 $Ids.Street
F 7 -4 53 $Fx.CoalBasin; P 7 -3 55 3458; P 7 -2 56 15826
F 7 -4 56 $Fx.Barrel; F 7 -2 53 $Fx.Crate; F 7 -4 55 $Fx.Crate
Window 7 -1 55 $Marble

# --- rabbits in the pilgrims' maze, nibbling the flowers ------------------------------
Spawn 7 65 31 1 'Garden Rabbit'; Spawn 7 75 31 1 'Garden Rabbit'

# --- flowers in every spare patch of grass inside the walls ---------------------------
for ($x = 1; $x -lt $W; $x++) { for ($y = 1; $y -lt $H; $y++) {
	$t = Tile 7 $x $y
	if ($t.Count -eq 1 -and $t[0] -notin 429, 409, 410, 408, 103, 1152, 4597 -and -not $script:Reserved["7,$x,$y"]) {
		$r = Rnd $x $y 100
		if ($r -lt 15) { P 7 $x $y $Flowers[(Rnd $y $x $Flowers.Count)] }
		elseif ($r -lt 20) { P 7 $x $y $FlowerBeds[$r % 2] }
	}
} }

# --- outside the south gate: the farms --------------------------------------------------
Area 7 1 61 ($W - 1) 86 11711
Area 7 30 61 32 86 $Fx.Dirt                      # the country road
# Wheat field (west): ripe wheat with a few late rows.
Area 7 3 63 13 71 $Fx.Dirt
for ($x = 3; $x -le 13; $x++) { for ($y = 63; $y -le 71; $y++) { P 7 $x $y $(if ($y % 4 -eq 1) { $Fx.WheatGreen } else { $Fx.Wheat }) } }
Ring 7 2 62 14 72 $Fence; Door 7 14 67 $Fence
# Carrot field (west), rows of leaves between furrows.
Area 7 3 76 13 84 $Fx.Dirt
for ($x = 3; $x -le 13; $x++) { foreach ($y in 76, 78, 80, 82, 84) { P 7 $x $y $(if ($x % 2) { $Fx.CarrotTops } else { $Fx.CarrotLeaves }) } }
Ring 7 2 75 14 85 $Fence; Door 7 14 80 $Fence
# The farmstead: a stone farmhouse, the yard with hay, a cart, a well and a trough.
Walls 7 17 63 26 70 $StoneWall $Ids.Wood
Roof 6 17 63 26 70
Door 7 26 66 $StoneWall; KeepFree 7 25 66; KeepFree 7 27 66
Window 7 20 70 $StoneWall; Window 7 17 66 $StoneWall
Doodad 7 18 64 'hay bed'; Doodad 7 20 64 'hay bed'
Oven 7 25 64; F 7 22 68 $Fx.SquareTable; F 7 21 68 $Fx.ChairE; F 7 23 68 $Fx.ChairW; F 7 22 68 $Fx.Candlestick
F 7 18 69 $Fx.Barrel; F 7 19 69 $Fx.Crate; F 7 24 69 $Fx.Chest
WallCandle 7 17 68 1; WallLamp 7 22 63 0
foreach ($p in @(@(18, 73), @(19, 73), @(18, 74), @(21, 82), @(22, 82))) { P 7 $p[0] $p[1] $Fx.Hay }
foreach ($p in @(@(20, 73), @(19, 74), @(22, 83))) { P 7 $p[0] $p[1] $Fx.HayLow }
Doodad 7 24 74 'empty sugar cart'
Doodad 7 22 77 'draw well'
F 7 25 79 $Fx.Trough; F 7 26 79 $Fx.Trough
Ring 7 16 72 28 85 $Fence; Door 7 28 78 $Fence
# Sunflower field (east).
Area 7 35 63 45 71 $Fx.Dirt
for ($x = 35; $x -le 45; $x++) { for ($y = 63; $y -le 71; $y++) { P 7 $x $y $(if ((Rnd $x $y 5) -eq 0) { $Fx.Sunflower } else { $Fx.Sunflowers }) } }
Ring 7 34 62 46 72 $Fence; Door 7 34 67 $Fence
# The orchard: blossom trees in rows, flowers in the grass, a bench in the shade.
for ($x = 49; $x -le 59; $x++) { for ($y = 63; $y -le 72; $y++) {
	if (($x - 49) % 3 -eq 0 -and ($y - 63) % 3 -eq 0) { P 7 $x $y $Fx.CherryTree }
	elseif ((Rnd $x $y 6) -eq 0) { P 7 $x $y $Flowers[(Rnd $y $x $Flowers.Count)] }
} }
Bench 7 50 74
# Young wheat (east), sown later than the west field.
Area 7 35 76 58 84 $Fx.Dirt
for ($x = 35; $x -le 58; $x++) { for ($y = 76; $y -le 84; $y++) { P 7 $x $y $(if ($y -le 79) { $Fx.WheatGreen } else { $Fx.WheatYoung }) } }
Ring 7 34 75 59 85 $Fence; Door 7 34 80 $Fence
# A wayside shrine on the road for the travellers who come to pray.
Doodad 7 33 73 'female statue with flame'; F 7 34 73 $Fx.FlowerBowl; Bench 7 33 74
foreach ($y in 66, 79) { Lamp 29 $y; Lamp 33 $y }
# A white-flower shrine between the fields (after the White Flower Temple south of
# Thais on TibiaWiki): the flame-bearing statue in a bed of white flowers.
Doodad 7 42 73 'female statue with flame'
foreach ($x in 38..46) { foreach ($y in 73, 74) { if (-not ($x -eq 42 -and $y -eq 73) -and -not ($y -eq 74 -and $x -in 44, 45)) {
	P 7 $x $y 102; P 7 $x $y 6226 } } }
foreach ($x in 37, 47) { P 7 $x 73 108; P 7 $x 74 109 }                          # bushes close the bed
Bench 7 44 74
# The mill beside the wheat field, as Thais has its mill by the bakery: the wheat is
# carried through the field's west gate, ground on the millstone (wheat on the stone
# gives flour, data-otservbr-global/scripts/actions/other/baking.lua) and taken up
# to the ovens in the city.
Area 7 -11 61 0 72 11711
Area 7 -1 67 1 67 $Fx.Dirt; Door 7 2 67 $Fence; KeepFree 7 1 67; KeepFree 7 3 67
Walls 7 -9 62 -2 70 $StoneWall $Ids.Wood
Roof 6 -9 62 -2 70
Door 7 -2 67 $StoneWall; KeepFree 7 -3 67; KeepFree 7 -1 67
Window 7 -5 70 $StoneWall
Doodad 7 -7 64 'horizontal mill'
foreach ($p in @(@(-4, 63), @(-3, 63), @(-3, 64))) { F 7 $p[0] $p[1] $Fx.Hay }
F 7 -8 69 $Fx.Crate; F 7 -7 69 $Fx.Crate; F 7 -3 69 $Fx.Barrel; F 7 -8 67 $Fx.Trough
P 7 -6 67 3605; P 7 -6 68 3603                                                  # a bunch of wheat, a bag of flour
WallLamp 7 -5 62 0; WallCandle 7 -9 65 1

# Farm animals (the island's harmless ones): hens and sheep in the yard, a pig by
# the trough, the farm dog at the gate, a cat asleep in the farmhouse.
Spawn 7 20 77 2 'Farm Chicken' 'Farm Chicken' 'Farm Chicken'
Spawn 7 24 81 3 'Farm Sheep' 'Farm Sheep' 'Farm Sheep'
Spawn 7 19 83 1 'Farm Pig'
Spawn 7 27 75 1 'Farm Dog'
Spawn 7 21 67 1 'Farm Cat'


# --- the gates: banners on the wall and a brazier each side outside ------------------
# Leonia's white-and-blue banner hangs on the wall face either side of each gate: on
# the east and south walls it faces arriving travellers, on the west wall the avenue.
foreach ($y in 46, 50) { Doodad 7 0 $y 'banner3' 1; Doodad 7 62 $y 'banner3' 1 }
foreach ($x in 29, 33) { Doodad 7 $x 60 'banner3' 0 }
foreach ($p in @(@(-2, 46), @(-2, 50), @(64, 46), @(64, 50), @(28, 61), @(34, 61))) { P 7 $p[0] $p[1] $Fx.CoalBasin }


Complete-City
