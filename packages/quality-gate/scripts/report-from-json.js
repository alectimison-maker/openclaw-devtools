#!/usr/bin/env node
const fs = require('fs');

const args = process.argv.slice(2);
const file = args.find(a => !a.startsWith('--'));
const markdown = args.includes('--md');
const summaryOnly = args.includes('--summary-only');
if (!file) {
  console.error('Usage: node scripts/report-from-json.js <lint-result.json> [--md]');
  process.exit(1);
}

const data = JSON.parse(fs.readFileSync(file, 'utf8'));

if (data.ok) {
  if (summaryOnly) {
    console.log('PASS high=0 medium=0 low=0 missing=0');
  } else if (markdown) {
    console.log('## Prompt quality\n\n✅ PASS');
  } else {
    console.log('✅ Prompt quality: PASS');
  }
  process.exit(0);
}

const byLevel = data.failed.reduce((acc, cur) => {
  acc[cur.level] = (acc[cur.level] || 0) + 1;
  return acc;
}, {});

if (summaryOnly) {
  console.log(
    `FAIL high=${byLevel.high || 0} medium=${byLevel.medium || 0} low=${byLevel.low || 0} missing=${data.failed.length}`
  );
} else if (markdown) {
  console.log('## Prompt quality\n\n⚠️ FAIL');
  console.log('');
  console.log(`- high: ${byLevel.high || 0}`);
  console.log(`- medium: ${byLevel.medium || 0}`);
  console.log(`- low: ${byLevel.low || 0}`);
  console.log(`- missing sections: ${data.failed.map(i => i.id).join(', ')}`);
} else {
  console.log('⚠️ Prompt quality: FAIL');
  console.log(`- high: ${byLevel.high || 0}`);
  console.log(`- medium: ${byLevel.medium || 0}`);
  console.log(`- low: ${byLevel.low || 0}`);
  console.log('- missing sections: ' + data.failed.map(i => i.id).join(', '));
}
