# Generates data-otservbr-global/world/island.otbm: the island with the family
# farm (two-floor house for three, kitchen, animal pen, orchard, wheat field,
# vegetables, buried ruin, beach) and the village of Saltmeadow (tavern, supply
# shop, smithy, scholar's house, square, dock). Names are placeholders. Original
# layout; item IDs come from the map editor's brush files and items.xml.
# RETIRED (2026-12-15): island.otbm is now edited by hand in the map editor
# (barn, wider roads, village clearing). Do not run this again: it would
# overwrite those edits. It stays only as the record of how the first version
# was built and for scripts/forsena/island_details.lua, which it generated.
# After saving in the editor, run tools\map\fix-otbm-version.ps1.
$ErrorActionPreference = 'Stop'

$world = Join-Path (Split-Path $PSScriptRoot -Parent) 'data-otservbr-global\world'
$name = 'island'
$baseX = 32088; $baseY = 32088   # local 24,24 is the temple, 32112,32112
$width = 80; $height = 48

# $tiles[z]["x,y"] = list of items, the first one is the ground.
$tiles = @{ 7 = @{}; 6 = @{}; 5 = @{} }
function Ground($z, $x, $y, $id) { $tiles[$z]["$x,$y"] = New-Object System.Collections.ArrayList; [void]$tiles[$z]["$x,$y"].Add($id) }
function Put($z, $x, $y, $id) { [void]$tiles[$z]["$x,$y"].Add($id) }
function Sign($x, $y, $text) { Put 7 $x $y @{ id = 2012; text = $text } }
function GroundId($x, $y) { $t = $tiles[7]["$x,$y"]; if ($null -eq $t) { return 4597 }; return $t[0] }
function IsSea($x, $y) { $g = GroundId $x $y; return $g -ge 4597 -and $g -le 4614 }
function IsSand($x, $y) { return (GroundId $x $y) -eq 231 }
function Dirt($x, $y) { Ground 7 $x $y 103 }

# --- land: two rounded halves joined in the middle, sand beach in the south ---
for ($x = 0; $x -lt $width; $x++) {
	for ($y = 0; $y -lt $height; $y++) {
		$dy = ($y - 23.0) / 19.5
		$farm = ($x - 23.5) / 20.0; $town = ($x - 56.5) / 21.0
		if (($farm * $farm + $dy * $dy -le 1) -or ($town * $town + $dy * $dy -le 1)) {
			if ($y -ge (34 + [int](($x % 11) -lt 5))) { Ground 7 $x $y 231 }
			else {
				$grass = 4515
				if (($x * 5 + $y * 11) % 9 -eq 0) { $grass = 4517 + (($x + $y) % 5) }
				Ground 7 $x $y $grass
			}
		} else {
			Ground 7 $x $y (4597 + (($x * 3 + $y) % 5))
		}
	}
}

# Border pieces, chosen the way the editor does it: the letters say on which
# side of the tile the neighbouring terrain lies.
function Edge($x, $y, $set, [scriptblock]$is) {
	$n = & $is $x ($y - 1); $s = & $is $x ($y + 1); $w = & $is ($x - 1) $y; $e = & $is ($x + 1) $y
	$used = @{}
	if ($n -and $w) { Put 7 $x $y $set.dnw; $used.n = $used.w = 1 }
	if ($n -and $e -and -not $used.n) { Put 7 $x $y $set.dne; $used.n = $used.e = 1 }
	if ($s -and $w -and -not $used.w) { Put 7 $x $y $set.dsw; $used.s = $used.w = 1 }
	if ($s -and $e -and -not $used.s -and -not $used.e) { Put 7 $x $y $set.dse; $used.s = $used.e = 1 }
	if ($n -and -not $used.n) { Put 7 $x $y $set.n }
	if ($s -and -not $used.s) { Put 7 $x $y $set.s }
	if ($w -and -not $used.w) { Put 7 $x $y $set.w }
	if ($e -and -not $used.e) { Put 7 $x $y $set.e }
	if (-not $n -and -not $w -and (& $is ($x - 1) ($y - 1))) { Put 7 $x $y $set.cnw }
	if (-not $n -and -not $e -and (& $is ($x + 1) ($y - 1))) { Put 7 $x $y $set.cne }
	if (-not $s -and -not $w -and (& $is ($x - 1) ($y + 1))) { Put 7 $x $y $set.csw }
	if (-not $s -and -not $e -and (& $is ($x + 1) ($y + 1))) { Put 7 $x $y $set.cse }
}
$rockShore = @{ n = 4633; e = 4634; s = 4635; w = 4636; cnw = 4641; cne = 4642; csw = 4643; cse = 4644; dnw = 4637; dne = 4638; dsw = 4639; dse = 4640 }
$sandShore = @{ n = 4621; e = 4624; s = 4623; w = 4622; cnw = 4632; cne = 4631; csw = 4630; cse = 4629; dnw = 4628; dne = 4627; dsw = 4626; dse = 4625 }
$sandEdge = @{ n = 4761; e = 4764; s = 4762; w = 4763; cnw = 4765; cne = 4766; csw = 4767; cse = 4768; dnw = 4769; dne = 4770; dsw = 4771; dse = 4772 }
for ($x = 0; $x -lt $width; $x++) {
	for ($y = 0; $y -lt $height; $y++) {
		if (IsSea $x $y) { continue }
		if (IsSand $x $y) { Edge $x $y $sandShore { param($a, $b) IsSea $a $b } }
		else {
			Edge $x $y $rockShore { param($a, $b) IsSea $a $b }
			Edge $x $y $sandEdge { param($a, $b) IsSand $a $b }
		}
	}
}

