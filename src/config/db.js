// src/config/db.js
import oracledb from 'oracledb';

// Activar modo Thick (necesario para Oracle Instant Client)
oracledb.initOracleClient({ libDir: 'C:\\oracle\\instantclient_21_13' });

let pool;

export async function initializeDB() {
  if (!pool) {
    pool = await oracledb.createPool({
      user: process.env.DB_USER,
      password: process.env.DB_PASSWORD,
      connectString: process.env.DB_CONNECT_STRING,
      poolMin: 2,
      poolMax: 10,
      poolIncrement: 1
    });
    console.log('✅ Pool de Oracle inicializado');
  }
  return pool;
}

export async function getConnection() {
  if (!pool) {
    await initializeDB();
  }
  return await pool.getConnection();
}