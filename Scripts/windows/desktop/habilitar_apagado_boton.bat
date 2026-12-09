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

title Habilitar Apagado Fisico sin Iniciar Sesion

:: Verificar permisos de administrador
net session >nul 2>&1
if %errorLevel% neq 0 (
    color 0C
    echo [ERROR] Debes ejecutar este script como ADMINISTRADOR.
    echo Haz clic derecho sobre el archivo y elige "Ejecutar como administrador".
    pause
    exit /b
)

echo Aplicando configuracion global de apagado...

:: 1. Permitir el apagado sin haber iniciado sesion
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v "shutdownwithoutlogon" /t REG_DWORD /d 1 /f

:: 2. Configurar el boton fisico para APAGAR (3) en TODOS los planes de energia (Español e Inglés)
for /f "tokens=2 delims=:" %%a in ('powercfg /list ^| findstr /i "GUID"') do (
    for /f "tokens=1" %%i in ("%%a") do (
        powercfg /setacvalueindex %%i 4f971e89-eebd-4455-a8de-9e59040e7347 7648efa3-dd9c-4e3e-b566-50f929386280 3
        powercfg /setdcvalueindex %%i 4f971e89-eebd-4455-a8de-9e59040e7347 7648efa3-dd9c-4e3e-b566-50f929386280 3
    )
)

:: 3. Desactivar Inicio Rapido / Hibernacion (evita que Windows ignore el boton o se quede congelado en la pantalla de bloqueo)
powercfg /h off

:: 4. Forzar el cierre de cualquier aplicacion o servicio que intente bloquear el apagado sin sesion
reg add "HKU\.DEFAULT\Control Panel\Desktop" /v "AutoEndTasks" /t REG_SZ /d "1" /f
reg add "HKU\.DEFAULT\Control Panel\Desktop" /v "WaitToKillAppTimeout" /t REG_SZ /d "2000" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control" /v "WaitToKillServiceTimeout" /t REG_SZ /d "2000" /f

:: Aplicar cambios al plan activo
powercfg /setactive SCHEME_CURRENT

echo.
echo [LISTO] Configuracion aplicada. Reinicia el equipo una vez para que surta efecto.
pause
