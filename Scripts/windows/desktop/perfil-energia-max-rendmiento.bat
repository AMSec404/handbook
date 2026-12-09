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
echo %DB%  ^|%NC%   %WH%/_/  ^|_/_/  /_/ %RD%/____/\___/\___/   /_/  \____/  /_/%NC%                %DB%^|%NC%
echo %DB%  +----------------------------------------------------------------------+%NC%
echo %DB%  ^|%NC%  %HB%[+]%WH% Infrastructure                   %GR%::%NC% %RD%https//github.com/AMSec404  %DB%^|%NC%
echo %DB%  ^|%NC%  %HB%[+]%WH% Security                         %GR%::%NC% %HB%v1.0.0%NC%                      %DB%^|%NC%
echo %DB%  ^|%NC%  %HB%[+]%WH% Management                                                      %DB%^|%NC%
echo %DB%  +----------------------------------------------------------------------+%NC%
echo.

:: Esperar 5 segundos silenciosamente para lucir el banner
timeout /t 5 /nobreak > nul

cls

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
set "ULTIMATE_GUID=e9a42b02-d5df-448d-aa00-03f14749eb61"
set "BUTTONS_GUID=4f971e89-eebd-4455-a8de-9e59040e7347"
set "POWER_BUTTON_GUID=7648efa3-dd9c-4e3e-b566-50f929386280"
set "LID_CLOSE_GUID=5ca83367-6e45-459f-a27b-476b1d01c936"
set "SLEEP_GUID=238c9fa8-0aad-41ed-83f4-97be242c8f20"
set "SYSTEM_IDLE_GUID=29f6c1db-86da-48c5-9fdb-f2b67b1f44da"
set "MAX_SCHEME="

echo Buscando el perfil de maximo rendimiento...
for /f "tokens=2 delims=:" %%A in ('powercfg /list ^| findstr /i /c:"Ultimate Performance"') do (
    for /f "tokens=1" %%G in ("%%A") do set "MAX_SCHEME=%%G"
)

if not defined MAX_SCHEME (
    for /f "tokens=2 delims=:" %%A in ('powercfg /list ^| findstr /i /c:"rendimiento" ^| findstr /i /v /c:"Alto rendimiento"') do (
        for /f "tokens=1" %%G in ("%%A") do set "MAX_SCHEME=%%G"
    )
)

if not defined MAX_SCHEME (
    powercfg /list | findstr /i /c:"!ULTIMATE_GUID!" >nul
    if not errorlevel 1 (
        set "MAX_SCHEME=!ULTIMATE_GUID!"
    ) else (
        echo Creando el perfil Ultimate Performance...
        for /f "tokens=2 delims=:" %%A in ('powercfg /duplicatescheme !ULTIMATE_GUID! ^| findstr /r /i "[0-9a-f][0-9a-f]*-[0-9a-f-]*"') do (
            for /f "tokens=1" %%G in ("%%A") do set "MAX_SCHEME=%%G"
        )
    )

    if not defined MAX_SCHEME (
        echo [ERROR] Windows no pudo encontrar ni crear el perfil Ultimate Performance.
        echo Verifica que esta edicion de Windows lo admita y vuelve a intentarlo.
        pause
        exit /b 1
    )
)

echo Configurando tapa, boton de encendido y suspension en todos los perfiles...
for /f "tokens=2 delims=:" %%A in ('powercfg /list ^| findstr /r /i "[0-9a-f][0-9a-f]*-[0-9a-f-]*"') do (
    for /f "tokens=1" %%G in ("%%A") do (
        call :ConfigurePlan %%G
        if errorlevel 1 goto :configuration_failed
    )
)

echo Permitiendo el apagado desde la pantalla de inicio de sesion...
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v "shutdownwithoutlogon" /t REG_DWORD /d 1 /f >nul 2>&1
if errorlevel 1 (
    echo [ERROR] No se pudo habilitar el apagado sin iniciar sesion.
    goto :configuration_failed
)

powercfg /setactive !MAX_SCHEME! >nul 2>&1
if errorlevel 1 (
    echo [ERROR] No se pudo activar el perfil de maximo rendimiento.
    goto :configuration_failed
)

echo.
echo [LISTO] Perfil de maximo rendimiento activo.
echo La tapa no suspende el equipo; la suspension automatica esta desactivada.
echo El boton de encendido inicia el apagado, incluso desde la pantalla de inicio de sesion.
pause
exit /b 0

:ConfigurePlan
powercfg /setacvalueindex %~1 %BUTTONS_GUID% %POWER_BUTTON_GUID% 3 >nul 2>&1
if errorlevel 1 (
    echo [ERROR] No se pudo configurar el boton de encendido en el perfil %~1.
    exit /b 1
)
powercfg /setdcvalueindex %~1 %BUTTONS_GUID% %POWER_BUTTON_GUID% 3 >nul 2>&1
if errorlevel 1 (
    echo [ERROR] No se pudo configurar el boton de encendido en el perfil %~1.
    exit /b 1
)
powercfg /setacvalueindex %~1 %BUTTONS_GUID% %LID_CLOSE_GUID% 0 >nul 2>&1
if errorlevel 1 (
    echo [ERROR] No se pudo configurar el cierre de tapa en el perfil %~1.
    exit /b 1
)
powercfg /setdcvalueindex %~1 %BUTTONS_GUID% %LID_CLOSE_GUID% 0 >nul 2>&1
if errorlevel 1 (
    echo [ERROR] No se pudo configurar el cierre de tapa en el perfil %~1.
    exit /b 1
)
powercfg /setacvalueindex %~1 %SLEEP_GUID% %SYSTEM_IDLE_GUID% 0 >nul 2>&1
if errorlevel 1 (
    echo [ERROR] No se pudo desactivar la suspension en el perfil %~1.
    exit /b 1
)
powercfg /setdcvalueindex %~1 %SLEEP_GUID% %SYSTEM_IDLE_GUID% 0 >nul 2>&1
if errorlevel 1 (
    echo [ERROR] No se pudo desactivar la suspension en el perfil %~1.
    exit /b 1
)
exit /b 0

:configuration_failed
echo.
echo [ERROR] Configuracion incompleta. Revisa los errores anteriores.
pause
exit /b 1