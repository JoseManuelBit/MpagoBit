# ================================================
# Script para inicializar repositorio Git
# ================================================

Write-Host "================================================" -ForegroundColor Cyan
Write-Host "   INICIALIZAR REPOSITORIO GIT - MPagoBit" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

# Verificar si Git está instalado
$gitInstalled = $false
try {
    $gitVersion = git --version 2>&1
    if ($gitVersion -match "git version") {
        $gitInstalled = $true
        Write-Host "[OK] Git instalado: $gitVersion" -ForegroundColor Green
    }
} catch {
    Write-Host "[ERROR] Git no esta instalado" -ForegroundColor Red
}

if (-not $gitInstalled) {
    Write-Host ""
    Write-Host "Git no esta instalado. Opciones:" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "1. Instalar con winget (recomendado)" -ForegroundColor White
    Write-Host "2. Descargar manualmente desde https://git-scm.com/download/win" -ForegroundColor White
    Write-Host "3. Salir" -ForegroundColor White
    Write-Host ""
    
    $opcion = Read-Host "Selecciona una opcion (1/2/3)"
    
    if ($opcion -eq "1") {
        Write-Host ""
        Write-Host "[INFO] Instalando Git con winget..." -ForegroundColor Yellow
        winget install --id Git.Git -e --source winget
        
        Write-Host ""
        Write-Host "[INFO] Git instalado. Reinicia PowerShell y ejecuta este script nuevamente." -ForegroundColor Green
        Read-Host "Presiona Enter para salir"
        exit 0
    }
    elseif ($opcion -eq "2") {
        Write-Host ""
        Write-Host "[INFO] Abriendo navegador..." -ForegroundColor Yellow
        Start-Process "https://git-scm.com/download/win"
        Write-Host "[INFO] Despues de instalar Git, reinicia PowerShell y ejecuta este script nuevamente." -ForegroundColor Green
        Read-Host "Presiona Enter para salir"
        exit 0
    }
    else {
        Write-Host "[CANCELADO] Instalacion cancelada" -ForegroundColor Yellow
        Read-Host "Presiona Enter para salir"
        exit 0
    }
}

# Verificar si ya existe un repositorio
if (Test-Path .git) {
    Write-Host ""
    Write-Host "[AVISO] Ya existe un repositorio Git en este directorio" -ForegroundColor Yellow
    $continuar = Read-Host "Deseas continuar de todos modos? (S/N)"
    
    if ($continuar -ne 'S' -and $continuar -ne 's') {
        Write-Host "[CANCELADO] Operacion cancelada" -ForegroundColor Yellow
        Read-Host "Presiona Enter para salir"
        exit 0
    }
}

# Configurar Git si es primera vez
Write-Host ""
Write-Host "[CONFIG] Configuracion de Git" -ForegroundColor Cyan
Write-Host ""

$userName = git config --global user.name
$userEmail = git config --global user.email

if (-not $userName) {
    $userName = Read-Host "Ingresa tu nombre"
    git config --global user.name "$userName"
    Write-Host "[OK] Nombre configurado: $userName" -ForegroundColor Green
} else {
    Write-Host "[OK] Nombre ya configurado: $userName" -ForegroundColor Green
}

if (-not $userEmail) {
    $userEmail = Read-Host "Ingresa tu email"
    git config --global user.email "$userEmail"
    Write-Host "[OK] Email configurado: $userEmail" -ForegroundColor Green
} else {
    Write-Host "[OK] Email ya configurado: $userEmail" -ForegroundColor Green
}

# Inicializar repositorio
Write-Host ""
Write-Host "[INFO] Inicializando repositorio Git..." -ForegroundColor Yellow

if (-not (Test-Path .git)) {
    git init
    Write-Host "[OK] Repositorio inicializado" -ForegroundColor Green
}

# Verificar .gitignore
if (-not (Test-Path .gitignore)) {
    Write-Host "[ERROR] No se encontro .gitignore" -ForegroundColor Red
    Write-Host "        El archivo .gitignore deberia existir para proteger archivos sensibles" -ForegroundColor Yellow
} else {
    Write-Host "[OK] Archivo .gitignore encontrado" -ForegroundColor Green
}

# Agregar archivos
Write-Host ""
Write-Host "[INFO] Agregando archivos al repositorio..." -ForegroundColor Yellow
git add .

# Mostrar archivos que se van a agregar
Write-Host ""
Write-Host "[INFO] Archivos en staging:" -ForegroundColor Cyan
git status --short

