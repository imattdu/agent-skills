# agent-skills

个人沉淀的 AI Agent Skills 仓库，遵循通用 Agent Skills 目录规范（`skills/<skill-name>/SKILL.md`），兼容 Antigravity、Claude Code、Cursor、Codex 等支持 `SKILL.md` 的工具。

## 目录结构

```text
agent-skills/
├── skills/                  # 存放所有可复用 Skills（每个子目录独立成 Skill）
│   ├── design-doc/          # 面向团队评审的技术设计方案 / RFC 全流程 Skill（联动 drawio 出图）
│   ├── drawio/              # 官方 draw.io 图表生成与导出 Skill（源自 jgraph/drawio-mcp）
│   ├── handoff/             # 长会话与阶段交接高信噪比摘要 Skill
│   └── web-ui-design/       # 网页界面设计审美规范与双视口真浏览器验收 Skill
└── scripts/
    └── install-local.sh     # 将本仓库的 skills 软链到本地 Agent 配置目录
```

## 已收录 Skills

| Skill | 适用场景 | 入口文件 |
| :--- | :--- | :--- |
| `design-doc` | 技术设计方案 / RFC 的写前收敛、面向评审起草（联动 `drawio` 产出高清可编辑架构图）、多角色与无上下文读者盲审、评审意见消化及定稿清理 | [`skills/design-doc/SKILL.md`](./skills/design-doc/SKILL.md) |
| `drawio` | 生成原生 `.drawio` 图表（Mermaid 转换 / XML + ELK 自动排版），支持导出内嵌可编辑源码的 PNG / SVG / PDF 或浏览器预览链接（上游：[jgraph/drawio-mcp](https://github.com/jgraph/drawio-mcp)，Apache-2.0） | [`skills/drawio/SKILL.md`](./skills/drawio/SKILL.md) |
| `handoff` | 长会话重启或阶段切换时生成 30–60 行高信噪比交接摘要（目标、已定决策、关键文件、未验证项与下一步） | [`skills/handoff/SKILL.md`](./skills/handoff/SKILL.md) |
| `web-ui-design` | 网页界面、前端页面、HTML 原型、后台仪表盘与文档站的视觉审美约束、Design Tokens 及双视口真浏览器截图验收 | [`skills/web-ui-design/SKILL.md`](./skills/web-ui-design/SKILL.md) |

## 一句话让 AI Agent 自动安装（推荐）

直接复制下面任一段提示词发给 **Antigravity / Codex / Claude Code** 即可自动拉取仓库、按需安装并完成环境校验：

### 1. 安装全部 Skills（换新电脑 / 首次接入）

```text
请帮我安装 GitHub 私有仓库 https://github.com/imattdu/agent-skills 里的全部 skills：
1. 如果 ~/Workspace/agy/agent-skills 不存在就 clone 下来，已存在则 git pull 更新。
2. 根据你当前所处的 Agent 环境选择对应的全局 skills 目录（Antigravity 用 ~/.gemini/config/skills，Codex 用 ~/.codex/skills，Claude Code 用 ~/.claude/skills；如果本机同时有 Antigravity 和 Codex，直接运行 ./scripts/install-local.sh --all），默认用目录软链接安装。
3. 如果本机已安装 /Applications/draw.io.app 但尚未配置 drawio CLI，按 README 中的 macOS wrapper 脚本方式配置 ~/.local/bin/drawio 并运行 drawio --version 验证。
4. 完成后汇报已安装的 skills 列表和验证结果。
```

### 2. 只安装指定的某几个 Skill（按需挑选）

把下面括号里的名称换成你想装的（如 `design-doc`、`drawio`、`handoff`、`web-ui-design`）：

```text
请帮我从 https://github.com/imattdu/agent-skills 只安装指定 skills：[design-doc, drawio]：
1. 如果 ~/Workspace/agy/agent-skills 不存在就 clone 下来，已存在则 git pull 更新。
2. 运行 ./scripts/install-local.sh --target <当前Agent全局skills目录> --skill design-doc --skill drawio（若需同时装到 Antigravity 和 Codex 则改用 --all）。
3. 若包含 drawio 或 design-doc 且本机有 /Applications/draw.io.app，顺手检查/配置 ~/.local/bin/drawio wrapper 并验证 drawio --version。
4. 完成后汇报软链路径与校验结果。
```

---

## 本地命令行安装（默认软链，单一事实源）

默认软链到 Antigravity 全局配置目录 `~/.gemini/config/skills/`，仓库内修改实时生效：

```bash
./scripts/install-local.sh
```

常用组合：

```bash
# 查看仓库里有哪些可安装 Skills
./scripts/install-local.sh --list

# 一键同时软链到 Antigravity + Codex（~/.gemini/config/skills 与 ~/.codex/skills）
./scripts/install-local.sh --all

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

## 新增 Skill 约定

1. 在 `skills/<skill-name>/` 下创建小写连字符命名的目录及 `SKILL.md`（必须包含 `name`、`description` 的 YAML frontmatter）。
2. 主 `SKILL.md` 保持精炼高密度，长模板、审稿清单或风格规范放进同级 `references/` 并用相对路径引用。
3. 新增后运行 `./scripts/install-local.sh` 建立本地软链，并更新本 `README.md` 索引表。
