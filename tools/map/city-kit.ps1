# Building tools for the city scripts in tools/map/cities. Dot-sourced by
# make-continent.ps1 after the Continent class exists. Every function works in
# city-local coordinates (Set-CityOrigin) and writes into [Continent]::Over,
# which make-continent stamps over the terrain.
#
# Stairs follow the client's rule: the upper floor has a stairs-down ground at
# (x, y); the floor below has stairs going north at (x, y). Walking up lands on
# (x, y-1) of the upper floor, walking down lands on (x, y+1) of the lower one,
# so both of those tiles must be floor.

$script:CityX = 0; $script:CityY = 0
$script:Reserved = @{}
$script:Stairs = New-Object System.Collections.ArrayList
function Set-CityOrigin($x, $y) { $script:CityX = $x; $script:CityY = $y; $script:Reserved = @{}; $script:Stairs.Clear() }
function Key($z, $x, $y) { [Continent]::Key($script:CityX + $x, $script:CityY + $y, $z) }

# Wall sets: pieces from the map editor's wall brushes (walls.xml).
# Doors are the plain closed ones from data/libs/tables/doors.lua (the ids one
# lower are the locked variants, which nobody can open without a key).
$Marble = @{ h = 1357; v = 1356; pole = 1358; corner = 1360; doorH = 1672; doorV = 1669; winH = 1740; winV = 1741 }
$StoneWall = @{ h = 1295; v = 1294; pole = 1296; corner = 1298; doorH = 6252; doorV = 6249; winH = 1738; winV = 1739 }

$Ids = @{
	Grass = 11711; Street = 429; WhiteMarble = 409; Wood = 408; Cellar = 429; Roof = 1152
	StairsUp = 1947; StairsDown = 469
}

function G($z, [int]$x, [int]$y, $id) {
	$l = New-Object 'System.Collections.Generic.List[int]'; $l.Add($id)
	[Continent]::Over[(Key $z $x $y)] = $l
}
function Tile($z, $x, $y) { $t = $null; [void][Continent]::Over.TryGetValue((Key $z $x $y), [ref]$t); if ($null -eq $t) { return $null }; , $t }
function P($z, [int]$x, [int]$y) {
	$t = Tile $z $x $y
	if ($null -eq $t) { throw "no floor at $x,$y,$z" }
	foreach ($id in $args) { $t.Add([int]$id) }
}
function Strip($z, $x, $y) { $t = Tile $z $x $y; if ($t) { $t.RemoveRange(1, $t.Count - 1) } }
function Has($z, $x, $y, $id) { $t = Tile $z $x $y; $t -and $t.Contains([int]$id) }
function Area($z, [int]$l, [int]$t, [int]$r, [int]$b, $id) { for ($x = $l; $x -le $r; $x++) { for ($y = $t; $y -le $b; $y++) { G $z $x $y $id } } }

# Outer walls of a rectangle, with the floor inside and under the walls.
function Walls($z, [int]$l, [int]$t, [int]$r, [int]$b, $set, $floor) {
	Area $z $l $t $r $b $floor
	for ($x = $l; $x -le $r; $x++) {
		for ($y = $t; $y -le $b; $y++) {
			$w = 0
			if ($x -eq $l -and $y -eq $t) { $w = $set.pole }
			elseif ($x -eq $r -and $y -eq $b) { $w = $set.corner }
			elseif ($x -eq $l -and $y -eq $b) { $w = $set.v }
			elseif ($y -eq $t -or $y -eq $b) { $w = $set.h }
			elseif ($x -eq $l -or $x -eq $r) { $w = $set.v }
			if ($w) { P $z $x $y $w }
		}
	}
}
# Inner walls, drawn only over the given range.
function WallH($z, $y, [int]$l, [int]$r, $set) { for ($x = $l; $x -le $r; $x++) { P $z $x $y $set.h } }
function WallV($z, $x, [int]$t, [int]$b, $set) { for ($y = $t; $y -le $b; $y++) { P $z $x $y $set.v } }
# A door or window replaces the wall piece; its orientation follows the wall.
function Door($z, [int]$x, [int]$y, $set) {
	$vertical = Has $z $x $y $set.v
	Strip $z $x $y
	P $z $x $y $(if ($vertical) { $set.doorV } else { $set.doorH })
}
function Window($z, [int]$x, [int]$y, $set) {
	$vertical = Has $z $x $y $set.v
	Strip $z $x $y
	P $z $x $y $(if ($vertical) { $set.winV } else { $set.winH })
}
function Roof($z, $l, $t, $r, $b) { Area $z $l $t $r $b $Ids.Roof }

