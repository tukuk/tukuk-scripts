/**
 * T Chat Media Optimizer & Orphan Cleanup Script
 * Scans chat-media directory and removes orphaned files not linked in chat.json.
 */
const fs = require('fs');
const path = require('path');

const DATA_FILE = path.join(__dirname, '..', 'data', 'chat.json');
const MEDIA_DIR = path.join(__dirname, '..', 'data', 'chat-media');

console.log('====================================');
console.log('🧹 T CHAT MEDIA OPTIMIZER');
console.log('====================================');

try {
  if (!fs.existsSync(DATA_FILE) || !fs.existsSync(MEDIA_DIR)) {
    console.log('ℹ️ Database or media directory not found. Nothing to optimize.');
    process.exit(0);
  }

  const raw = fs.readFileSync(DATA_FILE, 'utf8');
  const data = JSON.parse(raw);
  const rooms = data.rooms || {};

  // Collect all referenced media filenames from messages
  const referencedFiles = new Set();
  for (const [roomId, msgs] of Object.entries(rooms)) {
    if (!Array.isArray(msgs)) continue;
    for (const m of msgs) {
      if (m.media) {
        const base = path.basename(m.media);
        referencedFiles.add(base);
      }
    }
  }

  const diskFiles = fs.readdirSync(MEDIA_DIR);
  let removedCount = 0;
  let savedBytes = 0;

  for (const file of diskFiles) {
    if (!referencedFiles.has(file)) {
      const filePath = path.join(MEDIA_DIR, file);
      try {
        const stat = fs.statSync(filePath);
        savedBytes += stat.size;
        fs.unlinkSync(filePath);
        removedCount++;
      } catch {}
    }
  }

  console.log(`🗑️ Removed ${removedCount} orphaned media files.`);
  console.log(`💾 Freed up ${Math.round(savedBytes / 1024 / 1024 * 100) / 100} MB of disk space.`);
  console.log('====================================');
  console.log('✨ Media optimization completed successfully.');
} catch (err) {
  console.error('✗ Optimization error:', err.message);
  process.exit(1);
}
