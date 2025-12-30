# SERVICIO DE WINDOWS - MPagoBit

## 📋 Descripción

Este documento explica cómo instalar y gestionar el servidor Node.js como un **Servicio de Windows** para que se ejecute automáticamente al iniciar el sistema y esté siempre disponible.

---

## 🔧 INSTALACIÓN DEL SERVICIO

### Paso 1: Abrir PowerShell como Administrador
1. Presiona `Windows + X`
2. Selecciona **"Windows PowerShell (Administrador)"** o **"Terminal (Admin)"**

### Paso 2: Ejecutar el instalador
```powershell
cd C:\DEVNode\MPagoBit
.\install-service.ps1
```

### Paso 3: Seguir las instrucciones
- El script te preguntará qué método usar (NSSM recomendado)
- Confirmará si deseas iniciar el servicio inmediatamente

---

## 📌 GESTIÓN DEL SERVICIO

### Iniciar el Servicio
**Opción 1 - Archivo .bat:**
```
Doble clic en: service-start.bat
```

**Opción 2 - Comando:**
```powershell
net start MPagoBit
```

---

### Detener el Servicio
**Opción 1 - Archivo .bat:**
```
Doble clic en: service-stop.bat
```

**Opción 2 - Comando:**
```powershell
net stop MPagoBit
```

---

### Ver Estado del Servicio
**Opción 1 - Archivo .bat:**
```
Doble clic en: service-status.bat
```

**Opción 2 - Comando:**
```powershell
sc query MPagoBit
```

**Opción 3 - PowerShell:**
```powershell
Get-Service -Name MPagoBit
```

---

### Reiniciar el Servicio
```powershell
net stop MPagoBit
net start MPagoBit
```

O en una sola línea:
```powershell
Restart-Service -Name MPagoBit
```

---

## 🗑️ DESINSTALAR EL SERVICIO

### Opción 1 - Script automático:
```powershell
.\uninstall-service.ps1
```

### Opción 2 - Manual:
```powershell
# Detener el servicio
net stop MPagoBit

# Eliminar el servicio
sc delete MPagoBit
```

---

## 📊 VER LOGS DEL SERVICIO

Si instalaste con NSSM, los logs están en:
```
logs/service-output.log  (salida estándar)
logs/service-error.log   (errores)
```

Ver logs en tiempo real:
```powershell
Get-Content logs\service-output.log -Tail 50 -Wait
```

---

## ⚙️ CONFIGURACIÓN AVANZADA

### Cambiar puerto o configuración
1. Editar archivo `.env`
2. Reiniciar el servicio:
```powershell
Restart-Service -Name MPagoBit
```

### Configurar inicio automático (si no está activado)
```powershell
sc config MPagoBit start= auto
```

### Deshabilitar inicio automático
```powershell
sc config MPagoBit start= demand
```

---

## 🚨 TROUBLESHOOTING

### El servicio no inicia
1. Verificar logs: `logs\service-error.log`
2. Verificar que Node.js esté instalado: `node --version`
3. Probar servidor manualmente: `node server.js`

### El servicio se detiene solo
- Revisar errores en Oracle DB
- Verificar conexión a base de datos
- Revisar logs del servicio

### No puedo instalar el servicio
- Asegúrate de ejecutar PowerShell como **Administrador**
- Verifica política de ejecución: `Set-ExecutionPolicy RemoteSigned`

---

## 🔐 PERMISOS

El servicio se ejecuta con la cuenta **Local System** por defecto.

Para cambiar la cuenta del servicio:
```powershell
sc config MPagoBit obj= ".\MiUsuario" password= "MiPassword"
```

---

## ✅ VERIFICACIÓN POST-INSTALACIÓN

Después de instalar, verifica:

1. **Estado del servicio:**
```powershell
Get-Service -Name MPagoBit
```

2. **Servidor respondiendo:**
```powershell
Invoke-WebRequest http://localhost:3000/health
```

3. **Logs funcionando:**
```powershell
Get-Content logs\service-output.log -Tail 10
```

---

## 📞 SOPORTE

Si tienes problemas con el servicio:
1. Revisar logs en `logs/`
2. Ejecutar servidor manualmente: `node server.js`
3. Verificar configuración en `.env`
4. Revisar conectividad Oracle DB

---

**Nota:** El servicio se configurará para **reiniciarse automáticamente** si falla, con intervalos de 5, 10 y 30 segundos entre reintentos.
