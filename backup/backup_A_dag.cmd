@echo off
rem ============================================================
rem  backup_A_dag.cmd  -  Rutin A-dag: daglig backup av nytt och andrat.
rem  Version 2.0 - 2026-12-07 - Kent Lundgren
rem  Skriven utan a, a och o (bara ASCII).
rem
rem  Allt arbete gors av a_dag.ps1: forlopp i ett fonster och en gron eller rod slutruta.
rem  ANDRA FORST raderna "set KALLA=" och "set DISKNAMN=" till dina egna. Spara a_dag.ps1 och sammanstallning.ps1 i samma mapp.
rem  backup_A_dag.cmd          kopierar
rem  backup_A_dag.cmd prova    visar bara vad som skulle kopieras
rem ============================================================
setlocal
set "KALLA=D:\MinaDokument"
set "DISKNAMN=MinBackupdisk"
set PROVA=
if /i "%~1"=="prova" set PROVA=-Prova
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0a_dag.ps1" -Kalla "%KALLA%" -DiskNamn "%DISKNAMN%" %PROVA%
exit /b %errorlevel%
