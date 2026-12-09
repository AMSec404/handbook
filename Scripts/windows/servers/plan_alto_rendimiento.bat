@echo off
setlocal
title Configuracion de energia para servidor

fltmc >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Ejecuta este archivo como administrador.
    pause
    exit /b 1
)

echo Activando Alto rendimiento...
powercfg /setactive SCHEME_MIN
if errorlevel 1 (
    echo [ERROR] No se pudo activar el plan de Alto rendimiento.
    pause
    exit /b 1
)

powercfg /getactivescheme | findstr /i /c:"8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c" >nul
if errorlevel 1 (
    echo [ERROR] Windows no confirmo Alto rendimiento como plan activo.
    pause
    exit /b 1
)

powershell.exe -NoProfile -Command "$ErrorActionPreference = 'Stop'; $powercfg = Join-Path $env:SystemRoot 'System32\powercfg.exe'; $pattern = '(?i)\b[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}\b'; try { $output = & $powercfg /list; if ($LASTEXITCODE -ne 0) { throw 'No se pudieron leer los planes de energia.' }; $schemes = @([regex]::Matches(($output -join [Environment]::NewLine), $pattern) | ForEach-Object { $_.Value } | Select-Object -Unique); if ($schemes.Count -eq 0) { throw 'No se encontraron planes de energia.' }; foreach ($scheme in $schemes) { & $powercfg /setacvalueindex $scheme '4f971e89-eebd-4455-a8de-9e59040e7347' '7648efa3-dd9c-4e3e-b566-50f929386280' 3; if ($LASTEXITCODE -ne 0) { throw ('Fallo al configurar CA en el plan ' + $scheme) }; & $powercfg /setdcvalueindex $scheme '4f971e89-eebd-4455-a8de-9e59040e7347' '7648efa3-dd9c-4e3e-b566-50f929386280' 3; if ($LASTEXITCODE -ne 0) { throw ('Fallo al configurar bateria en el plan ' + $scheme) }; $key = 'HKLM:\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes\{0}\4f971e89-eebd-4455-a8de-9e59040e7347\7648efa3-dd9c-4e3e-b566-50f929386280' -f $scheme; $values = Get-ItemProperty -LiteralPath $key -ErrorAction Stop; if ([int]$values.ACSettingIndex -ne 3 -or [int]$values.DCSettingIndex -ne 3) { throw ('No se pudo verificar el boton en el plan ' + $scheme) } }; exit 0 } catch { Write-Error $_; exit 1 }"
if errorlevel 1 (
    echo [ERROR] No se pudo aplicar o verificar el apagado desde el boton.
    pause
    exit /b 1
)

echo [OK] Alto rendimiento activo; boton configurado para apagar en todos los planes.
pause
exit /b 0
