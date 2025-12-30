// src/controllers/pagoController.js
import { getConnection } from '../config/db.js';
import { crearPreferencia } from '../service/mercadopagoservice.js';
import QRCode from 'qrcode';
import bmp from 'bmp-js';
import { PNG } from 'pngjs';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

export const crearPago = async (req, res) => {
  console.log("📥 Recibida solicitud:", req.body);
  let conn;
  const PUBLIC_URL = process.env.PUBLIC_URL;
  try {
    // Aceptar tanto "nroInterno" como "idPedido" para compatibilidad con Clarion
    const { descripcion, monto, nroInterno, idPedido } = req.body;
    const numeroInterno = nroInterno || idPedido;
    
    if (!descripcion || !monto || !numeroInterno) {
      return res.status(400).json({ error: 'Faltan: descripcion, monto y nroInterno/idPedido' });
    }

    // Formato correcto para el SDK v2 de MercadoPago
    const preferenceData = {
      body: {
        items: [{ 
          title: descripcion, 
          quantity: 1, 
          unit_price: parseFloat(monto), 
          currency_id: 'ARS' 
        }],
        external_reference: numeroInterno,
        back_urls: {
          success: `${PUBLIC_URL}/api/pagos/retorno/success`,
          failure: `${PUBLIC_URL}/api/pagos/retorno/failure`,
          pending: `${PUBLIC_URL}/api/pagos/retorno/pending`
        },
        auto_return: 'approved',
        notification_url: `${PUBLIC_URL}/api/pagos/webhook`
      }
    };

    console.log("ðŸ“¤ Enviando a Mercado Pago:", JSON.stringify(preferenceData, null, 2));

    const respuesta = await crearPreferencia(preferenceData);
    console.log("âœ… Respuesta de Mercado Pago recibida:", respuesta.id);

    // Guardar en Oracle
    conn = await getConnection();
    console.log("💾 Preparando inserción en Oracle para NROINTERNO:", numeroInterno);

    const result = await conn.execute(
      `INSERT INTO BVIRMPAGO (
          NROINTERNO, ESTADO, JSON_SOLICITUD, JSON_RESPUESTA, ID_PEDIDO, LINK_PEDIDO, F_CREACION, F_ACTUALIZA
       ) VALUES (
          :nroInterno, 'creado', :jsonSolicitud, :jsonRespuesta, :idMercadoPago, :linkPedido, CURRENT_TIMESTAMP, NULL
       )`,
      {
        nroInterno: numeroInterno,
        jsonSolicitud: JSON.stringify(preferenceData.body),
        jsonRespuesta: JSON.stringify(respuesta),
        idMercadoPago: respuesta.id,
        linkPedido: respuesta.init_point
      }
    );

    console.log("✅ Inserción en Oracle exitosa. Filas afectadas:", result.rowsAffected);
    await conn.commit();

    res.json({ 
      nroInterno: numeroInterno,
      idPedido: respuesta.id,
      linkPedido: respuesta.init_point,
      qrUrl: `${PUBLIC_URL}/api/pagos/qr/${numeroInterno}`
    });

  } catch (error) {
    console.error("âŒ Error en crearPago:", error.message);
    console.error("Stack completo:", error);
    
    // Verificar si es error de autenticaciÃ³n
    let errorMsg = error.message;
    if (error.message && error.message.includes('UNAUTHORIZED')) {
      errorMsg = 'El ACCESS_TOKEN de Mercado Pago no es vÃ¡lido. Verifica tus credenciales en el panel de MercadoPago (Tus integraciones â†’ Credenciales).';
    }
    
    if (conn) await conn.rollback();
    res.status(500).json({ 
      error: errorMsg,
      token_type: process.env.ACCESS_TOKEN?.startsWith('TEST-') ? 'TEST' : 'PRODUCTION',
      hint: 'Para crear pagos reales, usa el ACCESS_TOKEN de producciÃ³n (APP_USR-...)'
    });
  } finally {
    if (conn) {
      await conn.close();
      console.log("ðŸ”’ ConexiÃ³n a Oracle cerrada");
    }
  }
};

