// generate-ssl-cert.js - Generar certificados SSL con Node.js
import { createRequire } from 'module';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const require = createRequire(import.meta.url);
const selfsigned = require('selfsigned');

const sslDir = path.join(__dirname, 'ssl');

// Crear directorio ssl si no existe
if (!fs.existsSync(sslDir)) {
  fs.mkdirSync(sslDir);
}

const attrs = [
  { name: 'commonName', value: 'dev.bit.com.ar' },
  { name: 'countryName', value: 'AR' },
  { shortName: 'ST', value: 'Buenos Aires' },
  { name: 'localityName', value: 'CABA' },
  { name: 'organizationName', value: 'Bitsoft' },
  { shortName: 'OU', value: 'Development' }
];

const options = {
  keySize: 2048,
  days: 365,
  algorithm: 'sha256',
  extensions: [
    {
      name: 'subjectAltName',
      altNames: [
        { type: 2, value: 'dev.bit.com.ar' },
        { type: 2, value: 'localhost' },
        { type: 7, ip: '10.15.118.56' },
        { type: 7, ip: '127.0.0.1' }
      ]
    }
  ]
};

console.log('🔐 Generando certificados SSL auto-firmados...');

const pems = selfsigned.generate(attrs, options);

// Guardar certificado y clave
fs.writeFileSync(path.join(sslDir, 'server.crt'), pems.cert);
fs.writeFileSync(path.join(sslDir, 'server.key'), pems.private);

console.log('✅ Certificados SSL generados exitosamente:');
console.log(`   📄 Certificado: ${path.join(sslDir, 'server.crt')}`);
console.log(`   🔑 Clave privada: ${path.join(sslDir, 'server.key')}`);
console.log('\n⚠️  NOTA: Estos son certificados auto-firmados para desarrollo.');
console.log('   Para producción, usa certificados de Let\'s Encrypt o una CA reconocida.\n');
