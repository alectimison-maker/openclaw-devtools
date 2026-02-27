# memU 接入 OpenClaw Workspace 的最小 PoC 计划

更新时间：2026-02-25 15:50 UTC

## 1) 架构快照（基于代码阅读）

- 核心入口：`memorize()` / `retrieve()`（`src/memu/app/memorize.py` + `retrieve.py`）
- 执行模型：Workflow 分步管线（ingest → preprocess → extract → categorize → persist）
- 存储分层：
  - Metadata Store：`inmemory | sqlite | postgres`
  - Vector Index：`bruteforce | pgvector`
- 用户作用域：`where` 过滤 + `user_model` 字段校验（支持按 user_id 等隔离）
- 检索策略：
  - `rag`（向量召回）
  - `llm`（LLM 排序）
  - 可配置 sufficiency check（是否继续向下检索）

## 2) 与当前 workspace 的匹配点

适合接入点：
- 日志/对话/文档持续写入：可映射到 `memorize(resource_url, modality)`
- 问答前检索补充：可映射到 `retrieve(queries, where)`
- 任务隔离：用 `where={ user_id, agent_id/session_id }` 做主会话/子代理隔离

## 3) 最小 PoC 目标（本地可验证）

目标：在不改 OpenClaw 主流程的前提下，先证明“写入 + 检索 + 作用域隔离”可用。

### Step A：本地存储 PoC
- 后端：`sqlite + bruteforce`
- 准备 3 类输入：
  1. 一段对话（conversation）
  2. 一段项目文档（document）
  3. 一条任务状态更新（document）
- 验证：
  - `memorize()` 成功生成 categories/items/resources
  - `retrieve()` 能命中相关 items

### Step B：会话隔离 PoC
- 两组 `where`：`session_id=A` 与 `session_id=B`
- 各写入不同内容后交叉查询
- 验证：A 查不到 B 的私有记忆

### Step C：接入桥接脚本（workspace 内）
- 新建轻量包装：`projects/memu-bridge/`
- 提供两个命令：
  - `memu_ingest <file> --modality ... --user ...`
  - `memu_query "..." --where ...`
- 输出标准 JSON，方便后续接 heartbeat / cron / 子代理

## 4) 风险与规避

- 风险：LLM/Embedding 成本
  - 规避：PoC 阶段先限制输入长度 + top_k
- 风险：多会话污染
  - 规避：强制 where 字段校验（user_id + session_id）
- 风险：外网/Key 不可用
  - 规避：先做命令级 dry-run 与 mock 数据通路

## 5) 下一步（可立即执行）

1. 在 `projects/memu-bridge` 初始化最小 CLI 骨架
2. 写入样例资源文件并跑通一次 ingest/retrieve
3. 形成第一版“接入 OpenClaw 调用面”的参数规范文档