# Stairs from floor $zTop + 1 up to floor $zTop at (x, y). Marks the tiles that
# must stay free so furniture never lands on a stair or its landing.
# The stairs are laid by Complete-City, once every floor exists.
function Stair($x, $y, $zTop) {
	[void]$script:Stairs.Add(@($x, $y, $zTop))
	foreach ($k in "$zTop,$x,$y", "$zTop,$x,$($y - 1)", "$($zTop + 1),$x,$y", "$($zTop + 1),$x,$($y + 1)") { $script:Reserved[$k] = 1 }
}
# Furniture: skipped (with a warning) where it would block a stair or a doorway.
function F($z, [int]$x, [int]$y) {
	if ($script:Reserved["$z,$x,$y"]) { Write-Warning "furniture at $x,$y,$z would block a stair, skipped"; return }
	P $z $x $y @args
}
# Creatures wandering a spot: Spawn z x y radius name [name ...], city-local.
$script:Spawns = New-Object System.Collections.ArrayList
function Spawn($z, [int]$x, [int]$y, $r) {
	[void]$script:Spawns.Add(@{ X = $script:CityX + $x; Y = $script:CityY + $y; Z = $z; R = $r; Names = @($args) })
}
function KeepFree($z, [int]$x, [int]$y) { $script:Reserved["$z,$x,$y"] = 1 }