# --- buildings -----------------------------------------------------------------
# Wooden walls. A wall piece joins its neighbours to the north and west.
function Walls($z, $l, $t, $r, $b) {
	for ($x = $l; $x -le $r; $x++) {
		for ($y = $t; $y -le $b; $y++) {
			Ground $z $x $y 408
			$wall = 0
			if ($x -eq $l -and $y -eq $t) { $wall = 6841 }
			elseif ($x -eq $r -and $y -eq $b) { $wall = 6843 }
			elseif ($x -eq $l -and $y -eq $b) { $wall = 6839 }
			elseif ($y -eq $t -or $y -eq $b) { $wall = 6840; if (($x - $l) % 3 -eq 2) { $wall = 7027 } }
			elseif ($x -eq $l -or $x -eq $r) { $wall = 6839; if (($y - $t) % 3 -eq 0) { $wall = 7028 } }
			if ($wall) { Put $z $x $y $wall }
		}
	}
}
function Door($x, $y) {
	$tile = $tiles[7]["$x,$y"]
	for ($i = $tile.Count - 1; $i -ge 1; $i--) { $tile.RemoveAt($i) }
	Put 7 $x $y 6892
}
function Roof($z, $l, $t, $r, $b) { for ($x = $l; $x -le $r; $x++) { for ($y = $t; $y -le $b; $y++) { Ground $z $x $y 1152 } } }

# Farmhouse: x 11..22, y 9..17, two floors.
Walls 7 11 9 22 17
Walls 6 11 9 22 17
foreach ($y in 10..16) { if ($y -ne 14) { Put 7 18 $y 6839; Put 6 17 $y 6839 } }
Door 16 17
Roof 5 11 9 22 17
# Stairs go up to the north; the opening above them leads back down.
Put 7 13 12 1958
Put 6 13 12 469
# Dining table for three.
Put 7 15 13 2317; Put 7 16 13 2317
Put 7 15 12 2360; Put 7 14 13 2359; Put 7 16 14 2358
# Kitchen: oven, barrel, drawer, a counter with food.
Put 7 21 11 2538
Put 7 19 10 2523
Put 7 20 10 2433
foreach ($y in 13, 14, 15) { Put 7 21 $y 2320 }
Put 7 21 13 3600; Put 7 21 14 3607; Put 7 21 15 3582
Put 7 21 16 2320; Put 7 21 16 3578
# Upstairs: two beds for the parents, one for the child.
foreach ($x in 14, 15) { Put 6 $x 10 2487; Put 6 $x 11 2488 }
Put 6 20 10 738; Put 6 20 11 739
Put 6 12 16 2433
Put 6 21 16 2483

