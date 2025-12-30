# Script de despliegue - Copia dist/ al servidor C:\www\MPagoBit
# Ejecutar desde: C:\DEVNode\MPagoBit

$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  MPagoBit - Despliegue a Servidor     " -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$dist = "C:\DEVNode\MPagoBit\dist"
$servidor = "C:\www\MPagoBit"

# Verificar que existe carpeta dist
if (-not (Test-Path $dist)) {
    Write-Host "ERROR: No existe carpeta dist/" -ForegroundColor Red
    Write-Host "Ejecuta primero: .\build.ps1" -ForegroundColor Yellow
    exit 1
}

# 1. Preparar carpeta destino
Write-Host "[1/4] Preparando servidor C:\www\MPagoBit..." -ForegroundColor Yellow

if (Test-Path $servidor) {
    Write-Host "  La carpeta ya existe." -ForegroundColor Yellow
    Write-Host "  Desea ELIMINARLA y continuar? (S/N): " -NoNewline -ForegroundColor Red
    $respuesta = Read-Host
    
    if ($respuesta -eq 'S' -or $respuesta -eq 's') {
        Remove-Item -Path $servidor -Recurse -Force
        Write-Host "  OK Carpeta eliminada" -ForegroundColor Green
    } else {
        Write-Host "  CANCELADO" -ForegroundColor Red
        exit 0
    }
}

# Crear carpeta C:\www si no existe
if (-not (Test-Path "C:\www")) {
    New-Item -ItemType Directory -Path "C:\www" -Force | Out-Null
    Write-Host "  OK Carpeta C:\www creada" -ForegroundColor Green
}

# 2. Copiar todo el contenido de dist/
Write-Host "`n[2/4] Copiando archivos al servidor..." -ForegroundColor Yellow
Copy-Item -Path $dist -Destination $servidor -Recurse -Force
Write-Host "  OK Todos los archivos copiados" -ForegroundColor Green

# 3. Configurar .env
Write-Host "`n[3/4] Configurando archivo .env..." -ForegroundColor Yellow
if (Test-Path "$servidor\.env") {
    Write-Host "  YA existe archivo .env (se mantiene)" -ForegroundColor Yellow
} else {
    Copy-Item "$servidor\.env.template" -Destination "$servidor\.env" -Force
    Write-Host "  OK Archivo .env creado desde template" -ForegroundColor Green
    Write-Host "     Puedes editarlo si necesitas cambiar configuraciones" -ForegroundColor Gray
}

# 4. Instalar dependencias npm
Write-Host "`n[4/4] Instalando dependencias npm..." -ForegroundColor Yellow
Push-Location $servidor
try {
    npm install --production 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  OK Dependencias instaladas" -ForegroundColor Green
    } else {
        Write-Host "  ERROR instalando dependencias" -ForegroundColor Red
    }
} finally {
    Pop-Location
}

# Resumen final
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  DESPLIEGUE COMPLETADO" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Ubicacion: $servidor" -ForegroundColor White
Write-Host ""

$archivos = (Get-ChildItem $servidor -Recurse -File).Count
$carpetas = (Get-ChildItem $servidor -Recurse -Directory).Count
Write-Host "Archivos copiados: $archivos" -ForegroundColor Gray
Write-Host "Carpetas creadas: $carpetas" -ForegroundColor Gray
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "COMO INICIAR EL SERVIDOR:" -ForegroundColor Yellow
Write-Host ""
Write-Host "Opcion 1 - Manual:" -ForegroundColor White
Write-Host "  cd C:\www\MPagoBit" -ForegroundColor Gray
Write-Host "  node server.js" -ForegroundColor Gray
Write-Host ""
Write-Host "Opcion 2 - Desde esta terminal:" -ForegroundColor White
Write-Host "  cd C:\www\MPagoBit ; node server.js" -ForegroundColor Gray
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Desea iniciar el servidor AHORA? (S/N): " -NoNewline -ForegroundColor Green
$iniciar = Read-Host

if ($iniciar -eq 'S' -or $iniciar -eq 's') {
    Write-Host "`nIniciando servidor en nueva ventana..." -ForegroundColor Yellow
    $cmdArgs = "/k cd /d $servidor & title MPagoBit Testing Server & node server.js"
    Start-Process cmd -ArgumentList $cmdArgs
    Start-Sleep -Seconds 2
    Write-Host "OK Servidor iniciado" -ForegroundColor Green
    Write-Host ""
    Write-Host "Accede al simulador en:" -ForegroundColor Cyan
    Write-Host "  http://localhost:3000/simular-pago.html" -ForegroundColor White
}

Write-Host ""
Write-Host "DESPLIEGUE FINALIZADO!" -ForegroundColor Green
