# a_dag.ps1 - rutin A-dag i ett enda fönster: förlopp medan den kör, och en tydlig slutruta.
# Version 1.2 - 2026-12-07 - Kent Lundgren
# Sparad som UTF-8 med BOM, så att PowerShell 5.1 läser å, ä och ö rätt.
#
# Kopierar nytt och ändrat från -Kalla till <backupdisk>\Backup_av_dokument\aktuell. Inget raderas (ingen /MIR)
# och inget ändras i källan. Startas av backup_A_dag.cmd. Kräver sammanstallning.ps1 i samma mapp.

param(
  [string]$Kalla = '',
  [string]$DiskNamn = '',
  [string]$Mal = '',      # annat mål än det vanliga, för test
  [switch]$Prova,         # visar bara vad som skulle kopieras
  [switch]$IngenPaus      # för test: vänta inte på Enter
)

$Version = '1.2'   # höjs tillsammans med versionsraden överst
$Host.UI.RawUI.WindowTitle = "A-dag $Version"

function Avsluta([string]$Rubrik, [string]$Farg, [string[]]$Rader, [int]$Kod) {
  Clear-Host
  Write-Host ""
  Write-Host ("  {0}   {1}  " -f $Rubrik, (Get-Date -Format 'd MMMM HH:mm')) -ForegroundColor Black -BackgroundColor $Farg
  Write-Host "  a_dag.ps1 version $Version" -ForegroundColor DarkGray
  Write-Host ""
  foreach ($r in $Rader) { Write-Host "  $r" }
  Write-Host ""
  if (-not $IngenPaus) { [void](Read-Host "  Tryck Enter för att stänga") }
  exit $Kod
}

if ($Mal -eq '') {
  $v = Get-Volume -FileSystemLabel $DiskNamn -ErrorAction SilentlyContinue | Select-Object -First 1
  if (-not $v -or -not $v.DriveLetter) {
    Avsluta 'A-DAG MISSLYCKADES' 'Red' @("Backupdisken '$DiskNamn' är inte inkopplad.", "Ingenting kopierades. Koppla in den och kör igen.") 1
  }
  $bas = "$($v.DriveLetter):\Backup_av_dokument"
  $Mal = "$bas\aktuell"
} else {
  $bas = Split-Path $Mal -Parent
}
if ($Kalla -eq '' -or -not (Test-Path -LiteralPath $Kalla)) {
  Avsluta 'A-DAG MISSLYCKADES' 'Red' @("Hittar inte källmappen $Kalla.", "Ingenting kopierades.") 1
}
$annan = @(Get-CimInstance Win32_Process -Filter "Name='robocopy.exe'" | Where-Object { $_.CommandLine -notmatch '\s/L(\s|$)' })
if ($annan.Count -gt 0) {
  Avsluta 'A-DAG HOPPADES ÖVER' 'Yellow' @("En annan kopiering pågår. Ingenting kopierades av A-dag.", "Kör igen när den är klar.") 1
}

if ($Prova) {
  robocopy $Kalla $Mal /E /L /R:1 /W:1 /NP /NFL /NDL
  if (-not $IngenPaus) { [void](Read-Host "Provkörning: inget kopierades. Tryck Enter") }
  exit 0
}

New-Item -ItemType Directory -Force "$bas\loggar" | Out-Null
$logg = "$bas\loggar\$(Get-Date -Format 'yyMMdd_HHmm').log"
$start = Get-Date
$arg = "`"$Kalla`" `"$Mal`" /E /COPY:DAT /DCOPY:DT /R:1 /W:1 /NP /BYTES /UNILOG:`"$logg`""
$p = Start-Process robocopy -ArgumentList $arg -PassThru -WindowStyle Hidden
$null = $p.Handle   # behövs för att ExitCode ska gå att läsa

