@echo off
setlocal EnableExtensions
cd /d "%~dp0"
set "ROOT=%CD%"
set "WORK=%TEMP%\Ayu729"
if defined GITHUB_WORKSPACE set "WORK=%~d0\Ayu729"
set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSWHERE%" (echo Missing Visual Studio Installer & exit /b 2)
for /f "delims=" %%i in ('"%VSWHERE%" -latest -products * -property installationPath') do set "VSROOT=%%i"
if not defined VSROOT (echo No Visual Studio installation & exit /b 2)
echo Checking Visual Studio toolsets and available disk space
dir /b "%VSROOT%\VC\Tools\MSVC"
powershell -NoProfile -Command "Get-PSDrive -PSProvider FileSystem | Select-Object Name,Free"
call "%VSROOT%\VC\Auxiliary\Build\vcvars64.bat" 10.0.26100.0 -vcvars_ver=14.44
if errorlevel 1 exit /b 2
if not "%VCToolsVersion:~0,5%"=="14.44" (echo Missing MSVC 14.44 & exit /b 2)
if not exist "%VCToolsInstallDir%atlmfc\include\atlbase.h" (echo Missing ATL 14.44 & exit /b 2)
if not exist "%VCToolsInstallDir%atlmfc\include\afxwin.h" (echo Missing MFC 14.44 & exit /b 2)
if not exist "%WindowsSdkDir%Include\10.0.26100.0\um\Windows.h" (echo Missing Windows SDK 26100 & exit /b 2)
if exist C:\Python310-x64\python.exe set "PATH=C:\Python310-x64;C:\Python310-x64\Scripts;%PATH%"
python --version || exit /b 2
cmake --version || exit /b 2
ninja --version || exit /b 2
git --version || exit /b 2
if not exist "%WORK%" mkdir "%WORK%" || exit /b 3
cd /d "%WORK%" || exit /b 3
set "GIT_TERMINAL_PROMPT=0"
set "GIT_AUTHOR_NAME=Local Build"
set "GIT_COMMITTER_NAME=Local Build"
set "GIT_AUTHOR_EMAIL=build@example.invalid"
set "GIT_COMMITTER_EMAIL=build@example.invalid"
set "GIT_CONFIG_COUNT=2"
set "GIT_CONFIG_KEY_0=core.autocrlf"
set "GIT_CONFIG_VALUE_0=false"
set "GIT_CONFIG_KEY_1=core.longpaths"
set "GIT_CONFIG_VALUE_1=true"
git clone --branch v7.2.9 --single-branch --depth 1 https://github.com/AyuGram/AyuGramDesktop.git tdesktop || exit /b 4
set "SOURCE_REV="
for /f "delims=" %%v in ('git -C tdesktop rev-parse HEAD') do set "SOURCE_REV=%%v"
echo Source revision %SOURCE_REV%
if /i not "%SOURCE_REV%"=="d4b7546e77f93ac4c9bb53a3fcf7e9ffbbecf1b5" exit /b 4
git -C tdesktop apply --check "%ROOT%\AyuGram-7.2.9-300.patch" || exit /b 5
git -C tdesktop apply "%ROOT%\AyuGram-7.2.9-300.patch" || exit /b 5
git -C tdesktop submodule update --init --recursive --depth 1 --jobs 4 || exit /b 6
git -C tdesktop/Telegram/lib_webview apply --check "%ROOT%\Webview-account-storage.patch" || exit /b 6
git -C tdesktop/Telegram/lib_webview apply "%ROOT%\Webview-account-storage.patch" || exit /b 6
set "GYP_MSVS_OVERRIDE_PATH=%VSROOT%"
set "GYP_MSVS_VERSION=2022"
set "PYTHONUNBUFFERED=1"
rem Qt and the desktop client are compiled in Release mode.
rem MSYS2 ships diffutils in UCRT64. Use the same tool directory for every package.
rem Pin NASM per the upstream Windows notes for libvpx 1.14.1.
python -c "from pathlib import Path; p=Path('tdesktop/Telegram/build/prepare/prepare.py'); s=p.read_text(encoding='utf-8'); assert s.count('mingw-w64-x86_64-')==5 and s.count('mingw64')==1; s=s.replace('mingw64','ucrt64').replace('mingw-w64-x86_64-','mingw-w64-ucrt-x86_64-'); k='mingw-w64-ucrt-x86_64-pkgconf'; s=s.replace(k,k+chr(10)+'    pacman -U --noconfirm https://repo.msys2.org/mingw/ucrt64/mingw-w64-ucrt-x86_64-nasm-3.01-1-any.pkg.tar.zst'); p.write_bytes(s.encode('utf-8'))" || exit /b 7
call tdesktop\Telegram\build\prepare\win.bat silent
if errorlevel 1 exit /b 7
cd /d "%WORK%\tdesktop\Telegram" || exit /b 8
call configure.bat -G "Ninja Multi-Config" -D AYU_LOCAL_API=ON -D DESKTOP_APP_ENABLE_LTO=OFF -D DESKTOP_APP_DISABLE_AUTOUPDATE=ON -D CMAKE_CONFIGURATION_TYPES=Release -D CMAKE_MSVC_DEBUG_INFORMATION_FORMAT=
if errorlevel 1 exit /b 8
cmake --build ..\out --config Release --target Telegram --parallel 2 || exit /b 9
set "EXE=..\out\Release\AyuGram.exe"
if not exist "%EXE%" set "EXE=..\out\Release\Telegram.exe"
if not exist "%EXE%" (echo Executable missing & exit /b 10)
mkdir "%WORK%\bundle" || exit /b 10
copy /y "%EXE%" "%WORK%\bundle\AyuGram.exe" || exit /b 10
copy /y "%ROOT%\AyuGram-7.2.9-300.patch" "%WORK%\bundle\" || exit /b 10
copy /y "%ROOT%\Webview-account-storage.patch" "%WORK%\bundle\" || exit /b 10
copy /y "%ROOT%\build.cmd" "%WORK%\bundle\" || exit /b 10
copy /y "%ROOT%\README.md" "%WORK%\bundle\" || exit /b 10
copy /y "..\LICENSE" "%WORK%\bundle\" || exit /b 10
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; Get-FileHash -Algorithm SHA256 $env:WORK\bundle\AyuGram.exe; Compress-Archive -Path $env:WORK\bundle\* -DestinationPath $env:ROOT\AyuGram-x64.zip -Force"
exit /b %errorlevel%
