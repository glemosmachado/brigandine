# Backs up and restores the whole server database (campaign state lives in it).
#   powershell -File tools\campaign-save.ps1 backup before-kingdom1
#   powershell -File tools\campaign-save.ps1 list
#   powershell -File tools\campaign-save.ps1 restore before-kingdom1 -Yes
# Saves hold account data: they are written outside the repository.
param(
	[Parameter(Mandatory)][ValidateSet('backup', 'restore', 'list')][string]$Action,
	[string]$Name,
	[switch]$Yes,
	[string]$Database = 'otserv',
	[string]$Folder = 'D:\otserv\saves',
	[string]$MySql = 'C:\xampp\mysql\bin'
)
$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory $Folder -Force | Out-Null

if ($Action -eq 'list') {
	Get-ChildItem $Folder -Filter *.sql | Sort-Object LastWriteTime | ForEach-Object { '{0:yyyy-MM-dd HH:mm}  {1}' -f $_.LastWriteTime, $_.BaseName }
	return
}
if ($Name -notmatch '^[\w.-]+$') { throw 'Give a save name using letters, digits, dot, dash or underscore.' }
$file = Join-Path $Folder "$Name.sql"

function Export-Save([string]$path) {
	& "$MySql\mysqldump.exe" -uroot "--result-file=$path" $Database
	if ($LASTEXITCODE -ne 0) { throw 'mysqldump failed. Is MySQL running?' }
}

if ($Action -eq 'backup') {
	if (Test-Path $file) { throw "A save called '$Name' already exists." }
	Export-Save $file
	"Saved $file"
	return
}

if (-not (Test-Path $file)) { throw "No save called '$Name'." }
if (Get-Process canary -ErrorAction SilentlyContinue) {
	if ($Database -eq 'otserv') { throw 'Stop canary.exe first: it would overwrite the restored data.' }
}
if (-not $Yes) { throw "This replaces the '$Database' database with '$Name'. Add -Yes to do it." }
$safety = Join-Path $Folder ("before-restore-{0:yyyyMMdd-HHmmss}.sql" -f (Get-Date))
Export-Save $safety
& "$MySql\mysql.exe" -uroot -e "drop database $Database; create database $Database"
cmd /c "`"$MySql\mysql.exe`" -uroot $Database < `"$file`""
if ($LASTEXITCODE -ne 0) { throw "Restore failed. The previous data is in $safety" }
"Restored $Name. Previous data kept in $safety"
