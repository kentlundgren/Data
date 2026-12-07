@echo off
rem ============================================================
rem  kopiera_disk.cmd  -  Rutin B: radda eller flytta en hel disk.
rem  Version 1.1 - 2026-12-07 - Kent Lundgren
rem  Skriven utan a, a och o (bara ASCII), sa att Kommandotolken laser filen ratt.
rem
rem  SA HAR ANVANDS DEN
rem    kopiera_disk.cmd <fran-disk> <malmapp> [mappar att hoppa over ...]
rem    Exempel:  kopiera_disk.cmd F E:\FranF F:\GammalBackup
rem    Provkorning (inget kopieras), skriv fore kommandot:
rem      i PowerShell:       $env:PROVA='/L'
rem      i Kommandotolken:   set PROVA=/L
rem
rem  Hoppar alltid over System Volume Information, $RECYCLE.BIN och found.000-005.
rem  Inget raderas (ingen /MIR). Kor om samma kommando om det avbrots: bara det som saknas kopieras.
rem  Loggen skrivs i <malmapp>\loggar\kopia.log (vid provkorning i %TEMP%\kopia_prov.log).
rem  Efterat tas dold/system-markeringen bort fran malmappen, sa att den syns i Utforskaren.
rem ============================================================

setlocal
if "%~2"=="" (
  echo Anvandning: kopiera_disk.cmd ^<fran-disk^> ^<malmapp^> [mappar att hoppa over ...]
  pause
  exit /b 1
)
set DISK=%~1
set DISK=%DISK:~0,1%
set "MAL=%~2"
if not exist "%DISK%:\" (
  echo Hittar inte disk %DISK%:
  pause
  exit /b 1
)
shift
shift
set UNDANTA=
:nasta
if "%~1"=="" goto :kor
set UNDANTA=%UNDANTA% "%~1"
shift
goto :nasta

:kor
set "LOGG=%MAL%\loggar\kopia.log"
if defined PROVA set "LOGG=%TEMP%\kopia_prov.log"
if not defined PROVA if not exist "%MAL%\loggar\" mkdir "%MAL%\loggar"
robocopy %DISK%:\ "%MAL%" /E %PROVA% /COPY:DAT /DCOPY:DT /R:1 /W:1 /NP /XD "%DISK%:\System Volume Information" %DISK%:\$RECYCLE.BIN %DISK%:\found.000 %DISK%:\found.001 %DISK%:\found.002 %DISK%:\found.003 %DISK%:\found.004 %DISK%:\found.005 %UNDANTA% /LOG:"%LOGG%"
set KOD=%errorlevel%
if exist "%MAL%\" attrib -h -s -r "%MAL%"
echo.
if %KOD% GEQ 8 (echo *** Nagot kunde inte kopieras, robocopy-kod %KOD%. Sok efter FAILED och ERROR i loggen. ***) else (echo Klart, robocopy-kod %KOD% ^(0-7 = gick bra^).)
pause
exit /b %KOD%