export const webhook = async (req, res) => {
  let conn;
  
  try {
    console.log('ðŸ”” Webhook recibido:', JSON.stringify(req.body, null, 2));
    
    // Verificar si es una simulaciÃ³n
    const esSimulacion = req.body.__simulacion === true;
    console.log('ðŸ” Es simulaciÃ³n?', esSimulacion);
    
    if (esSimulacion) {
      // Verificar que NO estemos en producciÃ³n
      const ACCESS_TOKEN = process.env.ACCESS_TOKEN || '';
      const esProduccion = ACCESS_TOKEN.startsWith('APP-');
      
      if (esProduccion) {
        console.warn('âš ï¸ ALERTA: Intento de simulaciÃ³n en modo PRODUCCIÃ“N rechazado');
        console.warn('   Token usado:', ACCESS_TOKEN.substring(0, 15) + '...');
        return res.status(403).json({ 
          error: 'SimulaciÃ³n no permitida en producciÃ³n',
          mensaje: 'Las simulaciones solo estÃ¡n habilitadas en modo TEST. Cambie las credenciales de MercadoPago a TEST para usar el simulador.'
        });
      }
      
      // Modo simulaciÃ³n para pruebas (solo en TEST)
      console.log('ðŸ§ª Webhook en modo SIMULACIÃ“N (TEST)');
      const { __nroInterno, __estado, __payment_data } = req.body;
      
      if (!__nroInterno || !__estado) {
        return res.status(400).json({ error: 'Faltan __nroInterno o __estado en simulaciÃ³n' });
      }
      
      conn = await getConnection();
      
      // Crear JSON de pago simulado
      const pagoSimulado = __payment_data || {
        id: `SIM-${Date.now()}`,
        status: __estado,
        status_detail: 'simulacion',
        payment_type_id: 'credit_card',
        payment_method_id: 'visa',
        transaction_amount: 0,
        date_created: new Date().toISOString(),
        date_approved: __estado === 'approved' ? new Date().toISOString() : null,
        external_reference: __nroInterno,
        simulacion: true
      };
      
      const result = await conn.execute(
        `UPDATE BVIRMPAGO
         SET ESTADO = :estado,
             JSON_PAGO = :jsonPago,
             F_ACTUALIZA = CURRENT_TIMESTAMP
         WHERE NROINTERNO = :nroInterno`,
        {
          estado: __estado,
          jsonPago: JSON.stringify(pagoSimulado),
          nroInterno: __nroInterno
        }
      );
      
      await conn.commit();
      
      if (result.rowsAffected === 0) {
        console.warn(`âš ï¸ No se encontrÃ³ NROINTERNO: ${__nroInterno}`);
        return res.status(404).json({ error: 'Pedido no encontrado' });
      }
      
      console.log(`âœ… Pago SIMULADO actualizado: ${__nroInterno} â†’ ${__estado}`);
      console.log('ðŸ’³ Datos de pago guardados:', pagoSimulado);
      return res.status(200).json({ 
        mensaje: 'SimulaciÃ³n exitosa', 
        nroInterno: __nroInterno, 
        estado: __estado,
        payment_data: pagoSimulado
      });
    }
    
    // Webhook real de MercadoPago
    const paymentId = req.query['data.id'];
    if (!paymentId) return res.status(400).send('Falta payment_id');

    const payment = await fetch(
      `https://api.mercadopago.com/v1/payments/${paymentId}`,
      { headers: { Authorization: `Bearer ${process.env.ACCESS_TOKEN}` } }
    ).then(r => r.json());

    const idPedido = payment.external_reference;
    conn = await getConnection();

    const result = await conn.execute(
      `UPDATE BVIRMPAGO
       SET ESTADO = :estado,
           JSON_PAGO = :jsonPago,
           ID_PEDIDO = :paymentId,
           F_ACTUALIZA = CURRENT_TIMESTAMP
       WHERE NROINTERNO = :nroInterno`,
      {
        estado: payment.status,
        jsonPago: JSON.stringify(payment),
        paymentId: payment.id,
        nroInterno: idPedido
      }
    );

    await conn.commit();

    if (result.rowsAffected === 0) {
      console.warn(`âš ï¸ No se encontrÃ³ NROINTERNO: ${idPedido}`);
    } else {
      console.log(`âœ… Pago actualizado: ${idPedido} â†’ ${payment.status}`);
    }

    res.status(200).send();
  } catch (error) {
    console.error("âŒ Error en webhook:", error);
    if (conn) await conn.rollback();
    res.status(500).send();
  } finally {
    if (conn) await conn.close();
  }
};

