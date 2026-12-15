# Boots a throwaway copy of the server (other ports, scratch database) twice with
# tools/spikes/probe.lua and prints the results. Safe while the real server runs.
param(
	[string]$Scratch = (Join-Path $env:TEMP 'forsena-spikes'),
	[string]$MySql = 'C:\xampp\mysql\bin',
	[string]$Map = 'blank',
	[string]$Probe = 'probe.lua'
)
$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..\..')
New-Item -ItemType Directory $Scratch -Force | Out-Null
foreach ($d in 'data', 'data-otservbr-global') { robocopy "$root\$d" "$Scratch\$d" /MIR /NFL /NDL /NJH /NJS /NP | Out-Null }
Copy-Item "$root\canary.exe", "$root\config.lua", "$root\key.pem", "$root\schema.sql" $Scratch -Force
$config = Get-Content "$Scratch\config.lua" -Raw
$config = $config -replace 'loginProtocolPort = 7171', 'loginProtocolPort = 17171' -replace 'gameProtocolPort = 7172', 'gameProtocolPort = 17172' -replace 'statusProtocolPort = 7171', 'statusProtocolPort = 17171' -replace 'mysqlDatabase = "otserv"', 'mysqlDatabase = "otserv_spike"'
if ($Map) { $config = $config -replace '(?m)^mapName = "[^"]*"', "mapName = `"$Map`"" }
Set-Content "$Scratch\config.lua" $config -NoNewline
Copy-Item "$PSScriptRoot\$Probe" "$Scratch\data-otservbr-global\scripts\zz_probe.lua"

& "$MySql\mysql.exe" -uroot -e 'drop database if exists otserv_spike; create database otserv_spike'
cmd /c "$MySql\mysqldump.exe -uroot otserv | $MySql\mysql.exe -uroot otserv_spike"
& "$MySql\mysql.exe" -uroot otserv_spike -e "delete from global_storage where ``key``=900001; delete from kv_store where key_name like 'forsena%'"

foreach ($boot in 1, 2) {
	$out = "$Scratch\boot$boot.log"
	$p = Start-Process "$Scratch\canary.exe" -WorkingDirectory $Scratch -RedirectStandardOutput $out -RedirectStandardError "$Scratch\boot$boot.err" -WindowStyle Hidden -PassThru
	foreach ($i in 1..240) {
		Start-Sleep 1
		if ($p.HasExited -or (Select-String $out -Pattern 'PROBE DONE' -Quiet)) { break }
	}
	Start-Sleep 2
	if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force; $p.WaitForExit() }
	$lines = @(Get-Content $out) + @(Get-Content "$Scratch\boot$boot.err") -replace "\x1b\[[0-9;]*m", ''
	$problems = @($lines | Where-Object { $_ -match '\[(error|warning|critical)\]|stack traceback|attempt to ' })
	"== boot $boot : $($problems.Count) warning/error lines"
	$problems | Where-Object { $_ -notmatch 'registerWheelSpellTable|loadLuaMapBookDocument' } | ForEach-Object { $_ -replace '^\[[0-9-]+ [0-9:.]+\] ', '' }
	$lines | Where-Object { $_ -match 'PROBE' } | ForEach-Object { $_ -replace '^\[[0-9-]+ [0-9:.]+\] \[info\] ', '' }
}
& "$MySql\mysql.exe" -uroot -e 'drop database otserv_spike'
