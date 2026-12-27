@echo off
setlocal
cd /d "%~dp0"
if not defined GODOT_EXE for %%G in ("%~dp0Godot_v4.8-stable_win64.exe" "%~dp0godot.exe") do if exist "%%~G" set "GODOT_EXE=%%~G"
if not defined GODOT_EXE for %%G in (godot.exe godot4.exe Godot_v4.8-stable_win64.exe) do if not "%%~$PATH:G"=="" set "GODOT_EXE=%%~$PATH:G"
if not defined GODOT_EXE goto missing
"%GODOT_EXE%" --headless --path . --import
if errorlevel 1 goto missing
start "" "%GODOT_EXE%" --path .
exit /b
:missing
echo Para executar o fonte, indique o Godot 4.8 na variavel GODOT_EXE
echo ou importe project.godot no editor. A versao Windows inclui o motor.
pause
exit /b 1
