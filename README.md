# agent-skills

个人沉淀的 AI Agent Skills 与工程规则仓库，遵循通用 Agent Skills 目录规范（`skills/<skill-name>/SKILL.md`），兼容 Antigravity、Claude Code、Cursor、Codex 等支持 `SKILL.md` 的工具。

## 日常协作流（默认零记忆负担）

接入后日常无需背命令，直接用大白话提需求即可，规则与 Skills 会按阶段自动串联：

- **接需求与对齐**：`dev-workflow` 自动分流——小改动直接动手；模糊需求先查代码再出 2–4 个选择题收敛，给 5–10 行极简方案确认（仅跨团队评审或架构级改动转 `design-doc` + `drawio`）。
- **编码与专项**：前端界面走 `web-ui-design`、后端接口契约走 `api-doc`，改完按风险分级静态+动态验证。
- **把关与沉淀**：中大型改动自动触发 `code-review` 独立只读审查；踩到非显性暗坑时顺手提醒补录 `agents-md`；长会话或跨阶段切换用 `handoff` 交接。

## 目录结构

```text
agent-skills/
├── skills/                  # 存放所有可复用 Skills（每个子目录独立成 Skill）
│   ├── agents-md/           # 项目 AGENTS.md / CLAUDE.md 生成、瘦身与踩坑沉淀 Skill
│   ├── api-doc/             # 后端 API 接口文档、源码提取、契约评审与 OpenAPI 3.1 导出 Skill
│   ├── code-review/         # 独立只读子 Agent + 高危 Codex 跨模型复审的代码审查 Skill
│   ├── design-doc/          # 面向团队评审的技术设计方案 / RFC 全流程 Skill（联动 drawio 出图）
│   ├── drawio/              # 官方 draw.io 图表生成与导出 Skill（源自 jgraph/drawio-mcp）
│   ├── handoff/             # 长会话与阶段交接高信噪比摘要 Skill
│   └── web-ui-design/       # 网页界面设计定调、反 AI 味审美、工程底线与双视口真浏览器验收 Skill
├── rules/                   # 条件触发的轻量工程护栏规则（Antigravity Rules / Codex AGENTS.md 通用）
│   └── dev-workflow.md      # 需求分级对齐、开发调试、分级验证、交付自查与 code-review/agents-md 联动规范
├── global/                  # 常驻全局指令模板（不放在仓库根目录，避免被误识别为本仓库项目规则）
│   └── GEMINI.md            # 全局沟通、事实核实与对外写入前确认底线（Antigravity / Codex / Claude 通用）
└── scripts/
    ├── install-local.sh     # 将本仓库的 skills / rules / global 软链或复制到本地 Agent 配置目录
    └── validate-skills.py   # 校验 frontmatter、相对链接、README 同步、篇幅体积与防泄露扫描
```

## 已收录 Skills

