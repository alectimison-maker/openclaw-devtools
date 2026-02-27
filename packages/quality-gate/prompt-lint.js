#!/usr/bin/env node
const fs = require('fs');
const path = require('path');

const args = process.argv.slice(2);
if (!args.length) {
  console.error('Usage: node prompt-lint.js <prompt-file> [--json] [--scaffold] [--strict]');
  process.exit(1);
}

const file = args.find(a => !a.startsWith('--'));
const jsonMode = args.includes('--json');
const printScaffold = args.includes('--scaffold');
const strictMode = args.includes('--strict');
if (!file) {
  console.error('Usage: node prompt-lint.js <prompt-file> [--json] [--scaffold] [--strict]');
  process.exit(1);
}

const text = fs.readFileSync(file, 'utf8');
const cfgPath = path.join(path.dirname(file), '..', 'prompt-lint-config.json');
let cfg = { failOnHigh: true };
if (fs.existsSync(cfgPath)) {
  try { cfg = { ...cfg, ...JSON.parse(fs.readFileSync(cfgPath, 'utf8')) }; } catch {}
}

const checks = [
  {
    id: 'goal',
    level: 'high',
    ok: /(目标|goal|目的|outcome|要实现)/i.test(text),
    hint: '补充明确目标：要完成什么、完成标准是什么。'
  },
  {
    id: 'constraints',
    level: 'high',
    ok: /(限制|约束|不要|must not|cannot|禁止|constraint|constraints)/i.test(text),
    hint: '补充约束：不能做什么、边界在哪里。'
  },
,
  {
    id: 'input',
    level: 'medium',
    ok: /(输入|input|context|资料|已知信息)/i.test(text),
    hint: '补充输入上下文：模型可使用的信息来源与范围。'
  }
  {
    id: 'output',
    level: 'medium',
    ok: /(输出|格式|json|markdown|deliverable|产出)/i.test(text),
    hint: '补充输出格式：最终要交付什么样式。'
  },
  {
    id: 'steps',
    level: 'low',
    ok: /(步骤|step|先|然后|最后|流程)/i.test(text),
    hint: '可补充执行步骤，提升稳定性。'
  }
];

const failed = checks.filter(c => !c.ok);
const highCount = failed.filter(f => f.level === 'high').length;
const result = {
  file,
  ok: failed.length === 0,
  failed,
  summary: {
    totalChecks: checks.length,
    failed: failed.length,
    high: highCount
  }
};

const scaffold = `目标:\n- ...\n\n约束:\n- ...\n\n输入:\n- ...\n\n输出:\n- 格式: ...\n- 字段: ...\n\n步骤:\n1) ...\n2) ...\n3) ...`;

const exitCode = strictMode
  ? (failed.length ? 2 : 0)
  : (cfg.failOnHigh && highCount > 0 ? 2 : failed.length ? 1 : 0);

if (jsonMode) {
  console.log(JSON.stringify(result, null, 2));
  if (printScaffold && failed.length) {
    console.log('\n---SCAFFOLD---\n');
    console.log(scaffold);
  }
  process.exit(exitCode);
}

if (!failed.length) {
  console.log('✅ Prompt looks good. No obvious structural issues found.');
  process.exit(0);
}

console.log('⚠️ Found issues:');
for (const f of failed) {
  console.log(`- [${f.level}] ${f.id}: ${f.hint}`);
}

if (printScaffold) {
  console.log('\nSuggested scaffold:\n');
  console.log(scaffold);
}
process.exit(exitCode);
