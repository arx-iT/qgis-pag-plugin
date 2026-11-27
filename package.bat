@echo off
rem package.bat - construit le zip d installation du plugin en lancant package.ps1.
rem Mode d emploi et reglages : README.md, section Compilation.
setlocal
set "POWERSHELL=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
set "SCRIPT=%~dp0package.ps1"

rem -- Deblocage PowerShell de package.ps1.
"%POWERSHELL%" -NoProfile -Command "Unblock-File -LiteralPath $env:SCRIPT"

"%POWERSHELL%" -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%"
set "CODE_RETOUR=%ERRORLEVEL%"

rem -- Presentation du resultat
pause
exit /b %CODE_RETOUR%
