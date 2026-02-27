# repo-seed-pipeline

按「每次提交可新建仓库」策略准备的一套本地流水线草案：

- 统一仓库命名规则（日期 + 项目主题）
- 一键初始化仓库目录与模板文件
- 输出可直接执行的 `gh` 建仓命令（权限不足时也可手动复制执行）

## 命名规则

默认格式：

`corgi-lab-<topic-kebab>-<YYYYMMDD>-<seq>`

示例：

`corgi-lab-prompt-audit-20260225-01`

规则约束：

- 全小写
- 非字母数字字符归一化为 `-`
- 连续 `-` 合并
- 长度限制 64 字符以内

## 使用

```bash
./new-repo.sh --topic "Prompt Audit" --desc "Prompt lint + report toolkit"
```

执行后会：

1. 在 `out/<repo-name>/` 生成新仓库模板
2. 输出后续 Git 初始化与 GitHub 建仓命令

## 参数

- `--topic` 主题（必填）
- `--desc` 描述（可选）
- `--owner` 组织/用户名（默认：`alectimison-maker`）
- `--seq` 序号（默认：`01`）

## 备注

- 本脚本不强依赖 `gh`，只负责生成命令，便于在权限受限环境回退执行。