// Consultar estado de un pago
export const consultarEstado = async (req, res) => {
  const { nroInterno } = req.params;
  let conn;
  
  try {
    console.log(`ðŸ” Consultando estado de NROINTERNO: ${nroInterno}`);
    
    conn = await getConnection();
    const result = await conn.execute(
      `SELECT NROINTERNO, ID_PEDIDO, ESTADO, LINK_PEDIDO, 
              TO_CHAR(F_CREACION, 'YYYY-MM-DD HH24:MI:SS') AS F_CREACION,
              TO_CHAR(F_ACTUALIZA, 'YYYY-MM-DD HH24:MI:SS') AS F_ACTUALIZA,
              JSON_PAGO
       FROM BVIRMPAGO 
       WHERE NROINTERNO = :nroInterno`,
      { nroInterno }
    );

    if (result.rows.length === 0) {
      console.warn(`âš ï¸ NROINTERNO ${nroInterno} no encontrado`);
      return res.status(404).json({ error: 'Pedido no encontrado' });
    }

    const row = result.rows[0];
    
    // Leer JSON_PAGO si existe (puede ser CLOB)
    let jsonPago = null;
    if (row[6]) {
      try {
        const jsonString = typeof row[6] === 'string' ? row[6] : await row[6].getData();
        jsonPago = JSON.parse(jsonString);
      } catch (e) {
        console.warn('âš ï¸ No se pudo parsear JSON_PAGO:', e.message);
      }
    }
    
    const pago = {
      nroInterno: row[0],
      idPedido: row[1],
      estado: row[2],
      linkPedido: row[3],
      fechaCreacion: row[4],
      fechaActualizacion: row[5],
      jsonPago: jsonPago
    };

    console.log(`âœ… Estado encontrado: ${pago.estado}`);
    res.json(pago);

  } catch (error) {
    console.error('âŒ Error consultando estado:', error);
    res.status(500).json({ error: 'Error al consultar estado', mensaje: error.message });
  } finally {
    if (conn) await conn.close();
  }
};

// Endpoints de retorno (solo UX)
export const retornoSuccess = (req, res) => 
  res.send('<h1>âœ… Pago exitoso</h1><p>Gracias por tu compra.</p>');

export const retornoFailure = (req, res) => 
  res.send('<h1>âŒ Pago fallido</h1><p>IntentÃ¡ nuevamente.</p>');

export const retornoPending = (req, res) => 
  res.send('<h1>â³ Pago pendiente</h1><p>Te avisaremos cuando se acredite.</p>');

