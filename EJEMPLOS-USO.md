# Ejemplos de Uso de la API de Pagos

## 📋 Endpoint: Crear Link de Pago

**URL:** `POST https://10.15.118.56:3000/api/pagos/crear-pago`

**Headers:**
```
Content-Type: application/json
```

**Body (JSON):**
```json
{
  "descripcion": "Descripción del producto/servicio",
  "monto": 1500.50,
  "idPedido": "PEDIDO-123"
}
```

**Respuesta Exitosa:**
```json
{
  "init_point": "https://www.mercadopago.com.ar/checkout/v1/redirect?pref_id=xxx"
}
```

---

## 🔧 Ejemplos de Implementación

### 1️⃣ JavaScript / Node.js

```javascript
// Usando fetch (nativo en Node.js 18+)
async function crearLinkPago() {
  try {
    const response = await fetch('https://10.15.118.56:3000/api/pagos/crear-pago', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({
        descripcion: 'Producto Premium',
        monto: 2500,
        idPedido: 'ORD-2025-001'
      })
    });

    const data = await response.json();
    
    if (response.ok) {
      console.log('✅ Link de pago:', data.init_point);
      // Redirigir al usuario
      window.location.href = data.init_point;
    } else {
      console.error('❌ Error:', data.error);
    }
  } catch (error) {
    console.error('❌ Error de conexión:', error);
  }
}

// Ejecutar
crearLinkPago();
```

### 2️⃣ JavaScript / jQuery

```javascript
$.ajax({
  url: 'https://10.15.118.56:3000/api/pagos/crear-pago',
  type: 'POST',
  contentType: 'application/json',
  data: JSON.stringify({
    descripcion: 'Suscripción Mensual',
    monto: 1999.99,
    idPedido: 'SUB-2025-045'
  }),
  success: function(response) {
    console.log('✅ Link creado:', response.init_point);
    // Abrir en nueva pestaña
    window.open(response.init_point, '_blank');
  },
  error: function(xhr) {
    console.error('❌ Error:', xhr.responseJSON.error);
  }
});
```

### 3️⃣ Python

```python
import requests
import json

def crear_link_pago():
    url = 'https://10.15.118.56:3000/api/pagos/crear-pago'
    
    payload = {
        'descripcion': 'Curso de programación',
        'monto': 5000,
        'idPedido': 'CURSO-2025-123'
    }
    
    headers = {
        'Content-Type': 'application/json'
    }
    
    try:
        # Si tienes certificado auto-firmado, usa verify=False
        response = requests.post(url, json=payload, headers=headers, verify=False)
        
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Link de pago: {data['init_point']}")
            return data['init_point']
        else:
            print(f"❌ Error: {response.json()['error']}")
            return None
            
    except Exception as e:
        print(f"❌ Error de conexión: {str(e)}")
        return None

# Ejecutar
link = crear_link_pago()
```

### 4️⃣ C# / .NET

```csharp
using System;
using System.Net.Http;
using System.Text;
using System.Text.Json;
using System.Threading.Tasks;

public class PagoService
{
    private static readonly HttpClient client = new HttpClient();
    
    public async Task<string> CrearLinkPago()
    {
        var url = "https://10.15.118.56:3000/api/pagos/crear-pago";
        
        var payload = new
        {
            descripcion = "Licencia de Software",
            monto = 12500.00,
            idPedido = "LIC-2025-789"
        };
        
        var json = JsonSerializer.Serialize(payload);
        var content = new StringContent(json, Encoding.UTF8, "application/json");
        
        try
        {
            var response = await client.PostAsync(url, content);
            var responseString = await response.Content.ReadAsStringAsync();
            
            if (response.IsSuccessStatusCode)
            {
                var result = JsonSerializer.Deserialize<JsonElement>(responseString);
                var initPoint = result.GetProperty("init_point").GetString();
                Console.WriteLine($"✅ Link de pago: {initPoint}");
                return initPoint;
            }
            else
            {
                Console.WriteLine($"❌ Error: {responseString}");
                return null;
            }
        }
        catch (Exception ex)
        {
            Console.WriteLine($"❌ Error de conexión: {ex.Message}");
            return null;
        }
    }
}
```

### 5️⃣ PHP

```php
<?php

function crearLinkPago() {
    $url = 'https://10.15.118.56:3000/api/pagos/crear-pago';
    
    $data = array(
        'descripcion' => 'Membresía Premium',
        'monto' => 3500,
        'idPedido' => 'MEM-2025-456'
    );
    
    $options = array(
        'http' => array(
            'header'  => "Content-Type: application/json\r\n",
            'method'  => 'POST',
            'content' => json_encode($data),
        ),
        'ssl' => array(
            'verify_peer' => false,
            'verify_peer_name' => false,
        )
    );
    
    $context  = stream_context_create($options);
    $result = file_get_contents($url, false, $context);
    
    if ($result === FALSE) {
        echo "❌ Error de conexión\n";
        return null;
    }
    
    $response = json_decode($result);
    
    if (isset($response->init_point)) {
        echo "✅ Link de pago: " . $response->init_point . "\n";
        return $response->init_point;
    } else {
        echo "❌ Error: " . $response->error . "\n";
        return null;
    }
}

// Ejecutar
$link = crearLinkPago();

// Redirigir al usuario
if ($link) {
    header("Location: " . $link);
    exit();
}
?>
```

### 6️⃣ cURL (Línea de comandos)

```bash
# Linux/Mac (con certificado auto-firmado)
curl -k -X POST https://10.15.118.56:3000/api/pagos/crear-pago \
  -H "Content-Type: application/json" \
  -d '{
    "descripcion": "Producto de prueba",
    "monto": 999.99,
    "idPedido": "TEST-001"
  }'

# Windows PowerShell
Invoke-RestMethod -Uri "https://10.15.118.56:3000/api/pagos/crear-pago" `
  -Method POST `
  -ContentType "application/json" `
  -Body '{"descripcion":"Producto de prueba","monto":999.99,"idPedido":"TEST-001"}' `
  -SkipCertificateCheck
```

---

## 🎯 Flujo Completo de Uso

1. **Tu aplicación** llama al endpoint `/api/pagos/crear-pago`
2. **El servidor** crea la preferencia en Mercado Pago
3. **El servidor** guarda la información en Oracle
4. **Recibes** el `init_point` (link de pago)
5. **Rediriges** al usuario al `init_point`
6. **El usuario** completa el pago en Mercado Pago
7. **Mercado Pago** notifica a tu servidor vía webhook
8. **Tu servidor** actualiza el estado en Oracle
9. **El usuario** regresa a tu sitio (success/failure/pending)

---

## 📝 Notas Importantes

### Certificado SSL Auto-firmado
Si estás usando el certificado auto-firmado (desarrollo), necesitas:

- **JavaScript/Browser:** El usuario debe aceptar el certificado en el navegador
- **Node.js:** Usar `process.env.NODE_TLS_REJECT_UNAUTHORIZED = '0'` (solo desarrollo)
- **Python:** `verify=False` en requests
- **cURL:** Flag `-k` o `--insecure`
- **PowerShell:** `-SkipCertificateCheck`

### Producción
Para producción, reemplaza el certificado auto-firmado con uno válido de Let's Encrypt.

---

## 🧪 Probar Ahora

Abre el archivo `ejemplo-crear-pago.html` en tu navegador para probar la integración visualmente.
