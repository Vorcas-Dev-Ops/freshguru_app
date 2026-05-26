const { Pool } = require('pg');
require('dotenv').config();

const pool = new Pool({
  connectionString: process.env.DATABASE_URL
});

async function enable() {
  try {
    console.log('Enabling uuid-ossp extension...');
    await pool.query('CREATE EXTENSION IF NOT EXISTS "uuid-ossp";');
    console.log('Extension enabled successfully!');
    await pool.end();
  } catch (err) {
    console.error('Error enabling extension:', err);
    process.exit(1);
  }
}

enable();
