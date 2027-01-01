@echo off
cd /d %~dp0

whoami /priv | find "SeDebugPrivilege">nul
if %errorlevel% neq 0 (
  powershell start-process %~nx0 -verb runas
  exit
)

set scriptRoot=%~dp0
set scriptBaseName=%~n0

powershell.exe -ExecutionPolicy Bypass -NoLogo -NoExit -Command "& { . '%scriptRoot%bin/win-setup.ps1' setup -Minimal }"

pause
