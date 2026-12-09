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

:MENU
cls
echo %DB%  +----------------------------------------------------------------------+%NC%
echo %DB%  ^|%NC%  %HB%[ AMSec404 :: WINDOWS SYSTEM REPAIR ^& HEALTH UTILITY ]%NC%              %DB%^|%NC%
echo %DB%  +----------------------------------------------------------------------+%NC%
echo.
echo   %HB%[1]%NC% %WH%Escaneo Rapido de Imagen%NC%       %GR%(DISM /CheckHealth)%NC%
echo   %HB%[2]%NC% %WH%Escaneo Profundo de Imagen%NC%     %GR%(DISM /ScanHealth)%NC%
echo   %HB%[3]%NC% %WH%Reparar Imagen de Windows%NC%      %GR%(DISM /RestoreHealth)%NC%
echo   %HB%[4]%NC% %WH%Reparar Archivos del Sistema%NC%   %GR%(SFC /scannow)%NC%
echo   %HB%[5]%NC% %GN%REPARACION COMPLETA AUTOMATICA%NC% %GR%(DISM RestoreHealth + SFC + ComponentCleanup)%NC%
echo   %HB%[0]%NC% %RD%Salir%NC%
echo.
set /p "OPT=%HB%  >> Selecciona una opcion [0-5]: %NC%"

if "%OPT%"=="1" goto CHECKHEALTH
if "%OPT%"=="2" goto SCANHEALTH
if "%OPT%"=="3" goto RESTOREHEALTH
if "%OPT%"=="4" goto SFC
if "%OPT%"=="5" goto FULLREPAIR
if "%OPT%"=="0" exit /b

echo %RD%  [!] Opcion invalida.%NC%
timeout /t 2 /nobreak > nul
goto MENU

:CHECKHEALTH
cls
echo %HB%[*] Ejecutando DISM /CheckHealth...%NC%
echo.
DISM /Online /Cleanup-Image /CheckHealth
echo.
pause
goto MENU

:SCANHEALTH
cls
echo %HB%[*] Ejecutando DISM /ScanHealth (Esto puede tardar unos minutos)...%NC%
echo.
DISM /Online /Cleanup-Image /ScanHealth
echo.
pause
goto MENU

:RESTOREHEALTH
cls
echo %HB%[*] Ejecutando DISM /RestoreHealth (Requiere conexion a Internet)...%NC%
echo.
DISM /Online /Cleanup-Image /RestoreHealth
echo.
pause
goto MENU

:SFC
cls
echo %HB%[*] Ejecutando SFC /scannow...%NC%
echo.
sfc /scannow
echo.
pause
goto MENU

:FULLREPAIR
cls
echo %GN%======================================================================%NC%
echo %GN%  INICIANDO REPARACION INTEGRAL DEL SISTEMA (NO CIERRES LA VENTANA)%NC%
echo %GN%======================================================================%NC%
echo.
echo %HB%[1/3] Reparando imagen de Windows con DISM /RestoreHealth...%NC%
DISM /Online /Cleanup-Image /RestoreHealth
echo.
echo %HB%[2/3] Verificando y reparando archivos protegidos con SFC /scannow...%NC%
sfc /scannow
echo.
echo %HB%[3/3] Limpiando componentes obsoletos de WinSxS...%NC%
DISM /Online /Cleanup-Image /StartComponentCleanup
echo.
echo %GN%[OK] Proceso completo finalizado. Se recomienda reiniciar el equipo.%NC%
echo.
pause
goto MENU