# Tavern.
Walls 7 46 7 54 14; Door 50 14; Roof 6 46 7 54 14
foreach ($y in 9, 10, 11) { Put 7 48 $y 2320 }
Put 7 47 8 2520; Put 7 47 9 2520
foreach ($p in @(@(51, 9), @(51, 12))) { Put 7 $p[0] $p[1] 2317; Put 7 ($p[0] + 1) $p[1] 2359; Put 7 ($p[0] - 1) $p[1] 2361 }
Sign 51 15 'The Salt Cask. Ale, stew and a dry chair.'
# Supply shop.
Walls 7 58 8 64 14; Door 61 14; Roof 6 58 8 64 14
foreach ($x in 60, 61, 62) { Put 7 $x 12 2318 }
Put 7 59 9 2471; Put 7 60 9 2523; Put 7 63 9 2471; Put 7 63 10 2523
Sign 62 15 'Supplies and provisions.'
# Scholar's house.
Walls 7 66 11 72 16; Door 69 16; Roof 6 66 11 72 16
foreach ($x in 67, 68, 70, 71) { Put 7 $x 12 2435 }
Put 7 71 14 2317; Put 7 70 14 2361
Sign 70 17 'Books lent. Questions welcome, mornings only.'
# Smithy, door on the north side.
Walls 7 48 23 54 29; Door 51 23; Roof 6 48 23 54 29
Put 7 50 26 3458; Put 7 49 27 2110; Put 7 53 27 2523; Put 7 53 25 2471
Sign 52 22 'Brann, smith. Tools mended, horses shod.'

# --- paths and square -----------------------------------------------------------
foreach ($y in 18..24) { Dirt 16 $y }
foreach ($x in 15..29) { Dirt $x 24 }
foreach ($y in 25..33) { Dirt 24 $y }
foreach ($y in 18..24) { Dirt 27 $y }
foreach ($x in 27..70) { Dirt $x 18 }
foreach ($y in 15..17) { Dirt 50 $y; Dirt 61 $y }
Dirt 69 17
foreach ($y in 19..22) { Dirt 51 $y }
foreach ($y in 19..33) { Dirt 58 $y }
foreach ($x in 55..61) { foreach ($y in 16..21) { Ground 7 $x $y 429 } }
Put 7 56 20 1930; Put 7 57 20 1931
foreach ($p in @(@(55, 16), @(55, 21), @(45, 17), @(65, 19))) { Put 7 $p[0] $p[1] 2108 }
Sign 40 17 'Saltmeadow. West: the farm. South: the dock.'

# --- dock: planks running out from the beach -------------------------------------
foreach ($x in 58, 59) { foreach ($y in 34..45) { Ground 7 $x $y 408 } }
Sign 57 34 'Saltmeadow dock.'
Put 7 59 36 2471
Put 7 60 43 1755; Put 7 60 44 1757; Put 7 60 45 1759

# --- fenced areas -----------------------------------------------------------------
function Fence($l, $t, $r, $b, $gateX, $gateY) {
	for ($x = $l; $x -le $r; $x++) {
		for ($y = $t; $y -le $b; $y++) {
			$fence = 0
			if ($x -eq $l -and $y -eq $t) { $fence = 2171 }
			elseif ($x -eq $r -and $y -eq $b) { $fence = 2173 }
			elseif ($x -eq $l -and $y -eq $b) { $fence = 2172 }
			elseif ($y -eq $t -or $y -eq $b) { $fence = 2174 }
			elseif ($x -eq $l -or $x -eq $r) { $fence = 2172 }
			if ($x -eq $gateX -and $y -eq $gateY) { $fence = 0 }
			if ($fence) { Put 7 $x $y $fence }
		}
	}
}
# Wheat field, gate on the west.
foreach ($x in 30..39) { foreach ($y in 20..28) { Dirt $x $y } }
foreach ($x in 31..38) { foreach ($y in 21, 22, 26) { Put 7 $x $y (3651 + (($x + $y) % 3)) } }
Fence 30 20 39 28 30 24
# Animal pen, gate on the east, with a trough and straw.
Fence 7 21 14 29 14 24
Put 7 9 23 2524
Put 7 8 28 5484; Put 7 9 28 5485
# Vegetable patch.
foreach ($x in 26..30) { foreach ($y in 30..32) { Dirt $x $y; Put 7 $x $y (@(3594, 3595, 3593)[$y - 30]) } }

