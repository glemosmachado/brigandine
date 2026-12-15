param($dat, $out)
$b = [IO.File]::ReadAllBytes($dat)
function V([ref]$p) { $r = 0L; $s = 0; do { $c = $b[$p.Value]; $p.Value++; $r = $r -bor ([long]($c -band 0x7F) -shl $s); $s += 7 } while ($c -band 0x80); return $r }
# returns list of (field, wire, value, start, length)
function Fields($from, $to) {
	$p = $from
	while ($p -lt $to) {
		$key = V ([ref]$p); $f = $key -shr 3; $w = $key -band 7
		if ($w -eq 0) { $v = V ([ref]$p); , @($f, $v, 0, 0) }
		elseif ($w -eq 2) { $len = V ([ref]$p); , @($f, $null, $p, $len); $p += $len }
		elseif ($w -eq 5) { $p += 4 } elseif ($w -eq 1) { $p += 8 } else { throw "wire $w" }
	}
}
$lines = New-Object System.Collections.ArrayList
foreach ($top in Fields 0 $b.Length) {
	if ($top[0] -ne 2) { continue }   # field 2 = outfits
	$id = 0; $layers = 0
	foreach ($a in Fields $top[2] ($top[2] + $top[3])) {
		if ($a[0] -eq 1) { $id = $a[1] }
		elseif ($a[0] -eq 2) {
			foreach ($g in Fields $a[2] ($a[2] + $a[3])) {
				if ($g[0] -ne 3) { continue }
				foreach ($si in Fields $g[2] ($g[2] + $g[3])) { if ($si[0] -eq 4 -and $si[1] -gt $layers) { $layers = $si[1] } }
			}
		}
	}
	[void]$lines.Add("$id`t$layers")
}
[IO.File]::WriteAllLines($out, $lines)
"outfits: $($lines.Count), with 2+ layers: $(@($lines | Where-Object { [int]($_.Split("`t")[1]) -ge 2 }).Count)"
