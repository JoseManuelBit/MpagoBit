# Instalación de Git y Creación del Repositorio

## 📥 Instalar Git en Windows

### Opción 1: Instalador oficial

1. Descargar desde: https://git-scm.com/download/win
2. Ejecutar el instalador
3. Usar configuración por defecto (recomendado)
4. Reiniciar PowerShell después de la instalación

### Opción 2: Con Chocolatey

```powershell
# Instalar Chocolatey si no lo tienes
Set-ExecutionPolicy Bypass -Scope Process -Force; [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))

# Instalar Git
choco install git -y
```

### Opción 3: Con winget

```powershell
winget install --id Git.Git -e --source winget
```

## 🔧 Configurar Git

Después de instalar, configurar tu identidad:

```bash
git config --global user.name "Tu Nombre"
git config --global user.email "tu@email.com"
```

## 📂 Crear Repositorio Local

```bash
# Navegar al proyecto
cd C:\DEVNode\MPagoBit

# Inicializar repositorio
git init

# Agregar todos los archivos (respetando .gitignore)
git add .

# Hacer el primer commit
git commit -m "Initial commit: MPagoBit - Integracion MercadoPago con Clarion 5.5"
```

## 🌐 Conectar con Repositorio Remoto

### GitHub

```bash
# Crear repositorio en GitHub primero, luego:
git remote add origin https://github.com/tu-usuario/mpagobit.git
git branch -M main
git push -u origin main
```

### GitLab

```bash
git remote add origin https://gitlab.com/tu-usuario/mpagobit.git
git branch -M main
git push -u origin main
```

### Bitbucket

```bash
git remote add origin https://bitbucket.org/tu-usuario/mpagobit.git
git branch -M main
git push -u origin main
```

### Azure DevOps

```bash
git remote add origin https://dev.azure.com/tu-org/mpagobit/_git/mpagobit
git branch -M main
git push -u origin main
```

## 📋 Comandos Git Útiles

### Ver estado
```bash
git status
```

### Agregar cambios
```bash
git add .                    # Todos los archivos
git add archivo.js          # Archivo específico
```

### Hacer commit
```bash
git commit -m "Descripción del cambio"
```

### Ver historial
```bash
git log --oneline
```

### Subir cambios
```bash
git push
```

### Bajar cambios
```bash
git pull
```

### Crear rama
```bash
git checkout -b nombre-rama
```

### Cambiar de rama
```bash
git checkout main
```

## 🔒 Seguridad

⚠️ **IMPORTANTE: Archivos ya excluidos en .gitignore**

Los siguientes archivos **NO** se subirán al repositorio:

- ✓ `.env` - Credenciales y configuración
- ✓ `node_modules/` - Dependencias (se instalan con npm)
- ✓ `logs/` - Logs del servicio
- ✓ `qr_generados/` - QR generados
- ✓ `ssl/` - Certificados SSL
- ✓ `nssm/` - NSSM descargado

### Verificar antes de hacer commit

```bash
git status
```

Si ves archivos `.env` en la lista, **NO** hacer commit. Revisar `.gitignore`

## 📝 Flujo de Trabajo Recomendado

### Desarrollo

```bash
# 1. Crear rama para nueva funcionalidad
git checkout -b feature/nueva-funcionalidad

# 2. Hacer cambios y commits
git add .
git commit -m "Descripción del cambio"

# 3. Subir rama
git push -u origin feature/nueva-funcionalidad

# 4. Crear Pull Request en GitHub/GitLab/etc

# 5. Después de merge, volver a main
git checkout main
git pull
```

### Hotfix

```bash
# 1. Crear rama desde main
git checkout -b hotfix/fix-urgente

# 2. Hacer el fix y commit
git add .
git commit -m "Fix: descripción del problema resuelto"

# 3. Subir y hacer PR
git push -u origin hotfix/fix-urgente
```

## 🏷️ Tags para Versiones

```bash
# Crear tag
git tag -a v1.0.0 -m "Version 1.0.0 - Release inicial"

# Subir tag
git push origin v1.0.0

# Listar tags
git tag -l
```

## 🔄 Actualizar después de cambios

```bash
# Ver cambios
git status

# Agregar cambios
git add .

# Commit
git commit -m "Descripción de los cambios"

# Subir
git push
```

## 📊 Ver Diferencias

```bash
# Ver cambios no guardados
git diff

# Ver cambios en staging
git diff --staged

# Comparar con commit anterior
git diff HEAD~1
```

## ↩️ Deshacer Cambios

```bash
# Descartar cambios en archivo
git checkout -- archivo.js

# Deshacer último commit (mantener cambios)
git reset --soft HEAD~1

# Deshacer último commit (eliminar cambios)
git reset --hard HEAD~1
```

## ✅ Verificación Final

Después de crear el repositorio:

```bash
# 1. Verificar repositorio remoto
git remote -v

# 2. Ver ramas
git branch -a

# 3. Ver último commit
git log -1

# 4. Verificar que .env NO está en el repo
git ls-files | grep .env
# (No debe retornar nada)
```

---

**¡Listo!** Tu proyecto MPagoBit ahora está bajo control de versiones.
