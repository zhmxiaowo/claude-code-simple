@echo off
echo ========================================================
echo   Everything-Claude-Code 核心提纯脚本 (纯前端通用版)
echo ========================================================
echo.

echo [1/6] 正在清理多余的特定语言和后端规则 (Rules)...
IF EXIST rules\golang rmdir /S /Q rules\golang
IF EXIST rules\python rmdir /S /Q rules\python
IF EXIST rules\rust rmdir /S /Q rules\rust
IF EXIST rules\ruby rmdir /S /Q rules\ruby
IF EXIST rules\java rmdir /S /Q rules\java
IF EXIST rules\php rmdir /S /Q rules\php
IF EXIST rules\elixir rmdir /S /Q rules\elixir
:: 保留 common 和 typescript/javascript

echo [2/6] 正在清理无用的 Agents (保留 Planner, Code-Reviewer, Orchestrator)...
del /Q agents\backend-engineer.md 2>nul
del /Q agents\database-admin.md 2>nul
del /Q agents\devops-engineer.md 2>nul
del /Q agents\go-expert.md 2>nul
del /Q agents\python-reviewer.md 2>nul
del /Q agents\chief-of-staff.md 2>nul
del /Q agents\security-auditor.md 2>nul

echo [3/6] 正在清理冗余的 Skills (清理数据库、部署、后端语言、商业分析等)...
del /Q skills\sql*.md 2>nul
del /Q skills\postgres*.md 2>nul
del /Q skills\supabase*.md 2>nul
del /Q skills\docker*.md 2>nul
del /Q skills\aws*.md 2>nul
del /Q skills\stripe*.md 2>nul
del /Q skills\railway*.md 2>nul
del /Q skills\go-*.md 2>nul
del /Q skills\py-*.md 2>nul
del /Q skills\rust-*.md 2>nul
del /Q skills\java-*.md 2>nul
del /Q skills\investor-*.md 2>nul
del /Q skills\market-research.md 2>nul
del /Q skills\article-writing.md 2>nul
del /Q skills\content-engine.md 2>nul
del /Q skills\frontend-slides.md 2>nul
:: 保留 continuous-learning.md, strategic-compact.md 等核心技能

echo [4/6] 正在清理多余的 Commands...
del /Q commands\db-migrate.md 2>nul
del /Q commands\go-build.md 2>nul
del /Q commands\py-test.md 2>nul
:: 保留 /plan, /code-review, /learn, /compact, /update-codemaps 等核心指令

echo [5/6] 正在清理多余的 Hooks (保留核心的 PreCompact, SessionStart, Stop 等)...
del /Q hooks\gofmt-trigger.* 2>nul
del /Q hooks\pylint-trigger.* 2>nul

echo [6/6] 正在清理多余且消耗 Token 的 MCP 配置...
del /Q mcp-configs\postgres.json 2>nul
del /Q mcp-configs\sqlite.json 2>nul
del /Q mcp-configs\mcp-memory-server.json 2>nul 
:: 官方承认 mcp-memory-server 目前只是个占位符，不仅没用还会白白消耗 Token，必须删掉。

echo.
echo ========================================================
echo 清理完成！多余功能已剔除，目前仅保留最强核心记忆与编排引擎。
echo ========================================================
pause