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
powershell.exe -NoProfile -Command "$ErrorActionPreference = 'Stop'; $powercfg = Join-Path $env:SystemRoot 'System32\powercfg.exe'; $pattern = '(?i)\b[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}\b'; try { $output = & $powercfg /list; if ($LASTEXITCODE -ne 0) { throw 'No se pudieron leer los planes de energia.' }; $schemes = @([regex]::Matches(($output -join [Environment]::NewLine), $pattern) | ForEach-Object { $_.Value } | Select-Object -Unique); if ($schemes.Count -eq 0) { throw 'No se encontraron planes de energia.' }; foreach ($scheme in $schemes) { & $powercfg /setacvalueindex $scheme '4f971e89-eebd-4455-a8de-9e59040e7347' '7648efa3-dd9c-4e3e-b566-50f929386280' 3; if ($LASTEXITCODE -ne 0) { throw ('Fallo al configurar CA en el plan ' + $scheme) }; & $powercfg /setdcvalueindex $scheme '4f971e89-eebd-4455-a8de-9e59040e7347' '7648efa3-dd9c-4e3e-b566-50f929386280' 3; if ($LASTEXITCODE -ne 0) { throw ('Fallo al configurar bateria en el plan ' + $scheme) }; $key = 'HKLM:\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes\{0}\4f971e89-eebd-4455-a8de-9e59040e7347\7648efa3-dd9c-4e3e-b566-50f929386280' -f $scheme; $values = Get-ItemProperty -LiteralPath $key -ErrorAction Stop; if ([int]$values.ACSettingIndex -ne 3 -or [int]$values.DCSettingIndex -ne 3) { throw ('No se pudo verificar el boton en el plan ' + $scheme) } }; $policy = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'; New-Item -Path $policy -Force | Out-Null; New-ItemProperty -LiteralPath $policy -Name 'shutdownwithoutlogon' -PropertyType DWord -Value 1 -Force | Out-Null; $setting = Get-ItemProperty -LiteralPath $policy -Name 'shutdownwithoutlogon' -ErrorAction Stop; if ([int]$setting.shutdownwithoutlogon -ne 1) { throw 'No se pudo verificar shutdownwithoutlogon=1.' }; exit 0 } catch { Write-Error $_; exit 1 }"
if errorlevel 1 (
    echo [ERROR] No se pudo configurar o verificar el boton o la opcion de apagado.
    pause
    exit /b 1
)

echo [OK] El boton solicita apagar en todos los planes.
echo [OK] La opcion Apagar se permite en la pantalla de inicio de sesion.
echo El apagado puede tardar mientras Windows cierra servicios.
pause
exit /b 0
