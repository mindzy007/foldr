@echo off
cd /d "%~dp0"
set BUILD_ICON=%TEMP%\Foldr-build.ico
set APP_DIST=%TEMP%\Foldr-app-dist
for /f "delims=" %%v in ('python -c "from foldr.version import APP_VERSION; print(APP_VERSION)"') do set VERSION=%%v
if "%VERSION%"=="" goto fail
set SETUP_NAME=Foldr-Setup-%VERSION%
echo Building version %VERSION%
set ICON_SOURCE=%~dp0foldr\icon.png
echo Installing build tools...
python -m pip install -r requirements.txt pyinstaller -q
if errorlevel 1 goto fail

echo Generating icon from %ICON_SOURCE%...
python tools\make_icon.py "%ICON_SOURCE%" "%BUILD_ICON%"
if errorlevel 1 goto fail

echo Building Foldr.exe (temporary, goes inside the installer)...
python -m PyInstaller --clean --noconfirm --onefile --windowed --name Foldr --distpath "%APP_DIST%" --icon "%BUILD_ICON%" --paths . --add-data "foldr\icon.png;." --add-data "%BUILD_ICON%;." --add-data "foldr\assets;assets" --add-data "foldr\fonts;fonts" --collect-all tkinterdnd2 foldr\__main__.py
if errorlevel 1 goto fail

echo Building %SETUP_NAME%.exe (Foldr.exe is bundled inside)...
python -m PyInstaller --clean --noconfirm --onefile --windowed --name "%SETUP_NAME%" --icon "%BUILD_ICON%" --add-data "%APP_DIST%\Foldr.exe;." --add-data "%BUILD_ICON%;." --add-data "foldr\icon.png;." installer\installer.py
if errorlevel 1 goto fail

ie4uinit.exe -ClearIconCache >nul 2>&1
ie4uinit.exe -show >nul 2>&1

rmdir /S /Q build 2>nul
rmdir /S /Q "%APP_DIST%" 2>nul
del Foldr.spec 2>nul
del "%SETUP_NAME%.spec" 2>nul
del "%BUILD_ICON%" 2>nul
echo.
echo Done! Installer: dist\%SETUP_NAME%.exe
pause
exit /b 0

:fail
rmdir /S /Q "%APP_DIST%" 2>nul
del "%BUILD_ICON%" 2>nul
echo.
echo Build failed. See the error above.
pause
exit /b 1
