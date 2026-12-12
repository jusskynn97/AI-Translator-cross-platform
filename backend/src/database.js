import { readFileSync } from 'node:fs';
import pg from 'pg';

function databaseOptions() {
  const value = process.env.SUPABASE_DEV_DATABASE_URL;
  try {
    const url = new URL(value);
    if (
      !['postgres:', 'postgresql:'].includes(url.protocol) ||
      !url.username || !url.password || !url.hostname || url.pathname.length < 2
    ) {
      throw new Error();
    }
    return {
      host: url.hostname,
      port: url.port ? Number(url.port) : 5432,
      user: decodeURIComponent(url.username),
      password: decodeURIComponent(url.password),
      database: decodeURIComponent(url.pathname.slice(1)),
      ssl: {
        ca: readFileSync(new URL('../certs/supabase-root.crt', import.meta.url)),
        rejectUnauthorized: true,
      },
      connectionTimeoutMillis: 5000,
      query_timeout: 5000,
      max: 4,
    };
  } catch {
    throw new Error('Set a valid SUPABASE_DEV_DATABASE_URL and check the Supabase CA file.');
  }
}

export const pool = new pg.Pool(databaseOptions());
pool.on('error', () => console.error('An idle database connection failed.'));
