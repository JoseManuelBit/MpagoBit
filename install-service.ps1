# ================================================
# INSTALADOR DE SERVICIO DE WINDOWS - MPagoBit
# ================================================

Write-Host "================================================" -ForegroundColor Cyan
Write-Host "   INSTALADOR DE SERVICIO - MPagoBit" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

# Verificar si se ejecuta como Administrador
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "[ERROR] Este script debe ejecutarse como Administrador" -ForegroundColor Red
    Write-Host "        Haz clic derecho en PowerShell y selecciona 'Ejecutar como administrador'" -ForegroundColor Yellow
    Read-Host "Presiona Enter para salir"
    exit 1
}

# Configuracion del servicio
$serviceName = "MPagoBit"
$serviceDisplayName = "MercadoPago Bit - Servidor de Pagos"
$serviceDescription = "Servidor Node.js para integracion con MercadoPago y Oracle DB"
$scriptPath = $PSScriptRoot
$nodeExe = (Get-Command node).Source
$serverScript = Join-Path $scriptPath "server.js"

Write-Host "[CONFIG] Configuracion del Servicio:" -ForegroundColor Green
Write-Host "         Nombre: $serviceName"
Write-Host "         Ubicacion: $scriptPath"
Write-Host "         Node.js: $nodeExe"
Write-Host "         Script: $serverScript"
Write-Host ""

# Verificar que exista server.js
if (-not (Test-Path $serverScript)) {
    Write-Host "[ERROR] No se encontro server.js en $scriptPath" -ForegroundColor Red
    Read-Host "Presiona Enter para salir"
    exit 1
}

# Verificar si el servicio ya existe
$existingService = Get-Service -Name $serviceName -ErrorAction SilentlyContinue

if ($existingService) {
    Write-Host "[AVISO] El servicio '$serviceName' ya existe" -ForegroundColor Yellow
    $response = Read-Host "Deseas reinstalarlo? (S/N)"
    
    if ($response -eq 'S' -or $response -eq 's') {
        Write-Host "[INFO] Deteniendo servicio..." -ForegroundColor Yellow
        Stop-Service -Name $serviceName -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 2
        
        Write-Host "[INFO] Eliminando servicio..." -ForegroundColor Yellow
        sc.exe delete $serviceName
        Start-Sleep -Seconds 2
    } else {
        Write-Host "[CANCELADO] Instalacion cancelada" -ForegroundColor Red
        Read-Host "Presiona Enter para salir"
        exit 0
    }
}

# Instalar con NSSM
Write-Host ""
Write-Host "[INFO] Descargando NSSM..." -ForegroundColor Yellow

$nssmPath = Join-Path $scriptPath "nssm"
if (-not (Test-Path $nssmPath)) {
    New-Item -ItemType Directory -Path $nssmPath -Force | Out-Null
}

$nssmExe = Join-Path $nssmPath "nssm.exe"

if (-not (Test-Path $nssmExe)) {
    $nssmUrl = "https://nssm.cc/ci/nssm-2.24-101-g897c7ad.zip"
    $nssmZip = Join-Path $nssmPath "nssm.zip"
    
    try {
        Write-Host "[INFO] Descargando desde $nssmUrl..." -ForegroundColor Cyan
        Invoke-WebRequest -Uri $nssmUrl -OutFile $nssmZip
        Expand-Archive -Path $nssmZip -DestinationPath $nssmPath -Force
        
        # Mover nssm.exe a la raiz
        $arch = if ([Environment]::Is64BitOperatingSystem) { "win64" } else { "win32" }
        $nssmExtracted = Get-ChildItem -Path $nssmPath -Filter "nssm.exe" -Recurse | Where-Object { $_.Directory.Name -eq $arch } | Select-Object -First 1
        
        if ($nssmExtracted) {
            Copy-Item -Path $nssmExtracted.FullName -Destination $nssmExe -Force
            Write-Host "[OK] NSSM descargado correctamente" -ForegroundColor Green
        }
    } catch {
        Write-Host "[ERROR] Error descargando NSSM: $_" -ForegroundColor Red
        Read-Host "Presiona Enter para salir"
        exit 1
    }
} else {
    Write-Host "[OK] NSSM ya existe" -ForegroundColor Green
}

Write-Host "[INFO] Instalando servicio con NSSM..." -ForegroundColor Yellow

& $nssmExe install $serviceName $nodeExe "--openssl-legacy-provider" $serverScript
& $nssmExe set $serviceName AppDirectory $scriptPath
& $nssmExe set $serviceName DisplayName $serviceDisplayName
& $nssmExe set $serviceName Description $serviceDescription
& $nssmExe set $serviceName Start SERVICE_AUTO_START

# Crear carpeta de logs
$logsPath = Join-Path $scriptPath "logs"
if (-not (Test-Path $logsPath)) {
    New-Item -ItemType Directory -Path $logsPath -Force | Out-Null
}

& $nssmExe set $serviceName AppStdout (Join-Path $logsPath "service-output.log")
& $nssmExe set $serviceName AppStderr (Join-Path $logsPath "service-error.log")
& $nssmExe set $serviceName AppRotateFiles 1
& $nssmExe set $serviceName AppRotateSeconds 86400

Write-Host "[OK] Servicio instalado con NSSM" -ForegroundColor Green

# Configurar recuperacion automatica
Write-Host "[INFO] Configurando recuperacion automatica..." -ForegroundColor Yellow
sc.exe failure $serviceName reset= 86400 actions= restart/5000/restart/10000/restart/30000

Write-Host ""
Write-Host "================================================" -ForegroundColor Green
Write-Host "   [OK] SERVICIO INSTALADO EXITOSAMENTE" -ForegroundColor Green
Write-Host "================================================" -ForegroundColor Green
Write-Host ""
Write-Host "[INFO] Comandos utiles:" -ForegroundColor Cyan
Write-Host "       Iniciar:  net start $serviceName" -ForegroundColor White
Write-Host "       Detener:  net stop $serviceName" -ForegroundColor White
Write-Host "       Estado:   sc query $serviceName" -ForegroundColor White
Write-Host "       Logs:     Get-Content logs\service-output.log -Tail 50 -Wait" -ForegroundColor White
Write-Host ""

$startNow = Read-Host "Deseas iniciar el servicio ahora? (S/N)"
if ($startNow -eq 'S' -or $startNow -eq 's') {
    Write-Host "[INFO] Iniciando servicio..." -ForegroundColor Yellow
    Start-Service -Name $serviceName
    Start-Sleep -Seconds 3
    
    $status = Get-Service -Name $serviceName
    if ($status.Status -eq 'Running') {
        Write-Host "[OK] Servicio iniciado correctamente" -ForegroundColor Green
        Write-Host "     Estado: $($status.Status)" -ForegroundColor White
    } else {
        Write-Host "[AVISO] El servicio no esta corriendo. Estado: $($status.Status)" -ForegroundColor Yellow
        Write-Host "        Revisa los logs en: logs\service-error.log" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "[OK] Instalacion completada" -ForegroundColor Green
Read-Host "Presiona Enter para salir"
