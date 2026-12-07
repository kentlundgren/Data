# kopieringsstatus.ps1 - visar hur en kopiering (till exempel med robocopy) gar, i ett PowerShell-fonster.
# Version 1.8 - 2026-12-07 - Kent Lundgren
# UPPDATERING 2026-12-07: kontrollrakningar visas som kontrollrakning, inte som annan kopiering.
# UPPDATERING 2026-12-07: utan -Disk tas allt fran den kopiering som pagar. Versionen visas overst i fonstret.
# UPPDATERING 2026-12-07: egen forklaring for manga sma filer, svenska tecken ur loggen ratt.
# UPPDATERING 2026-12-07: rutinnamnen A-dag, A-full och B-disk.
# UPPDATERING 2026-12-07: visningen uppdateras var tionde sekund.
# UPPDATERING 2026-12-07: skiljer pa "gar igenom mappar" (loggen vaxer, 0 MB/s) och att inget hander.
# UPPDATERING 2026-12-07: visar om rutin A eller rutin B kors, och hur manga kopieringar som pagar.
# UPPDATERING 2026-12-07: visar rubrik (-Titel) och vilken mapp och fil som kopieras just nu (hamtat ur loggen).
# Filen ar skriven utan a, a och o (bara ASCII) sa att PowerShell 5.1 laser den ratt.
#
# VAD DEN GOR
#   Den LASER bara hur mycket som ar belagt pa mal-disken och vad som star sist i loggen. Den andrar ingenting
#   och paverkar inte kopieringen. Ctrl+C avslutar visningen, kopieringen fortsatter.
#
# SA HAR ANVANDS DEN (en webbsida kan inte starta ett program pa din dator, sa filen maste sparas och koras lokalt)
#   1. Spara filen, till exempel i Hamtade filer.
#   2. Oppna PowerShell och skriv (byt E mot mal-diskens bokstav och 700 mot det som ska kopieras, i GiB):
#        powershell -ExecutionPolicy Bypass -File "$HOME\Downloads\kopieringsstatus.ps1" -Disk E -TotalGiB 700 -Logg "E:\kopia.log"
#   Utan -TotalGiB visas bara hur mycket som kopierats och farten. Utan -BaselineGiB raknas kopierat fran det att skriptet startades.
#   Kopierade du redan innan: ange -BaselineGiB med det belagda utrymmet pa mal-disken innan kopieringen startade.
#
# HUR DET RAKNAS
#   Kopierat = belagt utrymme pa mal-disken nu minus belagt utrymme vid start (eller -BaselineGiB). Det ar en uppskattning
#   och stammer inte om du lagger andra filer pa mal-disken under tiden.
#   Hastighet = medel over de senaste ca 30 sekunderna. Aterstaende tid = kvarvarande mangd delat med den hastigheten.

param(
  [string]$Disk = '',
  [double]$TotalGiB = 0,
  [double]$BaselineGiB = -1,
  [string]$Logg = '',
  [string]$Titel = ''
)

$VERSION = '1.8'
$VERSIONSDATUM = '2026-12-07'

# Utan -Disk: hamta mal-disk, logg och startvarden fran den robocopy som kors.
if ($Disk -eq '') {
  $p = @(Get-CimInstance Win32_Process -Filter "Name='robocopy.exe'") | Select-Object -First 1
  if (-not $p -or $p.CommandLine -notmatch 'robocopy(\.exe)?"?\s+("[^"]+"|\S+)\s+("[^"]+"|\S+)') {
    Write-Host "Ingen kopiering kors just nu (visning version $VERSION)."
    return
  }
  $fran = $Matches[2].Trim('"')
  $till = $Matches[3].Trim('"')
  $Disk = $till.Substring(0, 1)
  if ($Logg -eq '' -and $p.CommandLine -match '/LOG\+?:("[^"]+"|\S+)') { $Logg = $Matches[1].Trim('"') }
  # Startvarden skrivna av rutinen: "belagt GiB vid start;GiB att kopiera" i <mal>_start.txt (punkt som decimaltecken).
  $start = "$($till)_start.txt"
  if (Test-Path -LiteralPath $start) {
    $delar = (Get-Content -LiteralPath $start -TotalCount 1) -split ';'
    $BaselineGiB = [double]::Parse($delar[0], [Globalization.CultureInfo]::InvariantCulture)
    $TotalGiB = [double]::Parse($delar[1], [Globalization.CultureInfo]::InvariantCulture)
  }
}
$Disk = $Disk.TrimEnd(':')
$v0 = Get-Volume -DriveLetter $Disk
$baseline = if ($BaselineGiB -ge 0) { $BaselineGiB * 1GB } else { [double]($v0.Size - $v0.SizeRemaining) }
$total = $TotalGiB * 1GB
$hist = New-Object System.Collections.Generic.Queue[object]

