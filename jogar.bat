@echo off
setlocal
pushd "%~dp0" || exit /b 1
if not exist "Lume.pck" goto falta
if exist "Lume.exe" goto jogar
echo Preparando Lume das Mares pela primeira vez...
for %%i in (001 002 003 004) do if not exist "motor\motor.%%i" goto falta
copy /b /y "motor\motor.001"+"motor\motor.002"+"motor\motor.003"+"motor\motor.004" "motor\Lume.zip" >nul || goto falta
tar.exe -xf "motor\Lume.zip" -C "motor" Lume.exe 2>nul
if errorlevel 1 powershell.exe -NoProfile -NonInteractive -Command "Expand-Archive -LiteralPath 'motor\Lume.zip' -DestinationPath 'motor' -Force -ErrorAction Stop"
if errorlevel 1 goto falta
if not exist "motor\Lume.exe" goto falta
for %%F in ("motor\Lume.exe") do if not "%%~zF"=="104544768" goto falta
move /y "motor\Lume.exe" "Lume.exe" >nul || goto falta
del /q "motor\Lume.zip"
:jogar
start "" "%CD%\Lume.exe" --rendering-method gl_compatibility
popd
exit /b 0
:falta
echo Extraia todo o ZIP para uma pasta com permissao de escrita.
echo Mantenha Lume.pck e a pasta motor ao lado de jogar.bat.
popd
pause
exit /b 1
