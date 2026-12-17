# agent-skills

个人沉淀的 AI Agent Skills 仓库，遵循通用 Agent Skills 目录规范（`skills/<skill-name>/SKILL.md`），兼容 Antigravity、Claude Code、Cursor、Codex 等支持 `SKILL.md` 的工具。

## 目录结构

```text
agent-skills/
├── skills/                  # 存放所有可复用 Skills（每个子目录独立成 Skill）
│   └── design-doc/          # 面向团队评审的技术设计方案 / RFC 全流程 Skill
│       ├── SKILL.md
│       └── references/
└── scripts/
    └── install-local.sh     # 将本仓库的 skills 软链到本地 Agent 配置目录
```

## 已收录 Skills

| Skill | 适用场景 | 入口文件 |
| :--- | :--- | :--- |
| `design-doc` | 技术设计方案 / RFC 的写前收敛、面向评审起草、多角色与无上下文读者盲审、评审意见消化及定稿清理 | [`skills/design-doc/SKILL.md`](./skills/design-doc/SKILL.md) |

## 本地启用（软链安装）

默认软链到 Antigravity 全局配置目录 `~/.gemini/config/skills/`，仓库内修改实时生效：

```bash
./scripts/install-local.sh
```

如需同步安装到其他 Agent 目录（如 Claude Code）：

```bash
./scripts/install-local.sh --target ~/.claude/skills
```

## 新增 Skill 约定

1. 在 `skills/<skill-name>/` 下创建小写连字符命名的目录及 `SKILL.md`（必须包含 `name`、`description` 的 YAML frontmatter）。
2. 主 `SKILL.md` 保持精炼高密度，长模板、审稿清单或风格规范放进同级 `references/` 并用相对路径引用。
3. 新增后运行 `./scripts/install-local.sh` 建立本地软链，并更新本 `README.md` 索引表。