// Generar cÃ³digo QR del link de pago
export const generarQR = async (req, res) => {
  const { nroInterno } = req.params;
  let conn;

  try {
    // Buscar el link de pago en la base de datos
    conn = await getConnection();
    
    const result = await conn.execute(
      `SELECT LINK_PEDIDO FROM BVIRMPAGO WHERE NROINTERNO = :nroInterno`,
      { nroInterno }
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Pedido no encontrado' });
    }

    const linkPedido = result.rows[0][0];

    if (!linkPedido) {
      return res.status(404).json({ error: 'Link de pago no disponible' });
    }

    // Generar QR como imagen PNG
    const qrImagePNG = await QRCode.toBuffer(linkPedido, {
      type: 'png',
      width: 300,
      margin: 2,
      errorCorrectionLevel: 'M'
    });

    // Parsear PNG
    const png = PNG.sync.read(qrImagePNG);
    
    // Convertir a BMP 24-bit sin compresiÃ³n (compatible con Clarion 5.5 y Windows 95/98)
    const width = png.width;
    const height = png.height;
    
    // Calcular tamaÃ±o de fila (debe ser mÃºltiplo de 4 bytes)
    const rowSize = Math.floor((24 * width + 31) / 32) * 4;
    const pixelDataSize = rowSize * height;
    const fileSize = 54 + pixelDataSize; // 14 (file header) + 40 (info header) + pixel data
    
    const qrImageBMP = Buffer.alloc(fileSize);
    
    // BMP File Header (14 bytes)
    qrImageBMP.write('BM', 0);                      // Signature
    qrImageBMP.writeUInt32LE(fileSize, 2);          // File size
    qrImageBMP.writeUInt16LE(0, 6);                 // Reserved 1
    qrImageBMP.writeUInt16LE(0, 8);                 // Reserved 2
    qrImageBMP.writeUInt32LE(54, 10);               // Offset to pixel data
    
    // BITMAPINFOHEADER (40 bytes) - Windows 95/98 compatible
    qrImageBMP.writeUInt32LE(40, 14);               // Header size
    qrImageBMP.writeInt32LE(width, 18);             // Width
    qrImageBMP.writeInt32LE(height, 22);            // Height (positivo = bottom-up)
    qrImageBMP.writeUInt16LE(1, 26);                // Planes (siempre 1)
    qrImageBMP.writeUInt16LE(24, 28);               // Bits per pixel (24-bit)
    qrImageBMP.writeUInt32LE(0, 30);                // Compression (0 = BI_RGB, sin compresiÃ³n)
    qrImageBMP.writeUInt32LE(pixelDataSize, 34);    // Image size
    qrImageBMP.writeInt32LE(2835, 38);              // X pixels per meter (72 DPI)
    qrImageBMP.writeInt32LE(2835, 42);              // Y pixels per meter (72 DPI)
    qrImageBMP.writeUInt32LE(0, 46);                // Colors used (0 = default)
    qrImageBMP.writeUInt32LE(0, 50);                // Important colors (0 = all)
    
    // Pixel data (formato BGR, bottom-up, con padding)
    let offset = 54;
    for (let y = height - 1; y >= 0; y--) {
      for (let x = 0; x < width; x++) {
        const i = (y * width + x) * 4; // PNG tiene 4 bytes (RGBA)
        
        // Escribir en formato BGR (BMP usa BGR en lugar de RGB)
        qrImageBMP[offset++] = png.data[i + 2]; // Blue
        qrImageBMP[offset++] = png.data[i + 1]; // Green
        qrImageBMP[offset++] = png.data[i];     // Red
        // No escribimos Alpha (canal transparente), BMP 24-bit no lo soporta
      }
      
      // Padding para alinear a mÃºltiplo de 4 bytes
      const padding = rowSize - (width * 3);
      for (let p = 0; p < padding; p++) {
        qrImageBMP[offset++] = 0;
      }
    }

    // Guardar copia en el servidor para validaciÃ³n
    const qrFolder = path.join(__dirname, '..', '..', 'qr_generados');
    if (!fs.existsSync(qrFolder)) {
      fs.mkdirSync(qrFolder, { recursive: true });
    }
    const filePath = path.join(qrFolder, `qr_pedido_${nroInterno}.bmp`);
    fs.writeFileSync(filePath, qrImageBMP);
    console.log(`âœ… QR guardado en: ${filePath}`);

    // Devolver imagen BMP
    res.setHeader('Content-Type', 'image/bmp');
    res.setHeader('Content-Disposition', `inline; filename="qr_pedido_${nroInterno}.bmp"`);
    res.send(qrImageBMP);

  } catch (error) {
    console.error('âŒ Error generando QR:', error);
    res.status(500).json({ error: 'Error generando cÃ³digo QR' });
  } finally {
    if (conn) await conn.close();
  }
};

