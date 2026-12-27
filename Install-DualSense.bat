@echo off
setlocal EnableExtensions DisableDelayedExpansion
title FNF 0.8.6 - DualSense L2/R2 Installer

rem ============================================================
rem Friday Night Funkin' 0.8.6 - DualSense L2/R2 Support
rem Downloads the official source, applies the patch, repairs the
rem known dependency/toolchain issues, and builds the Windows game.
rem ============================================================

set "SOURCE_REPO=https://github.com/FunkinCrew/Funkin.git"
set "SOURCE_TAG=v0.8.6"
set "INSTALL_DIR=%LOCALAPPDATA%\FNF086DS"
set "PATCH_FILE=%~dp0DualSense-L2-R2.patch"
set "HXCPP_WORKING_REF=8937d1d0ce3758c73f5783b7c7bdcd04f83399f"
set "PUSHED=0"
set "VSROOT="
set "ACTUAL_TAG="
set "HXCPP_COMPILE_RC=0"

echo.
echo ============================================================
echo   Friday Night Funkin' 0.8.6 - DualSense L2/R2 Installer
echo ============================================================
echo.
echo This installer downloads the official v0.8.6 source and its
echo submodules, applies the DualSense patch, prepares dependencies,
echo rebuilds Lime, and builds the Windows game.
echo.
echo Installation folder (short path to avoid Windows path-length issues):
echo "%INSTALL_DIR%"
echo.
echo The first build can take a long time. Keep this window open.
echo.
pause

rem --- Check required command-line tools ---
where git >nul 2>&1
if errorlevel 1 goto :missing_git
where haxe >nul 2>&1
if errorlevel 1 goto :missing_haxe
where haxelib >nul 2>&1
if errorlevel 1 goto :missing_haxelib
where hmm >nul 2>&1
if errorlevel 1 goto :missing_hmm
where powershell.exe >nul 2>&1
if errorlevel 1 goto :missing_powershell
if not defined LOCALAPPDATA goto :missing_localappdata

rem --- Check the patch file beside this installer ---
if not exist "%PATCH_FILE%" goto :patch_file_missing
findstr /l /c:"diff --git a/source/funkin/input/PreciseInputManager.hx" "%PATCH_FILE%" >nul
if errorlevel 1 goto :patch_incomplete
findstr /l /c:"diff --git a/source/funkin/ui/options/ControlsMenu.hx" "%PATCH_FILE%" >nul
if errorlevel 1 goto :patch_incomplete
findstr /l /c:"diff --git a/source/funkin/save/Save.hx" "%PATCH_FILE%" >nul
if errorlevel 1 goto :patch_incomplete

rem --- Find Visual Studio with the MSVC v143 14.44 x64/x86 component ---
rem VS 2026 is supported when this exact v143 component is installed.
set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSWHERE%" goto :missing_vswhere
set "VS_PATH_FILE=%TEMP%\fnf_vs_path_%RANDOM%.txt"
"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.14.44.17.14.x86.x64 -property installationPath > "%VS_PATH_FILE%" 2>nul
if errorlevel 1 goto :missing_v143
if not exist "%VS_PATH_FILE%" goto :missing_v143
set /p "VSROOT="<"%VS_PATH_FILE%"
del "%VS_PATH_FILE%" >nul 2>&1
if not defined VSROOT goto :missing_v143
if not exist "%VSROOT%\VC\Auxiliary\Build\vcvars64.bat" goto :missing_v143

