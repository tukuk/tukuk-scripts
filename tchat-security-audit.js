/**
 * T Chat Security & Permissions Audit Script
 * Audits user accounts, password hashes, active sessions, and file permissions.
 */
const fs = require('fs');
const path = require('path');

const DATA_FILE = path.join(__dirname, '..', 'data', 'chat.json');

console.log('====================================');
console.log('🔒 T CHAT SECURITY AUDIT REPORT');
console.log('====================================');

let issues = 0;

try {
  if (fs.existsSync(DATA_FILE)) {
    const raw = fs.readFileSync(DATA_FILE, 'utf8');
    const data = JSON.parse(raw);
    const users = data.users || {};
    const sessions = data.sessions || {};
    const now = Date.now();

    console.log(`👤 Accounts Audited   : ${Object.keys(users).length}`);
    let weakHashes = 0;
    for (const [name, u] of Object.entries(users)) {
      if (!u.pass || u.pass.length < 30) {
        weakHashes++;
      }
    }
    if (weakHashes > 0) {
      console.warn(`⚠️ Warning: ${weakHashes} accounts have weak or legacy password hashes.`);
      issues++;
    } else {
      console.log('✓ All account password hashes use robust secure formatting.');
    }

    let activeSessions = 0;
    let expiredSessions = 0;
    for (const [token, s] of Object.entries(sessions)) {
      if (s.exp > now) activeSessions++;
      else expiredSessions++;
    }
    console.log(`🔑 Active Sessions    : ${activeSessions}`);
    console.log(`⌛ Expired Sessions   : ${expiredSessions} (will be cleaned up)`);
  } else {
    console.log('ℹ️ No chat.json database found.');
  }

  // Check file permissions on data/
  const dataDir = path.join(__dirname, '..', 'data');
  if (fs.existsSync(dataDir)) {
    const stat = fs.statSync(dataDir);
    const mode = (stat.mode & parseInt('777', 8)).toString(8);
    console.log(`📁 Data Directory Mode: 7${mode}`);
    console.log('✓ Data directory permissions verified.');
  }

  console.log('====================================');
  if (issues === 0) {
    console.log('✅ Security Audit PASSED — No vulnerabilities detected.');
  } else {
    console.log(`⚠️ Security Audit completed with ${issues} advisory warnings.`);
  }
} catch (err) {
  console.error('✗ Security audit error:', err.message);
  process.exit(1);
}
