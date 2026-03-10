# Claude Code 框架提纯分析

> 本文档记录了对 everything-claude-code 框架的提纯过程：提炼最核心的通用机制，去除所有语言特定、领域特定的内容，使其成为适用于任何工程或代码开发的通用模板。

---

## 一、框架核心思想提炼

### 1. Hooks 事件驱动系统（最重要）

Hooks 是整个框架的神经系统，在 Claude Code 工具执行前后自动触发，无需用户干预。

| Hook 类型 | 触发时机 | 核心用途 |
|-----------|---------|---------|
| `PreToolUse` | 工具执行前 | 检查、提醒、阻断危险操作 |
| `PostToolUse` | 工具执行后 | 质量门控、格式化、观测记录 |
| `Stop` | 每次响应结束 | 会话持久化、模式提取、成本追踪 |
| `PreCompact` | 上下文压缩前 | 保存状态防止重要信息丢失 |
| `SessionStart` | 新会话开始 | 加载历史上下文、恢复状态 |
| `SessionEnd` | 会话结束 | 生命周期清理标记 |

**保留的核心 Hooks（语言无关）：**
- `suggest-compact.js` — 智能提示压缩时机（每 ~50 次工具调用）
- `pre-compact.js` — 压缩前保存状态
- `session-start.js` — 会话开始加载历史上下文
- `session-end.js` — 会话摘要持久化
- `evaluate-session.js` — 从会话中提取可复用模式
- `cost-tracker.js` — Token/成本追踪
- `pre-bash-git-push-reminder.js` — git push 前提醒检查
- `doc-file-warning.js` — 文档文件命名规范警告
- `quality-gate.js` — 编辑后运行质量检查（通用）

**删除的 TS/JS 特定 Hooks：**
- `post-edit-format.js` — 仅用于 JS/TS Prettier/Biome 格式化
- `post-edit-typecheck.js` — 仅用于 TypeScript 类型检查
- `post-edit-console-warn.js` — 仅用于 JS console.log 检查
- `check-console-log.js` — 同上
- `auto-tmux-dev.js` — 仅用于 npm run dev 类开发服务器
- `pre-bash-tmux-reminder.js` — 仅提示 npm/cargo 等命令
- `pre-bash-dev-server-block.js` — 仅阻断 npm run dev 等

---

### 2. 持续学习系统（自我进化）

框架的第二核心机制：通过观察会话自动提炼经验，形成可复用的"本能（Instinct）"。

**两个版本：**
- `continuous-learning` (v1)：Stop Hook → 会话结束评估 → 提取 Skill
- `continuous-learning-v2` (v2.1)：PreToolUse/PostToolUse 观察 → Haiku 后台分析 → 原子级 Instinct + 项目隔离

**核心数据流：**
```
会话活动
  ↓ hooks 捕获（observe.sh）
observations.jsonl（按项目隔离）
  ↓ Haiku 后台分析
原子 Instinct（confidence: 0.3~0.9）
  ↓ 积累 + 晋升
全局 Skill / Command / Agent
```

**Instinct 原子格式（保留）：**
```yaml
id: prefer-functional-style
trigger: "when writing new functions"
confidence: 0.7
domain: "code-style"
scope: project | global
```

**保留的学习命令：**
- `/learn` — 手动从当前会话提取模式
- `/skill-create` — 从 git 历史分析生成 SKILL.md
- `/instinct-status` — 查看当前项目 + 全局 Instinct
- `/instinct-export` / `/instinct-import` — 迁移 Instinct
- `/promote` — 项目级 Instinct 晋升为全局

---

### 3. 上下文压缩与会话连续性

**问题：** Claude Code 上下文窗口有限，自动压缩丢失关键状态。

**解决机制：**
1. **战略性压缩建议**（`suggest-compact.js`）：每 50 次工具调用提示人工 `/compact`，避免自动压缩打断任务中途
2. **压缩前状态快照**（`pre-compact.js`）：压缩发生前写入状态文件
3. **会话摘要持久化**（`session-end.js`）：从 transcript 提取 用户请求 + 工具使用 + 修改文件 → `~/.claude/sessions/*.tmp`
4. **下次加载**（`session-start.js`）：新会话读取最近 7 天会话摘要注入上下文

---

### 4. 模型智能路由（成本感知）

通过任务复杂度自动选择合适的模型，平衡质量与成本：

| 模型 | 适用场景 |
|------|---------|
| `haiku` | 分类、样板转换、狭窄编辑、后台观察分析 |
| `sonnet` | 实现、重构（默认） |
| `opus` | 架构设计、深度审查、模糊需求 |

**核心命令：** `/model-route [任务描述] [--budget low|med|high]`

---

### 5. Agent 编排（多智能体协作）

通过专用 Sub-agent 分解复杂任务，每个 agent 有明确的职责边界：

**通用 Agent（语言无关，保留）：**
- `planner` (opus) — 规划分解复杂功能
- `architect` (opus) — 系统架构设计
- `code-reviewer` (sonnet) — 代码质量审查
- `security-reviewer` (sonnet) — 安全漏洞检测
- `refactor-cleaner` (sonnet) — 死代码清理
- `doc-updater` (haiku) — 文档同步更新

