@echo off
setlocal EnableExtensions
cd /d "%~dp0"

echo ==========================================
echo       SOFTWARE HUB - WINDOWS BUILDER
echo ==========================================
echo.
echo Requirements:
echo  - Visual Studio 2022 with Desktop development with C++
echo  - Qt 6 MSVC 2022 64-bit (Widgets + Network)
echo  - CMake OR Qt qmake (qmake fallback is automatic)
echo.
echo The website must be deployed before customers can use the app online.
set "SERVER_URL=http://127.0.0.1:8000"
set /p "SERVER_URL=Enter your hosted website URL (or press Enter for local testing): "
if not defined SERVER_URL set "SERVER_URL=http://127.0.0.1:8000"
echo.

set "QT_DIR=%~1"
if not defined QT_DIR set /p "QT_DIR=Paste your Qt kit folder (example C:\Qt\6.12.1\msvc2022_64): "
set "QT_DIR=%QT_DIR:"=%"

if not exist "%QT_DIR%\bin\windeployqt.exe" (
    echo.
    echo ERROR: Qt kit was not found at:
    echo %QT_DIR%
    echo Select the kit folder containing bin\windeployqt.exe.
    pause
    exit /b 1
)

where cmake >nul 2>nul
if not errorlevel 1 goto cmake_build

echo.
echo CMake was not found. Trying Qt qmake instead...
if not exist "%QT_DIR%\bin\qmake.exe" goto qmake_missing
if not exist "client\SoftwareHub.pro" (
    echo ERROR: client\SoftwareHub.pro is missing.
    pause
    exit /b 1
)

set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSWHERE%" goto vs_not_found
set "VS_PATH="
for /f "usebackq delims=" %%I in (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set "VS_PATH=%%I"
if not defined VS_PATH goto vs_not_found
if not exist "%VS_PATH%\VC\Auxiliary\Build\vcvars64.bat" goto vcvars_missing

call "%VS_PATH%\VC\Auxiliary\Build\vcvars64.bat"
if errorlevel 1 goto build_error
where cl >nul 2>nul
if errorlevel 1 goto compiler_missing
where nmake >nul 2>nul
if errorlevel 1 goto nmake_missing

if not exist "client\build-qmake" mkdir "client\build-qmake"
pushd "client\build-qmake"
echo.
echo Generating the project with Qt qmake...
"%QT_DIR%\bin\qmake.exe" ..\SoftwareHub.pro -spec win32-msvc "CONFIG+=release"
if errorlevel 1 (
    popd
    goto build_error
)

echo.
echo Compiling SoftwareHub.exe with NMake...
nmake
if errorlevel 1 (
    popd
    goto build_error
)
popd

set "APP_EXE=%CD%\client\build-qmake\SoftwareHub.exe"
if not exist "%APP_EXE%" goto exe_missing

echo.
echo Deploying Qt runtime files...
"%QT_DIR%\bin\windeployqt.exe" --release --compiler-runtime "%APP_EXE%"
if errorlevel 1 goto build_error

echo.
for %%I in ("%APP_EXE%") do set "APP_DIR=%%~dpI"
>"%APP_DIR%server_url.txt" echo %SERVER_URL%
echo.
echo SUCCESS! Your desktop app is here:
echo %APP_EXE%
echo Licensing URL saved to:
echo %APP_DIR%server_url.txt
echo.
pause
exit /b 0

:cmake_build
if not exist "%QT_DIR%\lib\cmake\Qt6\Qt6Config.cmake" (
    echo ERROR: Qt 6 CMake package was not found at %QT_DIR%.
    pause
    exit /b 1
)
echo.
echo Configuring the C++ desktop app with CMake...
cmake -S client -B client\build -G "Visual Studio 17 2022" -A x64 -DCMAKE_PREFIX_PATH="%QT_DIR%"
if errorlevel 1 goto build_error

echo.
echo Compiling SoftwareHub.exe...
cmake --build client\build --config Release
if errorlevel 1 goto build_error

set "APP_EXE=%CD%\client\build\Release\SoftwareHub.exe"
if not exist "%APP_EXE%" set "APP_EXE=%CD%\client\build\SoftwareHub.exe"
if not exist "%APP_EXE%" goto exe_missing

echo.
echo Deploying Qt runtime files...
"%QT_DIR%\bin\windeployqt.exe" --release --compiler-runtime "%APP_EXE%"
if errorlevel 1 goto build_error

echo.
for %%I in ("%APP_EXE%") do set "APP_DIR=%%~dpI"
>"%APP_DIR%server_url.txt" echo %SERVER_URL%
echo.
echo SUCCESS! Your desktop app is here:
echo %APP_EXE%
echo Licensing URL saved to:
echo %APP_DIR%server_url.txt
echo.
pause
exit /b 0

:qmake_missing
echo ERROR: qmake.exe was not found in %QT_DIR%\bin.
echo This Qt kit may not include qmake. Keep the MSVC kit installed and ask your PC administrator to provide CMake or qmake.
pause
exit /b 1

:vs_not_found
echo ERROR: Visual Studio 2022 C++ Build Tools could not be located.
echo Check that Desktop development with C++ is installed.
pause
exit /b 1

:vcvars_missing
echo ERROR: Visual Studio's vcvars64.bat was not found under:
echo %VS_PATH%
pause
exit /b 1

:compiler_missing
echo ERROR: MSVC compiler (cl.exe) is not available after loading Visual Studio tools.
pause
exit /b 1

:nmake_missing
echo ERROR: NMake was not found. The Visual Studio C++ build tools may be incomplete.
pause
exit /b 1

:exe_missing
echo ERROR: Build finished but SoftwareHub.exe could not be located.
pause
exit /b 1

:build_error
echo.
echo BUILD FAILED. Check the error messages above.
pause
exit /b 1
