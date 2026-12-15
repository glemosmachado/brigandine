# Generates data-otservbr-global/world/island.otbm: a small island with a two-floor
# farmhouse, a fenced wheat field, a well and some trees. Original layout.
# Run from the server folder:  powershell -File docs\make_island_map.ps1
# Running it again overwrites island.otbm, including edits made in the map editor.
$ErrorActionPreference = 'Stop'

$world = Join-Path (Split-Path $PSScriptRoot -Parent) 'data-otservbr-global\world'
$name = 'island'
$baseX = 32096; $baseY = 32096
$size = 32

# $tiles[z]["x,y"] = list of item ids, the first one is the ground.
$tiles = @{ 7 = @{}; 6 = @{}; 5 = @{} }
function Ground($z, $x, $y, $id) { $tiles[$z]["$x,$y"] = New-Object System.Collections.ArrayList; [void]$tiles[$z]["$x,$y"].Add($id) }
function Put($z, $x, $y, $id) { [void]$tiles[$z]["$x,$y"].Add($id) }

# Sea, then a grass island around the temple at local 16,16.
for ($x = 0; $x -lt $size; $x++) {
	for ($y = 0; $y -lt $size; $y++) {
		$dx = ($x - 16) / 13.5; $dy = ($y - 16) / 12.5
		$ripple = 0
		if ($dx * $dx + $dy * $dy + $ripple -le 1) {
			$grass = 4515
			if (($x * 5 + $y * 11) % 9 -eq 0) { $grass = 4517 + (($x + $y) % 5) }
			Ground 7 $x $y $grass
		} else {
			Ground 7 $x $y (4597 + (($x * 3 + $y) % 5))
		}
	}
}

# Coastline: the sea border pieces (editor border id 5) on grass tiles that touch water.
function Wet($x, $y) { $t = $tiles[7]["$x,$y"]; return ($null -eq $t) -or ($t[0] -ge 4597 -and $t[0] -le 4614) }
for ($x = 0; $x -lt $size; $x++) {
	for ($y = 0; $y -lt $size; $y++) {
		if (Wet $x $y) { continue }
		$n = Wet $x ($y - 1); $s = Wet $x ($y + 1); $w = Wet ($x - 1) $y; $e = Wet ($x + 1) $y
		$used = @{}
		if ($s -and $e) { Put 7 $x $y 4640; $used.s = $used.e = 1 }
		if ($s -and $w -and -not $used.s) { Put 7 $x $y 4639; $used.s = $used.w = 1 }
		if ($n -and $e -and -not $used.n -and -not $used.e) { Put 7 $x $y 4638; $used.n = $used.e = 1 }
		if ($n -and $w -and -not $used.n -and -not $used.w) { Put 7 $x $y 4637; $used.n = $used.w = 1 }
		if ($s -and -not $used.s) { Put 7 $x $y 4635 }
		if ($w -and -not $used.w) { Put 7 $x $y 4636 }
		if ($n -and -not $used.n) { Put 7 $x $y 4633 }
		if ($e -and -not $used.e) { Put 7 $x $y 4634 }
		# Corners: water only diagonally.
		if (-not $s -and -not $e -and (Wet ($x + 1) ($y + 1))) { Put 7 $x $y 4644 }
		if (-not $s -and -not $w -and (Wet ($x - 1) ($y + 1))) { Put 7 $x $y 4643 }
		if (-not $n -and -not $e -and (Wet ($x + 1) ($y - 1))) { Put 7 $x $y 4642 }
		if (-not $n -and -not $w -and (Wet ($x - 1) ($y - 1))) { Put 7 $x $y 4641 }
	}
}

# Farmhouse: x 8..14, y 6..11 on both floors.
$left = 8; $right = 14; $top = 6; $bottom = 11
foreach ($z in 7, 6) {
	for ($x = $left; $x -le $right; $x++) {
		for ($y = $top; $y -le $bottom; $y++) {
			Ground $z $x $y 408
			$wall = 0
			if ($x -eq $left -and $y -eq $top) { $wall = 6841 }
			elseif ($x -eq $right -and $y -eq $bottom) { $wall = 6843 }
			elseif ($x -eq $left -and $y -eq $bottom) { $wall = 6839 }
			elseif ($y -eq $top -or $y -eq $bottom) { $wall = 6840 }
			elseif ($x -eq $left -or $x -eq $right) { $wall = 6839 }
			# Windows, then the front door (ground floor only).
			if ($wall -eq 6840 -and ($x -eq 10 -or ($x -eq 12 -and $z -eq 6))) { $wall = 7027 }
			if ($wall -eq 6839 -and $y -eq 9) { $wall = 7028 }
			if ($z -eq 7 -and $x -eq 11 -and $y -eq $bottom) { $wall = 6892 }
			if ($wall) { Put $z $x $y $wall }
		}
	}
}
# Flat roof over the house.
for ($x = $left; $x -le $right; $x++) { for ($y = $top; $y -le $bottom; $y++) { Ground 5 $x $y 1152 } }
# Stairs go up to the north; the opening above them leads back down.
Put 7 9 8 1958
Put 6 9 8 469
# Ground floor: table and chairs. Upper floor: two beds.
Put 7 12 8 2317
Put 7 13 8 2361
Put 7 12 9 2358
foreach ($x in 11, 13) { Put 6 $x 7 5501; Put 6 $x 8 5502 }

# Paths: door to temple, temple to the field gate.
function Dirt($x, $y) { Ground 7 $x $y 103 }
foreach ($y in 12..16) { Dirt 11 $y }
foreach ($x in 12..19) { Dirt $x 16 }

# Fenced field with rows of wheat and a gate on the west side.
$fl = 19; $fr = 26; $ft = 12; $fb = 20
for ($x = $fl; $x -le $fr; $x++) {
	for ($y = $ft; $y -le $fb; $y++) {
		Ground 7 $x $y 103
		$fence = 0
		if ($x -eq $fl -and $y -eq $ft) { $fence = 2171 }
		elseif ($x -eq $fr -and $y -eq $fb) { $fence = 2173 }
		elseif ($x -eq $fl -and $y -eq $fb) { $fence = 2172 }
		elseif ($y -eq $ft -or $y -eq $fb) { $fence = 2174 }
		elseif ($x -eq $fl -or $x -eq $fr) { $fence = 2172 }
		if ($x -eq $fl -and $y -eq 16) { $fence = 0 }
		if ($fence) { Put 7 $x $y $fence }
		elseif ($y % 2 -eq 0 -and $y -ne 16 -and $x -gt $fl) { Put 7 $x $y (3651 + ($x % 3)) }
	}
}

# Well and trees.
Put 7 16 9 1930
Put 7 17 9 1931
foreach ($t in @(@(6,14,3621), @(5,18,3614), @(8,22,3621), @(12,24,3682), @(18,25,3621), @(23,23,3614), @(19,6,3621), @(22,8,3614), @(14,22,3614), @(26,9,3682))) {
	Put 7 $t[0] $t[1] $t[2]
}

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
		for ($i = 1; $i -lt $items.Count; $i++) { Node-Start 6; U16 $items[$i]; Node-End }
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
$xml = @{ 'monster' = 'monsters'; 'npc' = 'npcs'; 'house' = 'houses'; 'zones' = 'zones' }
foreach ($k in $xml.Keys) {
	[IO.File]::WriteAllText((Join-Path $world "$name-$k.xml"), "<?xml version=`"1.0`"?>`r`n<$($xml[$k])/>`r`n")
}
"wrote $name.otbm ($($ms.Length) bytes) and 4 companion files in $world"
