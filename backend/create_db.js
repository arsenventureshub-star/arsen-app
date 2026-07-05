const { Pool } = require('pg');
const fs = require('fs');
const path = require('path');

const envPath = path.resolve(__dirname, '.env');
if (!fs.existsSync(envPath)) {
  console.error('.env file not found');
  process.exit(1);
}
const env = fs.readFileSync(envPath, 'utf8')
  .split(/\r?\n/)
  .filter(Boolean)
  .reduce((acc, line) => {
    const [key, ...rest] = line.split('=');
    acc[key.trim()] = rest.join('=').trim();
    return acc;
  }, {});

const pool = new Pool({
  host: env.PGHOST || 'localhost',
  port: parseInt(env.PGPORT || '5432', 10),
  database: 'postgres',
  user: env.PGUSER,
  password: env.PGPASSWORD,
});

const dbName = env.PGDATABASE || 'fantansia';
(async () => {
  try {
    const res = await pool.query(`SELECT 1 FROM pg_database WHERE datname = $1`, [dbName]);
    if (res.rowCount > 0) {
      console.log(`Database '${dbName}' already exists.`);
    } else {
      await pool.query(`CREATE DATABASE ${dbName}`);
      console.log(`Database '${dbName}' created successfully.`);
    }
  } catch (err) {
    console.error('Failed to create database:', err.message || err);
    process.exit(1);
  } finally {
    await pool.end();
  }
})();
