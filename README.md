# agent-skills

个人沉淀的 AI Agent Skills 仓库，遵循通用 Agent Skills 目录规范（`skills/<skill-name>/SKILL.md`），兼容 Antigravity、Claude Code、Cursor、Codex 等支持 `SKILL.md` 的工具。

## 目录结构

```text
agent-skills/
├── skills/                  # 存放所有可复用 Skills（每个子目录独立成 Skill）
│   ├── design-doc/          # 面向团队评审的技术设计方案 / RFC 全流程 Skill（联动 drawio 出图）
│   ├── drawio/              # 官方 draw.io 图表生成与导出 Skill（源自 jgraph/drawio-mcp）
│   ├── handoff/             # 长会话与阶段交接高信噪比摘要 Skill
│   └── web-ui-design/       # 网页界面设计定调、反 AI 味审美、工程底线与双视口真浏览器验收 Skill
├── rules/                   # 轻量通用工程护栏规则（Antigravity Rules / Codex AGENTS.md 通用）
│   └── dev-workflow.md      # 开发、调试定位根因、分级验证与交付前自查规范
└── scripts/
    ├── install-local.sh     # 将本仓库的 skills / rules 软链或复制到本地 Agent 配置目录
    └── validate-skills.py   # 校验 Skill/Rule frontmatter、相对链接、README 同步与防泄露扫描
```

## 已收录 Skills

