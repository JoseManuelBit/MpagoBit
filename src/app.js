// src/app.js
import express from 'express';
import pagoRoutes from './routes/pagoRoutes.js';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const app = express();
app.use(express.json());

// Bloquear acceso a simulador en producción
app.use((req, res, next) => {
  const ACCESS_TOKEN = process.env.ACCESS_TOKEN || '';
  const esProduccion = ACCESS_TOKEN.startsWith('APP-');
  
  if (esProduccion && req.path === '/simular-pago.html') {
    console.warn('⚠️ ALERTA: Intento de acceso a simulador en PRODUCCIÓN bloqueado');
    console.warn('   IP:', req.ip);
    console.warn('   URL:', req.originalUrl);
    return res.status(404).send('<!DOCTYPE html><html><head><title>No encontrado</title></head><body><h1>404 - Página no encontrada</h1><p>El recurso solicitado no está disponible en producción.</p></body></html>');
  }
  next();
});

// Servir archivos estáticos desde la raíz del proyecto
app.use(express.static(path.join(__dirname, '..')));

app.use('/api/pagos', pagoRoutes);

// Ruta de salud
app.get('/health', (req, res) => {
  res.json({ status: 'OK', public_url: process.env.PUBLIC_URL });
});

export default app;