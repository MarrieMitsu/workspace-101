@echo off
:: =============================================================================
:: Script Name: init.bat
:: Description: Generates an opinionated workspace directory structure.
:: Author:      MarrieMitsu
:: Version:     v2026.05.16
:: Usage:       init.bat [workspace_name]
::              curl -sSL "https://raw.githubusercontent.com/MarrieMitsu/workspace-101/refs/tags/v2026.05.16/install/init.bat" -o temp.bat && temp.bat name & del temp.bat
:: =============================================================================

setlocal EnableExtensions EnableDelayedExpansion

set "WORKSPACE_NAME=%~1"
if "%WORKSPACE_NAME%"=="" set "WORKSPACE_NAME=workspace-101"

set "TAGS=v2026.05.16"
set "SOURCE=https://github.com/MarrieMitsu/workspace-101/releases/download/%TAGS%"

set "WS101=%SOURCE%/workspace-101.pdf"

echo %WORKSPACE_NAME% | findstr /c:".." >nul
if not errorlevel 1 goto InvalidName
echo %WORKSPACE_NAME% | findstr /c:"/" >nul
if not errorlevel 1 goto InvalidName
echo %WORKSPACE_NAME% | findstr /c:"\" >nul
if not errorlevel 1 goto InvalidName
goto ValidName

:InvalidName
echo Error: Invalid workspace name. Do not use slashes or '..'
exit /b 1

:ValidName
if exist "%WORKSPACE_NAME%" (
    echo Error: Directory '%WORKSPACE_NAME%' already exists.
    exit /b 1
)

echo Initializing workspace: %WORKSPACE_NAME%...

mkdir "%WORKSPACE_NAME%\.archive" 2>nul
mkdir "%WORKSPACE_NAME%\.home\assets" 2>nul
mkdir "%WORKSPACE_NAME%\.home\docs" 2>nul
mkdir "%WORKSPACE_NAME%\.home\meeting-notes" 2>nul
mkdir "%WORKSPACE_NAME%\.home\templates\YYYYMMDD_template\assets" 2>nul
mkdir "%WORKSPACE_NAME%\.home\templates\YYYYMMDD_template\dist" 2>nul
mkdir "%WORKSPACE_NAME%\.home\templates\YYYYMMDD_template\src" 2>nul
mkdir "%WORKSPACE_NAME%\.tmp" 2>nul

type nul > "%WORKSPACE_NAME%\.home\templates\YYYYMMDD_template\README.txt"

where curl >nul 2>nul
if errorlevel 1 (
    echo Warning: 'curl' not found in PATH.
) else (
    curl -sSLf "%WS101%" -o "%WORKSPACE_NAME%\workspace-101.pdf"
    if errorlevel 1 (
        echo Warning: Failed to retrieve 'workspace-101.pdf'. Skipping.
    )
)

echo Done! %WORKSPACE_NAME% created.
endlocal
exit /b 0
