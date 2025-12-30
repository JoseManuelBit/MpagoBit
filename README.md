# MPagoBit - Integración MercadoPago para Clarion 5.5

Sistema de integración entre aplicaciones Clarion 5.5 y MercadoPago mediante un servidor Node.js que gestiona pagos, genera códigos QR y almacena transacciones en Oracle DB.

## 🚀 Características

- ✅ API REST compatible con Clarion 5.5
- ✅ Generación de códigos QR en formato BMP 24-bit
- ✅ Servicio de Windows con inicio automático
- ✅ Almacenamiento en Oracle Database
- ✅ Modo TEST y PRODUCCIÓN
- ✅ Simulador de pagos para desarrollo
- ✅ Webhooks para actualización automática de estados

## 📋 Requisitos

- Node.js 18+
- Oracle Instant Client 21.13
- Base de datos Oracle 11g+
- Windows Server/Desktop
- MercadoPago cuenta de vendedor

## 🔧 Instalación

### 1. Clonar repositorio

```bash
git clone <url-repositorio>
cd MPagoBit
```

### 2. Instalar dependencias

```bash
npm install
```

### 3. Configurar Oracle Instant Client

Descargar e instalar Oracle Instant Client en:
```
C:\oracle\instantclient_21_13
```

### 4. Crear base de datos

Ejecutar el script SQL de la documentación para crear la tabla `BVIRMPAGO`

### 5. Configurar variables de entorno

Copiar `.env.template` a `.env` y configurar:

```env
NODE_ENV=development
SERVER_PORT=3000
PUBLIC_URL=https://tu-dominio.ngrok-free.app
ACCESS_TOKEN=TEST-xxx-xxx-xxx
DB_USER=usuario
DB_PASSWORD=password
DB_CONNECT_STRING=host:1521/servicio
```

### 6. Instalar como servicio de Windows

**Ejecutar como Administrador:**

```powershell
.\install-service.ps1
```

## 📖 Documentación

- **[INTEGRACION-CLARION.md](INTEGRACION-CLARION.md)** - Guía completa de integración
- **[CONFIGURAR-MERCADOPAGO.md](CONFIGURAR-MERCADOPAGO.md)** - Configuración de MercadoPago
- **[README-SERVICIO.md](README-SERVICIO.md)** - Gestión del servicio de Windows

## 🎯 Endpoints

### Crear Pago
```
POST /api/pagos/crear-pago
Body: { "idPedido": "123", "monto": 1500.50, "descripcion": "Venta" }
```

### Obtener QR
```
GET /api/pagos/qr/{nroInterno}
Response: Archivo BMP 300x300px
```

### Consultar Estado
```
GET /api/pagos/estado/{nroInterno}
Response: { "estado": "approved", ... }
```

### Anular Pago
```
POST /api/pagos/anular/{nroInterno}
```

## 🧪 Testing

### Modo Desarrollo

```bash
npm start
```

### Simulador de Pagos

Abrir en navegador:
```
http://localhost:3000/simular-pago.html
```

## 🔒 Seguridad

⚠️ **IMPORTANTE:**
- No subir archivos `.env` al repositorio
- Mantener credenciales de producción seguras
- Usar tokens TEST solo en desarrollo
- Configurar firewall para puerto de producción

## 📦 Estructura del Proyecto

```
MPagoBit/
├── src/
│   ├── app.js                 # Aplicación Express
│   ├── config/
│   │   └── db.js             # Configuración Oracle
│   ├── controllers/
│   │   └── pagoController.js # Lógica de negocio
│   ├── routes/
│   │   └── pagoRoutes.js     # Rutas API
│   └── service/
│       └── mercadopagoservice.js
├── server.js                  # Servidor principal
├── .env                       # Configuración (no subir)
├── package.json
├── install-service.ps1        # Instalador servicio
├── service-start.bat          # Iniciar servicio
├── service-stop.bat           # Detener servicio
└── logs/                      # Logs del servicio
```

## 🛠️ Gestión del Servicio

### Iniciar
```bash
net start MPagoBit
# o doble clic en service-start.bat
```

### Detener
```bash
net stop MPagoBit
# o doble clic en service-stop.bat
```

### Ver Estado
```bash
sc query MPagoBit
# o doble clic en service-status.bat
```

### Ver Logs
```powershell
Get-Content logs\service-output.log -Tail 50 -Wait
```

## 🐛 Troubleshooting

### Servicio no inicia
1. Revisar logs: `logs\service-error.log`
2. Verificar Oracle DB accesible
3. Validar credenciales en `.env`

### Error de conexión
1. Verificar servicio: `sc query MPagoBit`
2. Iniciar si está detenido: `net start MPagoBit`
3. Verificar puerto en firewall

### QR no se genera
- Verificar que NROINTERNO exista en BD
- Revisar permisos de carpeta `qr_generados/`

## 📄 Licencia

ISC

## 👥 Autor

Desarrollado para integración con sistemas Clarion 5.5

## 🔗 Links Útiles

- [MercadoPago Developers](https://www.mercadopago.com.ar/developers)
- [Node.js](https://nodejs.org/)
- [Oracle Instant Client](https://www.oracle.com/database/technologies/instant-client.html)

---

**Versión:** 1.0.0  
**Última actualización:** Diciembre 2025
