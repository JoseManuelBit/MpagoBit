# 🔧 Configuración del ACCESS_TOKEN de Mercado Pago

## ⚠️ Error Actual

Si ves el error: **"At least one policy returned UNAUTHORIZED"**, significa que tu ACCESS_TOKEN no es válido.

## 📝 Cómo Obtener tu ACCESS_TOKEN

### Paso 1: Crear una cuenta de Mercado Pago (si no tienes)
1. Ve a [Mercado Pago](https://www.mercadopago.com.ar/)
2. Crea una cuenta o inicia sesión

### Paso 2: Acceder al Panel de Desarrolladores
1. Ve a [Mercado Pago Developers](https://www.mercadopago.com.ar/developers/panel)
2. Inicia sesión con tu cuenta

### Paso 3: Crear una Aplicación
1. Haz clic en **"Tus aplicaciones"** en el menú izquierdo
2. Haz clic en **"Crear aplicación"**
3. Completa los datos:
   - **Nombre de la aplicación:** Ej: "Sistema de Pagos"
   - **¿Qué producto va a integrar?:** Checkout Pro
   - **Modelo de integración:** Online (preferido)
4. Haz clic en **"Crear aplicación"**

### Paso 4: Obtener las Credenciales

Una vez creada la aplicación, verás:

#### 🔑 Credenciales de Prueba (Para desarrollo)
```
Public Key: TEST-xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
Access Token: TEST-2577330990207538-101416-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx-xxxxxxxxxx
```

#### 🔐 Credenciales de Producción (Para cuando vayas a producción)
```
Public Key: APP-xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
Access Token: APP-2577330990207538-101416-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx-xxxxxxxxxx
```

### Paso 5: Configurar en tu Aplicación

1. Abre el archivo `.env` en la raíz del proyecto
2. Busca la línea que dice `ACCESS_TOKEN=`
3. Reemplaza el valor con tu Access Token:

**Para Pruebas (Desarrollo):**
```env
ACCESS_TOKEN=TEST-2577330990207538-101416-tu_token_aqui-xxxxxxxxxx
```

**Para Producción:**
```env
ACCESS_TOKEN=APP-2577330990207538-101416-tu_token_aqui-xxxxxxxxxx
```

### Paso 6: Reiniciar el Servidor

1. Detén el servidor (Ctrl+C en la terminal)
2. Vuelve a ejecutar:
```bash
npm start
```

---

## ✅ Verificar que Funciona

Prueba el ejemplo HTML:

1. Abre `ejemplo-crear-pago.html` en tu navegador
2. Completa el formulario
3. Si todo está bien, recibirás un link de pago de Mercado Pago

---

## 🧪 Modo de Prueba vs Producción

### Modo de Prueba (TEST)
- ✅ No se cobran pagos reales
- ✅ Puedes usar tarjetas de prueba
- ✅ Ideal para desarrollo
- 🔗 [Tarjetas de Prueba](https://www.mercadopago.com.ar/developers/es/docs/checkout-pro/additional-content/test-cards)

### Modo de Producción (APP)
- 💰 Los pagos son reales
- 💳 Se cobran comisiones de Mercado Pago
- ⚠️ Solo activar cuando la aplicación esté lista

---

## 🐛 Solución de Problemas

### Error: "UNAUTHORIZED"
- ❌ El ACCESS_TOKEN no es válido
- ✅ Verifica que copiaste correctamente el token
- ✅ Asegúrate de no tener espacios extras
- ✅ El token debe empezar con `TEST-` o `APP-`

### Error: "Invalid token"
- ❌ El token expiró o fue revocado
- ✅ Genera un nuevo token desde el panel de desarrolladores

### Error: "Connection refused"
- ❌ El servidor no está corriendo
- ✅ Ejecuta `npm start`

---

## 📚 Documentación Oficial

- [Guía de Inicio - Mercado Pago](https://www.mercadopago.com.ar/developers/es/docs)
- [Checkout Pro](https://www.mercadopago.com.ar/developers/es/docs/checkout-pro/landing)
- [Credenciales](https://www.mercadopago.com.ar/developers/es/docs/credentials)

---

## 🔒 Seguridad

⚠️ **NUNCA** compartas tu ACCESS_TOKEN de producción

- ❌ No lo subas a GitHub/GitLab
- ❌ No lo incluyas en código del cliente
- ✅ Manténlo siempre en el archivo `.env`
- ✅ Agrega `.env` a tu `.gitignore`

---

¿Necesitas ayuda? Revisa la [documentación oficial](https://www.mercadopago.com.ar/developers/es/support) de Mercado Pago.