echo.
echo [INFO] Initializing the MSVC v143 (14.44) x64 compiler...
call "%VSROOT%\VC\Auxiliary\Build\vcvars64.bat" -vcvars_ver=14.44
if errorlevel 1 goto :vs_setup_failed
where cl.exe >nul 2>&1
if errorlevel 1 goto :missing_cl
if not defined WindowsSdkDir goto :missing_sdk
echo(%VCToolsVersion%| findstr /b /c:"14.44." >nul
if errorlevel 1 goto :wrong_v143_version

echo.
echo [INFO] Detected Haxe version:
haxe --version

rem --- Reuse a previous v0.8.6 install or clone a clean source tree ---
if exist "%INSTALL_DIR%" goto :reuse_source

echo.
echo [INFO] Downloading official Funkin source (%SOURCE_TAG%)...
git clone --depth 1 --branch "%SOURCE_TAG%" "%SOURCE_REPO%" "%INSTALL_DIR%"
if errorlevel 1 goto :clone_failed
goto :source_ready

:reuse_source
if not exist "%INSTALL_DIR%\.git" goto :invalid_existing_folder
set "ACTUAL_TAG="
for /f "delims=" %%T in ('git -C "%INSTALL_DIR%" describe --tags --exact-match HEAD 2^>nul') do set "ACTUAL_TAG=%%T"
if /i not "%ACTUAL_TAG%"=="%SOURCE_TAG%" goto :wrong_existing_tag
echo [INFO] Found an existing official %SOURCE_TAG% source folder. Reusing it.

:source_ready
pushd "%INSTALL_DIR%"
if errorlevel 1 goto :cannot_enter_source
set "PUSHED=1"

rem --- Verify the exact source tag and expected project files ---
set "ACTUAL_TAG="
for /f "delims=" %%T in ('git describe --tags --exact-match HEAD 2^>nul') do set "ACTUAL_TAG=%%T"
if /i not "%ACTUAL_TAG%"=="%SOURCE_TAG%" goto :wrong_source_version
if not exist "project.hxp" goto :wrong_source_tree
if not exist "hmm.json" goto :wrong_source_tree
if not exist ".gitmodules" goto :wrong_source_tree
echo [OK] Official source version verified: %ACTUAL_TAG%

rem --- Download the submodules pinned by the v0.8.6 source tag ---
echo.
echo [INFO] Downloading the official Assets and Art submodules.
echo These downloads are large and may take some time.
git submodule update --init --recursive --depth 1
if errorlevel 1 goto :submodule_failed
if not exist "assets\preload" goto :assets_missing
if not exist "art\LICENSE.md" goto :art_missing

rem --- Apply the patch only if it is not already present ---
git apply --reverse --check "%PATCH_FILE%" >nul 2>&1
if not errorlevel 1 goto :patch_already_applied

git apply --check "%PATCH_FILE%"
if errorlevel 1 goto :patch_mismatch

if not exist ".dualsense-backup" mkdir ".dualsense-backup"
copy /y "source\funkin\input\PreciseInputManager.hx" ".dualsense-backup\PreciseInputManager.hx" >nul
if errorlevel 1 goto :backup_failed
copy /y "source\funkin\ui\options\ControlsMenu.hx" ".dualsense-backup\ControlsMenu.hx" >nul
if errorlevel 1 goto :backup_failed
copy /y "source\funkin\save\Save.hx" ".dualsense-backup\Save.hx" >nul
if errorlevel 1 goto :backup_failed

echo [INFO] Applying DualSense L2/R2 support...
git apply "%PATCH_FILE%"
if errorlevel 1 goto :patch_apply_failed
goto :patch_done

:patch_already_applied
echo [INFO] DualSense patch is already applied. Skipping patch application.

:patch_done
copy /y "%PATCH_FILE%" "DualSense-L2-R2.patch" >nul
if errorlevel 1 goto :patch_copy_failed

rem --- Repair the unreachable hxcpp commit reference in this tag's hmm.json ---
echo.
echo [INFO] Preparing the hxcpp dependency reference...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$p='hmm.json'; try { $j=Get-Content -LiteralPath $p -Raw | ConvertFrom-Json; $d=@($j.dependencies | Where-Object { $_.name -eq 'hxcpp' -and $_.url -eq 'https://github.com/FunkinCrew/hxcpp' }); if($d.Count -ne 1){exit 2}; $currentRef=[string]$d[0].ref; if($currentRef -ne '0376e9b19af9a4d91f9d9afc131a358467856a10' -and $currentRef -ne '%HXCPP_WORKING_REF%'){exit 4}; $d[0].ref='%HXCPP_WORKING_REF%'; $out=$j | ConvertTo-Json -Depth 20; [IO.File]::WriteAllText($p,$out,(New-Object System.Text.UTF8Encoding($false))); exit 0 } catch { exit 3 }"
if errorlevel 1 goto :hmm_json_fix_failed

rem --- Install project dependencies ---
echo.
echo [INFO] Installing project dependencies with HMM...
call hmm install
if errorlevel 1 goto :hmm_failed

rem --- Compile the hxcpp command-line tools (required by the source build) ---
echo.
echo [INFO] Compiling hxcpp tools...
if not exist ".haxelib\hxcpp\git\tools\hxcpp\compile.hxml" goto :hxcpp_tools_missing
pushd ".haxelib\hxcpp\git\tools\hxcpp"
if errorlevel 1 goto :hxcpp_tools_missing
call haxe compile.hxml
set "HXCPP_COMPILE_RC=%ERRORLEVEL%"
popd
if not "%HXCPP_COMPILE_RC%"=="0" goto :hxcpp_tools_failed

rem --- Apply the tested OpenAL compatibility change before rebuilding Lime ---
echo.
echo [INFO] Preparing Lime/OpenAL for the installed MSVC toolchain...
if not exist ".haxelib\lime\git\project\lib\openal\alc\alc.cpp" goto :openal_file_missing
if not exist ".dualsense-backup" mkdir ".dualsense-backup"
if not exist ".dualsense-backup\openal-alc.cpp" copy /y ".haxelib\lime\git\project\lib\openal\alc\alc.cpp" ".dualsense-backup\openal-alc.cpp" >nul
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$p='.haxelib\lime\git\project\lib\openal\alc\alc.cpp'; $s=[IO.File]::ReadAllText($p); $pattern='(?m)^        std::ranges::for_each\(context->mEffectSlotClusters\r?\n            \| std::views::transform\(&ContextBase::EffectSlotCluster::operator\*\)\r?\n            \| std::views::join, \[\]\(EffectSlotBase &slot\)\r?\n        \{\r?\n            slot\.mWetBuffer\.clear\(\);\r?\n            slot\.mWetBuffer\.shrink_to_fit\(\);\r?\n            slot\.Wet\.Buffer = \{\};\r?\n        \}\);'; $new=@('        for(auto &cluster : context->mEffectSlotClusters)','        {','            for(EffectSlotBase &slot : *cluster)','            {','                slot.mWetBuffer.clear();','                slot.mWetBuffer.shrink_to_fit();','                slot.Wet.Buffer = {};','            }','        }') -join [Environment]::NewLine; $rx=[regex]::new($pattern); if($rx.IsMatch($s)){ $s=$rx.Replace($s,$new,1); [IO.File]::WriteAllText($p,$s,(New-Object System.Text.UTF8Encoding($false))); exit 0 }; if($s.Contains('for(auto &cluster : context->mEffectSlotClusters)')){exit 0}; exit 2"
if errorlevel 1 goto :openal_patch_failed

rem --- Rebuild Lime's native Windows CFFI library ---
echo.
echo [INFO] Rebuilding Lime native libraries for Windows...
call haxelib run lime rebuild cpp
if errorlevel 1 goto :lime_rebuild_failed
if not exist ".haxelib\lime\git\ndll\Windows64\lime.ndll" goto :lime_ndll_missing

rem --- Build Friday Night Funkin' for Windows ---
echo.
echo [INFO] Building Friday Night Funkin' for Windows...
call haxelib run lime build windows
if errorlevel 1 goto :game_build_failed
if not exist "export\release\windows\bin\Funkin.exe" goto :exe_missing

echo.
echo ============================================================
echo   SUCCESS - DualSense L2/R2 build completed!
echo ============================================================
echo.
echo Game executable:
echo "%INSTALL_DIR%\export\release\windows\bin\Funkin.exe"
echo.
echo IMPORTANT: Keep the entire "bin" folder, not only Funkin.exe.
echo Original source and OpenAL backup files are in ".dualsense-backup".
echo.
explorer.exe "%INSTALL_DIR%\export\release\windows\bin"
goto :success

rem ============================================================
rem Error handlers
rem ============================================================
:missing_git
echo [ERROR] Git was not found. Install Git for Windows and try again.
goto :failed
:missing_haxe
echo [ERROR] Haxe was not found. Install Haxe and try again.
goto :failed
:missing_haxelib
echo [ERROR] Haxelib was not found. Repair the Haxe installation and try again.
goto :failed
:missing_hmm
echo [ERROR] HMM was not found. Complete the HMM setup described in README.md.
goto :failed
:missing_powershell
echo [ERROR] Windows PowerShell was not found. It is required for the setup fixes.
goto :failed
:missing_localappdata
echo [ERROR] The LOCALAPPDATA folder could not be detected.
echo Check your Windows user profile and try again.
goto :failed
:patch_file_missing
echo [ERROR] DualSense-L2-R2.patch was not found beside this installer.
echo Keep Install-DualSense.bat and DualSense-L2-R2.patch in the same folder.
goto :failed
:patch_incomplete
echo [ERROR] The patch does not contain all three expected source-file changes.
echo Download the complete latest project files and try again.
goto :failed
:missing_vswhere
echo [ERROR] Visual Studio Installer / vswhere.exe was not found.
echo Install Visual Studio with the MSVC v143 x64/x86 component described in README.md.
goto :failed
:missing_v143
echo [ERROR] The MSVC v143 (14.44) x64/x86 component was not found.
echo Check the Individual components list and install the v143 14.44 tools and a Windows SDK.
goto :failed
:wrong_v143_version
echo [ERROR] Visual Studio did not activate the expected MSVC v143 14.44 toolset.
echo Detected toolset: %VCToolsVersion%
goto :failed
:vs_setup_failed
echo [ERROR] The MSVC v143 x64 build environment could not be initialized.
goto :failed
:missing_cl
echo [ERROR] The MSVC C++ compiler (cl.exe) is unavailable.
goto :failed
:missing_sdk
echo [ERROR] A Windows SDK was not detected by Visual Studio.
echo Install a Windows 10/11 SDK through Visual Studio Installer.
goto :failed
:clone_failed
echo [ERROR] Could not clone the official Funkin source repository.
goto :failed
:invalid_existing_folder
echo [ERROR] The target folder exists but is not a Git repository:
echo "%INSTALL_DIR%"
echo Rename or remove it before running the installer again.
goto :failed
:wrong_existing_tag
echo [ERROR] The existing folder is not checked out at the official v0.8.6 tag.
echo Found tag: %ACTUAL_TAG%
echo Rename or remove the folder before running the installer again.
goto :failed
:cannot_enter_source
echo [ERROR] Could not enter the downloaded source folder.
goto :failed
:wrong_source_version
echo [ERROR] Source version verification failed. Expected v0.8.6; found %ACTUAL_TAG%.
goto :failed
:wrong_source_tree
echo [ERROR] The source folder is missing expected v0.8.6 project files.
goto :failed
:submodule_failed
echo [ERROR] Git could not download one or more required submodules.
goto :failed
:assets_missing
echo [ERROR] The Assets submodule is incomplete.
goto :failed
:art_missing
echo [ERROR] The Art submodule is incomplete.
goto :failed
:patch_mismatch
echo [ERROR] The patch does not match the official v0.8.6 source files.
echo No patch changes have been applied by this run.
echo If this is an old test folder, rename it and let the installer clone a clean source tree.
goto :failed
:backup_failed
echo [ERROR] Could not back up one of the original source files. Patch was not applied.
goto :failed
:patch_apply_failed
echo [ERROR] Git failed while applying the patch.
goto :failed
:patch_copy_failed
echo [ERROR] Could not copy the patch into the source folder.
goto :failed
:hmm_json_fix_failed
echo [ERROR] Could not update the hxcpp reference in hmm.json.
echo The expected hxcpp dependency entry was not found exactly once.
goto :failed
:hmm_failed
echo [ERROR] HMM could not install the project's Haxe dependencies.
goto :failed
:hxcpp_tools_missing
echo [ERROR] HMM did not create .haxelib\hxcpp\git\tools\hxcpp\compile.hxml.
goto :failed
:hxcpp_tools_failed
echo [ERROR] Compiling hxcpp tools with haxe compile.hxml failed.
goto :failed
:openal_file_missing
echo [ERROR] Lime's OpenAL alc.cpp file was not found after dependency installation.
goto :failed
:openal_patch_failed
echo [ERROR] The expected OpenAL std::ranges block was not found and the workaround was not applied.
echo Check the Lime revision before continuing; no blind source replacement was made.
goto :failed
:lime_rebuild_failed
echo [ERROR] Lime's native Windows library rebuild failed.
echo Review the first C++ compiler error above. The known OpenAL ranges workaround has already been applied.
goto :failed
:lime_ndll_missing
echo [ERROR] Lime rebuild returned success, but Windows64\lime.ndll was not created.
goto :failed
:game_build_failed
echo [ERROR] The FNF Windows build failed. Review the compiler output above.
goto :failed
:exe_missing
echo [ERROR] The build ended but Funkin.exe was not found at the expected path.
goto :failed

:failed
echo.
echo ============================================================
echo   INSTALLATION STOPPED
echo ============================================================
echo.
echo Read the error message above and check README.md.
echo The downloaded source folder has been kept for troubleshooting.
echo.
if "%PUSHED%"=="1" popd
pause
endlocal
exit /b 1

:success
if "%PUSHED%"=="1" popd
pause
endlocal
exit /b 0