**删除的语言特定 Agent：**
- `tdd-guide` — TDD 相对通用但偏 JS/TS 习惯
- `go-reviewer` — Go 专用
- `go-build-resolver` — Go 专用
- `build-error-resolver` — 偏 JS/TS 工具链
- `e2e-runner` — 偏 Web E2E 测试
- `harness-optimizer` — 专用于 eval harness
- `loop-operator` — 专用于 autonomous loop 管理
- `database-reviewer` — 相对通用但属于特定领域

---

## 二、删除清单

### 删除的 Skills（语言/领域特定）

| 目录 | 原因 |
|------|------|
| `cpp-coding-standards/` | C++ 专用 |
| `cpp-testing/` | C++ 专用 |
| `golang-patterns/` | Go 专用 |
| `golang-testing/` | Go 专用 |
| `java-coding-standards/` | Java 专用 |
| `jpa-patterns/` | Java/JPA 专用 |
| `springboot-patterns/` | Spring Boot 专用 |
| `springboot-security/` | Spring Boot 专用 |
| `springboot-tdd/` | Spring Boot 专用 |
| `springboot-verification/` | Spring Boot 专用 |
| `swift-actor-persistence/` | Swift 专用 |
| `swift-concurrency-6-2/` | Swift 专用 |
| `swift-protocol-di-testing/` | Swift 专用 |
| `swiftui-patterns/` | SwiftUI 专用 |
| `django-patterns/` | Django 专用 |
| `django-security/` | Django 专用 |
| `django-tdd/` | Django 专用 |
| `django-verification/` | Django 专用 |
| `frontend-patterns/` | Web 前端专用 |
| `frontend-slides/` | 前端展示专用 |
| `liquid-glass-design/` | Apple UI 设计专用 |
| `clickhouse-io/` | ClickHouse 专用 |
| `database-migrations/` | 数据库迁移专用 |
| `docker-patterns/` | Docker 专用（工程通用性有限） |
| `postgres-patterns/` | PostgreSQL 专用 |
| `e2e-testing/` | Web E2E 专用 |
| `tdd-workflow/` | 偏 TDD 方法论（可选保留） |
| `eval-harness/` | LLM eval 专用 |
| `nutrient-document-processing/` | 文档处理专用 |
| `ralphinho-rfc-pipeline/` | 特定 RFC 流程 |
| `investor-materials/` | 商业材料专用 |
| `investor-outreach/` | 商业材料专用 |
| `market-research/` | 商业研究专用 |
| `article-writing/` | 文章写作专用 |
| `content-engine/` | 内容生成专用 |
| `foundation-models-on-device/` | 特定模型部署 |
| `nanoclaw-repl/` | NanoClaw 工具专用 |
| `visa-doc-translate/` | 签证文档翻译专用 |
| `plankton-code-quality/` | Plankton 专用工具 |
| `enterprise-agent-ops/` | 企业级运营专用 |

### 删除的 Skills（保留 Python，删除其余）

| 保留 | 删除 |
|------|------|
| `python-patterns/` ✅ | `coding-standards/`（JS/TS 为主）❌ |
| `python-testing/` ✅ | |

### 删除的 Commands

| 命令 | 原因 |
|------|------|
| `tdd.md` | TDD 偏 JS/TS 工作流 |
| `go-review.md` | Go 专用 |
| `go-test.md` | Go 专用 |
| `python-review.md` | Python 专用审查（功能已含在通用 code-review 中） |
| `e2e.md` | Web E2E 专用 |
| `harness-audit.md` | eval harness 专用 |
| `loop-start.md` | 自动循环专用 |
| `loop-status.md` | 自动循环专用 |
| `pm2.md` | Node.js pm2 专用 |
| `multi-backend.md` | 可选保留（偏特定架构） |
| `multi-frontend.md` | 前端专用 |
| `setup-pm.md` | npm/yarn/pnpm 包管理器专用 |
| `test-coverage.md` | 偏 JS/TS 覆盖率工具 |
| `build-fix.md` | 偏 JS/TS 构建工具 |

### 删除的 Rules

| 目录 | 原因 |
|------|------|
| `rules/typescript/` | TypeScript 专用 |
| `rules/swift/` | Swift 专用 |

### 删除的 Agents

| 文件 | 原因 |
|------|------|
| `go-reviewer.md` | Go 专用 |
| `go-build-resolver.md` | Go 专用 |
| `build-error-resolver.md` | 偏 JS/TS 工具链 |
| `e2e-runner.md` | Web E2E 专用 |
| `harness-optimizer.md` | eval harness 专用 |
| `loop-operator.md` | autonomous loop 专用 |
| `tdd-guide.md` | TDD 偏 JS/TS |
| `database-reviewer.md` | 数据库专用 |

---

## 三、保留清单（提纯后的框架核心）

### 保留的架构组件

