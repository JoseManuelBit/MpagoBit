# Script para desplegar MPagoBit en carpeta www (simulación de cliente)
# Ejecutar como Administrador si es necesario

$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  DESPLIEGUE MPagoBit - Testing Local  " -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Configuración
$origenPath = "C:\DEVNode\MPagoBit"
$destinoPath = "C:\www\MPagoBit"

# 1. Crear carpeta destino
Write-Host "[1/7] Creando carpeta destino..." -ForegroundColor Yellow
if (Test-Path $destinoPath) {
    Write-Host "  ⚠️  La carpeta ya existe. ¿Desea eliminarla y continuar? (S/N): " -NoNewline -ForegroundColor Red
    $respuesta = Read-Host
    if ($respuesta -eq 'S' -or $respuesta -eq 's') {
        Remove-Item -Path $destinoPath -Recurse -Force
        Write-Host "  ✓ Carpeta eliminada" -ForegroundColor Green
    } else {
        Write-Host "  ✗ Despliegue cancelado" -ForegroundColor Red
        exit
    }
}
New-Item -ItemType Directory -Path $destinoPath -Force | Out-Null
Write-Host "  ✓ Carpeta creada: $destinoPath" -ForegroundColor Green

# 2. Copiar archivos necesarios
Write-Host "`n[2/7] Copiando archivos del proyecto..." -ForegroundColor Yellow

# Archivos raíz
$archivosRaiz = @(
    "server.js",
    "package.json",
    "simular-pago.html",
    "ejemplo-crear-pago.html",
    "CONFIGURAR-MERCADOPAGO.md",
    "EJEMPLOS-USO.md"
)

foreach ($archivo in $archivosRaiz) {
    if (Test-Path "$origenPath\$archivo") {
        Copy-Item "$origenPath\$archivo" -Destination $destinoPath -Force
        Write-Host "  ✓ $archivo" -ForegroundColor Gray
    }
}

# Copiar carpeta src completa
Write-Host "  ✓ Copiando carpeta src/..." -ForegroundColor Gray
Copy-Item "$origenPath\src" -Destination "$destinoPath\src" -Recurse -Force

# Crear carpetas necesarias
Write-Host "  ✓ Creando carpetas auxiliares..." -ForegroundColor Gray
New-Item -ItemType Directory -Path "$destinoPath\qr_generados" -Force | Out-Null
New-Item -ItemType Directory -Path "$destinoPath\logs" -Force | Out-Null

Write-Host "  ✓ Archivos copiados correctamente" -ForegroundColor Green

# 3. Crear .env para testing
Write-Host "`n[3/7] Configurando archivo .env..." -ForegroundColor Yellow

$envContent = @"
# Configuración para Testing Local
NODE_ENV=testing
SERVER_PORT=3000
USE_HTTPS=false

# URL pública (cambiar si usas ngrok o IP del servidor)
PUBLIC_URL=http://localhost:3000

# MercadoPago - Credenciales TEST
ACCESS_TOKEN=TEST-2577330990207538-101416-a7814e7c7c7a6edb479b1c0ff1b8c5e6-1048569014

# Base de datos Oracle
DB_USER=TST_DULCECOMER
DB_PASSWORD=bitsssarto
DB_CONNECT_STRING=10.15.0.50:1521/BITSOFT

# Oracle Instant Client
ORACLE_INSTANT_CLIENT_PATH=C:\\oracle\\instantclient_21_13
"@

Set-Content -Path "$destinoPath\.env" -Value $envContent -Encoding UTF8
Write-Host "  ✓ Archivo .env creado (modo TEST)" -ForegroundColor Green

# 4. Instalar dependencias
Write-Host "`n[4/7] Instalando dependencias npm..." -ForegroundColor Yellow
Set-Location $destinoPath
$npmOutput = npm install 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "  ✓ Dependencias instaladas correctamente" -ForegroundColor Green
} else {
    Write-Host "  ✗ Error instalando dependencias:" -ForegroundColor Red
    Write-Host $npmOutput
    exit 1
}

# 5. Verificar Oracle Instant Client
Write-Host "`n[5/7] Verificando Oracle Instant Client..." -ForegroundColor Yellow
if (Test-Path "C:\oracle\instantclient_21_13") {
    Write-Host "  ✓ Oracle Instant Client encontrado" -ForegroundColor Green
} else {
    Write-Host "  ⚠️  Oracle Instant Client NO encontrado en C:\oracle\instantclient_21_13" -ForegroundColor Red
    Write-Host "     Asegúrate de instalarlo antes de ejecutar el servidor" -ForegroundColor Yellow
}

# 6. Crear archivo de inicio
Write-Host "`n[6/7] Creando scripts de inicio..." -ForegroundColor Yellow

$startBatContent = @'
@echo off
title MPagoBit Testing Server
echo ========================================
echo   MPagoBit - Servidor de Testing
echo ========================================
echo.
echo Iniciando servidor en puerto 3000...
echo.
node server.js
pause
'@

Set-Content -Path "$destinoPath\start-server.bat" -Value $startBatContent -Encoding ASCII
Write-Host "  ✓ Script start-server.bat creado" -ForegroundColor Green

# 7. Resumen
Write-Host "`n[7/7] Resumen del despliegue" -ForegroundColor Yellow
Write-Host "================================================" -ForegroundColor Cyan
Write-Host "✓ Proyecto desplegado en: $destinoPath" -ForegroundColor Green
Write-Host "✓ Modo: TESTING (ACCESS_TOKEN=TEST-...)" -ForegroundColor Green
Write-Host "✓ Puerto: 3000" -ForegroundColor Green
Write-Host "✓ Base de datos: TST_DULCECOMER@10.15.0.50" -ForegroundColor Green
Write-Host "================================================" -ForegroundColor Cyan

Write-Host "`n📋 SIGUIENTE PASOS:" -ForegroundColor Yellow
Write-Host "1. Abrir una nueva terminal PowerShell" -ForegroundColor White
Write-Host "2. Navegar a: cd C:\www\MPagoBit" -ForegroundColor White
Write-Host "3. Ejecutar: .\start-server.bat" -ForegroundColor White
Write-Host "   (o directamente: node server.js)" -ForegroundColor White
Write-Host ""
Write-Host "4. Probar en navegador:" -ForegroundColor White
Write-Host "   http://localhost:3000/simular-pago.html" -ForegroundColor Cyan
Write-Host ""
Write-Host "5. Para instalar como servicio Windows:" -ForegroundColor White
Write-Host "   nssm install MPagoBit `"C:\Program Files\nodejs\node.exe`" `"$destinoPath\server.js`"" -ForegroundColor Gray
Write-Host "   nssm set MPagoBit AppDirectory `"$destinoPath`"" -ForegroundColor Gray
Write-Host "   nssm start MPagoBit" -ForegroundColor Gray
Write-Host ""

Write-Host "¿Desea iniciar el servidor ahora? (S/N): " -NoNewline -ForegroundColor Green
$iniciar = Read-Host

if ($iniciar -eq 'S' -or $iniciar -eq 's') {
    Write-Host "`nIniciando servidor..." -ForegroundColor Yellow
    Start-Process cmd -ArgumentList "/k", "cd /d $destinoPath `& title MPagoBit Testing `& node server.js"
    Start-Sleep -Seconds 2
    Write-Host "✓ Servidor iniciado en nueva ventana CMD" -ForegroundColor Green
    Write-Host "✓ Accede a: http://localhost:3000/simular-pago.html" -ForegroundColor Cyan
}

Write-Host "`n[COMPLETADO] Despliegue exitoso!" -ForegroundColor Green
Set-Location $origenPath
