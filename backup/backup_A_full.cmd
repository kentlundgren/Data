@echo off
rem ============================================================
rem  backup_A_full.cmd  -  Rutin A-full: kopia av allt, till exempel var 14:e dag.
rem  Version 1.3 - 2026-12-07 - Kent Lundgren
rem  Skriven utan a, a och o (bara ASCII), sa att Kommandotolken laser filen ratt.
rem
rem  Kopierar mappen i KALLA till <disk>\Backup_av_dokument\AAMMDD (dagens datum).
rem
rem  ANDRA FORST raden "set KALLA=..." nedan till din egen mapp.
rem
rem  SA HAR ANVANDS DEN
rem    Dubbelklicka och skriv backupdiskens bokstav, till exempel E
rem    Eller:  backup_A_full.cmd E          (kopierar)
rem            backup_A_full.cmd E prova    (visar bara vad som skulle kopieras)
rem
rem  Inget raderas (ingen /MIR) och inget andras i kallan. Loggen: <disk>\Backup_av_dokument\loggar\AAMMDD.log
rem  Efter kopieringen sparas antal filer och storlek i AAMMDD_sammanstallning.txt (kraver sammanstallning.ps1).
rem ============================================================

setlocal
set "KALLA=D:\MinaDokument"

set DISK=%~1
if "%DISK%"=="" set /p DISK=Backupdiskens bokstav (till exempel E):
set DISK=%DISK:~0,1%
if /i "%DISK%"=="C" goto :feldisk
if /i "%DISK%"=="%KALLA:~0,1%" goto :feldisk
if not exist "%DISK%:\" goto :feldisk

if not exist "%KALLA%\" (
  echo Hittar inte kallmappen %KALLA%. Andra raden "set KALLA=" i filen.
  pause
  exit /b 1
)

for /f %%d in ('powershell -NoProfile -Command "Get-Date -Format yyMMdd"') do set DATUM=%%d
set "BAS=%DISK%:\Backup_av_dokument"
set "MAL=%BAS%\%DATUM%"

set PROVA=
if /i "%~2"=="prova" set PROVA=/L
if not defined PROVA if not exist "%BAS%\loggar\" mkdir "%BAS%\loggar"

echo Fran: %KALLA%
echo Till: %MAL%
if defined PROVA (
  echo *** PROVKORNING: inget kopieras ***
  robocopy "%KALLA%" "%MAL%" /E /L /R:1 /W:1 /NP /NFL /NDL
) else (
  robocopy "%KALLA%" "%MAL%" /E /COPY:DAT /DCOPY:DT /R:2 /W:2 /NP /LOG:"%BAS%\loggar\%DATUM%.log" /TEE
)
set KOD=%errorlevel%
echo.
if %KOD% GEQ 8 (echo *** FEL, robocopy-kod %KOD%. Las loggen. ***) else (echo Klart, robocopy-kod %KOD% ^(0-7 = gick bra^).)
if not defined PROVA if %KOD% LSS 16 powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sammanstallning.ps1" -Kalla "%KALLA%" -Mal "%MAL%"
pause
exit /b %KOD%

:feldisk
echo Ange en inkopplad backupdisk, inte C: eller samma disk som kallan.
pause
exit /b 1
