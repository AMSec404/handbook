@echo off
cls

for /F "tokens=1,2 delims=#" %%a in ('"prompt #$H#$E# & echo on & for %%b in (1) do rem"') do set "ESC=%%b"

set "HB=%ESC%[38;2;0;229;255m"
set "DB=%ESC%[38;2;0;136;255m"
set "WH=%ESC%[1;37m"
set "RD=%ESC%[1;31m"
set "GR=%ESC%[0;90m"
set "NC=%ESC%[0m"

echo %DB%  +----------------------------------------------------------------------+%NC%
echo %DB%  ^|%NC%   %WH%    ___    __  ___ %RD%_____            __ __  ____  __ __%NC%             %DB%^|%NC%
echo %DB%  ^|%NC%   %WH%   /   ^|  /  ^|/  /%RD%/ ___/___  _____ / // / / __ \/ // /%NC%             %DB%^|%NC%
echo %DB%  ^|%NC%   %WH%  / /^| ^| / /^|_/ / %RD%\__ \/ _ \/ ___// // /_/ / / / // /_%NC%             %DB%^|%NC%
echo %DB%  ^|%NC%   %WH% / ___ ^|/ /  / / %RD%___/ /  __/ /__ /__  __/ /_/ /__  __/%NC%             %DB%^|%NC%
echo %DB%  ^|%NC%  %WH%/_/  ^|_/_/  /_/ %RD%/____/\___/\___/   /_/  \____/  /_/%NC%                %DB%^|%NC%
echo %DB%  +----------------------------------------------------------------------+%NC%
echo %DB%  ^|%NC%  %HB%[+]%WH% Infrastructure                   %GR%::%NC% %RD%https//github.com/AMSec404  %DB%^|%NC%
echo %DB%  ^|%NC%  %HB%[+]%WH% Security                         %GR%::%NC% %HB%v1.0.0%NC%                      %DB%^|%NC%
echo %DB%  ^|%NC%  %HB%[+]%WH% Management                                                      %DB%^|%NC%
echo %DB%  +----------------------------------------------------------------------+%NC%
echo.

timeout /t 5 /nobreak > nul
cls

title Apagado desde Boton y Pantalla de Inicio

:: Verificar permisos de administrador
net session >nul 2>&1
if %errorLevel% neq 0 (
    color 0C
    echo [ERROR] Debes ejecutar este script como ADMINISTRADOR.
    echo Haz clic derecho sobre el archivo y elige "Ejecutar como administrador".
    pause
    exit /b
)

setlocal EnableExtensions EnableDelayedExpansion

echo Configurando apagado del boton y opcion en pantalla de inicio...
set "SCHEME_FOUND="
for /f "tokens=2 delims=:" %%a in ('powercfg /list ^| findstr /i "GUID"') do (
    for /f "tokens=1" %%i in ("%%a") do (
        set "SCHEME_FOUND=1"
        call :ConfigurePlan %%i
        if errorlevel 1 goto :configuration_failed
    )
)
if not defined SCHEME_FOUND goto :configuration_failed

reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v "shutdownwithoutlogon" /t REG_DWORD /d 1 /f >nul 2>&1
if errorlevel 1 goto :configuration_failed
set "POLICY_VALUE="
for /f "tokens=3" %%v in ('reg query "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v "shutdownwithoutlogon" 2^>nul') do set "POLICY_VALUE=%%v"
if /i not "%POLICY_VALUE%"=="0x1" goto :configuration_failed

echo [OK] El boton solicita apagar en todos los planes.
echo [OK] La opcion Apagar esta habilitada en la pantalla de inicio de sesion.
echo El apagado puede tardar mientras Windows cierra servicios.
pause
exit /b 0

:ConfigurePlan
powercfg /setacvalueindex %~1 4f971e89-eebd-4455-a8de-9e59040e7347 7648efa3-dd9c-4e3e-b566-50f929386280 3 >nul 2>&1
if errorlevel 1 exit /b 1
powercfg /setdcvalueindex %~1 4f971e89-eebd-4455-a8de-9e59040e7347 7648efa3-dd9c-4e3e-b566-50f929386280 3 >nul 2>&1
if errorlevel 1 exit /b 1
set "AC_VALUE="
for /f "tokens=3" %%v in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes\%~1\4f971e89-eebd-4455-a8de-9e59040e7347\7648efa3-dd9c-4e3e-b566-50f929386280" /v ACSettingIndex 2^>nul') do set "AC_VALUE=%%v"
if /i not "!AC_VALUE!"=="0x3" exit /b 1
set "DC_VALUE="
for /f "tokens=3" %%v in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes\%~1\4f971e89-eebd-4455-a8de-9e59040e7347\7648efa3-dd9c-4e3e-b566-50f929386280" /v DCSettingIndex 2^>nul') do set "DC_VALUE=%%v"
if /i not "!DC_VALUE!"=="0x3" exit /b 1
exit /b 0

:configuration_failed
echo.
echo [ERROR] No se pudo aplicar o verificar la accion del boton o la opcion de inicio.
pause
exit /b 1