# --- well, ruin, orchard, trees, flowers ------------------------------------------
Put 7 24 14 1930; Put 7 25 14 1931
# The buried ruin near the farm.
foreach ($p in @(@(22, 5), @(23, 5), @(24, 5), @(26, 5), @(22, 6), @(24, 6), @(25, 6), @(23, 7), @(25, 7), @(26, 7))) { Ground 7 $p[0] $p[1] 429 }
Put 7 22 5 2152; Put 7 26 5 2263; Put 7 23 7 2289
# Orchard: bananas and mangoes.
$fruit = @(5091, 5092, 5156, 5093, 5155, 5094)
$i = 0
foreach ($y in 10, 13, 16) { foreach ($x in 29, 32, 35) { Put 7 $x $y $fruit[$i % 6]; $i++ } }
foreach ($t in @(@(8,16,3621), @(6,20,3614), @(9,12,3622), @(18,6,3621), @(28,6,3616), @(39,14,3621), @(9,31,3614), @(14,32,3682),
		@(20,30,3622), @(34,31,3682), @(19,32,3621), @(42,12,3614), @(43,30,3621), @(42,22,3622), @(63,28,3614), @(68,29,3621),
		@(74,22,3622), @(63,6,3682), @(75,17,3614), @(66,24,3626), @(43,16,3682))) {
	Put 7 $t[0] $t[1] $t[2]
}
foreach ($f in @(@(12,18,3889), @(13,18,3893), @(14,18,3654), @(19,18,3654), @(20,18,3889), @(21,18,3893), @(12,19,3667), @(21,19,3667),
		@(26,22,3893), @(21,22,3654), @(18,28,3889), @(47,15,3889), @(53,15,3893), @(67,17,3654), @(72,17,3667), @(54,22,3893), @(62,22,3889))) {
	Put 7 $f[0] $f[1] $f[2]
}

# --- beach: palms, shells, chairs, a parasol ----------------------------------
foreach ($p in @(@(10,35,3639), @(16,37,3640), @(31,36,3639), @(37,35,3640), @(20,40,3640), @(48,37,3639), @(66,36,3640), @(72,35,3639))) { Put 7 $p[0] $p[1] $p[2] }
foreach ($p in @(@(13,38,5679), @(18,39,5680), @(27,40,5682), @(33,38,5681), @(29,37,5679), @(15,35,5682), @(52,39,5680), @(68,38,5679))) { Put 7 $p[0] $p[1] $p[2] }
Put 7 23 37 620; Put 7 25 37 623; Put 7 24 37 625

