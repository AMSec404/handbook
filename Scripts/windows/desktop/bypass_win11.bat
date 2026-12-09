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

title Gestor de Bypass TPM/CPU para Windows 11
color 0B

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
echo ========================================================
echo      GESTOR DE COMPATIBILIDAD WINDOWS 11 (TPM / CPU)
echo ========================================================
echo.
echo  1. Aplicar BYPASS (Saltar TPM, CPU, RAM y Secure Boot)
echo  2. Restaurar valores PREDETERMINADOS (Eliminar Bypass)
echo  3. Verificar estado actual en el Registro
echo  4. Salir
echo.
echo ========================================================
set /p opcion="Selecciona una opcion (1-4): "

if "%opcion%"=="1" goto APLICAR
if "%opcion%"=="2" goto RESTAURAR
if "%opcion%"=="3" goto VERIFICAR
if "%opcion%"=="4" exit /b

echo.
echo Opcion no valida. Intenta de nuevo.
timeout /t 2 >nul
goto MENU

:APLICAR
cls
echo Aplicando modificaciones en el Registro de Windows...
echo.

:: Permitir actualizacion con CPU o TPM no soportados (Metodo Microsoft)
reg add "HKLM\SYSTEM\Setup\MoSetup" /v "AllowUpgradesWithUnsupportedTPMOrCPU" /t REG_DWORD /d 1 /f >nul

:: Saltar verificaciones en el instalador (LabConfig)
reg add "HKLM\SYSTEM\Setup\LabConfig" /v "BypassTPMCheck" /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SYSTEM\Setup\LabConfig" /v "BypassSecureBootCheck" /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SYSTEM\Setup\LabConfig" /v "BypassRAMCheck" /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SYSTEM\Setup\LabConfig" /v "BypassCPUCheck" /t REG_DWORD /d 1 /f >nul

:: Limpiar banderas de incompatibilidad previas de Windows Update
reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\CompatMarkers" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Shared" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\TargetVersionUpgradeExperienceIndicators" /f >nul 2>&1

echo [EXITO] Bypass aplicado correctamente.
echo.
echo NOTA: Si vas a actualizar mediante una imagen ISO, ejecuta el archivo
echo "setup.exe" ahora (preferiblemente desconectado de internet para evitar
echo que descargue comprobaciones dinamicas nuevas).
echo.
pause
goto MENU

:RESTAURAR
cls
echo Eliminando modificaciones y restaurando valores predeterminados...
echo.

reg delete "HKLM\SYSTEM\Setup\MoSetup" /v "AllowUpgradesWithUnsupportedTPMOrCPU" /f >nul 2>&1
reg delete "HKLM\SYSTEM\Setup\LabConfig" /f >nul 2>&1

echo [EXITO] El sistema ha vuelto a su configuracion original de fabrica.
echo.
pause
goto MENU

:VERIFICAR
cls
echo Estado actual de las claves en el Registro:
echo --------------------------------------------------------
reg query "HKLM\SYSTEM\Setup\MoSetup" /v "AllowUpgradesWithUnsupportedTPMOrCPU" 2>nul || echo [MoSetup] No configurado (Predeterminado)
echo.
reg query "HKLM\SYSTEM\Setup\LabConfig" 2>nul || echo [LabConfig] No configurado (Predeterminado)
echo --------------------------------------------------------
echo.
pause
goto MENU
