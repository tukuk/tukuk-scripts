/**
 * T Chat Cloudflare Deployment Script
 * Deploys the worker and static assets to Cloudflare Workers / Edge with retry logic.
 * Usage: node scripts/cf-deploy.js
 */
const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');

const envPath = path.join(__dirname, '..', '.env');
if (fs.existsSync(envPath)) {
  const lines = fs.readFileSync(envPath, 'utf8').split('\n');
  for (const line of lines) {
    const m = line.match(/^([A-Za-z0-9_]+)=(.*)$/);
    if (m && !process.env[m[1]]) {
      process.env[m[1]] = m[2].trim();
    }
  }
}

console.log('====================================');
console.log('☁️ Memulakan penyebaran ke Cloudflare...');
console.log('====================================');

try {
  console.log('1. Menyemak sintaks dan persediaan aset statik...');
  execSync('node scripts/check-syntax.js', { stdio: 'inherit', env: process.env });

  console.log('\n2. Menjalankan Cloudflare Deploy (dengan sistem cuba semula)...');
  let success = false;
  let attempts = 0;
  const maxAttempts = 3;

  while (!success && attempts < maxAttempts) {
    attempts++;
    try {
      execSync('npx wrangler deploy', { stdio: 'inherit', env: process.env });
      success = true;
    } catch (err) {
      console.warn(`⚠️ Percubaan ${attempts}/${maxAttempts} mengalami gangguan sambungan. Mencuba semula dalam 3 saat...`);
      if (attempts >= maxAttempts) throw err;
      const start = Date.now();
      while (Date.now() - start < 3000);
    }
  }

  console.log('\n✅ Penyebaran ke Cloudflare BERJAYA!');
} catch (err) {
  console.error('\n✗ Ralat semasa penyebaran Cloudflare.');
  if (err.message) console.error(err.message);
  process.exit(1);
}
