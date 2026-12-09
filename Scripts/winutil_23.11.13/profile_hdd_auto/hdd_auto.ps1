# 1. Aplicar preferencias de la columna derecha (Registro de Windows)
Write-Host "Aplicando preferencias visuales y de privacidad..." -ForegroundColor Cyan

# Desactivar Bing Search y sugerencias en el menú Inicio
reg add "HKCU\Software\Policies\Microsoft\Windows\Explorer" /v "DisableSearchBoxSuggestions" /t REG_DWORD /d 1 /f | Out-Null
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v "BingSearchEnabled" /t REG_DWORD /d 0 /f | Out-Null
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "Start_IrisRecommendations" /t REG_DWORD /d 0 /f | Out-Null

# Quitar desenfoque (Acrylic Blur) en pantalla de inicio de sesión
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v "DisableAcrylicBackgroundOnLogon" /t REG_DWORD /d 1 /f | Out-Null

# Desactivar aceleración del mouse
reg add "HKCU\Control Panel\Mouse" /v "MouseSpeed" /t REG_SZ /d "0" /f | Out-Null
reg add "HKCU\Control Panel\Mouse" /v "MouseThreshold1" /t REG_SZ /d "0" /f | Out-Null
reg add "HKCU\Control Panel\Mouse" /v "MouseThreshold2" /t REG_SZ /d "0" /f | Out-Null

# Activar Alto rendimiento y configurar suspensión y botón de encendido.
$BUTTONS_GUID = "4f971e89-eebd-4455-a8de-9e59040e7347"
$POWER_BUTTON_GUID = "7648efa3-dd9c-4e3e-b566-50f929386280"
$SLEEP_GUID = "238c9fa8-0aad-41ed-83f4-97be242c8f20"
$SYSTEM_IDLE_GUID = "29f6c1db-86da-48c5-9fdb-f2b67b1f44da"

powercfg /setactive SCHEME_MIN
if ($LASTEXITCODE -ne 0) {
    throw "No se pudo activar el plan de Alto rendimiento."
}

$activeSchemeOutput = powercfg /getactivescheme
if ($LASTEXITCODE -ne 0) {
    throw "No se pudo consultar el plan de energía activo."
}
$activeScheme = $null
foreach ($line in $activeSchemeOutput) {
    if ($line -match '(?i)\b[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}\b') {
        $activeScheme = $Matches[0]
        break
    }
}
if (-not $activeScheme) {
    throw "No se pudo identificar el GUID del plan de energía activo."
}

powercfg /setacvalueindex $activeScheme $SLEEP_GUID $SYSTEM_IDLE_GUID 0
if ($LASTEXITCODE -ne 0) {
    throw "No se pudo desactivar la suspensión con alimentación de CA."
}
powercfg /setdcvalueindex $activeScheme $SLEEP_GUID $SYSTEM_IDLE_GUID 0
if ($LASTEXITCODE -ne 0) {
    throw "No se pudo desactivar la suspensión con alimentación de batería."
}
powercfg /setacvalueindex $activeScheme $BUTTONS_GUID $POWER_BUTTON_GUID 3
if ($LASTEXITCODE -ne 0) {
    throw "No se pudo configurar el botón de encendido con alimentación de CA."
}
powercfg /setdcvalueindex $activeScheme $BUTTONS_GUID $POWER_BUTTON_GUID 3
if ($LASTEXITCODE -ne 0) {
    throw "No se pudo configurar el botón de encendido con alimentación de batería."
}

powercfg /setactive $activeScheme
if ($LASTEXITCODE -ne 0) {
    throw "No se pudieron aplicar los cambios del plan de energía."
}

# 2. Optimización crítica para Discos Mecánicos (Desactivar SysMain)
Write-Host "Desactivando SysMain para aliviar el disco mecanico..." -ForegroundColor Cyan
Stop-Service -Name "SysMain" -Force -ErrorAction SilentlyContinue
Set-Service -Name "SysMain" -StartupType Disabled -ErrorAction SilentlyContinue

# 3. Ejecutar WinUtil con tu perfil JSON de forma desatendida
Write-Host "Iniciando WinUtil con configuracion personalizada..." -ForegroundColor Green
$ConfigURL = "https://raw.githubusercontent.com/AMSec404/handbook/main/Scripts/winutil_23.11.13/profile_hdd_auto/hdd-profile.json"
& ([ScriptBlock]::Create((Invoke-RestMethod 'https://christitus.com/win'))) -Config $ConfigURL
