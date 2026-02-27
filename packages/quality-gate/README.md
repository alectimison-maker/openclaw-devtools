# dyad-microkit

[![Node.js](https://img.shields.io/badge/Node.js-18+-green?logo=nodedotjs)](https://nodejs.org)
[![CI](https://img.shields.io/badge/CI-GitHub_Actions-blue?logo=githubactions)](.github/workflows/prompt-lint.yml)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

> AI app builder 工作流微型工具包 - Prompt 质量门禁与报告系统

## 快速开始

```bash
# 安装
npm install

# 检查单个 prompt
node prompt-lint.js prompts/example.txt

# CI 模式（JSON 输出）
node prompt-lint.js prompts/example.txt --json

# 质量门禁（high>0 阻断）
npm run gate:publish
```

## 核心功能

| 工具 | 用途 | 场景 |
|------|------|------|
| `prompt-lint.js` | Prompt 静态检查 | 目标不清、约束缺失、格式缺失 |
| `gate-publish` | 发布前质量门禁 | CI/CD 流水线阻断 |
| `report-*` | 多格式报告生成 | Markdown/JSON/单行摘要 |

## 问题检测矩阵

| 级别 | 问题类型 | 阻断发布 |
|------|----------|----------|
| 🔴 high | 目标缺失、约束缺失、角色不清 | ✅ 是 |
| 🟡 medium | 示例不足、边界情况未说明 | ❌ 否 |
| 🟢 low | 格式优化建议 | ❌ 否 |

## CI/CD 集成

```yaml
# .github/workflows/prompt-lint.yml
- name: Quality Gate
  run: npm run gate:publish
  
- name: Generate Report
  run: npm run report:bad:md >> $GITHUB_STEP_SUMMARY
```

## 配置

```json
// prompt-lint-config.json
{
  "rules": {
    "requireGoal": true,
    "requireConstraints": true,
    "requireOutputFormat": true
  },
  "thresholds": {
    "high": 0,
    "medium": 5
  }
}
```

## 报告格式

```bash
# Markdown（用于 PR 评论）
npm run report:bad:md

# JSON（用于自动化消费）
npm run report:bad -- --json

# 单行（用于日志）
npm run report:bad:summary
```

## 原理

参考 [Continue.dev](https://github.com/continuedev/continue) 的 checks 模式：
- Markdown 文件作为可版本控制的配置
- 退出码作为质量门禁信号
- 多格式输出适配不同消费端

## License

MIT