| Skill | 适用场景 | 入口文件 |
| :--- | :--- | :--- |
| `design-doc` | 面向研发团队评审的 S / M / L 三档设计方案与 RFC 全流程：第一屏亮改前/改后与核心设计、联动 `drawio` 出图自检、分级预审及评审意见反盲从消化 | [`skills/design-doc/SKILL.md`](./skills/design-doc/SKILL.md) |
| `drawio` | 生成原生 `.drawio` 图表（Mermaid 转换 / XML + ELK 自动排版），支持导出内嵌可编辑源码的 PNG / SVG / PDF 或浏览器预览链接（上游：[jgraph/drawio-mcp](https://github.com/jgraph/drawio-mcp)，Apache-2.0） | [`skills/drawio/SKILL.md`](./skills/drawio/SKILL.md) |
| `handoff` | 长会话重启或阶段切换时生成 30–60 行高信噪比交接摘要（目标、已定决策、关键文件、未验证项与下一步） | [`skills/handoff/SKILL.md`](./skills/handoff/SKILL.md) |
| `web-ui-design` | 网页界面、前端页面、HTML 原型、后台仪表盘与文档站的新建/重构/微调/UI 审查：4 模式视觉定调、反 AI 味 2.0、交互与无障碍工程清单及双视口真浏览器截图验收 | [`skills/web-ui-design/SKILL.md`](./skills/web-ui-design/SKILL.md) |

## 已收录 Rules（可选通用工程护栏）

| Rule | 适用场景 | 入口文件 |
| :--- | :--- | :--- |
| `dev-workflow.md` | 编写、修改、重构或调试代码时的底线规范：贴合上下文、最小必要改动、先定根因再修 Bug、按风险分级验证（禁改断言凑绿灯）及 `git diff` 交付自查 | [`rules/dev-workflow.md`](./rules/dev-workflow.md) |

> **跨工具说明**：Antigravity 可直接通过 `--with-rules` 软链到 `~/.gemini/config/rules/`；Codex / Claude Code 用户可将其正文（去掉 YAML frontmatter）合并到全局 `~/.codex/AGENTS.md` 或 `~/.claude/CLAUDE.md`。

## 一句话让 AI Agent 自动安装（推荐）

直接复制下面任一段提示词发给 **Antigravity / Codex / Claude Code** 即可自动拉取仓库、按需安装并完成环境校验：

### 1. 安装全部 Skills + Rules（首次安装 / 日常更新）

```text
请从 https://github.com/imattdu/agent-skills 安装或更新全部 skills 与 rules：

执行要求：
1. 若当前工作区或已有软链已指向该仓库本地路径则复用，否则默认使用 ~/.agent-skills（不要全盘搜索）；不存在则 clone，已存在则用 git pull --ff-only 更新（若有未提交改动或不在默认分支，先暂停询问）。
2. 阅读仓库 README.md，按文档方式以目录软链安装全部 skills 到当前 Agent 目录；遇到已存在的同名非软链目录先询问，不要直接覆盖（若本机装有其他 Agent，完成后可询问我是否同步）。
3. 按 README.md 同步安装 rules：Antigravity 走软链；Codex / Claude Code 按 README 说明去掉 YAML frontmatter 合并到 AGENTS.md / CLAUDE.md，保留原有内容不覆盖，已有旧版区块则原地替换更新（勿重复追加）。
4. 检查 drawio --version（若 ~/.local/bin 不在 PATH，改查 ~/.local/bin/drawio --version 并提示我配置 PATH，勿擅自修改 shell 配置文件）：
   - 不可用时，macOS 若缺客户端先征求同意再通过 brew 安装，再按 README 配置 wrapper 并验证；
   - 非 macOS 仅汇报缺失与安装建议，不自动安装。
5. 完成后汇报已安装的 skills 软链路径、rules 状态与 drawio 校验结果。
```

### 2. 只安装指定的 Skills / Rules（只需改顶部清单）

> 提示：按需增删 `skills` / `rules` 名称，不装规则可将 `rules` 改为「无」或删掉该行；不确定可选名称，直接把顶部三行替换为「请从 https://github.com/imattdu/agent-skills 先列出可选 skills 与 rules 再问我装哪些」。

```text
请从 https://github.com/imattdu/agent-skills 仅安装以下内容：
- skills：design-doc, drawio
- rules：dev-workflow

执行要求：
1. 若当前工作区或已有软链已指向该仓库本地路径则复用，否则默认使用 ~/.agent-skills（不要全盘搜索）；不存在则 clone，已存在则用 git pull --ff-only 更新（若有未提交改动或不在默认分支，先暂停询问）。
2. 阅读仓库 README.md，仅对上面列出的 skills 按文档方式以目录软链安装到当前 Agent 目录；遇到已存在的同名非软链目录先询问，不要直接覆盖（若本机装有其他 Agent，完成后可询问我是否同步）。
3. 若上面指定了 rules（非空且非「无」），按 README.md 仅安装对应 rules：Antigravity 走软链；Codex / Claude Code 去掉 YAML frontmatter 合并到 AGENTS.md / CLAUDE.md，保留原有内容不覆盖，已有旧版区块则原地替换更新（勿重复追加）。
4. 仅当本次包含 drawio 或 design-doc 时，检查 drawio --version（若 ~/.local/bin 不在 PATH，改查 ~/.local/bin/drawio --version 并提示我配置 PATH，勿擅自修改 shell 配置文件）：
   - 不可用时，macOS 若缺客户端先征求同意再通过 brew 安装，再按 README 配置 wrapper 并验证；
   - 非 macOS 仅汇报缺失与安装建议，不自动安装。
5. 完成后汇报已安装的 skills 软链路径、rules 状态与校验结果。
```

---

## 本地命令行安装（默认软链，单一事实源）

默认软链到 Antigravity 全局配置目录 `~/.gemini/config/skills/`，仓库内修改实时生效：

```bash
./scripts/install-local.sh
```

常用组合：

```bash
# 查看仓库里有哪些可安装 Skills 与 Rules
./scripts/install-local.sh --list

# 一键同时软链到 Antigravity + Codex，并同步安装 Antigravity Rules
./scripts/install-local.sh --all --with-rules

# 只安装指定某几个 Skill
./scripts/install-local.sh --all --skill design-doc --skill drawio

# 安装到其他 Agent 目录，或改用复制模式（--copy）
./scripts/install-local.sh --target ~/.codex/skills
./scripts/install-local.sh --target ~/.claude/skills
./scripts/install-local.sh --target ~/.codex/skills --copy --force
```

### macOS 配置 `drawio` CLI（供 `drawio` 与 `design-doc` 导出图片）

安装 [draw.io Desktop](https://github.com/jgraph/drawio-desktop/releases) 后，使用 wrapper 脚本加入 `PATH`（macOS Electron 应用不要直接建软链，否则会报 `Unable to find helper app`）：

```bash
cat <<'EOF' > ~/.local/bin/drawio
#!/usr/bin/env bash
exec /Applications/draw.io.app/Contents/MacOS/draw.io "$@"
EOF
chmod +x ~/.local/bin/drawio
drawio --version
```

## 新增与校验约定

1. 在 `skills/<skill-name>/` 下创建小写连字符命名的目录及 `SKILL.md`（必须包含 `name`、`description` 的 YAML frontmatter）。
2. 主 `SKILL.md` 保持精炼高密度，长模板、审稿清单或风格规范放进同级 `references/` 并用相对路径引用。
3. 新增或修改后运行校验脚本并同步软链：
   ```bash
   python3 scripts/validate-skills.py
   ./scripts/install-local.sh --all
   ```

## License

- 仓库自研内容与脚本采用 [MIT License](./LICENSE)。
- 引入的第三方 Skill（如 `skills/drawio` 源自 [jgraph/drawio-mcp](https://github.com/jgraph/drawio-mcp)）保留各自目录内的原始开源协议与上游来源说明（`LICENSE` / `UPSTREAM.md`）。