| Skill | 适用场景 | 入口文件 |
| :--- | :--- | :--- |
| `agents-md` | 为项目创建、瘦身更新或补录踩坑到根目录/子目录 `AGENTS.md`（及 `CLAUDE.md`）：最多 3 章节、目标 30–80 行，只留实测命令、环境红线、测试/架构 Gotchas 与条件指针 | [`skills/agents-md/SKILL.md`](./skills/agents-md/SKILL.md) |
| `api-doc` | 后端 API 接口文档的源码逆向提取、前后端联调契约编写、破坏性变更与接口评审，以及按需导出 OpenAPI 3.1 | [`skills/api-doc/SKILL.md`](./skills/api-doc/SKILL.md) |
| `code-review` | 通过全新只读子 Agent 隔离实现上下文，对代码改动/分支 diff 做分级审查（`P0/P1/P2`）；本机已装 Codex CLI 时，高危或按需叠加跨模型复审并支持最多 2 轮修复闭环 | [`skills/code-review/SKILL.md`](./skills/code-review/SKILL.md) |
| `design-doc` | 面向研发团队评审的 S / M / L 三档设计方案与 RFC 全流程：第一屏亮改前/改后与核心设计、联动 `drawio` 出图自检、分级预审及评审意见反盲从消化 | [`skills/design-doc/SKILL.md`](./skills/design-doc/SKILL.md) |
| `drawio` | 生成原生 `.drawio` 图表（Mermaid 转换 / XML + ELK 自动排版），支持导出内嵌可编辑源码的 PNG / SVG / PDF 或浏览器预览链接（上游：[jgraph/drawio-mcp](https://github.com/jgraph/drawio-mcp)，Apache-2.0） | [`skills/drawio/SKILL.md`](./skills/drawio/SKILL.md) |
| `handoff` | 长会话重启或阶段切换时生成 30–60 行高信噪比交接摘要（目标、已定决策、关键文件、未验证项与下一步） | [`skills/handoff/SKILL.md`](./skills/handoff/SKILL.md) |
| `web-ui-design` | 网页界面、前端页面、HTML 原型、后台仪表盘与文档站的新建/重构/微调/UI 审查：4 模式视觉定调、反 AI 味 2.0、交互与无障碍工程清单及双视口真浏览器截图验收 | [`skills/web-ui-design/SKILL.md`](./skills/web-ui-design/SKILL.md) |

## 已收录 Rules 与全局指令（可选通用护栏）

| 文件 | 类型 | 适用场景 | 入口文件 |
| :--- | :--- | :--- | :--- |
| `GEMINI.md` | 常驻全局指令 | 简洁中文回复、事实核实不编造、对外写入/高危操作前先预览确认 | [`global/GEMINI.md`](./global/GEMINI.md) |
| `dev-workflow.md` | 条件触发 Rule | 提出开发需求或编写/修改/调试代码时的默认流：小改动直做、模糊需求先查后问（选择题收敛 + 极简方案确认，复杂架构转 `design-doc`）、先定根因、分级验证（禁改断言）、`git diff` 自查、暗坑提醒补录 `agents-md` 及中大型改动自动 `code-review` | [`rules/dev-workflow.md`](./rules/dev-workflow.md) |

> **跨工具说明**：`global/GEMINI.md` 与 `rules/*.md` 均为可选通用护栏，不同 Agent 的接入方式见下方「跨 Agent 与跨系统适配表」。

## 一句话让 AI Agent 自动安装（推荐）

适用于 **macOS / Linux / Windows** 及任意支持 `SKILL.md` 的 AI Agent（Antigravity、Codex、Claude Code、Cursor、Windsurf、Copilot、OpenCode 等），复制发给你的 Agent 即可：

### 1. 安装或更新全部 Skills + Rules

```text
请从 https://github.com/imattdu/agent-skills 安装或更新全部 skills 与 rules：

1. 仓库位置：若当前工作区或已有配置已指向该仓库则复用，否则默认使用
   用户主目录下的 .agent-skills（不要全盘搜索）。不存在则 clone，
   已存在则 git pull --ff-only（若有未提交改动或非默认分支先暂停询问）。
2. 自动识别你当前的操作系统与 Agent 环境，阅读仓库 README.md 的适配表：
   - 安装全部 skills（支持目录软链/联接则优先链接，受限环境如无权限
     Windows 改用目录复制）；
   - 按当前 Agent 规范接入全部 rules 与 global/GEMINI.md（需合并进全局指令
     文件时，保留原有内容，已有旧版区块则原地替换，勿重复追加）。
   遇到已存在的同名本地文件或非软链目录先询问，不要直接覆盖。
3. 检测 draw.io CLI 是否可用；不可用时先说明当前系统的安装方案，
   征得我同意后再协助安装与配置，勿擅自修改 shell 配置文件。
4. 完成后汇报：仓库路径、已安装的 skills/rules 位置与 draw.io 检测结果。
```

### 2. 按需只安装指定的 Skills / Rules（只需改前两行）

> 不确定可选名称时，可直接发给 Agent：`请先读取 https://github.com/imattdu/agent-skills 的 README，列出可选 skills 与 rules 再问我装哪些`。不装规则时删掉 `rules` 行或写 `无`。

```text
请从 https://github.com/imattdu/agent-skills 仅安装以下内容：
- skills：design-doc, drawio
- rules：dev-workflow

1. 复用已有本地仓库或 clone 到用户主目录下的 .agent-skills（勿全盘搜索）；
   已存在则 git pull --ff-only（有未提交改动或非默认分支先暂停询问）。
2. 自动识别当前操作系统与 Agent，阅读 README.md 仅安装上面列出的项：
   - skills 优先目录软链/联接，不支持则自动降级为复制；
   - rules 非空时按当前 Agent 规范接入（合并类文件保留原内容、旧区块原地替换）。
   遇到已有同名本地文件或非软链目录先询问，不要直接覆盖。
3. 仅当包含 drawio 或 design-doc 时检测 draw.io CLI；不可用时先说明
   当前系统安装方案，征得同意后再协助安装配置，勿擅自修改 shell 配置。
4. 完成后汇报安装路径与检测结果。
```

---

## 跨 Agent 与跨系统适配表

### 1. 常见 Agent 目录映射

| Agent | 全局 Skills 目录 | 全局指令（`global/GEMINI.md`）与 Rules 接入方式 |
| :--- | :--- | :--- |
| **Antigravity** | `~/.gemini/config/skills/` | `global/GEMINI.md` 复制/合并到 `~/.gemini/config/GEMINI.md`；`rules/*.md` 软链或复制到 `~/.gemini/config/rules/` |
| **Codex** | `~/.codex/skills/`（或 `~/.agents/skills/`） | 将 `global/GEMINI.md` 与 `rules/*.md` 正文（去 YAML frontmatter）合并到 `~/.codex/AGENTS.md` |
| **Claude Code** | `~/.claude/skills/` | 将 `global/GEMINI.md` 与 `rules/*.md` 正文（去 YAML frontmatter）合并到 `~/.claude/CLAUDE.md` |
| **Cursor / Windsurf / Copilot / OpenCode 等** | 按该 Agent 约定的全局或项目 `.agents/skills/` 目录 | 将 `global/GEMINI.md` 与 `rules/*.md` 正文合并到对应全局/项目规则文件 |

### 2. 命令行安装（macOS / Linux / Windows）

* **macOS / Linux**（默认目录软链，仓库改完即时生效）：
  ```bash
  # 查看可选 Skills、Rules 与 Global 指令
  ./scripts/install-local.sh --list

  # 默认安装全部 Skills 到 Antigravity（~/.gemini/config/skills）
  ./scripts/install-local.sh

  # 同时软链到 Antigravity + Codex，并安装 Rules（加 --with-global 可一并同步 GEMINI.md，已有本地文件默认跳过）
  ./scripts/install-local.sh --all --with-rules
  ./scripts/install-local.sh --all --with-rules --with-global

  # 按需只装指定 Skill，或指定其他目标目录 / 复制模式
  ./scripts/install-local.sh --target ~/.claude/skills --skill design-doc --skill drawio
  ./scripts/install-local.sh --target ~/.codex/skills --copy --force
  ```
* **Windows**：
  * **PowerShell**：将 `skills\<name>` 整个目录复制到对应 Agent 的全局 skills 目录（如 `%USERPROFILE%\.codex\skills\` 或 `%USERPROFILE%\.gemini\config\skills\`）；如已开启开发者模式，也可用 `cmd /c mklink /J "<目标>" "<源目录>"` 建目录联接。
  * **Git Bash / WSL**：可直接使用 `./scripts/install-local.sh --target <目录> --copy`。

### 3. 配置 `draw.io` CLI（供 `drawio` 与 `design-doc` 导出高清图）

需先安装 [draw.io Desktop](https://github.com/jgraph/drawio-desktop/releases)，各系统验证与配置方式如下：

* **macOS**：可用 `brew install --cask drawio` 安装，随后用 wrapper 脚本加入 `PATH`（**不要直接建软链**，否则 Electron 会报 `Unable to find helper app`）：
  ```bash
  mkdir -p ~/.local/bin
  cat <<'EOF' > ~/.local/bin/drawio
  #!/usr/bin/env bash
  exec /Applications/draw.io.app/Contents/MacOS/draw.io "$@"
  EOF
  chmod +x ~/.local/bin/drawio
  drawio --version
  ```
* **Linux**：通过官方 `.deb` / `.rpm` / AppImage / Snap 安装后，运行 `drawio --version` 验证。
* **Windows**：可用 `winget install JGraph.Draw` 安装，命令行可执行文件为 `draw.io.exe`（默认路径通常在 `C:\Program Files\draw.io\draw.io.exe` 或 `%LOCALAPPDATA%\Programs\draw.io\draw.io.exe`），运行 `& "<路径>\draw.io.exe" --version` 验证。

## 新增与校验约定

1. 在 `skills/<skill-name>/` 下创建小写连字符命名的目录及 `SKILL.md`（必须包含 `name`、`description` 的 YAML frontmatter）。
2. 主 `SKILL.md` 保持精炼高密度（自研建议 ≤ 150 行），长模板、审稿清单或风格规范放进同级 `references/` 并用相对路径引用；`rules/*.md` 与 `global/*.md` 单文件不可超过 24 KB。
3. 新增或修改后运行校验脚本（覆盖 frontmatter、相对链接、README 同步、篇幅体积与防泄露扫描）并同步软链：
   ```bash
   python3 scripts/validate-skills.py
   ./scripts/install-local.sh --all --with-rules
   # 如修改了 global/GEMINI.md 且本地未建软链，可加 --with-global（已有本地文件需确认后再用 --force）
   ```

## License

- 仓库自研内容与脚本采用 [MIT License](./LICENSE)。
- 引入的第三方 Skill（如 `skills/drawio` 源自 [jgraph/drawio-mcp](https://github.com/jgraph/drawio-mcp)）保留各自目录内的原始开源协议与上游来源说明（`LICENSE` / `UPSTREAM.md`）。
