@echo off
cd /d %~dp0

set scriptRoot=%~dp0
set scriptBaseName=%~n0

powershell.exe -ExecutionPolicy Bypass -NoLogo -NoExit -Command "& { . '%scriptRoot%bin/win-setup.ps1' setup -NoAdmin }"

pause
