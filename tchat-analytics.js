/**
 * T Chat Analytics & Statistics Script
 * Reports message volume, active rooms, media attachments, and user growth.
 */
const fs = require('fs');
const path = require('path');

const DATA_FILE = path.join(__dirname, '..', 'data', 'chat.json');
const MEDIA_DIR = path.join(__dirname, '..', 'data', 'chat-media');

console.log('====================================');
console.log('📊 T CHAT ANALYTICS & STATS REPORT');
console.log('====================================');

try {
  if (!fs.existsSync(DATA_FILE)) {
    console.log('ℹ️ No chat.json database found yet.');
    process.exit(0);
  }

  const raw = fs.readFileSync(DATA_FILE, 'utf8');
  const data = JSON.parse(raw);

  const users = data.users || {};
  const sessions = data.sessions || {};
  const rooms = data.rooms || {};
  const messages = data.messages || {};

  console.log(`👤 Total Registered Users : ${Object.keys(users).length}`);
  console.log(`🔑 Active Sessions        : ${Object.keys(sessions).length}`);
  console.log(`💬 Total Chat Rooms       : ${Object.keys(rooms).length}`);

  let totalMessages = 0;
  for (const [roomId, msgs] of Object.entries(rooms)) {
    const count = Array.isArray(msgs) ? msgs.length : 0;
    totalMessages += count;
    console.log(`   - Room "${roomId}": ${count} messages`);
  }

  console.log(`📨 Total Messages Recorded: ${totalMessages}`);

  if (fs.existsSync(MEDIA_DIR)) {
    const files = fs.readdirSync(MEDIA_DIR);
    let totalSize = 0;
    for (const f of files) {
      try {
        const st = fs.statSync(path.join(MEDIA_DIR, f));
        totalSize += st.size;
      } catch {}
    }
    console.log(`📁 Stored Media Files     : ${files.length} files (${Math.round(totalSize / 1024 / 1024 * 100) / 100} MB)`);
  }

  console.log('====================================');
  console.log('✨ Analytics report completed successfully.');
} catch (err) {
  console.error('✗ Analytics error:', err.message);
  process.exit(1);
}
