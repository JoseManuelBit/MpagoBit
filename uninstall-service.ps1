# ================================================
# DESINSTALADOR DE SERVICIO DE WINDOWS - MPagoBit
# ================================================

Write-Host "================================================" -ForegroundColor Cyan
Write-Host "   DESINSTALADOR DE SERVICIO - MPagoBit" -ForegroundColor Cyan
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

$serviceName = "MPagoBit"

# Verificar si el servicio existe
$service = Get-Service -Name $serviceName -ErrorAction SilentlyContinue

if (-not $service) {
    Write-Host "[AVISO] El servicio '$serviceName' no existe" -ForegroundColor Yellow
    Read-Host "Presiona Enter para salir"
    exit 0
}

Write-Host "[INFO] Servicio encontrado:" -ForegroundColor Green
Write-Host "        Nombre: $($service.Name)"
Write-Host "        Estado: $($service.Status)"
Write-Host ""

$confirm = Read-Host "Deseas eliminar el servicio? (S/N)"

if ($confirm -ne 'S' -and $confirm -ne 's') {
    Write-Host "[CANCELADO] Operacion cancelada" -ForegroundColor Yellow
    Read-Host "Presiona Enter para salir"
    exit 0
}

# Detener el servicio si esta corriendo
if ($service.Status -eq 'Running') {
    Write-Host "[INFO] Deteniendo servicio..." -ForegroundColor Yellow
    Stop-Service -Name $serviceName -Force
    Start-Sleep -Seconds 3
    Write-Host "[OK] Servicio detenido" -ForegroundColor Green
}

# Eliminar el servicio
Write-Host "[INFO] Eliminando servicio..." -ForegroundColor Yellow
sc.exe delete $serviceName

Start-Sleep -Seconds 2

# Verificar que se elimino
$checkService = Get-Service -Name $serviceName -ErrorAction SilentlyContinue
if (-not $checkService) {
    Write-Host ""
    Write-Host "[OK] Servicio eliminado exitosamente" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "[AVISO] El servicio podria no haberse eliminado completamente" -ForegroundColor Yellow
    Write-Host "        Reinicia el sistema para completar la eliminacion" -ForegroundColor Yellow
}

Write-Host ""
Read-Host "Presiona Enter para salir"
