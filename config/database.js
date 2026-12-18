const sql = require('mssql');

let pool;

function databaseConfig() {
  return {
    server: process.env.DB_SERVER || 'localhost',
    port: Number(process.env.DB_PORT) || 1433,
    database: process.env.DB_NAME || 'ViecGanTest',
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    options: {
      encrypt: process.env.DB_ENCRYPT === 'true',
      trustServerCertificate: process.env.DB_TRUST_SERVER_CERTIFICATE !== 'false',
      instanceName: process.env.DB_INSTANCE || undefined
    },
    pool: { max: 10, min: 0, idleTimeoutMillis: 30000 }
  };
}

async function getPool() {
  if (!pool) {
    pool = await sql.connect(databaseConfig());
  }
  return pool;
}

module.exports = { sql, databaseConfig, getPool };
