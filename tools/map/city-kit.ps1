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
$Marble = @{ h = 1357; v = 1356; pole = 1358; corner = 1360; doorH = 1671; doorV = 1668; winH = 1740; winV = 1741 }
$StoneWall = @{ h = 1295; v = 1294; pole = 1296; corner = 1298; doorH = 6251; doorV = 6248; winH = 1738; winV = 1739 }

$Ids = @{
	Grass = 11711; Street = 429; WhiteMarble = 409; Wood = 408; Cellar = 429; Roof = 1152
	StairsUp = 1947; StairsDown = 469
}

function G($z, $x, $y, $id) {
	$l = New-Object 'System.Collections.Generic.List[int]'; $l.Add($id)
	[Continent]::Over[(Key $z $x $y)] = $l
}
function Tile($z, $x, $y) { $t = $null; [void][Continent]::Over.TryGetValue((Key $z $x $y), [ref]$t); if ($null -eq $t) { return $null }; , $t }
function P($z, $x, $y) {
	$t = Tile $z $x $y
	if ($null -eq $t) { throw "no floor at $x,$y,$z" }
	foreach ($id in $args) { $t.Add([int]$id) }
}
function Strip($z, $x, $y) { $t = Tile $z $x $y; if ($t) { $t.RemoveRange(1, $t.Count - 1) } }
function Has($z, $x, $y, $id) { $t = Tile $z $x $y; $t -and $t.Contains([int]$id) }
function Area($z, $l, $t, $r, $b, $id) { for ($x = $l; $x -le $r; $x++) { for ($y = $t; $y -le $b; $y++) { G $z $x $y $id } } }

# Outer walls of a rectangle, with the floor inside and under the walls.
function Walls($z, $l, $t, $r, $b, $set, $floor) {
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
function WallH($z, $y, $l, $r, $set) { for ($x = $l; $x -le $r; $x++) { P $z $x $y $set.h } }
function WallV($z, $x, $t, $b, $set) { for ($y = $t; $y -le $b; $y++) { P $z $x $y $set.v } }
# A door or window replaces the wall piece; its orientation follows the wall.
function Door($z, $x, $y, $set) {
	$vertical = Has $z $x $y $set.v
	Strip $z $x $y
	P $z $x $y $(if ($vertical) { $set.doorV } else { $set.doorH })
}
function Window($z, $x, $y, $set) {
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
function F($z, $x, $y) {
	if ($script:Reserved["$z,$x,$y"]) { Write-Warning "furniture at $x,$y,$z would block a stair, skipped"; return }
	P $z $x $y @args
}
function KeepFree($z, $x, $y) { $script:Reserved["$z,$x,$y"] = 1 }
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