# Map-editor doodads: multi-tile objects (benches, fountains, wagons, statues),
# wall-hung signs and lamps, laid exactly as the editor's brush lays them. The
# definitions are read from the editor's doodads.xml ($env:RME_DIR overrides
# the default install path). $alt picks the brush alternate (usually 0 south,
# 1 east, 2 north, 3 west); for brushes with loose items $pick chooses one.
$script:RmeDir = if ($env:RME_DIR) { $env:RME_DIR } else { 'D:\otserv\map-editor\v4.0\canary-map-editor-v4.0-windows' }
# The file is not strict XML, so brushes are cut out with regular expressions.
$script:DoodadText = $null
function Get-Doodad($name) {
	if (-not $script:DoodadText) {
		$path = Join-Path $script:RmeDir 'data\materials\brushs\doodads.xml'
		if (-not (Test-Path $path)) { throw "map editor doodads not found at $path (set RME_DIR)" }
		$script:DoodadText = [IO.File]::ReadAllText($path)
	}
	$m = [regex]::Match($script:DoodadText, '<brush name="' + [regex]::Escape($name) + '"[^>]*>(.*?)</brush>', 'Singleline')
	if (-not $m.Success) { throw "no doodad brush '$name'" }
	$m.Groups[1].Value
}
function Doodad($z, [int]$x, [int]$y, $name, $alt = 0, $pick = 0) {
	$body = Get-Doodad $name
	$alts = [regex]::Matches($body, '<alternate>(.*?)</alternate>', 'Singleline')
	$src = if ($alts.Count) { $alts[[Math]::Min($alt, $alts.Count - 1)].Groups[1].Value } else { $body }
	$comp = [regex]::Match($src, '<composite[^>]*>(.*?)</composite>', 'Singleline')
	if ($comp.Success) {
		foreach ($t in [regex]::Matches($comp.Groups[1].Value, '<tile x="(-?\d+)" y="(-?\d+)">(.*?)</tile>', 'Singleline')) {
			foreach ($i in [regex]::Matches($t.Groups[3].Value, '<item id="(\d+)"')) {
				F $z ($x + [int]$t.Groups[1].Value) ($y + [int]$t.Groups[2].Value) ([int]$i.Groups[1].Value)
			}
		}
	} else {
		$items = [regex]::Matches($src, '<item id="(\d+)"')
		F $z $x $y ([int]$items[$pick % $items.Count].Groups[1].Value)
	}
}
# Counters, bookcases and altars are "table" brushes: a row needs its west end,
# middle and east end pieces (a column: north, middle, south), or it looks broken.
function TablePiece($name, $align) {
	$m = [regex]::Match((Get-Doodad $name), '<table align="' + $align + '">\s*<item id="(\d+)"', 'Singleline')
	[int]$m.Groups[1].Value
}
function TableRow($z, [int]$x1, [int]$x2, [int]$y, $name) {
	if ($x1 -eq $x2) { F $z $x1 $y (TablePiece $name 'alone'); return }
	for ($x = $x1; $x -le $x2; $x++) { F $z $x $y (TablePiece $name $(if ($x -eq $x1) { 'west' } elseif ($x -eq $x2) { 'east' } else { 'horizontal' })) }
}
function TableCol($z, $x, $y1, $y2, $name) {
	for ($y = $y1; $y -le $y2; $y++) { F $z $x $y (TablePiece $name $(if ($y -eq $y1) { 'north' } elseif ($y -eq $y2) { 'south' } else { 'vertical' })) }
}
# The big brown table: two rows deep, any length. Pieces as the editor's brush
# lays them (checked by painting one in the editor): top row 2302/2303/2304,
# bottom row 2305/2306/2307, left/middle/right.
function BigTable($z, [int]$l, [int]$r, [int]$t) {
	for ($x = $l; $x -le $r; $x++) {
		F $z $x $t $(if ($x -eq $l) { 2302 } elseif ($x -eq $r) { 2304 } else { 2303 })
		F $z $x ($t + 1) $(if ($x -eq $l) { 2305 } elseif ($x -eq $r) { 2307 } else { 2306 })
	}
}
# Fences and hedges are wall brushes too.
$Fence = @{ h = 2174; v = 2172; pole = 2171; corner = 2173; doorH = 2179; doorV = 2177; winH = 2174; winV = 2172 }
$Hedge = @{ h = 18436; v = 18437; pole = 18911; corner = 18438; doorH = 18440; doorV = 18441; winH = 18436; winV = 18437 }
# A fence or hedge ring around ground that is already laid (Walls would relay the floor).
function Ring($z, [int]$l, [int]$t, [int]$r, [int]$b, $set) {
	for ($x = $l; $x -le $r; $x++) { foreach ($y in $t, $b) { if ($x -eq $l -and $y -eq $t) { P $z $x $y $set.pole } elseif ($x -eq $r -and $y -eq $b) { P $z $x $y $set.corner } elseif ($x -eq $l) { P $z $x $y $set.v } else { P $z $x $y $set.h } } }
	for ($y = $t + 1; $y -lt $b; $y++) { foreach ($x in $l, $r) { P $z $x $y $set.v } }
}
function Complete-City {
	foreach ($st in $script:Stairs) {
		$x, $y, $z = $st
		foreach ($need in @(@($z, $x, ($y - 1)), @(($z + 1), $x, $y), @(($z + 1), $x, ($y + 1)))) {
			if ($null -eq (Tile $need[0] $need[1] $need[2])) { throw "stairs at $x,$y,$z need a floor at $($need[1]),$($need[2]),$($need[0])" }
		}
		# The opening matches the floor around it: wood, cellar stone or marble.
		$floor = (Tile $z $x $y)[0]
		G $z $x $y $(if ($floor -eq $Ids.Wood) { 469 } elseif ($floor -eq $Ids.Cellar) { 428 } else { 485 })
		P ($z + 1) $x $y $Ids.StairsUp
	}
}