# --- details: every object belongs to someone and says why it is there -----------
# Players read these with "look". Canary's map loader ignores descriptions stored
# in the map file, so they go into a Lua file applied at server start. Detail
# places an object; Describe adds the line to one that is already on the map.
$script:details = New-Object System.Collections.ArrayList
function Note($z, $x, $y, $id, $text) {
	[void]$script:details.Add("`t{ $($baseX + $x), $($baseY + $y), $z, $id, `"$text`" },")
}
function Detail($x, $y, $id, $text, $z = 7) { Put $z $x $y $id; Note $z $x $y $id $text }
function Describe($x, $y, $id, $text, $z = 7) {
	if (-not ($tiles[$z]["$x,$y"] -contains $id)) { throw "nothing with id $id at $x,$y,$z" }
	Note $z $x $y $id $text
}
# Farmhouse, downstairs.
Detail 15 13 2905 "Two plates and a small one with a chipped rim. Tomi will not eat from any other."
Detail 16 13 2983 "Beach flowers. Wren changes them every few days."
Detail 12 14 2382 "Wren's chair, turned toward the window that faces the path you walk home on."
Detail 12 15 2855 "Mending basket. On top: your work shirt, patched at both elbows."
Detail 15 16 3454 "The broom lives by the door. The sand never stops coming in."
Detail 17 16 641 "A drawing: three people, a dog, and a pig bigger than the house."
Detail 12 10 122 "The cat's basket. The cat sleeps anywhere else."
Detail 14 16 123 "A cloth mouse, well chewed."
# Kitchen.
Describe 21 11 2538 "Still warm. Someone was up before dawn to bake."
Describe 19 10 2523 "Rainwater barrel. It is your turn to fill it."
Describe 21 13 3600 "This morning's loaf, one end already torn off by a small hand."
Describe 21 14 3607 "Cheese from Saltmeadow, traded for eggs."
Describe 21 15 3582 "The last of the winter ham."
Describe 21 16 3578 "Caught off the beach this morning, still to be gutted."
Detail 19 12 3466 "Wren's stew pan, black with years of use."
Detail 20 10 3603 "Flour, ground at the mainland mill and brought over by ferry."
Detail 19 11 2873 "Milk from this morning."
# Upstairs: the parents, then Tomi.
Detail 12 10 2427 "Two sets of work clothes and one good set, worn at weddings and little else." 6
# The carpet at the foot of the bed: four pieces, one story.
$rug = "A rug from Esgares, bought the year you married. The one fine thing in the house."
Detail 14 13 4854 $rug 6; Detail 15 13 4856 $rug 6; Detail 14 14 4860 $rug 6; Detail 15 14 4862 $rug 6
Detail 12 16 3505 "From Wren's sister on the mainland: 'Come and visit before the harvest.'" 6
Describe 14 10 2487 "Your side of the bed sags in the middle." 6
Describe 20 10 738 "Too big for Tomi yet. You built it so it would last." 6
Detail 20 13 2993 "One eye is a button from your old coat." 6
Detail 19 15 2990 "Banned from the house twice." 6
Describe 21 16 2483 "Tomi's treasures: seven shells, a gull feather and a bent nail." 6

# Around the house.
Detail 9 14 7958 "The chopping stump, scarred by years of firewood."
Detail 10 14 3274 "Your hand axe. You keep it sharp. It has only ever met wood."
Detail 23 11 7917 "Stacked against the kitchen wall before winter comes."
Detail 23 16 3452 "Wren's rake, left where the flower bed stops."
Describe 24 14 1930 "The well your grandfather dug. Your family's first mark on this land."
Detail 26 14 7142 "A bucket on a rope, its handle worn smooth."

# Work places. The gap in the pen is the job Wren keeps mentioning.
$gap = $tiles[7]["10,29"]; while ($gap.Count -gt 1) { $gap.RemoveAt($gap.Count - 1) }
Detail 10 30 5901 "New planks for the fence. They have been lying here for a week."
Detail 11 30 3460 "Your hammer. The sheep are grateful you have been busy."
Detail 15 23 2873 "Kitchen scraps for the pig."
Detail 15 25 3451 "Pitchfork for the straw. The tines are bent from prising up stones."
Describe 9 23 2524 "The water trough. A chicken considers it hers."
Detail 29 22 3453 "Scythe, freshly honed. The wheat is nearly ready."
Detail 29 26 5545 "The market cart. Hobb buys your wheat for the Salt Cask's ale."
Detail 25 31 3455 "A hoe left mid-row. Someone was called in to eat."
Detail 31 11 3587 "A windfall. The gulls have not found it yet."
Detail 30 14 2855 "Half full. Picking stopped when the light went."

# The ruin.
Describe 22 5 2152 "Older than the village. No mason on the island knows the cut."
Describe 26 5 2263 "Letters, worn too smooth to read. Or never letters at all."
Describe 23 7 2289 "Warm to the touch, even in the morning shade."
Detail 25 8 2989 "Tomi's wooden knight. He was told not to play here."

# The beach, where the family spends rest days.
Describe 24 37 625 "Wren's sunshade, patched with sailcloth that Ada gave her."
Detail 14 37 3483 "Your rod. Tomi holds it while you pretend not to help."
Detail 15 37 2001 "A ring of stones, black inside. Fish suppers happen here."
Detail 17 38 5416 "Dried stiff. Set aside to carry home, then forgotten."

# The Salt Cask.
Detail 51 9 2880 "A sailor's mug. He says he will be back for it."
Detail 51 12 2880 "Ale rings on the table, one for every story Hobb has told twice."
Describe 47 8 2520 "Stamped: Iscalio. Hobb saves the wine for weddings."
Describe 48 9 2320 "Knife marks tally who owes what. Brann's column is the longest."
Detail 53 13 2950 "Left by a travelling singer as payment. It has two strings."
Detail 48 15 2370 "Ada's bench. It has the best view of the dock road."

# The shop.
Describe 59 9 2471 "Stamped: Leonia. Candles and temple honey."
Describe 63 9 2471 "Stamped: Caerleon. Paper and ink, mostly for Oren."
Describe 60 9 2523 "Salt fish packed for the mainland."
Detail 59 12 3003 "Good rope, sold by the arm's length."
Detail 63 12 3457 "A new shovel. The price tag has been crossed out and lowered twice."

# The smithy.
Describe 53 25 2471 "Stamped: Norgard. Pig iron, the only kind Brann trusts."
Describe 50 26 3458 "Brann's anvil, brought over from the mainland on two ferries."
Detail 53 27 30318 "Shoes for the only horse on the island, and a spare."
Detail 49 25 3455 "Your hoe, chalked by Brann: 'Third time.'"
Detail 52 28 3119 "A soldier's sword, waiting to become two sickles."

# Oren's house.
Describe 67 12 2435 "Histories of the six kingdoms. Several disagree with each other."
Describe 70 12 2435 "One shelf is empty. The dust shows where the books stood."
Detail 71 14 2816 "An old account of the Rune Stones. A second hand has corrected it, very neatly."
Detail 67 14 2917 "Burned to a stub. Oren reads late."

# Square and dock.
Describe 56 20 1930 "The village well. News travels from here faster than from the dock."
Detail 60 17 2370 "Carved: 'For those the sea kept.'"
Describe 59 36 2471 "Waiting for the ferry: Saltmeadow wool, bound for New Almekia."
Detail 59 39 3003 "Ada's mooring line, coiled her way. Nobody else may touch it."
Detail 57 36 2745 "Nets drying. Somebody ought to mend that hole."

# The village shrine and the harvest table: what people believe before anything
# goes wrong. The six marks stand for the six Rune Stones.
Detail 58 16 2199 "Six marks are cut into it, one for each Rune Stone. Most people touch it in passing, for luck."
Detail 58 17 5679 "Shells left at the foot of the stone. Children bring one for each wish."
Detail 59 17 3600 "The first loaf of the harvest, left for the gods who sleep. By morning the gulls have usually had it."
Detail 59 16 2983 "Flowers, still fresh. Someone tends this every day."
foreach ($x in 59, 60, 61) { Put 7 $x 20 2318; Put 7 $x 19 2360 }
Detail 59 20 3600 "Harvest bread, one loaf from every oven in Saltmeadow."
Detail 60 20 3607 "Hobb's best cheese, which appears once a year."
Detail 60 21 3594 "The biggest pumpkin on the island, according to whoever grew it."
Detail 61 20 3605 "The first sheaf from your field. It always goes on this table."

# --- write ---------------------------------------------------------------------
$ms = New-Object System.IO.MemoryStream
function Node-Start([byte]$type) { $ms.WriteByte(0xFE); Emit @($type) }
function Node-End { $ms.WriteByte(0xFF) }
function Emit([byte[]]$b) { foreach ($x in $b) { if ($x -ge 0xFD) { $ms.WriteByte(0xFD) }; $ms.WriteByte($x) } }
function U16([int]$v) { Emit @(($v -band 0xFF), (($v -shr 8) -band 0xFF)) }
function U32([long]$v) { Emit @(($v -band 0xFF), (($v -shr 8) -band 0xFF), (($v -shr 16) -band 0xFF), (($v -shr 24) -band 0xFF)) }
function Str([string]$s) { $b = [Text.Encoding]::ASCII.GetBytes($s); U16 $b.Length; Emit $b }

$ms.Write([byte[]]@(0, 0, 0, 0), 0, 4)  # identifier
Node-Start 0                            # root
U32 2; U16 35143; U16 34812; U32 3; U32 62
Node-Start 2                            # map data
Emit @(0x01); Str 'Forsena farm island (generated by docs/make_island_map.ps1)'
Emit @(0x0B); Str "$name-monster.xml"
Emit @(0x17); Str "$name-npc.xml"
Emit @(0x0D); Str "$name-house.xml"
Emit @(0x18); Str "$name-zones.xml"
foreach ($z in 7, 6, 5) {
	Node-Start 4; U16 $baseX; U16 $baseY; Emit @($z)
	foreach ($key in $tiles[$z].Keys) {
		$x, $y = $key.Split(',')
		$items = $tiles[$z][$key]
		Node-Start 5; Emit @([byte]$x, [byte]$y); Emit @(0x09); U16 $items[0]
		for ($i = 1; $i -lt $items.Count; $i++) {
			Node-Start 6
			if ($items[$i] -is [hashtable]) { U16 $items[$i].id; Emit @(0x06); Str $items[$i].text }
			else { U16 $items[$i] }
			Node-End
		}
		Node-End
	}
	Node-End
}
Node-End                                # map data
Node-Start 12                           # towns
Node-Start 13; U32 1; Str 'Test Island'; U16 32112; U16 32112; Emit @(7); Node-End
Node-End
Node-Start 15; Node-End                 # waypoints
Node-End                                # root

[IO.File]::WriteAllBytes((Join-Path $world "$name.otbm"), $ms.ToArray())
foreach ($k in @(@('house', 'houses'), @('zones', 'zones'))) {
	[IO.File]::WriteAllText((Join-Path $world "$name-$($k[0]).xml"), "<?xml version=`"1.0`"?>`r`n<$($k[1])/>`r`n")
}

# Animals: one spawn per group, offsets are from the group's centre.
function Spawn($tag, $cx, $cy, $radius, $who) {
	$out = "`t<$tag centerx=`"$($baseX + $cx)`" centery=`"$($baseY + $cy)`" centerz=`"7`" radius=`"$radius`">`r`n"
	foreach ($a in $who) { $out += "`t`t<$tag name=`"$($a[0])`" x=`"$($a[1])`" y=`"$($a[2])`" z=`"7`" spawntime=`"120`" />`r`n" }
	return $out + "`t</$tag>`r`n"
}
$spawns = "<?xml version=`"1.0`"?>`r`n<monsters>`r`n"
$spawns += Spawn 'monster' 11 25 3 @(@('Farm Chicken', -2, -1), @('Farm Chicken', 1, -2), @('Farm Chicken', -1, 2), @('Farm Pig', 2, 1), @('Farm Sheep', -1, 0), @('Farm Sheep', 2, -1))
$spawns += Spawn 'monster' 18 20 2 @(, @('Farm Dog', 0, 0))
$spawns += Spawn 'monster' 17 15 1 @(, @('Farm Cat', 0, 0))
$spawns += Spawn 'monster' 30 40 3 @(@('Farm Seagull', -2, 0), @('Farm Seagull', 2, -1))
[IO.File]::WriteAllText((Join-Path $world "$name-monster.xml"), $spawns + "</monsters>`r`n")

# People. The family lives in the farmhouse; the rest run the village.
$people = "<?xml version=`"1.0`"?>`r`n<npcs>`r`n"
foreach ($n in @(@('Wren', 20, 12), @('Tomi', 14, 15), @('Hobb', 47, 11), @('Forsena Merchant', 61, 10), @('Brann', 51, 26), @('Oren', 69, 14), @('Ada', 58, 40))) {
	$people += Spawn 'npc' $n[1] $n[2] 1 @(, @($n[0], 0, 0))
}
[IO.File]::WriteAllText((Join-Path $world "$name-npc.xml"), $people + "</npcs>`r`n")
"wrote $name.otbm ($($ms.Length) bytes) and 4 companion files in $world"
$lua = @"
-- Generated by docs/make_island_map.ps1. Do not edit by hand.
-- What a player reads when looking at an object on the island.
ForsenaIslandDetails = {
$($script:details -join "`n")
}

local event = GlobalEvent("ForsenaIslandDetails")

function event.onStartup()
	if configManager.getString(configKeys.MAP_NAME) ~= "island" then
		return true
	end
	for _, detail in ipairs(ForsenaIslandDetails) do
		local x, y, z, id, text = unpack(detail)
		local tile = Tile(Position(x, y, z))
		local item = tile and tile:getItemById(id)
		if item then
			item:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, text)
		else
			logger.warn("[island details] no item {} at {}, {}, {}", id, x, y, z)
		end
	end
	return true
end

event:register()
"@
[IO.File]::WriteAllText((Join-Path (Split-Path $PSScriptRoot -Parent) 'data-otservbr-global\scripts\forsena\island_details.lua'), $lua.Replace("`r`n", "`n") + "`n")
"$($script:details.Count) described details"
