# Claude Code 通用工作流框架

> 从 [everything-claude-code](https://github.com/affaan-m/everything-claude-code) 提纯而来的**语言无关**核心框架。
> 去除了所有特定语言/框架的臃肿内容，保留最广义的四大机制：
> **Hooks 事件系统 · 持续自我学习 · 上下文压缩连续性 · 成本感知模型路由**
>
> 适用于任何工程领域：游戏开发 (Unity/UE)、系统编程、科学计算、Web 后端、嵌入式等。
> 唯一具体语言支持：**Python**。其余语言请参考 [扩展到新语言](#扩展到新语言) 章节。

---

## 目录

1. [核心架构](#核心架构)
2. [从零开始：完整接入流程](#从零开始完整接入流程)
3. [必用技巧速查](#必用技巧速查)
4. [Hooks 事件系统详解](#hooks-事件系统详解)
5. [持续学习系统详解](#持续学习系统详解)
6. [上下文压缩与会话连续性](#上下文压缩与会话连续性)
7. [模型路由与成本控制](#模型路由与成本控制)
8. [Agent 编排](#agent-编排)
9. [可用命令速览](#可用命令速览)
10. [扩展到新语言](#扩展到新语言)
11. [目录结构](#目录结构)

---

## 核心架构

本框架围绕四个相互协作的机制构建：

```
+-------------------------------------------------------------------+
|                      Claude Code Session                          |
|                                                                   |
|  用户请求 -> Claude 选工具 -> [PreToolUse Hook] -> 工具执行        |
|                            -> [PostToolUse Hook] -> 响应结束       |
|                            -> [Stop Hook]                         |
|                                                                   |
|  +------------------+  +------------------+  +----------------+  |
|  | Hooks 事件系统    |  | 持续学习系统      |  | 上下文连续性    |  |
|  | 自动化质量门控    |  | Instinct 自进化   |  | 跨会话记忆     |  |
|  +------------------+  +------------------+  +----------------+  |
|                                                                   |
|  +-------------------------------------------------------------+  |
|  |         模型路由：haiku / sonnet / opus 按需选用             |  |
|  +-------------------------------------------------------------+  |
+-------------------------------------------------------------------+
```

---

## 从零开始：完整接入流程

### 前置条件

- 已安装 [Claude Code](https://claude.ai/code)（CLI 或桌面端）
- Node.js 18+（用于运行 hook 脚本）
- Git（用于持续学习系统的项目识别）

---

### 第一步：克隆框架

```bash
git clone https://github.com/affaan-m/everything-claude-code.git
cd everything-claude-code
```

---

### 第二步：安装为 Claude Code Plugin

这是**推荐方式**，框架会被自动加载到所有 Claude Code 会话中。

```bash
# 在 Claude Code 中执行（非终端）：
/plugin marketplace add affaan-m/everything-claude-code
/plugin install everything-claude-code@everything-claude-code
```

**或者手动安装**（更直接，推荐用于定制）：

```bash
# 将整个框架复制到 Claude 插件目录
cp -r . ~/.claude/plugins/everything-claude-code

# Windows PowerShell:
# Copy-Item -Recurse . "$env:USERPROFILE\.claude\plugins\everything-claude-code"
```

然后在 `~/.claude/settings.json` 中注册插件根路径：

```json
{
  "env": {
    "CLAUDE_PLUGIN_ROOT": "/Users/yourname/.claude/plugins/everything-claude-code"
  }
}
```

---

### 第三步：配置 MCP 工具（可选但推荐）

> **为什么 MCP 默认未激活？** `mcp-configs/mcp-servers.json` 是一个**参考菜单**，不会被 Claude Code 自动读取。MCP 的实际激活通过 `~/.claude.json` 全局配置文件进行，避免 API Key 意外提交到代码仓库。

**推荐的 6 个通用 MCP：**

| MCP | 用途 | 是否需要 API Key |
|-----|------|-----------------|
| `context7` | 实时查询最新库文档，避免使用过期 API | 否，开箱即用 |
| `sequential-thinking` | 链式推理，辅助复杂任务分解 | 否，开箱即用 |
| `memory` | 跨会话持久记忆 | 否，开箱即用 |
| `filesystem` | 跨目录文件访问 | 否，配置路径即可 |
| `github` | PR/Issues/代码搜索 | 需要 GitHub PAT |
| `exa-web-search` | 网络研究与文档查找 | 需要 [Exa API Key](https://exa.ai) |

**激活步骤：**

```jsonc
// 打开（或创建）~/.claude.json，添加 mcpServers 字段：
// Windows: %USERPROFILE%\.claude.json
// macOS/Linux: ~/.claude.json
{
  "mcpServers": {
    "context7": {
      "command": "npx",
      "args": ["-y", "@context7/mcp-server"]
    },
    "sequential-thinking": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-sequential-thinking"]
    },
    "memory": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-memory"]
    },
    "github": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-github"],
      "env": { "GITHUB_PERSONAL_ACCESS_TOKEN": "your_token_here" }
    },
    "exa-web-search": {
      "command": "npx",
      "args": ["-y", "exa-mcp-server"],
      "env": { "EXA_API_KEY": "your_exa_key_here" }
    }
  }
}
```

> ⚠️ 每多启用一个 MCP，其工具描述就会消耗上下文窗口。建议**同时启用不超过 10 个**。
> 完整配置模板见 [`mcp-configs/mcp-servers.json`](mcp-configs/mcp-servers.json)。

---

### 第四步：安装 Rules（必须手动）

>  Claude Code 插件系统不会自动分发 rules，必须手动复制。

```bash
# 安装通用规则（所有项目必装）
cp -r rules/common ~/.claude/rules/common

# 如果你的项目用 Python，额外安装：
cp -r rules/python ~/.claude/rules/python

# Windows PowerShell:
# Copy-Item -Recurse rules\common "$env:USERPROFILE\.claude\rules\common"
```

Rules 会作为**隐性约束**注入每次 Claude Code 会话，让 Claude 自动遵守安全规范、代码风格、Git 工作流等。

---

### 第五步：激活 Hooks

Hooks 是框架最重要的基础设施。确认 `~/.claude/settings.json` 中已包含或合并以下配置：

```json
{
  "env": {
    "CLAUDE_PLUGIN_ROOT": "/absolute/path/to/everything-claude-code"
  },
  "hooks": {
    "PreToolUse": [...],
    "PostToolUse": [...],
    "Stop": [...],
    "PreCompact": [...],
    "SessionStart": [...],
    "SessionEnd": [...]
  }
}
```

若通过插件安装，hooks 已自动注册。若手动安装，将 `hooks/hooks.json` 的内容合并进你的 `settings.json`。

用环境变量控制 hook 严格程度：

```bash
# 三个级别：minimal | standard | strict（默认 standard）
export ECC_HOOK_PROFILE=standard

# 临时禁用某个 hook（逗号分隔 hook ID）
export ECC_DISABLED_HOOKS="pre:bash:git-push-reminder"
```

---

### 第六步：在你的项目中创建 CLAUDE.md

在**你自己的项目根目录**（不是框架目录）创建 `CLAUDE.md`，这是 Claude Code 读取的项目级配置文件：

```bash
# 进入你的项目目录
cd /path/to/your-project

# 使用框架提供的示例作为起点
cat ~/.claude/plugins/everything-claude-code/examples/CLAUDE.md
```

一个最简化的 `CLAUDE.md` 模板：

```markdown
# CLAUDE.md

## 项目概述
[一句话描述这个项目是什么]

## 技术栈
- 语言：[Python / C# / C++ / 其他]
- 框架：[如适用]
- 构建工具：[cmake / make / cargo / 其他]

## 运行 & 构建
```bash
# 构建命令
# 测试命令
# 运行命令
```

## 代码约定
- [项目特有规范，例如：命名空间前缀、文件组织方式]

## 重要文件
- `src/core/`  核心逻辑
- `tests/`  测试文件
```

---

### 第七步：开始第一个会话

打开 Claude Code，进入你的项目目录，开始工作：

```bash
cd /path/to/your-project
claude  # 或在 VS Code 中打开 Claude Code 侧边栏
```

**SessionStart hook 会自动运行**，加载上一次的会话摘要（如果有的话）。

---

### 完整流程图

```
你的新项目（无 .claude）
         |
         v
[1] clone everything-claude-code
         |
         v
[2] /plugin install  或  手动 cp 到 ~/.claude/plugins/
         |
         v
[3] 配置 ~/.claude.json 激活 MCP（可选）
         |
         v
[4] cp rules/common ~/.claude/rules/common
         |
         v
[5] 确认 CLAUDE_PLUGIN_ROOT 环境变量指向框架目录
         |
         v
[6] 在项目根目录创建 CLAUDE.md
         |
         v
[7] claude（打开 Claude Code）
         |
    SessionStart hook 自动运行
    加载历史上下文 <-----------------------------------------+
         |                                                  |
         v                                                  |
   开始开发任务                                              |
         |                                                  |
    PreToolUse hook  -> continuous-learning 观察             |
    PostToolUse hook -> 记录 observations.jsonl              |
         |                                                  |
         v                                                  |
   /compact（上下文满时）                                     |
    PreCompact hook 保存状态                                  |
         |                                                  |
         v                                                  |
   Stop hook 自动运行                                        |
    +-- 生成会话摘要 ----------------------------------------+
    +-- 提取可学习模式 -> ~/.claude/homunculus/
    +-- 记录成本统计
```

---

## 必用技巧速查

###  技巧一：会话开始前先看历史

SessionStart hook 会自动注入上一次会话摘要。但如果你想**主动查看**：

```
/sessions list          # 列出所有历史会话
/sessions load <id>     # 加载指定会话内容
```

###  技巧二：大任务先规划，不要直接动手

```
/plan 实现用户认证模块，支持 JWT token
```

**Planner agent（使用 opus 模型）** 会分析需求、拆解阶段、识别风险，并**等待你确认**后才继续。绝不跳过这一步。

###  技巧三：手动在合适时机压缩上下文

框架每 ~50 次工具调用会提示你压缩，但最佳实践是**在任务节点边界主动压缩**：

```
完成一个功能模块后  /compact
开始新的功能模块前  确认已压缩
调试陷入混乱时  /compact 然后重新描述问题
```

>  不要让 Claude 自动在任务中途压缩会丢失关键的中间状态。

###  技巧四：用模型路由节省成本

```
/model-route 帮我写一个解析 CSV 文件的函数 --budget low
#  推荐 haiku（便宜 3-4 倍，够用）

/model-route 设计整个项目的数据库 schema --budget high
#  推荐 opus（复杂架构决策）
```

###  技巧五：会话结束前提取经验

```
/learn
```

Claude 会扫描本次会话，提取解决过的问题、发现的规律、遇到的坑，保存为可复用的 Skill 文件。**这是框架自我进化的关键入口。**

###  技巧六：定期查看积累的本能

```
/instinct-status
```

显示框架从你的工作中自动学到的项目级和全局级"本能"，以及它们的置信度。高置信度的本能可以晋升为 Skill：

```
/promote instinct-id    # 将项目级本能晋升为全局本能
/evolve                 # 将积累的本能聚类成正式 Skill
```

###  技巧七：代码审查作为习惯，而非事后

每次修改后立即：
```
/code-review
```

code-reviewer agent 会运行 `git diff`，按 CRITICAL / HIGH / MEDIUM / LOW 分级报告问题，并过滤掉置信度低于 80% 的噪音。

###  技巧八：用检查点管理长任务

```
/checkpoint create "feature-auth-start"  # 开始前存档
# ... 开发 ...
/checkpoint create "feature-auth-done"   # 完成后存档
/checkpoint list                          # 查看所有检查点
```

###  技巧九：多 Agent 并行处理复杂任务

```
/orchestrate feature "实现带权限的文件上传 API"
```

自动编排：`planner  code-reviewer  security-reviewer`，每个 agent 输出传给下一个。

---

## Hooks 事件系统详解

Hooks 是**自动运行的脚本**，不需要用户任何操作。

### 触发时机

```
PreToolUse    工具执行前（可以阻断，exit 2）
PostToolUse   工具执行后（只分析，不阻断）
Stop          每次 Claude 响应结束后
PreCompact    /compact 执行前
SessionStart  新会话开始时
SessionEnd    会话结束时
```

### 当前激活的 Hooks

| Hook | 触发器 | 作用 |
|------|--------|------|
| `git-push-reminder` | `Bash (git push)` | push 前提醒检查改动 |
| `doc-file-warning` | `Write` | 警告非规范文档文件名 |
| `suggest-compact` | `Edit\|Write` | 每 ~50 次操作建议压缩 |
| `observe (pre)` | `*` | 记录工具调用，供持续学习使用 |
| `post-bash-pr-created` | `Bash (gh pr)` | PR 创建后记录 URL |
| `post-bash-build-complete` | `Bash (build)` | 构建完成后异步分析 |
| `quality-gate` | `Edit\|Write\|MultiEdit` | 编辑后运行质量检查 |
| `observe (post)` | `*` | 记录工具结果，供持续学习使用 |
| `session-end` | `Stop` | 生成并保存会话摘要 |
| `evaluate-session` | `Stop` | 从会话提取可学习模式 |
| `cost-tracker` | `Stop` | 记录 token/成本统计 |
| `pre-compact` | `PreCompact` | 压缩前保存当前状态快照 |
| `session-start` | `SessionStart` | 加载上一次会话摘要 |

### 添加自定义 Hook

在 `hooks/hooks.json` 中加入（也可以直接写在你项目的 `.claude/settings.json`）：

```json
{
  "matcher": "Edit",
  "hooks": [{
    "type": "command",
    "command": "node -e \"let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{const i=JSON.parse(d);const p=i.tool_input?.file_path||'';if(/\\.py$/.test(p)){const{execFileSync}=require('child_process');try{execFileSync('ruff',['format',p],{stdio:'pipe'})}catch(e){}}console.log(d)})\""
  }]
}
```

这个例子：编辑 `.py` 文件后自动运行 `ruff format`。

---

## 持续学习系统详解

框架最独特的能力：**从你的工作中自动学习，进化成更了解你的 AI 协作者。**

### 数据流

```
你的每次工具调用
       
        (observe.sh，后台异步)
~/.claude/homunculus/projects/<项目hash>/observations.jsonl
       
        (Haiku 模型后台分析)
原子 Instinct 文件（置信度 0.3~0.9）
       
        项目级  ~/.claude/homunculus/projects/<hash>/instincts/
        全局级  ~/.claude/homunculus/instincts/
```

### Instinct 格式

每个 Instinct 是一个小型 Markdown 文件：

```yaml
---
id: validate-before-write
trigger: "when writing data to disk"
confidence: 0.8
domain: "error-handling"
scope: project
project_id: "a1b2c3d4"
---

# Validate Before Write

## Action
Always validate data structure before writing to disk.
Check for required fields, type correctness, and size limits.

## Evidence
- Observed 3 instances where missing validation caused corrupt files
- User added validation manually on 2026-02-10
```

### 管理命令

```bash
/instinct-status          # 查看当前项目 + 全局本能列表
/learn                    # 手动触发：从当前会话提取本能
/skill-create             # 从 git 历史分析生成 SKILL.md
/evolve                   # 将多个本能聚合为正式 Skill
/promote <instinct-id>    # 项目级本能升级为全局
/instinct-export          # 导出本能库（用于团队共享）
/instinct-import          # 导入他人的本能库
```

### 使用策略

- **日常使用**：框架自动运行，无需干预
- **会话结束时**：运行 `/learn` 手动提取本次会话的关键发现
- **每周一次**：运行 `/instinct-status` 查看积累，`/evolve` 将高置信度本能晋升为 Skill
- **新项目开始**：运行 `/instinct-import` 导入来自其他项目的通用本能

---

## 上下文压缩与会话连续性

Claude Code 的上下文窗口是有限的。本框架建立了一套完整的**跨会话记忆机制**。

### 三层保护

```
层一：会话内保护（suggest-compact）
  每 ~50 次工具调用  提示你手动 /compact
  目的：在任务边界压缩，而不是任务中途

层二：压缩时保护（pre-compact）
  /compact 触发前  自动写入状态快照
  保存：当前任务状态、已修改文件列表

层三：跨会话保护（session-end + session-start）
  每次响应结束  从 transcript 提取摘要  写入 .tmp 文件
  下次会话开始  读取最近 7 天的摘要  注入上下文
```

### 摘要内容

自动保存的会话摘要包含：
- 用户的主要请求（前 200 字符）
- 使用过的工具列表
- 修改过的文件列表
- 关键决策和发现

### 最佳实践

```
 在完成一个功能后 /compact
 在开始新的大任务前 /compact
 调试卡死时 /compact 然后重新描述
 每天工作开始时检查 /sessions 确认历史加载

 不要等到上下文自动触发压缩
 不要在实现到一半时压缩
 不要在调试关键错误时压缩
```

---

## 模型路由与成本控制

不同任务应该使用不同复杂度的模型，避免用 opus 做简单事情浪费成本。

### 路由规则

| 模型 | 适用场景 | 相对成本 |
|------|---------|---------|
| `haiku` | 分类、简单查询、样板代码、后台观察分析 | 1x |
| `sonnet` | 实现新功能、重构、代码审查（默认） | ~3x |
| `opus` | 系统架构设计、复杂 bug 根因分析、模糊需求梳理 | ~15x |

### 框架内的模型分配

框架已经按最优原则分配了各 agent 的模型：

```
planner.md      model: opus    （架构规划，值得用贵的）
architect.md    model: opus    （架构设计）
code-reviewer   model: sonnet  （代码审查，平衡性价比）
security-reviewer  model: sonnet
refactor-cleaner   model: sonnet
doc-updater     model: haiku   （文档更新，简单任务用便宜的）
```

持续学习的后台观察分析也使用 **haiku**（对用户完全透明，零额外成本感知）。

### 手动路由

```
/model-route "帮我重构这个 300 行的类"
# 输出：推荐 sonnet，置信度 85%，原因：中等复杂度重构任务

/model-route "设计整个认证系统的架构" --budget high
# 输出：推荐 opus，置信度 90%，原因：架构决策，需要深度推理
```

---

## Agent 编排

框架提供 6 个专用 sub-agent，每个有明确的职责边界。

### 可用 Agents

| Agent | 模型 | 何时使用 |
|-------|------|---------|
| `planner` | opus | 开始复杂功能前，先规划再动手 |
| `architect` | opus | 系统设计、技术选型、架构决策 |
| `code-reviewer` | sonnet | 写完代码后立即检查质量 |
| `security-reviewer` | sonnet | 涉及认证/输入/API/密钥时 |
| `refactor-cleaner` | sonnet | 死代码清理、重复代码合并 |
| `doc-updater` | haiku | README/文档同步更新 |

### 单 Agent 使用

```
# Claude 会根据任务自动选择合适的 agent
# 也可以通过命令显式触发：

/plan 实现带 WebSocket 的实时通知系统
/code-review
/orchestrate security "新增文件上传 API"
```

### 多 Agent 串行编排

```
/orchestrate feature "用户权限管理模块"
# 自动执行：planner  code-reviewer  security-reviewer
```

```
/orchestrate refactor "清理 src/utils/ 目录"
# 自动执行：architect  code-reviewer  refactor-cleaner
```

### 多 Agent 并行执行

```
/multi-execute "分析整个代码库的安全问题"
# 同时启动多个 agent 分析不同模块，最后聚合结果
```

---

## 可用命令速览

在 Claude Code 中输入 `/` 可触发以下命令：

### 规划与执行
| 命令 | 用途 |
|------|------|
| `/plan` | 规划实现方案（等待确认后才动手） |
| `/orchestrate [type] [task]` | 多 agent 串行工作流 |
| `/multi-plan` | 多 agent 任务分解 |
| `/multi-execute` | 多 agent 并行执行 |
| `/multi-workflow` | 多 agent 通用工作流 |

### 质量保障
| 命令 | 用途 |
|------|------|
| `/code-review` | 代码质量 + 安全审查 |
| `/verify [quick\|full\|pre-commit]` | 运行构建/测试/lint 验证 |
| `/quality-gate` | 快速质量检查 |
| `/refactor-clean` | 死代码检测与清理 |
| `/checkpoint [create\|verify\|list]` | 工作流检查点管理 |

### 学习与记忆
| 命令 | 用途 |
|------|------|
| `/learn` | 从当前会话提取可复用模式 |
| `/learn-eval` | 提取 + 评估 + 保存模式 |
| `/skill-create` | 从 git 历史生成 SKILL.md |
| `/instinct-status` | 查看当前项目 + 全局本能 |
| `/instinct-export` | 导出本能库 |
| `/instinct-import` | 导入本能库 |
| `/promote <id>` | 项目本能升级为全局 |
| `/evolve` | 本能聚类为正式 Skill |
| `/projects` | 查看已学习的项目列表 |

### 成本与模型
| 命令 | 用途 |
|------|------|
| `/model-route [task] [--budget]` | 推荐最优模型 |
| `/eval [criteria]` | 按标准评估输出质量 |

### 文档与会话
| 命令 | 用途 |
|------|------|
| `/update-docs` | 同步更新项目文档 |
| `/update-codemaps` | 生成代码结构地图 |
| `/sessions [list\|load\|alias]` | 会话历史管理 |

---

## 扩展到新语言

框架设计为可以轻松扩展到任何语言（Unity C#、Unreal C++、Rust 等）。

### 步骤

**1. 添加 Skill**

在 `skills/` 下创建两个文件：

```bash
mkdir skills/csharp-patterns
mkdir skills/csharp-testing
```

`skills/csharp-patterns/SKILL.md` 结构：

```markdown
---
name: csharp-patterns
description: C# 惯用法、Unity 开发模式、最佳实践
origin: custom
---

# C# / Unity 开发模式

## When to Activate
- 编写 Unity MonoBehaviour 脚本
- 设计组件架构
- 处理协程和异步操作

## 核心模式

### MonoBehaviour 生命周期
[...具体内容...]

### ScriptableObject 数据模式
[...具体内容...]
```

**2. 添加 Rules**

```bash
mkdir rules/csharp
```

创建 `rules/csharp/coding-style.md`：

```markdown
# C# Coding Style

> Extends: [common/coding-style.md](../common/coding-style.md)

## Unity 特有约定
- MonoBehaviour 字段用 `[SerializeField]` 而非 public
- 协程命名以 `Co` 结尾
- 避免在 Update() 中分配内存
```

安装到 Claude：

```bash
cp -r rules/csharp ~/.claude/rules/csharp
```

**3. 添加自动格式化 Hook（可选）**

在 `hooks/hooks.json` 的 `PostToolUse` 中添加：

```json
{
  "matcher": "Edit",
  "hooks": [{
    "type": "command",
    "command": "node -e \"let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{const i=JSON.parse(d);const p=i.tool_input?.file_path||'';if(/\\.cs$/.test(p)){const{execFileSync}=require('child_process');try{execFileSync('dotnet-format',['--include',p],{stdio:'pipe'})}catch(e){}}console.log(d)})\""
  }],
  "description": "Auto-format C# files with dotnet-format"
}
```

**4. 在项目 CLAUDE.md 中声明**

```markdown
## 技术栈
- 语言：C# / Unity 2022.3 LTS
- 相关 Skills：csharp-patterns, csharp-testing, security-review
- Rules：common, csharp
```

---

## 目录结构

```
everything-claude-code/
├── CLAUDE.md                    # 框架自身的 Claude Code 配置
├── FRAMEWORK-DISTILLATION.md    # 提纯分析文档（设计决策记录）
│
├── agents/                      # 专用子 Agent（6 个，语言无关）
│   ├── planner.md               # 规划 (opus)
│   ├── architect.md             # 架构设计 (opus)
│   ├── code-reviewer.md         # 代码审查 (sonnet)
│   ├── security-reviewer.md     # 安全审查 (sonnet)
│   ├── refactor-cleaner.md      # 重构清理 (sonnet)
│   └── doc-updater.md           # 文档更新 (haiku)
│
├── skills/                      # 技能库（24 个，语言无关 + Python）
│   ├── continuous-learning/     # 学习系统 v1
│   ├── continuous-learning-v2/  # 学习系统 v2.1（Instinct 架构）★核心
│   ├── agentic-engineering/     # Agentic 工程操作原则
│   ├── ai-first-engineering/    # AI 优先工程模型
│   ├── agent-harness-construction/ # Agent 动作空间设计
│   ├── autonomous-loops/        # 自主循环架构模式
│   ├── continuous-agent-loop/   # 连续 Agent 循环
│   ├── cost-aware-llm-pipeline/ # 成本感知模型路由（Python 示例）
│   ├── python-patterns/         # Python 惯用法与最佳实践 ★
│   ├── python-testing/          # Python 测试策略（pytest）★
│   ├── api-design/              # REST API 设计通用模式
│   ├── backend-patterns/        # 后端通用模式
│   ├── deployment-patterns/     # 部署与 CI/CD 通用模式
│   ├── security-review/         # 安全审查清单
│   ├── security-scan/           # 安全扫描集成
│   ├── search-first/            # 先搜索再编码
│   ├── verification-loop/       # 验证循环
│   ├── strategic-compact/       # 战略性上下文压缩指南
│   ├── iterative-retrieval/     # 迭代检索（解决子 Agent 上下文问题）
│   ├── content-hash-cache-pattern/ # SHA-256 内容哈希缓存模式
│   ├── regex-vs-llm-structured-text/ # 正则 vs LLM 决策框架
│   ├── configure-ecc/           # 框架配置向导
│   ├── skill-stocktake/         # Skill 质量盘点
│   └── project-guidelines-example/  # 项目指引示例模板
│
├── commands/                    # 斜杠命令（25 个）
│   ├── plan.md                  # /plan
│   ├── orchestrate.md           # /orchestrate
│   ├── code-review.md           # /code-review
│   ├── verify.md                # /verify
│   ├── checkpoint.md            # /checkpoint
│   ├── learn.md                 # /learn ★
│   ├── skill-create.md          # /skill-create ★
│   ├── instinct-status.md       # /instinct-status ★
│   ├── model-route.md           # /model-route ★
│   ├── sessions.md              # /sessions
│   └── ...（其余 15 个）
│
├── rules/                       # 规则库
│   └── common/                  # 通用规则（所有语言必装）★
│       ├── coding-style.md      # 不可变性、文件组织、函数大小
│       ├── security.md          # 安全强制检查清单
│       ├── git-workflow.md      # Git 提交规范
│       ├── agents.md            # Agent 编排规则
│       ├── hooks.md             # Hook 架构规范
│       ├── patterns.md          # 设计模式指南
│       ├── performance.md       # 性能与模型选择
│       └── testing.md           # 测试覆盖率要求
│
├── hooks/
│   ├── hooks.json               # Hook 配置（已精简为通用版）★
│   └── README.md                # Hook 使用文档与配方
│
├── scripts/
│   ├── lib/                     # 跨平台工具库
│   │   ├── utils.js             # 文件/路径/系统工具（Win/Mac/Linux）
│   │   └── package-manager.js   # 包管理器检测
│   └── hooks/                   # Hook 脚本实现（16 个）
│       ├── session-start.js     # 会话上下文加载 ★
│       ├── session-end.js       # 会话摘要持久化 ★
│       ├── pre-compact.js       # 压缩前状态保存 ★
│       ├── suggest-compact.js   # 智能压缩建议 ★
│       ├── evaluate-session.js  # 模式提取（持续学习）★
│       ├── cost-tracker.js      # 成本追踪
│       ├── quality-gate.js      # 通用质量门控
│       └── ...（其余 9 个）
│
├── contexts/                    # 动态上下文注入
│   ├── dev.md                   # 开发模式
│   ├── review.md                # 审查模式
│   └── research.md              # 研究模式
│
├── mcp-configs/                 # MCP 服务器参考菜单（不自动激活，需手动复制到 ~/.claude.json）
│   └── mcp-servers.json         # 6 个通用 MCP：filesystem / github / memory / sequential-thinking / context7 / exa-web-search
│
├── examples/                    # 示例配置文件
│   ├── CLAUDE.md                # 项目级配置示例
│   └── user-CLAUDE.md           # 用户级配置示例
│
└── tests/                       # 框架自身测试套件
    └── run-all.js
```

---

## License

MIT  自由使用、修改、分发。