export const anularPago = async (req, res) => {
  const { nroInterno } = req.params;
  let conn;
  try {
    console.log(`ðŸ”´ Anulando pago NROINTERNO: ${nroInterno}`);
    
    // Buscar el ID de MercadoPago en Oracle
    conn = await getConnection();
    const result = await conn.execute(
      `SELECT ID_PEDIDO, ESTADO FROM BVIRMPAGO WHERE NROINTERNO = :nroInterno`,
      { nroInterno }
    );

    if (result.rows.length === 0) {
      console.warn(`âš ï¸ NROINTERNO ${nroInterno} no encontrado`);
      return res.status(404).json({ error: 'Pedido no encontrado' });
    }

    const idMercadoPago = result.rows[0][0];
    const estadoActual = result.rows[0][1];
    
    console.log(`ðŸ“Š Estado actual: ${estadoActual}, ID MercadoPago: ${idMercadoPago}`);

    // Verificar si ya estÃ¡ anulado
    if (estadoActual === 'anulado') {
      console.warn(`âš ï¸ El pago ya estaba anulado`);
      return res.status(400).json({ error: 'El pago ya estÃ¡ anulado' });
    }

    // Llamar a MercadoPago para desactivar la preferencia
    const ACCESS_TOKEN = process.env.ACCESS_TOKEN;
    console.log('ðŸ“¡ Llamando a MercadoPago para desactivar preferencia...');
    
    const response = await fetch(`https://api.mercadopago.com/checkout/preferences/${idMercadoPago}`, {
      method: 'PUT',
      headers: {
        'Authorization': `Bearer ${ACCESS_TOKEN}`,
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({ status: 'inactive' })
    });

    if (!response.ok) {
      const errorData = await response.json();
      console.error('âŒ Error al anular en MercadoPago:', errorData);
      return res.status(500).json({ error: 'Error al anular el pago en MercadoPago', details: errorData });
    }

    console.log('âœ… MercadoPago: Preferencia desactivada');
    console.log('ðŸ’¾ Actualizando estado en Oracle...');

    // Actualizar estado en Oracle
    const updateResult = await conn.execute(
      `UPDATE BVIRMPAGO 
       SET ESTADO = :nuevoEstado, F_ACTUALIZA = CURRENT_TIMESTAMP 
       WHERE NROINTERNO = :nroInterno`,
      { 
        nuevoEstado: 'anulado',
        nroInterno: nroInterno 
      }
    );
    
    console.log(`ðŸ“ Filas actualizadas: ${updateResult.rowsAffected}`);
    
    await conn.commit();
    console.log('âœ… Commit exitoso');

    console.log(`âœ… Pago anulado: NROINTERNO=${nroInterno}, ID_PEDIDO=${idMercadoPago}`);
    res.json({ 
      mensaje: 'Pago anulado exitosamente',
      nroInterno,
      idMercadoPago,
      estadoAnterior: estadoActual,
      filasActualizadas: updateResult.rowsAffected
    });

  } catch (error) {
    console.error('âŒ Error anulando pago:', error);
    if (conn) {
      try {
        await conn.rollback();
        console.log('ðŸ”„ Rollback ejecutado');
      } catch (rbError) {
        console.error('âŒ Error en rollback:', rbError);
      }
    }
    res.status(500).json({ error: 'Error al anular el pago', mensaje: error.message });
  } finally {
    if (conn) {
      await conn.close();
    }
  }
};

