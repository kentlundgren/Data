@echo off
rem ============================================================
rem  backup_A_dag.cmd  -  Rutin A-dag: daglig backup av nytt och andrat.
rem  Version 1.1 - 2026-12-07 - Kent Lundgren
rem  Skriven utan a, a och o (bara ASCII).
rem
rem  Kopierar KALLA till <backupdisk>\Backup_av_dokument\aktuell. Samma mapp varje gang, sa bara nya
rem  och andrade filer kopieras. Inget raderas (ingen /MIR) och inget andras i kallan.
rem  Backupdisken hittas pa sitt NAMN (volymetikett), sa att det inte spelar nagon roll vilken bokstav den far.
rem
rem  ANDRA FORST raderna "set KALLA=" och "set DISKNAMN=" till dina egna.
rem
rem  SA HAR ANVANDS DEN
rem    backup_A_dag.cmd          kopierar
rem    backup_A_dag.cmd prova    visar bara vad som skulle kopieras
rem    Kan schemalaggas i Windows Schemalaggaren, se sidan.
rem
rem  Loggar:        <disk>\Backup_av_dokument\loggar\AAMMDD.log
rem  Sammanstallning: <disk>\Backup_av_dokument\aktuell_sammanstallning.txt (kraver sammanstallning.ps1)
rem ============================================================

setlocal
set "KALLA=D:\MinaDokument"
set "DISKNAMN=MinBackupdisk"

set DISK=
for /f %%d in ('powershell -NoProfile -Command "(Get-Volume -FileSystemLabel '%DISKNAMN%' -ErrorAction SilentlyContinue).DriveLetter"') do set DISK=%%d
if not defined DISK (
  echo Hittar ingen disk som heter %DISKNAMN%. Koppla in den. Ingen backup gjordes.
  goto :fel
)
if not exist "%KALLA%\" (
  echo Hittar inte kallmappen %KALLA%. Ingen backup gjordes.
  goto :fel
)
tasklist /fi "imagename eq robocopy.exe" | find /i "robocopy.exe" >nul
if not errorlevel 1 (
  echo En annan kopiering pagar. A-dag hoppas over den har gangen.
  goto :fel
)

set "BAS=%DISK%:\Backup_av_dokument"
set "MAL=%BAS%\aktuell"
for /f %%d in ('powershell -NoProfile -Command "Get-Date -Format yyMMdd"') do set DATUM=%%d

echo A-dag: %KALLA%  till  %MAL%
if /i "%~1"=="prova" (
  echo *** PROVKORNING: inget kopieras ***
  robocopy "%KALLA%" "%MAL%" /E /L /R:1 /W:1 /NP /NFL /NDL
  pause
  exit /b 0
)
if not exist "%BAS%\loggar\" mkdir "%BAS%\loggar"
powershell -NoProfile -Command "$v=Get-Volume -DriveLetter %DISK%; ((($v.Size-$v.SizeRemaining)/1GB).ToString([Globalization.CultureInfo]::InvariantCulture))+';0'" > "%MAL%_start.txt"
if exist "%~dp0kopieringsstatus.ps1" start "A-dag status" powershell -NoExit -NoProfile -ExecutionPolicy Bypass -Command "Start-Sleep 3; & '%~dp0kopieringsstatus.ps1'"
echo Kopierar. Foljs i fonstret "A-dag status". Stang inte det har fonstret.
robocopy "%KALLA%" "%MAL%" /E /COPY:DAT /DCOPY:DT /R:1 /W:1 /NP /NDL /LOG+:"%BAS%\loggar\%DATUM%.log"
set KOD=%errorlevel%
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sammanstallning.ps1" -Kalla "%KALLA%" -Mal "%MAL%" -Aktuell
if %KOD% GEQ 8 (
  echo *** FEL, robocopy-kod %KOD%. Las loggen i %BAS%\loggar ***
  goto :fel
)
echo A-dag klar.
timeout /t 15 >nul
exit /b 0

:fel
rem Fonstret star kvar en stund sa att meddelandet hinner lasas.
timeout /t 300
exit /b 1
