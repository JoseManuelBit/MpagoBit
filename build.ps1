# Script de compilación - Genera carpeta dist/ lista para desplegar
# Ejecutar desde: C:\DEVNode\MPagoBit

$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  MPagoBit - Build para Despliegue     " -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$origen = "C:\DEVNode\MPagoBit"
$dist = "$origen\dist"

# 1. Limpiar carpeta dist si existe
if (Test-Path $dist) {
    Write-Host "[1/5] Limpiando carpeta dist anterior..." -ForegroundColor Yellow
    Remove-Item -Path $dist -Recurse -Force
    Write-Host "  OK Carpeta eliminada" -ForegroundColor Green
} else {
    Write-Host "[1/5] Preparando carpeta dist..." -ForegroundColor Yellow
}

# 2. Crear estructura de carpetas
Write-Host "`n[2/5] Creando estructura de carpetas..." -ForegroundColor Yellow
New-Item -ItemType Directory -Path $dist -Force | Out-Null
New-Item -ItemType Directory -Path "$dist\src\config" -Force | Out-Null
New-Item -ItemType Directory -Path "$dist\src\controllers" -Force | Out-Null
New-Item -ItemType Directory -Path "$dist\src\routes" -Force | Out-Null
New-Item -ItemType Directory -Path "$dist\src\service" -Force | Out-Null
New-Item -ItemType Directory -Path "$dist\qr_generados" -Force | Out-Null
New-Item -ItemType Directory -Path "$dist\logs" -Force | Out-Null
Write-Host "  OK Estructura creada" -ForegroundColor Green

# 3. Copiar archivos de aplicación
Write-Host "`n[3/5] Copiando archivos de aplicación..." -ForegroundColor Yellow

# Archivos raíz
Copy-Item "$origen\server.js" -Destination $dist -Force
Copy-Item "$origen\package.json" -Destination $dist -Force
Write-Host "  OK server.js, package.json" -ForegroundColor Gray

# HTML y documentación
Copy-Item "$origen\simular-pago.html" -Destination $dist -Force
Copy-Item "$origen\ejemplo-crear-pago.html" -Destination $dist -Force
Copy-Item "$origen\CONFIGURAR-MERCADOPAGO.md" -Destination $dist -Force -ErrorAction SilentlyContinue
Copy-Item "$origen\EJEMPLOS-USO.md" -Destination $dist -Force -ErrorAction SilentlyContinue
Write-Host "  OK Archivos HTML y documentación" -ForegroundColor Gray

# Código fuente
Copy-Item "$origen\src\app.js" -Destination "$dist\src\" -Force
Copy-Item "$origen\src\config\db.js" -Destination "$dist\src\config\" -Force
Copy-Item "$origen\src\controllers\pagoController.js" -Destination "$dist\src\controllers\" -Force
Copy-Item "$origen\src\routes\pagoRoutes.js" -Destination "$dist\src\routes\" -Force
Copy-Item "$origen\src\service\mercadopagoservice.js" -Destination "$dist\src\service\" -Force
Write-Host "  OK Código fuente (src/)" -ForegroundColor Gray

# 4. Crear .env de template
Write-Host "`n[4/5] Creando archivo .env.template..." -ForegroundColor Yellow
$envTemplate = @"
# ================================================
# CONFIGURACIÓN PARA SERVIDOR DE TESTING
# ================================================

# Entorno
NODE_ENV=testing
SERVER_PORT=3000
USE_HTTPS=false

# URL pública (cambiar según servidor)
# Ejemplos:
#   - Local: http://localhost:3000
#   - Red local: http://10.15.118.XXX:3000
#   - Con ngrok: https://tu-subdominio.ngrok-free.app
PUBLIC_URL=http://localhost:3000

# ================================================
# MERCADOPAGO - Credenciales TEST
# ================================================
# Para producción, cambiar a ACCESS_TOKEN que inicie con APP-
ACCESS_TOKEN=TEST-2577330990207538-101416-a7814e7c7c7a6edb479b1c0ff1b8c5e6-1048569014

# ================================================
# BASE DE DATOS ORACLE
# ================================================
DB_USER=TST_DULCECOMER
DB_PASSWORD=bitsssarto
DB_CONNECT_STRING=10.15.0.50:1521/BITSOFT

# Oracle Instant Client (verificar ruta en servidor)
ORACLE_INSTANT_CLIENT_PATH=C:\\oracle\\instantclient_21_13
"@

