import sql from 'mssql';

const config = {
  server: process.env.DB_SERVER || 'localhost',
  port: parseInt(process.env.DB_PORT || '1433', 10),
  database: process.env.DB_NAME || process.env.DB_DATABASE || 'ThreatTraceDB',
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  connectionTimeout: 15000,
  requestTimeout: 15000,
  options: {
    encrypt: process.env.DB_ENCRYPT !== 'false',
    trustServerCertificate:
      (process.env.DB_TRUST_CERT ?? process.env.DB_TRUST_SERVER_CERT) !== 'false',
  },
  pool: {
    max: 10,
    min: 0,
    idleTimeoutMillis: 30000,
  },
};

let poolPromise = null;

/**
 * Returns a shared SQL Server connection pool.
 */
export async function getPool() {
  if (!process.env.DB_SERVER || !process.env.DB_USER || !process.env.DB_PASSWORD) {
    throw new Error(
      'SQL Server environment variables (DB_SERVER, DB_USER, DB_PASSWORD) are missing in environment variables (.env.local locally or Project Settings on Vercel).'
    );
  }
  if (!poolPromise) {
    poolPromise = sql.connect(config).catch((err) => {
      poolPromise = null;
      throw err;
    });
  }
  return poolPromise;
}

/**
 * Executes a parameterized T-SQL query against ThreatTraceDB.
 * @param {string} queryText - T-SQL query with @param placeholders
 * @param {Record<string, any>} params - Key-value map of parameters
 */
export async function query(queryText, params = {}) {
  const pool = await getPool();
  const request = pool.request();
  for (const [key, value] of Object.entries(params)) {
    request.input(key, value);
  }
  return request.query(queryText);
}

export { sql };