# Confirmar antes de hacer commit
Write-Host ""
Write-Host "[IMPORTANTE] Verifica que NO aparezcan archivos .env en la lista" -ForegroundColor Red
Write-Host ""
$continuar = Read-Host "Deseas continuar con el commit? (S/N)"

if ($continuar -ne 'S' -and $continuar -ne 's') {
    Write-Host "[CANCELADO] Commit cancelado" -ForegroundColor Yellow
    Read-Host "Presiona Enter para salir"
    exit 0
}

# Hacer commit inicial
Write-Host ""
Write-Host "[INFO] Creando commit inicial..." -ForegroundColor Yellow
git commit -m "Initial commit: MPagoBit - Integracion MercadoPago con Clarion 5.5"

if ($LASTEXITCODE -eq 0) {
    Write-Host "[OK] Commit creado exitosamente" -ForegroundColor Green
} else {
    Write-Host "[ERROR] Error al crear commit" -ForegroundColor Red
}

# Configurar repositorio remoto (opcional)
Write-Host ""
Write-Host "[OPCIONAL] Configurar repositorio remoto" -ForegroundColor Cyan
Write-Host ""
$configurarRemoto = Read-Host "Deseas configurar un repositorio remoto ahora? (S/N)"

if ($configurarRemoto -eq 'S' -or $configurarRemoto -eq 's') {
    Write-Host ""
    Write-Host "Opciones de repositorio remoto:" -ForegroundColor White
    Write-Host "1. GitHub" -ForegroundColor White
    Write-Host "2. GitLab" -ForegroundColor White
    Write-Host "3. Bitbucket" -ForegroundColor White
    Write-Host "4. Azure DevOps" -ForegroundColor White
    Write-Host "5. Otro" -ForegroundColor White
    Write-Host ""
    
    $opcionRemoto = Read-Host "Selecciona una opcion (1-5)"
    
    $urlRemoto = ""
    switch ($opcionRemoto) {
        "1" { 
            $usuario = Read-Host "Usuario de GitHub"
            $repo = Read-Host "Nombre del repositorio"
            $urlRemoto = "https://github.com/$usuario/$repo.git"
        }
        "2" {
            $usuario = Read-Host "Usuario de GitLab"
            $repo = Read-Host "Nombre del repositorio"
            $urlRemoto = "https://gitlab.com/$usuario/$repo.git"
        }
        "3" {
            $usuario = Read-Host "Usuario de Bitbucket"
            $repo = Read-Host "Nombre del repositorio"
            $urlRemoto = "https://bitbucket.org/$usuario/$repo.git"
        }
        "4" {
            $org = Read-Host "Organizacion de Azure DevOps"
            $proyecto = Read-Host "Nombre del proyecto"
            $repo = Read-Host "Nombre del repositorio"
            $urlRemoto = "https://dev.azure.com/$org/$proyecto/_git/$repo"
        }
        "5" {
            $urlRemoto = Read-Host "URL del repositorio remoto"
        }
    }
    
    if ($urlRemoto) {
        Write-Host ""
        Write-Host "[INFO] Agregando repositorio remoto..." -ForegroundColor Yellow
        git remote add origin $urlRemoto
        
        Write-Host "[INFO] Renombrando rama a 'main'..." -ForegroundColor Yellow
        git branch -M main
        
        Write-Host ""
        Write-Host "[OK] Repositorio remoto configurado: $urlRemoto" -ForegroundColor Green
        Write-Host ""
        Write-Host "Para subir los cambios ejecuta:" -ForegroundColor Cyan
        Write-Host "  git push -u origin main" -ForegroundColor White
    }
}

# Resumen final
Write-Host ""
Write-Host "================================================" -ForegroundColor Green
Write-Host "   [OK] REPOSITORIO GIT INICIALIZADO" -ForegroundColor Green
Write-Host "================================================" -ForegroundColor Green
Write-Host ""
Write-Host "[INFO] Comandos utiles:" -ForegroundColor Cyan
Write-Host "  Ver estado:        git status" -ForegroundColor White
Write-Host "  Ver historial:     git log --oneline" -ForegroundColor White
Write-Host "  Agregar cambios:   git add ." -ForegroundColor White
Write-Host "  Hacer commit:      git commit -m 'mensaje'" -ForegroundColor White
Write-Host "  Subir cambios:     git push" -ForegroundColor White
Write-Host ""
Write-Host "Ver documentacion completa en: INSTALL-GIT.md" -ForegroundColor Cyan
Write-Host ""

Read-Host "Presiona Enter para salir"
