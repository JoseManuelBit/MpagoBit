// server.js
import app from './src/app.js';
import https from 'https';
import http from 'http';
import fs from 'fs';
import dotenv from 'dotenv';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

dotenv.config({ path: path.resolve(__dirname, '.env') });

const PORT = process.env.SERVER_PORT || 3000;
const HOST = process.env.SERVER_HOST || '0.0.0.0';
const USE_HTTPS = process.env.USE_HTTPS === 'true';
const SSL_PFX_PATH = process.env.SSL_PFX_PATH || '';
const SSL_PFX_PASSPHRASE = process.env.SSL_PFX_PASSPHRASE || '';

// Verificar si existen los certificados SSL
const sslKeyPath = path.join(__dirname, 'ssl', 'server.key');
const sslCertPath = path.join(__dirname, 'ssl', 'server.crt');
const hasSSL = fs.existsSync(sslKeyPath) && fs.existsSync(sslCertPath);
const pfxPath = SSL_PFX_PATH
  ? (path.isAbsolute(SSL_PFX_PATH) ? SSL_PFX_PATH : path.join(__dirname, SSL_PFX_PATH))
  : path.join(__dirname, 'cert', 'dev.bit.com.ar.pfx');
const hasPfx = fs.existsSync(pfxPath);

let server;
let isHttpsRuntime = false;

if (USE_HTTPS && (hasPfx || hasSSL)) {
  try {
    let httpsOptions;

    if (hasPfx) {
      httpsOptions = {
        pfx: fs.readFileSync(pfxPath),
        passphrase: SSL_PFX_PASSPHRASE || undefined
      };
      console.log(`🔐 Certificado PFX cargado: ${pfxPath}`);
    } else {
      httpsOptions = {
        key: fs.readFileSync(sslKeyPath),
        cert: fs.readFileSync(sslCertPath)
      };
      console.log('🔐 Certificado PEM cargado desde carpeta ssl');
    }

    server = https.createServer(httpsOptions, app);
    isHttpsRuntime = true;
    console.log('🔒 Modo HTTPS activado');
  } catch (error) {
    console.error('❌ Error cargando certificado HTTPS:', error.message);
    console.warn('⚠️  Se inicia en HTTP por fallback');
    server = http.createServer(app);
    isHttpsRuntime = false;
  }
} else {
  // Servidor HTTP estándar
  server = http.createServer(app);
  isHttpsRuntime = false;
  console.log('📡 Modo HTTP (no seguro)');
  
  if (USE_HTTPS && !hasPfx && !hasSSL) {
    console.warn('⚠️  USE_HTTPS está activado pero no se encontró certificado (PFX/PEM)');
    console.warn('   Configura SSL_PFX_PATH o usa ssl/server.crt + ssl/server.key');
  }
}

server.listen(PORT, HOST, () => {
  const protocol = isHttpsRuntime ? 'https' : 'http';
  console.log(`🚀 Servidor corriendo en ${process.env.PUBLIC_URL}`);
  console.log(`📡 Escuchando en ${protocol}://${HOST}:${PORT}`);
  
  // Mantener el proceso vivo
  setInterval(() => {
    // Heartbeat cada 30 segundos
  }, 30000);
});

// Manejo de errores
server.on('error', (error) => {
  console.error('❌ Error del servidor:', error.message);
  if (error.code === 'EADDRINUSE') {
    console.error(`   El puerto ${PORT} ya está en uso`);
    process.exit(1);
  }
});

// Evitar que el proceso se cierre inesperadamente
process.on('uncaughtException', (error) => {
  console.error('❌ Excepción no capturada:', error);
  // No cerrar el servidor, solo loguear
});

process.on('unhandledRejection', (reason, promise) => {
  console.error('❌ Promesa rechazada no manejada:', reason);
  // No cerrar el servidor, solo loguear
});