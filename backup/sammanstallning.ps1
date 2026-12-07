# sammanstallning.ps1 - raknar filer, mappar och byte i kallan och i backupen och sparar resultatet.
# Version 1.0 - 2026-12-07 - Kent Lundgren
# Skriven utan a, a och o (bara ASCII). Raknar med robocopy /L (listar bara, kopierar och andrar ingenting i kallan),
# sa att aven mycket langa sokvagar kommer med.
#
# Anvands av backup_14dagar.cmd. Kan aven koras for sig:
#   powershell -ExecutionPolicy Bypass -File sammanstallning.ps1 -Kalla "D:\MinaDokument" -Mal "E:\Backup_av_dokument\261207"
# Skriver <Mal>_sammanstallning.txt och lagger en rad i sammanstallningar.csv i samma mapp som <Mal>.

param(
  [Parameter(Mandatory = $true)][string]$Kalla,
  [Parameter(Mandatory = $true)][string]$Mal,
  # -Aktuell (rutin A-dag): backupen far innehalla fler filer an kallan, eftersom raderade filer ligger kvar.
  [switch]$Aktuell
)

function Get-Antal([string]$Mapp) {
  $ut = robocopy $Mapp "$env:TEMP\finns_inte_sammanstallning" /E /L /BYTES /NFL /NDL /NJH /R:0 /W:0
  $r = @{}
  foreach ($rad in $ut) {
    if ($rad -match '^\s*(Dirs|Files|Bytes)\s*:\s*(\d+)') { $r[$Matches[1]] = [long]$Matches[2] }
  }
  if (-not $r.ContainsKey('Files')) { throw "Kunde inte rakna $Mapp" }
  return $r
}

$k = Get-Antal $Kalla
$m = Get-Antal $Mal
$stammer = ($k.Files -eq $m.Files -and $k.Bytes -eq $m.Bytes)
$resultat = if ($stammer) { 'STAMMER: lika manga filer och byte' } else { 'SKILLNAD: kontrollera loggen' }
if ($Aktuell) {
  # Hur manga filer i kallan saknas eller ar andrade i backupen? Andra talet pa raden "Files" ar "skulle kopieras".
  $jfr = robocopy $Kalla $Mal /E /L /NFL /NDL /NJH /R:0 /W:0
  $saknas = -1
  foreach ($rad in $jfr) { if ($rad -match '^\s*Files\s*:\s*\d+\s+(\d+)') { $saknas = [long]$Matches[1] } }
  $stammer = ($saknas -eq 0)
  $resultat = if ($stammer) { 'STAMMER: alla filer i kallan finns i backupen (backupen kan ha fler, raderade filer ligger kvar)' } else { "SKILLNAD: $saknas filer saknas eller ar andrade, kontrollera loggen" }
}
$nu = Get-Date -Format 'yyyy-MM-dd HH:mm'

$text = @(
  "Sammanstallning $nu",
  "Kalla : $Kalla",
  "Backup: $Mal",
  "",
  ("           {0,18} {1,18}" -f 'Kalla', 'Backup'),
  ("Filer      {0,18:n0} {1,18:n0}" -f $k.Files, $m.Files),
  ("Mappar     {0,18:n0} {1,18:n0}" -f $k.Dirs, $m.Dirs),
  ("Byte       {0,18:n0} {1,18:n0}" -f $k.Bytes, $m.Bytes),
  ("GB         {0,18:n1} {1,18:n1}" -f ($k.Bytes / 1GB), ($m.Bytes / 1GB)),
  "",
  $resultat,
  "(GB raknas som i Utforskaren, 1 GB = 1 073 741 824 byte.)"
)

$text | ForEach-Object { Write-Host $_ }
$text | Out-File -FilePath "$($Mal)_sammanstallning.txt" -Encoding utf8

$csv = Join-Path (Split-Path $Mal -Parent) 'sammanstallningar.csv'
[pscustomobject]@{
  Tid = $nu; Backup = $Mal; FilerKalla = $k.Files; FilerBackup = $m.Files
  ByteKalla = $k.Bytes; ByteBackup = $m.Bytes; Resultat = $resultat
} | Export-Csv -Path $csv -Append -NoTypeInformation -Delimiter ';' -Encoding UTF8