while ($true) {
  $v = Get-Volume -DriveLetter $Disk
  $used = [double]($v.Size - $v.SizeRemaining)
  $kopierat = $used - $baseline
  if ($kopierat -lt 0) { $kopierat = 0 }
  $nu = Get-Date
  $hist.Enqueue([pscustomobject]@{ T = $nu; B = $kopierat })
  while ($hist.Count -gt 4) { [void]$hist.Dequeue() }
  $f = $hist.Peek()
  $sek = ($nu - $f.T).TotalSeconds
  $mbs = 0
  if ($sek -gt 1) { $mbs = ($kopierat - $f.B) / $sek / 1MB }
  $sista = ''
  $mapp = ''
  $fil = ''
  if ($Logg -ne '' -and (Test-Path $Logg)) { $sista = (Get-Content $Logg -Encoding Oem -Tail 1 -ErrorAction SilentlyContinue) -replace '\s+', ' '
    $rader = Get-Content $Logg -Encoding Oem -Tail 300 -ErrorAction SilentlyContinue
    foreach ($r in $rader) {
      if ($r -match '[A-Za-z]:\\.*\\\s*$') { $mapp = ($r -replace '^.*?(?=[A-Za-z]:\\)', '').Trim() }
      elseif ($r -match '^\s+(New File|Newer|Older|Changed|Modified)\s+(.+)$') { $fil = $Matches[2].Trim() }
    }
  }

  Clear-Host
  $rubrik = "Kopiering till ${Disk}:"
  if ($Titel -ne '') { $rubrik = $Titel }
  Write-Host "$rubrik   $(Get-Date -Format 'HH:mm:ss')"
  Write-Host "Visning version $VERSION ($VERSIONSDATUM)" -ForegroundColor DarkGray
  Write-Host ""

  # Vilken rutin kors? Avgors av hur robocopy startades: hel disk som kalla = B-disk, mal aktuell = A-dag, datummapp = A-full.
  $a = [char]0x00E4
  $o = [char]0x00F6
  $aa = [char]0x00E5
  $rc = @(Get-CimInstance Win32_Process -Filter "Name='robocopy.exe'" -ErrorAction SilentlyContinue)
  $kontroll = @($rc | Where-Object { $_.CommandLine -match '\s/L(\s|$)' })
  $rc = @($rc | Where-Object { $_.CommandLine -notmatch '\s/L(\s|$)' })
  if ($kontroll.Count -gt 0) { Write-Host "KONTROLLR${a}KNING p${aa}g${aa}r (inget kopieras)." -ForegroundColor Cyan }
  if ($rc.Count -eq 0 -and $kontroll.Count -eq 0) { Write-Host "INGEN kopiering k${o}rs just nu (klar eller stoppad)." -ForegroundColor Yellow }
  foreach ($p in $rc) {
    if ($p.CommandLine -match 'robocopy(\.exe)?"?\s+("[^"]+"|\S+)\s+("[^"]+"|\S+)') {
      $fran = $Matches[2].Trim('"')
      $till = $Matches[3].Trim('"')
      if ($fran -match '^[A-Za-z]:\\?$') { $namn = "RUTIN B-DISK: r${a}dda en hel disk" }
      elseif ($till -match 'Backup_av_dokument\\aktuell') { $namn = "RUTIN A-DAG: daglig backup av nytt och ${a}ndrat" }
      elseif ($till -match 'Backup_av_dokument') { $namn = "RUTIN A-FULL: kopia av allt till en datummapp" }
      else { $namn = "Annan kopiering (varken rutin A eller B)" }
      Write-Host $namn -ForegroundColor Cyan
      Write-Host "  fran $fran  till $till"
    }
  }
  if ($rc.Count -gt 1) { Write-Host "OBS: $($rc.Count) kopieringar kors samtidigt." -ForegroundColor Yellow }
  Write-Host ""
  if ($total -gt 0) {
    $pct = 100 * $kopierat / $total
    if ($pct -gt 100) { $pct = 100 }
    $n = [int]($pct / 2)
    Write-Host ("[{0}] {1,5:n1} %" -f (('#' * $n) + ('-' * (50 - $n))), $pct)
    Write-Host ("Kopierat : {0,8:n1} GiB av {1:n1} GiB" -f ($kopierat / 1GB), ($total / 1GB))
  } else {
    Write-Host ("Kopierat : {0,8:n1} GiB sedan start" -f ($kopierat / 1GB))
  }
  Write-Host ("Hastighet: {0,8:n1} MB/s  (medel senaste ca 30 s)" -f $mbs)
  if ($total -gt 0 -and $mbs -gt 0.5) {
    $eta = [TimeSpan]::FromSeconds(($total - $kopierat) / ($mbs * 1MB))
    Write-Host ("Aterstar : ca {0} h {1} min  (uppskattning)" -f [int]$eta.TotalHours, $eta.Minutes)
  }
  $loggNu = 0
  if ($Logg -ne '' -and (Test-Path $Logg)) { $loggNu = (Get-Item $Logg).Length }
  if ($mbs -lt 0.5) {
    if ($sista -match 'New File|Newer') {
      Write-Host "ARBETAR: kopierar m${aa}nga sm${aa} filer. Varje fil tar en stund att skapa, d${a}rf${o}r l${aa}g fart i MB/s." -ForegroundColor Green
    } elseif ($loggForra -gt 0 -and $loggNu -gt $loggForra) {
      Write-Host "ARBETAR: robocopy g${aa}r igenom mappar. Filer som redan finns hoppas ${o}ver, d${a}rf${o}r l${aa}g fart." -ForegroundColor Green
    } else {
      Write-Host "OBS: ingen okning just nu. Kan vara en stor fil som skrivs, eller att kopieringen stannat."
    }
  }
  $loggForra = $loggNu
  if ($mapp -ne '') { Write-Host ""; Write-Host "Mapp nu  : $mapp" }
  if ($fil -ne '') { Write-Host "Fil nu   : $fil" }
  if ($sista -ne '') { Write-Host ""; Write-Host "Senaste rad i loggen: $sista" }
  Write-Host "(Ctrl+C avslutar visningen. Kopieringen fortsatter.)"
  Start-Sleep 10
}
