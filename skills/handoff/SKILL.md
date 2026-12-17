---
name: handoff
description: >-
  Generates a concise, high-signal phase handoff summary (30-60 lines) when a
  long conversation needs a clean restart or a complex task transitions between
  phases (e.g., research to implementation, implementation to review/docs).
  Use when the user asks for a handoff, summary for a new session, or when
  proactively wrapping up a completed phase to avoid lossy mid-task compaction.
---

# Phase Handoff Skill

When wrapping up a phase or preparing to continue in a fresh session, produce a concise **30–60 line** handoff summary with high signal-to-noise ratio. Base every file path, symbol, command, and status strictly on verified tool outputs or files read in this session.

## Required Structure (5 Sections)

```markdown
## Handoff: <简短任务标题>

### 1. 目标（Goal）
- 用 1–2 句话说明最终目标与验收标准。

### 2. 已完成与已确认决策（Done & Decisions）
- 已落地的改动或产出（仅列已验证完成的事项）。
- 用户已拍板的关键决策与明确排除的方案，避免新会话推翻重来。

### 3. 关键文件（Key Files）
- `<精确路径>`（关键符号或行号范围）：一句话说明职责或改动点。

### 4. 当前状态与未验证项（Status & Open Risks）
- 已通过的检查/测试与未运行的验证项。
- 当前未提交改动、环境依赖、已知阻塞或待决风险。

### 5. 下一步（Next Step）
1. 新会话可直接执行的第 1 个具体动作。
2. 第 2 个具体动作（最多 1–3 步）。
```

## Guidelines
- **精简克制**：只保留新会话真正需要的精确指针（路径、符号、命令、决策），不复述历史探索过程和已放弃的弯路。
- **不编造状态**：未实际跑过的测试或未核实的行为必须标明“未验证”，不能写“已完成”。
- **按需落盘**：默认直接输出在回复中方便用户复制开新会话；仅当用户要求保存为交接文件时，写入指定路径（或项目临时交接文件）。
