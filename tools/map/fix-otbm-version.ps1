# Run after every save in Canary's Map Editor 4.0.
#
# That editor always writes OTBM version 4 in the file header, even when Map
# Properties says 0.6.1, but this Canary only loads versions up to 2
# (src/io/iomap.cpp: "Unknown OTBM version detected"). The rest of the file
# is the classic layout Canary reads, so only the header number is changed.
# Keep Map Properties on 0.6.1: lower settings make the editor drop the
# waypoints section, which Canary needs.
param([string]$Map = (Join-Path $PSScriptRoot '..\..\data-otservbr-global\world\island.otbm'))
$path = (Resolve-Path $Map).Path
$bytes = [IO.File]::ReadAllBytes($path)
if ($bytes[4] -ne 0xFE) { throw "$path does not look like an OTBM file." }
$version = [BitConverter]::ToUInt32($bytes, 6)
if ($version -le 2) { "$path is already version $version."; return }
[BitConverter]::GetBytes([uint32]2).CopyTo($bytes, 6)
[IO.File]::WriteAllBytes($path, $bytes)
"$path changed from version $version to 2."