# Förloppet: robocopy loggar varje genomgången mapp med antalet filer i den. Summan jämförs med
# antalet filer i källan vid förra körningen (sammanstallningar.csv).
$mappmonster = '^\t(?:\s*New Dir)?\s+(\d+)\t(?:[A-Za-z]:|\\)'
$forra = 0
$csv = Join-Path $bas 'sammanstallningar.csv'
if (Test-Path -LiteralPath $csv) {
  $rad = Import-Csv $csv -Delimiter ';' | Where-Object { $_.Backup -eq $Mal } | Select-Object -Last 1
  if ($rad) { $forra = [long]$rad.FilerKalla }
}
$monster = '^\s+(New File|Newer|Older|Changed|Modified)\s'
while (-not $p.HasExited) {
  $antal = 0; $sedda = [long]0
  if (Test-Path -LiteralPath $logg) {
    $antal = @(Select-String -LiteralPath $logg -Pattern $monster).Count
    foreach ($t in (Select-String -LiteralPath $logg -Pattern $mappmonster)) { $sedda += [long]$t.Matches[0].Groups[1].Value }
  }
  Clear-Host
  Write-Host ""
  Write-Host "  A-DAG PÅGÅR   daglig backup av nytt och ändrat   (version $Version)" -ForegroundColor Cyan
  Write-Host "  Från $Kalla"
  Write-Host "  Till $Mal"
  Write-Host ""
  if ($forra -gt 0) {
    $andel = [math]::Min(99, [math]::Floor(100 * $sedda / $forra))
    $fyllt = [int][math]::Floor($andel * 40 / 100)
    Write-Host ("  [{0}{1}] {2} %" -f ('#' * $fyllt), ('-' * (40 - $fyllt)), $andel) -ForegroundColor Green
    Write-Host ("  Genomgångna  : {0:n0} av cirka {1:n0} filer" -f $sedda, $forra)
  } else {
    Write-Host ("  Genomgångna  : {0:n0} filer (procent visas från andra körningen)" -f $sedda)
  }
  Write-Host ("  Tid hittills : {0:mm\:ss}" -f ((Get-Date) - $start))
  Write-Host ("  Kopierade    : {0:n0} nya eller ändrade filer" -f $antal)
  Write-Host ""
  Write-Host "  Stäng inte fönstret. Oförändrade filer hoppas över."
  Start-Sleep 10
}
$p.WaitForExit()
$kod = $p.ExitCode

$kopierade = 0; $misslyckade = -1
foreach ($rad in (Get-Content -LiteralPath $logg -Tail 20)) {
  # Rubrikerna: Total, Copied, Skipped, Mismatch, FAILED, Extras
  if ($rad -match '^\s*Files\s*:\s*(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)') { $kopierade = [long]$Matches[2]; $misslyckade = [long]$Matches[5] }
}

Clear-Host
Write-Host ""
Write-Host "  KONTROLLRÄKNAR (kan ta några minuter) ..." -ForegroundColor Cyan
& (Join-Path $PSScriptRoot 'sammanstallning.ps1') -Kalla $Kalla -Mal $Mal -Aktuell 6>$null
$s = Import-Csv (Join-Path $bas 'sammanstallningar.csv') -Delimiter ';' | Select-Object -Last 1

$tid = (Get-Date) - $start
$rader = @(
  ("{0,-10} {1,14} {2,14}" -f '', 'Källan', 'Backupen'),
  ("{0,-10} {1,14:n0} {2,14:n0}" -f 'Filer', [long]$s.FilerKalla, [long]$s.FilerBackup),
  ("{0,-10} {1,11:n1} GB {2,11:n1} GB" -f 'Storlek', ([double]$s.ByteKalla / 1GB), ([double]$s.ByteBackup / 1GB)),
  "",
  ("Nytt eller ändrat i dag : {0:n0} filer" -f $kopierade),
  ("Misslyckade             : {0}" -f $(if ($misslyckade -ge 0) { $misslyckade } else { 'okänt' })),
  ("Tid                     : {0} min" -f [int][math]::Ceiling($tid.TotalMinutes)),
  "Logg                    : $logg"
)
$ok = ($kod -lt 8 -and $misslyckade -eq 0 -and $s.Resultat -like 'STAMMER*')
if ($ok) { Avsluta 'A-DAG LYCKADES' 'Green' $rader 0 }
Avsluta 'A-DAG MISSLYCKADES' 'Red' ($rader + "", "Orsak: robocopy-kod $kod. $($s.Resultat)") 1