```
✅ hooks/hooks.json              — Hooks 配置（已精简）
✅ scripts/hooks/
   ├── run-with-flags.js         — Hook 条件执行框架（核心基础设施）
   ├── run-with-flags-shell.sh   — Shell 版本
   ├── session-start.js          — 会话上下文加载
   ├── session-end.js            — 会话状态持久化
   ├── session-end-marker.js     — 会话结束标记
   ├── evaluate-session.js       — 持续学习（模式提取）
   ├── pre-compact.js            — 压缩前状态保存
   ├── suggest-compact.js        — 智能压缩建议
   ├── cost-tracker.js           — 成本追踪
   ├── quality-gate.js           — 通用质量门控
   ├── doc-file-warning.js       — 文档命名规范
   └── pre-bash-git-push-reminder.js — git push 提醒

✅ scripts/lib/                  — 工具库（跨平台）

✅ skills/
   ├── continuous-learning/      — 学习系统 v1
   ├── continuous-learning-v2/   — 学习系统 v2.1（Instinct）
   ├── agentic-engineering/      — Agentic 工程模式
   ├── autonomous-loops/         — 自主循环模式
   ├── continuous-agent-loop/    — 连续 Agent 循环
   ├── cost-aware-llm-pipeline/  — 成本感知模型路由（Python）
   ├── python-patterns/          — Python 最佳实践
   ├── python-testing/           — Python 测试策略
   ├── search-first/             — 先搜索再编码
   ├── verification-loop/        — 验证循环
   ├── security-review/          — 安全审查
   ├── security-scan/            — 安全扫描
   ├── api-design/               — API 设计（通用）
   ├── coding-standards/         — （保留通用部分）
   ├── configure-ecc/            — 框架配置指南
   ├── skill-stocktake/          — Skill 盘点
   ├── strategic-compact/        — 战略压缩指南
   ├── backend-patterns/         — 后端通用模式
   ├── deployment-patterns/      — 部署模式（通用）
   └── project-guidelines-example/ — 项目指引示例

✅ agents/
   ├── planner.md                — 规划 (opus)
   ├── architect.md              — 架构 (opus)
   ├── code-reviewer.md          — 代码审查 (sonnet)
   ├── security-reviewer.md      — 安全审查 (sonnet)
   ├── refactor-cleaner.md       — 重构清理 (sonnet)
   └── doc-updater.md            — 文档更新 (haiku)

✅ commands/
   ├── plan.md                   — 规划
   ├── orchestrate.md            — 多 Agent 编排
   ├── code-review.md            — 代码审查
   ├── refactor-clean.md         — 重构清理
   ├── update-docs.md            — 文档更新
   ├── update-codemaps.md        — 代码地图更新
   ├── checkpoint.md             — 检查点管理
   ├── sessions.md               — 会话管理
   ├── verify.md                 — 验证检查
   ├── model-route.md            — 模型路由
   ├── learn.md                  — 模式学习
   ├── learn-eval.md             — 学习评估
   ├── skill-create.md           — Skill 生成
   ├── instinct-status.md        — Instinct 状态
   ├── instinct-export.md        — Instinct 导出
   ├── instinct-import.md        — Instinct 导入
   ├── promote.md                — Instinct 晋升
   ├── projects.md               — 项目管理
   ├── evolve.md                 — Skill 进化
   ├── eval.md                   — 评估执行
   ├── quality-gate.md           — 质量门控
   ├── multi-execute.md          — 多 Agent 并行执行
   ├── multi-plan.md             — 多 Agent 规划
   ├── multi-workflow.md         — 多 Agent 工作流
   └── claw.md                   — ECC 主命令

✅ rules/common/                 — 通用编码规范（语言无关）

✅ contexts/
   ├── dev.md                    — 开发上下文
   ├── research.md               — 研究上下文
   └── review.md                 — 审查上下文

✅ schemas/                      — JSON Schema 定义
✅ mcp-configs/                  — MCP 服务器配置
```

---

## 四、提纯后的框架哲学

提纯后的框架遵循以下原则：

1. **语言无关** — 只保留适用于任何编程语言的机制
2. **自我进化** — Hooks + 持续学习使框架随项目经验增长
3. **成本感知** — 模型路由确保 API 成本与任务复杂度匹配
4. **上下文连续** — 会话持久化确保跨会话的知识不丢失
5. **最小侵入** — Hooks 以警告为主（exit 0），尽量不阻断工作流
6. **Python 优先** — 唯一保留的具体语言支持（patterns + testing）

---

## 五、适用场景

提纯后的框架适用于：
- 游戏引擎开发（Unity C#、Unreal C++）—— 通过 common rules + python 工具脚本
- 系统级编程（Rust、C、C++）—— 通用 agents + hooks
- 科学计算（Python）—— 完整 Python 支持
- Web 后端（任意语言）—— 通用 API 设计 + 安全审查
- 嵌入式开发 —— 通用规划 + 验证循环
- 任何新领域 —— 通过 `/skill-create` 从项目历史自动生成专用 Skill

