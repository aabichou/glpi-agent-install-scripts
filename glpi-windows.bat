@echo off
setlocal

REM --- Parameter Handling ---
set "DEFAULT_SERVER=http://server-ip-or-hostname:port"
set "DEFAULT_VERSION=1.16"

REM Check for help parameter
if "%1"=="-h" goto :help
if "%1"=="--help" goto :help
if "%1"=="/?" goto :help

REM Set server URL from parameter or use default
if "%1"=="" (
    set "GLPI_SERVER_URL=%DEFAULT_SERVER%"
    echo Using default server URL: %DEFAULT_SERVER%
) else (
    set "GLPI_SERVER_URL=%1"
    REM Ensure URL ends with /
    if not "%GLPI_SERVER_URL:~-1%"=="/" set "GLPI_SERVER_URL=%GLPI_SERVER_URL%/"
    echo Using provided server URL: %GLPI_SERVER_URL%
)

REM Set version from parameter or use default
if "%2"=="" (
    set "AGENT_VERSION=%DEFAULT_VERSION%"
    echo Using default version: %DEFAULT_VERSION%
) else (
    set "AGENT_VERSION=%2"
    echo Using provided version: %2
)

REM --- Check for Admin Rights ---
REM This ensures the script has permissions to install Services
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Requesting administrative privileges...
    powershell -Command "Start-Process '%~f0' -ArgumentList '%1','%2' -Verb RunAs"
    exit /b
)

REM --- Variables ---
set "MSI_URL=https://github.com/glpi-project/glpi-agent/releases/download/%AGENT_VERSION%/GLPI-Agent-%AGENT_VERSION%-x64.msi"
set "MSI_FILENAME=GLPI-Agent-%AGENT_VERSION%-x64.msi"

echo ---------- Downloading GLPI Agent MSI ----------
curl -L -o "%MSI_FILENAME%" "%MSI_URL%"

if not exist "%MSI_FILENAME%" (
    echo ERROR: Download failed!
    pause
    exit /b 1
)

echo.
echo ---------- Installing GLPI Agent (Service Mode) ----------
echo Please wait, this may take a minute...

REM --- CRITICAL FIX: "start /wait" ensures we don't delete the file while installing ---
start /wait msiexec /i "%MSI_FILENAME%" /quiet /norestart ^
    SERVER="%GLPI_SERVER_URL%" ^
    EXECMODE=1 ^
    RUNNOW=1 ^
    ADD_FIREWALL_EXCEPTION=1 ^
    NO_SSL_CHECK=1

set "RC=%ERRORLEVEL%"

if %RC% neq 0 (
    echo.
    echo ERROR: msiexec failed with error code %RC%
    echo Common codes: 1603 (Fatal Error), 1619 (File not found/locked)
    pause
) else (
    echo.
    echo SUCCESS: Agent installed as a Service and Inventory triggered.
)

echo.
echo ---------- Cleaning Up ----------
del "%MSI_FILENAME%"

echo Done.
timeout /t 5
goto :end

:help
echo Usage: %0 [GLPI_SERVER_URL] [VERSION]
echo   GLPI_SERVER_URL: The GLPI server URL (default: %DEFAULT_SERVER%)
echo   VERSION: GLPI Agent version to install (default: %DEFAULT_VERSION%)
echo   Examples:
echo     %0
echo     %0 https://glpi.example.com/
echo     %0 https://192.168.1.100/glpi/ 1.15
echo     %0 "" 1.17   REM Use default server with custom version
echo.
echo   Options:
echo     -h, --help, /?  Show this help message
pause
exit /b 0

:end
endlocal