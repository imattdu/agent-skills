# Upstream Provenance

本目录内容直接同步自 draw.io 官方仓库，未修改上游 `SKILL.md` 与 `scripts/` 正文，便于后续追踪更新。

- **Upstream Repository**: https://github.com/jgraph/drawio-mcp
- **Upstream Path**: `plugins/antigravity/skills/drawio`
- **Upstream Commit**: `a180a6306781f224fd7108e0c634b9a9d698202b` (`2026-12-09T10:55:35Z`)
- **Fetched Date**: `2026-12-17`
- **License**: Apache-2.0（见同目录 [LICENSE](./LICENSE)）

## 检查上游更新

```bash
curl -s "https://api.github.com/repos/jgraph/drawio-mcp/commits?path=plugins/antigravity/skills/drawio&per_page=5" \
  | python3 -c "import sys,json; [print(c['sha'][:10], c['commit']['committer']['date'][:10], c['commit']['message'].splitlines()[0]) for c in json.load(sys.stdin)]"
```
