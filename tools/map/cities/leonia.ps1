# Leonia, the holy capital of Queen Lyonesse. Colour: white (docs/design/kingdoms.md).
# Dot-sourced by make-continent.ps1. Local 0,0 is 31338,31185; the city is 63x61
# tiles inside a white marble wall, and the river runs past its east gate.
#
#   north      the Queen's castle (floors 4-7 above, 8-10 below), lanes either side
#              priests' house, scriptorium (west); house of healing, hall of the
#              holy knights (east)
#   centre     marble plaza: fountain, statue of the first queen
#              cathedral (west, crypt and catacombs below, bell tower above)
#              temple of light (east, sisters' dormitory above)
#   south      the avenue between the west and east gates; houses and the inn
#
# Floors: 4, 5, 6 above ground (castle, cathedral tower, inn); 8, 9, 10 below
# (castle cellar, treasury and royal crypt; cathedral crypt, catacombs, reliquary).

Set-CityOrigin 31338 31185
# A fountain is four pieces, top-left at (x, y).
function Fountain($z, $x, $y) { F $z $x $y 1922; F $z ($x + 1) $y 1923; F $z $x ($y + 1) 1924; F $z ($x + 1) ($y + 1) 1925 }
$W = 62; $H = 60

$Fx = @{
	BedTop = 2487; BedBottom = 2488; Wardrobe = 2427; Dresser = 2441; Bookcase = 2435
	Table = 2317; Counter = 2320; ChairN = 2360; ChairW = 2359; ChairE = 2361; ChairS = 2358
	Oven = 2538; Barrel = 2523; Crate = 2471; Chest = 2480; TreasureChest = 2478
	Candelabrum = 2912; Candlestick = 2918; AngelStatue = 2031; SacredStatue = 2062; HeroStatue = 2027
	Throne = 2356; Bench = 2370; SofaChair = 2366; Harp = 2963; Organ = 2959; Altar = 3524
	StoneCoffin = 1983; Sarcophagus = 1983; Fountain = 1922; CoalBasin = 2110; StreetLamp = 2108
	Tapestry = 2665; Carpet = 23454; ShrineStone = 1841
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

# --- the city wall and its three gates --------------------------------------------
for ($x = 0; $x -le $W; $x++) { foreach ($y in 0, $H) { P 7 $x $y $Marble.h } }
for ($y = 1; $y -lt $H; $y++) { foreach ($x in 0, $W) { P 7 $x $y $Marble.v } }
Strip 7 0 0; P 7 0 0 $Marble.pole
Strip 7 $W $H; P 7 $W $H $Marble.corner
Strip 7 0 $H; P 7 0 $H $Marble.v
foreach ($y in 47..49) { foreach ($x in 0, $W) { G 7 $x $y $Ids.Street } }   # west and east gates
foreach ($x in 30..32) { G 7 $x $H $Ids.Street }                             # south gate
foreach ($p in @(@(1, 46), @(1, 50), @(61, 46), @(61, 50), @(29, 59), @(33, 59))) { P 7 $p[0] $p[1] $Fx.StreetLamp }

# --- the Queen's castle: x 18..44, y 2..20 ------------------------------------------
# Floor 7: throne hall (north), guard room, entrance hall, kitchen (south).
Walls 7 18 2 44 20 $Marble $Ids.WhiteMarble
WallH 7 13 19 43 $Marble
WallV 7 26 14 19 $Marble
WallV 7 36 14 19 $Marble
Door 7 31 20 $Marble; Door 7 31 13 $Marble; Door 7 26 16 $Marble; Door 7 36 16 $Marble
foreach ($x in 22, 40) { Window 7 $x 20 $Marble }
foreach ($y in 6, 10) { Window 7 18 $y $Marble; Window 7 44 $y $Marble }
foreach ($y in 5..12 + 14..19) { foreach ($x in 30..32) { P 7 $x $y $Fx.Carpet } }
F 7 31 4 $Fx.Throne
foreach ($x in 25, 37) { F 7 $x 3 $Fx.AngelStatue }
foreach ($x in 28, 34) { F 7 $x 4 $Fx.Candelabrum }
foreach ($p in @(@(20, 6), @(42, 6), @(20, 10), @(42, 10))) { F 7 $p[0] $p[1] $Fx.Candelabrum }
foreach ($x in 22, 26, 36, 40) { P 7 $x 2 $Fx.Tapestry }
foreach ($x in 28, 34) { P 7 $x 13 $Fx.Tapestry }
Stair 20 16 6                                   # guard room up to the royal floor
F 7 23 17 $Fx.Table; F 7 22 17 $Fx.ChairW; F 7 24 17 $Fx.ChairE
F 7 25 19 $Fx.Chest; F 7 19 19 $Fx.Barrel
Stair 42 16 7                                   # kitchen down to the cellar
F 7 43 14 $Fx.Oven; F 7 37 14 $Fx.Barrel; F 7 38 14 $Fx.Barrel
foreach ($x in 38..41) { F 7 $x 19 $Fx.Counter }
F 7 40 17 $Fx.Table; F 7 39 17 $Fx.ChairW
foreach ($x in 28, 34) { F 7 $x 15 $Fx.Bench }

# Floor 6: the royal quarters.
Walls 6 18 2 44 20 $Marble $Ids.WhiteMarble
WallH 6 12 19 43 $Marble
WallV 6 31 3 11 $Marble
WallV 6 26 13 19 $Marble
WallV 6 36 13 19 $Marble
Door 6 25 12 $Marble; Door 6 37 12 $Marble; Door 6 26 16 $Marble; Door 6 36 16 $Marble
foreach ($x in 25, 37) { Window 6 $x 2 $Marble }
foreach ($y in 6, 16) { Window 6 18 $y $Marble; Window 6 44 $y $Marble }
# The Queen's bedchamber.
foreach ($x in 21, 22) { F 6 $x 4 $Fx.BedTop; F 6 $x 5 $Fx.BedBottom }
F 6 24 3 $Fx.Wardrobe; F 6 27 3 $Fx.Dresser; F 6 30 3 $Fx.Candelabrum
foreach ($x in 21..24) { foreach ($y in 7..9) { F 6 $x $y $Fx.Carpet } }
F 6 28 8 $Fx.SofaChair
foreach ($x in 20, 29) { P 6 $x 2 $Fx.Tapestry }
# The library.
foreach ($x in 32..36 + 38..42) { F 6 $x 3 $Fx.Bookcase }
F 6 37 7 $Fx.Table; F 6 38 7 $Fx.Table; F 6 37 6 $Fx.ChairN; F 6 38 8 $Fx.ChairS; F 6 37 7 $Fx.Candlestick
# Sitting room with the stairs up; the Queen's private chapel to the east.
Stair 34 16 5
F 6 29 15 $Fx.SofaChair; F 6 31 14 $Fx.Table; F 6 33 14 $Fx.Harp
F 6 41 14 $Fx.Altar; F 6 39 14 $Fx.Candelabrum; F 6 43 14 $Fx.Candelabrum
foreach ($x in 39..42) { F 6 $x 18 $Fx.Bench }

# Floor 5: the council hall in the keep; roof over the rest of the castle.
Roof 5 18 2 44 20
Walls 5 24 6 38 18 $Marble $Ids.WhiteMarble
foreach ($x in 28, 34) { Window 5 $x 6 $Marble; Window 5 $x 18 $Marble }
foreach ($x in 28..33) { F 5 $x 11 $Fx.Table; F 5 $x 10 $Fx.ChairN; F 5 $x 12 $Fx.ChairS }
F 5 34 11 $Fx.ChairE
foreach ($x in 27, 35) { P 5 $x 6 $Fx.Tapestry }
foreach ($p in @(@(25, 7), @(37, 7), @(25, 17), @(37, 17))) { F 5 $p[0] $p[1] $Fx.Candelabrum }
Stair 26 10 4

# Floor 4: the open terrace on top of the keep.
Area 4 24 6 38 18 $Ids.WhiteMarble
F 4 31 12 $Fx.AngelStatue
foreach ($p in @(@(24, 6), @(38, 6), @(24, 18), @(38, 18))) { F 4 $p[0] $p[1] $Fx.CoalBasin }

# Floor 8: cellar. Wine to the west, stores to the east.
Walls 8 18 2 44 20 $StoneWall $Ids.Cellar
WallV 8 31 3 19 $StoneWall
Door 8 31 10 $StoneWall
foreach ($x in 20..29) { foreach ($y in 4, 7) { F 8 $x $y $Fx.Barrel } }
foreach ($p in @(@(33, 4), @(34, 4), @(35, 4), @(38, 4), @(39, 4), @(33, 8), @(34, 8), @(40, 8))) { F 8 $p[0] $p[1] $Fx.Crate }
Stair 20 18 8

# Floor 9: the treasury.
Walls 9 18 10 34 20 $StoneWall $Ids.Cellar
WallV 9 27 11 19 $StoneWall
Door 9 27 15 $StoneWall
foreach ($p in @(@(29, 12), @(30, 12), @(31, 12))) { F 9 $p[0] $p[1] $Fx.TreasureChest }
F 9 29 18 $Fx.TreasureChest; F 9 33 18 $Fx.Candelabrum
Stair 32 15 9

# Floor 10: the crypt of the queens of Leonia.
Walls 10 26 8 38 20 $StoneWall $Ids.Cellar
foreach ($x in 28, 31, 35) { F 10 $x 11 $Fx.Sarcophagus }
foreach ($x in 28, 35) { F 10 $x 15 $Fx.Sarcophagus }
F 10 31 18 $Fx.AngelStatue
foreach ($p in @(@(27, 9), @(37, 9), @(27, 19), @(37, 19))) { F 10 $p[0] $p[1] $Fx.Candelabrum }

# --- the cathedral: x 3..17, y 25..45 ------------------------------------------------
Walls 7 3 25 17 45 $Marble $Ids.WhiteMarble
Door 7 10 45 $Marble; Door 7 17 35 $Marble
foreach ($y in 30, 40) { Window 7 3 $y $Marble; Window 7 17 $y $Marble }
F 7 10 27 $Fx.Altar
foreach ($x in 5, 15) { F 7 $x 26 $Fx.AngelStatue }
foreach ($x in 7, 13) { F 7 $x 27 $Fx.Candelabrum }
F 7 4 29 $Fx.Organ
foreach ($y in 31, 33, 35, 37, 39, 41) { foreach ($x in 5..8 + 12..15) { F 7 $x $y $Fx.Bench } }
foreach ($x in 6, 14) { P 7 $x 25 $Fx.Tapestry }
Stair 4 43 6                                    # up to the choir loft
Stair 16 43 7                                   # down to the crypt
# Floor 6: choir loft over the south end; roof over the nave.
Roof 6 3 25 17 37
Walls 6 3 38 17 45 $Marble $Ids.WhiteMarble
foreach ($x in 10, 14) { Window 6 $x 45 $Marble }
foreach ($x in 9..14) { F 6 $x 40 $Fx.Bench }
F 6 12 43 $Fx.Harp; F 6 15 39 $Fx.Candelabrum
Stair 6 43 5
# Floor 5: bell tower; roof over the loft.
Roof 5 9 38 17 45
Walls 5 3 40 8 45 $Marble $Ids.WhiteMarble
Window 5 3 42 $Marble; Window 5 8 42 $Marble; Window 5 5 45 $Marble
Stair 5 41 4
F 5 7 44 $Fx.Candelabrum
# Floor 4: the lookout on the tower.
Area 4 3 40 8 45 $Ids.WhiteMarble
F 4 7 44 $Fx.CoalBasin
# Floor 8: the crypt.
Walls 8 3 25 17 45 $StoneWall $Ids.Cellar
foreach ($y in 28, 32, 36, 40) { foreach ($x in 6, 9, 12) { F 8 $x $y $Fx.StoneCoffin } }
foreach ($p in @(@(4, 26), @(16, 26), @(4, 44))) { F 8 $p[0] $p[1] $Fx.Candelabrum }
Stair 5 30 8
# Floor 9: the catacombs, narrow halls lined with the dead.
Walls 9 3 28 17 45 $StoneWall $Ids.Cellar
WallV 9 8 33 44 $StoneWall
WallV 9 12 29 40 $StoneWall
foreach ($y in 33..43) { if ($y % 2) { F 9 4 $y $Fx.StoneCoffin } }
foreach ($y in 30..40) { if ($y % 2 -eq 0) { F 9 16 $y $Fx.StoneCoffin } }
Stair 12 43 9
# Floor 10: the reliquary of the Rune Stone priests.
Walls 10 6 38 15 47 $StoneWall $Ids.Cellar
F 10 10 40 $Fx.Altar; F 10 10 41 $Fx.ShrineStone
foreach ($x in 8, 13) { F 10 $x 39 $Fx.AngelStatue; F 10 $x 45 $Fx.Candelabrum }

# --- the temple of light: x 45..59, y 25..41 ------------------------------------------
Walls 7 45 25 59 41 $Marble $Ids.WhiteMarble
Door 7 45 33 $Marble
foreach ($x in 49, 55) { Window 7 $x 25 $Marble; Window 7 $x 41 $Marble }
Fountain 7 52 32
foreach ($p in @(@(46, 26), @(58, 26), @(46, 40), @(57, 40))) { F 7 $p[0] $p[1] $Fx.SacredStatue }
foreach ($p in @(@(49, 29), @(55, 29), @(49, 36), @(55, 36))) { F 7 $p[0] $p[1] $Fx.CoalBasin }
foreach ($y in 30, 36) { P 7 59 $y $Fx.Tapestry }
foreach ($x in 51, 53) { P 7 $x 25 $Fx.Tapestry }
foreach ($y in 33) { foreach ($x in 46..50) { P 7 $x $y $Fx.Carpet } }
Stair 58 39 6
# Floor 6: the sisters' dormitory and the head priestess's room; roof above.
Walls 6 45 25 59 41 $Marble $Ids.WhiteMarble
WallV 6 53 26 40 $Marble
Door 6 53 33 $Marble
foreach ($x in 49, 55) { Window 6 $x 25 $Marble }
foreach ($x in 46, 48, 50) { F 6 $x 27 $Fx.BedTop; F 6 $x 28 $Fx.BedBottom; F 6 $x 37 $Fx.BedTop; F 6 $x 38 $Fx.BedBottom }
F 6 52 32 $Fx.Wardrobe; F 6 49 33 $Fx.Table; F 6 49 32 $Fx.ChairN
F 6 55 27 $Fx.BedTop; F 6 55 28 $Fx.BedBottom; F 6 57 27 $Fx.Bookcase; F 6 56 31 $Fx.Table; F 6 56 30 $Fx.ChairN; F 6 56 31 $Fx.Candlestick
Roof 5 45 25 59 41

# --- the plaza ---------------------------------------------------------------------
Fountain 7 31 34
F 7 31 27 $Fx.HeroStatue
foreach ($p in @(@(28, 34), @(34, 34), @(31, 37))) { F 7 $p[0] $p[1] $Fx.Bench }
foreach ($p in @(@(19, 24), @(43, 24), @(19, 45), @(43, 45))) { F 7 $p[0] $p[1] $Fx.StreetLamp }

# --- houses ------------------------------------------------------------------------
# One builder for the simple homes: walls, roof, door, a bed, a table and a hearth.
# Two-storey homes get the bedrooms upstairs, split into two rooms.
function Home($l, $t, $r, $b, $doorX, $doorY, [int]$floors, [switch]$Cellar) {
	foreach ($i in 0..($floors - 1)) { Walls (7 - $i) $l $t $r $b $Marble $Ids.Wood }
	Roof (7 - $floors) $l $t $r $b
	Door 7 $doorX $doorY $Marble
	$inX = [Math]::Min([Math]::Max($doorX, $l + 1), $r - 1); $inY = [Math]::Min([Math]::Max($doorY, $t + 1), $b - 1)
	KeepFree 7 $inX $inY
	Window 7 ($l + 2) $b $Marble
	if ($floors -ge 2) {
		Stair ($r - 1) ($t + 2) 6
		$mid = [int](($l + $r) / 2)
		WallV 6 $mid ($t + 1) ($b - 1) $Marble
		Door 6 $mid ($b - 2) $Marble
		Window 6 ($l + 2) $b $Marble
		F 6 ($l + 1) ($t + 1) $Fx.BedTop; F 6 ($l + 1) ($t + 2) $Fx.BedBottom
		F 6 ($l + 2) ($t + 1) $Fx.BedTop; F 6 ($l + 2) ($t + 2) $Fx.BedBottom
		F 6 ($mid + 1) ($t + 1) $Fx.BedTop; F 6 ($mid + 1) ($t + 2) $Fx.BedBottom; F 6 ($mid + 2) ($t + 1) $Fx.Wardrobe
	} else {
		F 7 ($l + 1) ($t + 1) $Fx.BedTop; F 7 ($l + 1) ($t + 2) $Fx.BedBottom
		F 7 ($l + 2) ($t + 1) $Fx.Wardrobe
	}
	F 7 ($l + 3) ($b - 2) $Fx.Table; F 7 ($l + 2) ($b - 2) $Fx.ChairW; F 7 ($l + 4) ($b - 2) $Fx.ChairE
	F 7 ($r - 1) ($b - 1) $Fx.Oven; F 7 ($r - 2) ($b - 1) $Fx.Barrel
	if ($Cellar) {
		Stair ($l + 1) ($b - 2) 7
		Walls 8 $l $t $r $b $StoneWall $Ids.Cellar
		F 8 ($r - 1) ($t + 1) $Fx.Barrel; F 8 ($r - 2) ($t + 1) $Fx.Crate; F 8 ($r - 1) ($t + 2) $Fx.Crate
	}
}
# South row, doors on the avenue.
Home 2 51 9 57 5 51 1
Home 11 51 18 57 14 51 2
Home 20 51 27 57 23 51 1 -Cellar
Home 50 51 58 57 54 51 2

# The inn: tavern below, guest rooms on two floors above.
Walls 7 35 51 47 58 $Marble $Ids.Wood
Door 7 41 51 $Marble; KeepFree 7 41 52
foreach ($x in 37, 45) { Window 7 $x 51 $Marble }
foreach ($x in 38..42) { F 7 $x 56 $Fx.Counter }
F 7 37 57 $Fx.Barrel; F 7 38 57 $Fx.Barrel; F 7 43 57 $Fx.Oven
foreach ($x in 38, 44) { F 7 $x 53 $Fx.Table; F 7 ($x - 1) 53 $Fx.ChairW; F 7 ($x + 1) 53 $Fx.ChairE }
Stair 46 53 6
foreach ($z in 6, 5) {
	Walls $z 35 51 47 58 $Marble $Ids.Wood
	WallH $z 55 36 46 $Marble
	WallV $z 39 56 57 $Marble; WallV $z 43 56 57 $Marble
	foreach ($x in 37, 41, 45) { Door $z $x 55 $Marble; F $z ($x - 1) 56 $Fx.BedTop; F $z ($x - 1) 57 $Fx.BedBottom; F $z ($x + 1) 57 $Fx.Table }
	foreach ($x in 37, 45) { Window $z $x 51 $Marble }
}
Stair 36 53 5
Roof 4 35 51 47 58

# North-west: the priests' house and the scriptorium, doors on the west lane.
Home 2 3 12 9 12 6 2
Walls 7 2 12 12 19 $Marble $Ids.WhiteMarble
Roof 6 2 12 12 19
Door 7 12 15 $Marble; KeepFree 7 11 15
Window 7 2 15 $Marble
foreach ($x in 3..10) { F 7 $x 13 $Fx.Bookcase }
foreach ($x in 4, 8) { F 7 $x 16 $Fx.Table; F 7 $x 15 $Fx.ChairN; F 7 $x 16 $Fx.Candlestick }
Stair 3 17 7
Walls 8 2 12 12 19 $StoneWall $Ids.Cellar
foreach ($x in 5..11) { F 8 $x 13 $Fx.Bookcase }
F 8 10 17 $Fx.Chest

# North-east: the house of healing and the hall of the holy knights, doors on the east lane.
Walls 7 49 3 60 9 $Marble $Ids.WhiteMarble
Roof 6 49 3 60 9
Door 7 49 6 $Marble; KeepFree 7 50 6
foreach ($x in 52, 54, 56, 58) { F 7 $x 4 $Fx.BedTop; F 7 $x 5 $Fx.BedBottom }
F 7 59 8 $Fx.Table; F 7 58 8 $Fx.ChairW; F 7 55 8 $Fx.Barrel; F 7 51 8 $Fx.Candelabrum
Walls 7 49 12 60 19 $Marble $Ids.WhiteMarble
Walls 6 49 12 60 19 $Marble $Ids.WhiteMarble
Roof 5 49 12 60 19
Door 7 49 15 $Marble; KeepFree 7 50 15
foreach ($x in 52..57) { F 7 $x 15 $Fx.Table; F 7 $x 14 $Fx.ChairN; F 7 $x 16 $Fx.ChairS }
F 7 59 13 $Fx.HeroStatue; P 7 55 12 $Fx.Tapestry
Stair 59 17 6
foreach ($x in 51, 53, 55, 57) { F 6 $x 13 $Fx.BedTop; F 6 $x 14 $Fx.BedBottom; F 6 $x 17 $Fx.Chest }

Complete-City