Set-Content -Path "$dist\.env.template" -Value $envTemplate -Encoding UTF8
Write-Host "  OK .env.template creado" -ForegroundColor Green
Write-Host "     (renombrar a .env y ajustar valores en el servidor)" -ForegroundColor Gray

# 5. Crear README de despliegue
Write-Host "`n[5/5] Creando instrucciones de despliegue..." -ForegroundColor Yellow
$readmeContent = @"
# MPagoBit - Instrucciones de Despliegue

## Fecha de compilación: $(Get-Date -Format "dd/MM/yyyy HH:mm")

## REQUISITOS EN EL SERVIDOR

1. **Node.js** v24.x o superior
   - Verificar: ``node --version``
   
2. **Oracle Instant Client** 21.13 (64-bit)
   - Ruta: C:\oracle\instantclient_21_13
   
3. **Acceso a Base de datos Oracle**
   - Host: 10.15.0.50:1521/BITSOFT

## PASOS DE INSTALACIÓN

### 1. Copiar archivos
Copiar toda esta carpeta a: ``C:\www\MPagoBit``

### 2. Configurar .env
``````powershell
# Renombrar .env.template a .env
cd C:\www\MPagoBit
Rename-Item .env.template .env

# Editar .env y ajustar:
# - PUBLIC_URL (IP del servidor)
# - DB_USER, DB_PASSWORD (si son diferentes)
``````

### 3. Instalar dependencias
``````powershell
npm install
``````

### 4. Verificar Oracle Instant Client
Debe existir: ``C:\oracle\instantclient_21_13``

### 5. Iniciar servidor (manual)
``````powershell
node server.js
``````

### 6. Probar en navegador
``````
http://localhost:3000/simular-pago.html
``````

### 7. Instalar como servicio Windows (opcional)
``````powershell
# Descargar NSSM: https://nssm.cc/download
nssm install MPagoBitTesting "C:\Program Files\nodejs\node.exe"
nssm set MPagoBitTesting AppParameters "C:\www\MPagoBit\server.js"
nssm set MPagoBitTesting AppDirectory "C:\www\MPagoBit"
nssm set MPagoBitTesting DisplayName "MPagoBit Testing Server"
nssm set MPagoBitTesting Description "Servidor de pagos MercadoPago para testing"
nssm set MPagoBitTesting Start SERVICE_AUTO_START
nssm start MPagoBitTesting
``````

## ENDPOINTS DISPONIBLES

- **Crear Pago**: POST /api/pagos/crear-pago
- **Webhook**: POST /api/pagos/webhook
- **Consultar Estado**: GET /api/pagos/estado/:nroInterno
- **Anular Pago**: POST /api/pagos/anular/:nroInterno
- **Generar QR**: GET /api/pagos/qr/:nroInterno
- **Simulador**: http://localhost:3000/simular-pago.html

## NOTAS IMPORTANTES

- Este build está en modo **TEST** (ACCESS_TOKEN=TEST-...)
- El simulador está ACTIVO para testing
- Para producción:
  1. Cambiar ACCESS_TOKEN a uno que inicie con APP-
  2. El simulador se bloqueará automáticamente
  3. Configurar webhooks en MercadoPago

## SOPORTE

Cualquier duda, revisar archivos:
- CONFIGURAR-MERCADOPAGO.md
- EJEMPLOS-USO.md
"@

Set-Content -Path "$dist\README-DEPLOY.md" -Value $readmeContent -Encoding UTF8
Write-Host "  OK README-DEPLOY.md creado" -ForegroundColor Green

# Resumen
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  BUILD COMPLETADO" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Carpeta generada: $dist" -ForegroundColor White
Write-Host ""
Write-Host "Contenido:" -ForegroundColor Yellow
Get-ChildItem $dist -Recurse -File | Select-Object FullName | ForEach-Object {
    $relativePath = $_.FullName.Replace("$dist\", "")
    Write-Host "  - $relativePath" -ForegroundColor Gray
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "SIGUIENTE PASO:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Revisar carpeta dist/" -ForegroundColor White
Write-Host "2. Copiar TODA la carpeta dist/ a C:\www\MPagoBit" -ForegroundColor White
Write-Host "   (o al servidor de testing)" -ForegroundColor White
Write-Host ""
Write-Host "3. En el servidor:" -ForegroundColor White
Write-Host "   cd C:\www\MPagoBit" -ForegroundColor Gray
Write-Host "   Rename-Item .env.template .env" -ForegroundColor Gray
Write-Host "   npm install" -ForegroundColor Gray
Write-Host "   node server.js" -ForegroundColor Gray
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
