````markdown
# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a **Claude Code plugin**  a distilled, language-agnostic collection of production-ready agents, skills, hooks, commands, rules, and MCP configurations. The project provides battle-tested workflows for software development using Claude Code, with Python as the primary supported language. It is designed as a universal template for any engineering domain (games, systems, science, web, etc.).

## Running Tests

```bash
# Run all tests
node tests/run-all.js

# Run individual test files
node tests/lib/utils.test.js
node tests/lib/package-manager.test.js
node tests/hooks/hooks.test.js
```

## Architecture

The project is organized into several core components:

- **agents/** - Specialized subagents for delegation (planner, architect, code-reviewer, security-reviewer, refactor-cleaner, doc-updater)
- **skills/** - Workflow definitions and domain knowledge (continuous learning, python patterns, agentic engineering, cost-aware pipelines, etc.)
- **commands/** - Slash commands invoked by users (/plan, /learn, /skill-create, /model-route, /orchestrate, etc.)
- **hooks/** - Trigger-based automations (session persistence, context compaction, continuous learning observations)
- **rules/** - Always-follow guidelines (common: security, coding style, git, agents, patterns)
- **mcp-configs/** - MCP server configurations for external integrations
- **scripts/** - Cross-platform Node.js utilities for hooks and setup
- **tests/** - Test suite for scripts and utilities

## Key Commands

- `/plan` - Implementation planning (waits for user confirmation)
- `/orchestrate` - Sequential multi-agent workflow
- `/code-review` - Quality review
- `/learn` - Extract patterns from current session
- `/skill-create` - Generate skills from git history
- `/model-route` - Route task to optimal model (haiku/sonnet/opus)
- `/instinct-status` - Show learned instincts for current project
- `/verify` - Run verification checks (build, lint, tests)
- `/checkpoint` - Create or verify workflow checkpoint
- `/sessions` - Manage session history

## Core Mechanisms

### Hooks (Event-Driven Automation)
Hooks fire automatically before/after tool executions. Key hooks:
- **SessionStart**: Loads previous session summary into context
- **PreCompact**: Saves state before context window compression
- **Stop**: Persists session summary + extracts learnable patterns + tracks costs
- **suggest-compact**: Recommends manual `/compact` every ~50 tool calls
- **quality-gate**: Runs checks after every file edit

### Continuous Learning (Self-Evolution)
The instinct system observes sessions via hooks and extracts atomic learned behaviors:
- Observations stored per-project in `~/.claude/homunculus/projects/<hash>/`
- Haiku agent analyzes patterns in the background
- Instincts accumulate confidence (0.3-0.9) and can promote to global scope
- Use `/instinct-status`, `/learn`, `/skill-create` to manage

### Model Routing (Cost-Aware)
- **haiku**: classification, boilerplate, narrow edits, background analysis
- **sonnet**: implementation, refactoring (default)
- **opus**: architecture, deep review, ambiguous requirements

## Development Notes

- Cross-platform: Windows, macOS, Linux support via Node.js scripts
- Agent format: Markdown with YAML frontmatter (name, description, tools, model)
- Skill format: Markdown with clear sections (When to Use, How It Works, Examples)
- Hook format: JSON with matcher conditions and command/notification hooks
- Language support: Python (patterns + testing); all other languages use universal rules in `rules/common/`

## Adding Language Support

To extend the framework for a new language (e.g., Rust, C#, C++):
1. Add `skills/<language>-patterns/SKILL.md` with idiomatic patterns
2. Add `skills/<language>-testing/SKILL.md` with testing strategy
3. Add `rules/<language>/` directory extending `rules/common/`
4. Add a PostToolUse hook in `hooks.json` for auto-formatting/linting

## Contributing

Follow the formats in CONTRIBUTING.md:
- Agents: Markdown with frontmatter (name, description, tools, model)
- Skills: Clear sections (When to Use, How It Works, Examples)
- Commands: Markdown with description frontmatter
- Hooks: JSON with matcher and hooks array

File naming: lowercase with hyphens (e.g., `rust-patterns.md`, `verification-loop.md`)

````
