#!/usr/bin/env python3
"""Validate agent-skills repository integrity (stdlib only)."""

from __future__ import annotations

import os
import pathlib
import re
import subprocess
import sys

REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
SKILLS_DIR = REPO_ROOT / "skills"
RULES_DIR = REPO_ROOT / "rules"
GLOBAL_DIR = REPO_ROOT / "global"
README_PATH = REPO_ROOT / "README.md"
SCRIPTS_DIR = REPO_ROOT / "scripts"

LEAK_PATTERNS: list[tuple[str, re.Pattern[str]]] = [
    ("macOS user home path", re.compile(r"/Users/[A-Za-z0-9._-]+/")),
    ("personal email", re.compile(r"\b[A-Za-z0-9._%+-]+@(?:gmail|qq|163|126|outlook|icloud)\.com\b", re.I)),
    ("GitHub token", re.compile(r"\b(?:ghp|gho|ghu|ghs|ghr)_[A-Za-z0-9]{20,}\b")),
    ("API key prefix", re.compile(r"\bsk-[A-Za-z0-9]{20,}\b")),
]

# Allowed generic doc examples (relative path -> substring whitelist)
LEAK_ALLOWLIST: dict[str, tuple[str, ...]] = {
    "skills/drawio/SKILL.md": ("/mnt/c/Users/$WIN_USER",),
}

# Size & length guardrails
RULE_MAX_BYTES = 24_000  # Antigravity per-file rule truncation cap
RULE_WARN_LINES = 80
GLOBAL_WARN_LINES = 40
SKILL_WARN_LINES = 150


def parse_frontmatter(text: str) -> dict[str, str] | None:
    match = re.match(r"^---\n(.*?)\n---\n", text, re.S)
    if not match:
        return None
    fields: dict[str, str] = {}
    current_key: str | None = None
    buf: list[str] = []

    def flush() -> None:
        if current_key is not None:
            fields[current_key] = " ".join(x.strip() for x in buf if x.strip()).strip()

    for raw_line in match.group(1).splitlines():
        if re.match(r"^[A-Za-z0-9_-]+\s*:", raw_line):
            flush()
            key, val = raw_line.split(":", 1)
            current_key = key.strip()
            val = val.strip()
            buf = [] if val in (">", ">-", "|", "|-") else [val.strip('"\'')]
        elif current_key is not None:
            buf.append(raw_line)
    flush()
    return fields


def check_relative_links(md_path: pathlib.Path, errors: list[str]) -> None:
    text = md_path.read_text(encoding="utf-8")
    # Strip fenced code blocks and inline code spans to avoid example placeholder links
    text_no_code = re.sub(r"```.*?```", "", text, flags=re.S)
    text_no_code = re.sub(r"`[^`\n]+`", "", text_no_code)
    for raw_target in re.findall(r"\[[^\]]+\]\(([^)\n]+)\)", text_no_code):
        target = raw_target.strip()
        target = re.split(r"\s+[\"\']", target, maxsplit=1)[0].strip()
        if target.startswith("<") and target.endswith(">"):
            target = target[1:-1].strip()
        if not target or target.startswith("#"):
            continue
        if re.match(r"^[A-Za-z][A-Za-z0-9+.-]*:", target):
            continue
        if "<" in target or ">" in target:
            continue
        target_path = target.split("#", 1)[0].split("?", 1)[0].strip()
        if not target_path:
            continue
        resolved = (md_path.parent / target_path).resolve()
        if not resolved.exists():
            rel = md_path.relative_to(REPO_ROOT)
            errors.append(f"[broken-link] {rel}: target '{target}' does not exist")


def main() -> int:
    errors: list[str] = []
    warnings: list[str] = []
    skill_names: list[str] = []

    if not SKILLS_DIR.is_dir():
        print("ERROR: skills/ directory not found", file=sys.stderr)
        return 1

    # 1. Validate each skill directory, frontmatter, and relative links
    for entry in sorted(SKILLS_DIR.iterdir()):
        if not entry.is_dir():
            continue
        name = entry.name
        skill_md = entry / "SKILL.md"
        if not skill_md.is_file():
            errors.append(f"[missing-skill-md] skills/{name}/SKILL.md not found")
            continue

        if not re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", name):
            errors.append(f"[invalid-name] skills/{name} must be lowercase hyphenated")

        text = skill_md.read_text(encoding="utf-8")
        fm = parse_frontmatter(text)
        if fm is None:
            errors.append(f"[frontmatter] skills/{name}/SKILL.md missing YAML frontmatter")
        else:
            if fm.get("name") != name:
                errors.append(
                    f"[frontmatter] skills/{name}/SKILL.md name='{fm.get('name')}' != directory '{name}'"
                )
            if not fm.get("description"):
                errors.append(f"[frontmatter] skills/{name}/SKILL.md missing non-empty description")

        if not (entry / "UPSTREAM.md").is_file():
            line_count = len(text.splitlines())
            if line_count > SKILL_WARN_LINES:
                warnings.append(
                    f"[length] skills/{name}/SKILL.md has {line_count} lines (soft cap {SKILL_WARN_LINES}); consider moving details into references/"
                )

        check_relative_links(skill_md, errors)
        refs_dir = entry / "references"
        if refs_dir.is_dir():
            for ref_md in sorted(refs_dir.rglob("*.md")):
                check_relative_links(ref_md, errors)

        skill_names.append(name)

    # 1b. Validate optional rules/*.md
    rule_names: list[str] = []
    if RULES_DIR.is_dir():
        for rule_md in sorted(RULES_DIR.glob("*.md")):
            rname = rule_md.name
            rule_bytes = rule_md.read_bytes()
            rule_text = rule_bytes.decode("utf-8")
            if len(rule_bytes) > RULE_MAX_BYTES:
                errors.append(
                    f"[size-limit] rules/{rname} is {len(rule_bytes)} bytes (exceeds {RULE_MAX_BYTES}-byte cap)"
                )
            line_count = len(rule_text.splitlines())
            if line_count > RULE_WARN_LINES:
                warnings.append(
                    f"[length] rules/{rname} has {line_count} lines (soft cap {RULE_WARN_LINES})"
                )
            fm = parse_frontmatter(rule_text)
            if fm is None:
                errors.append(f"[frontmatter] rules/{rname} missing YAML frontmatter")
            else:
                if not fm.get("trigger"):
                    errors.append(f"[frontmatter] rules/{rname} missing trigger")
                if not fm.get("description"):
                    errors.append(f"[frontmatter] rules/{rname} missing non-empty description")
            check_relative_links(rule_md, errors)
            rule_names.append(rname)

    # 1c. Validate optional global/*.md (plain Markdown global instructions)
    global_names: list[str] = []
    if GLOBAL_DIR.is_dir():
        for global_md in sorted(GLOBAL_DIR.glob("*.md")):
            gname = global_md.name
            global_bytes = global_md.read_bytes()
            global_text = global_bytes.decode("utf-8")
            if not global_text.strip():
                errors.append(f"[global-empty] global/{gname} is empty")
            if len(global_bytes) > RULE_MAX_BYTES:
                errors.append(
                    f"[size-limit] global/{gname} is {len(global_bytes)} bytes (exceeds {RULE_MAX_BYTES}-byte cap)"
                )
            line_count = len(global_text.splitlines())
            if line_count > GLOBAL_WARN_LINES:
                warnings.append(
                    f"[length] global/{gname} has {line_count} lines (soft cap {GLOBAL_WARN_LINES})"
                )
            check_relative_links(global_md, errors)
            global_names.append(gname)

    # 2. Check README.md links & Skills/Rules table sync
    if not README_PATH.is_file():
        errors.append("[readme] README.md not found")
    else:
        readme_text = README_PATH.read_text(encoding="utf-8")
        check_relative_links(README_PATH, errors)
        listed = set(re.findall(r"\./skills/([a-z0-9-]+)/SKILL\.md", readme_text))
        actual = set(skill_names)
        for missing in sorted(actual - listed):
            errors.append(f"[readme-sync] skill '{missing}' exists under skills/ but is not linked in README.md")
        for stale in sorted(listed - actual):
            errors.append(f"[readme-sync] skill '{stale}' is linked in README.md but missing under skills/")
        listed_rules = set(re.findall(r"\./rules/([A-Za-z0-9_.-]+\.md)", readme_text))
        actual_rules = set(rule_names)
        for missing in sorted(actual_rules - listed_rules):
            errors.append(f"[readme-sync] rule '{missing}' exists under rules/ but is not linked in README.md")
        for stale in sorted(listed_rules - actual_rules):
            errors.append(f"[readme-sync] rule '{stale}' is linked in README.md but missing under rules/")
        listed_globals = set(re.findall(r"\./global/([A-Za-z0-9_.-]+\.md)", readme_text))
        actual_globals = set(global_names)
        for missing in sorted(actual_globals - listed_globals):
            errors.append(f"[readme-sync] global '{missing}' exists under global/ but is not linked in README.md")
        for stale in sorted(listed_globals - actual_globals):
            errors.append(f"[readme-sync] global '{stale}' is linked in README.md but missing under global/")

    # 3. Check shell scripts are executable and pass `bash -n`
    if SCRIPTS_DIR.is_dir():
        for sh_file in sorted(SCRIPTS_DIR.glob("*.sh")):
            rel = sh_file.relative_to(REPO_ROOT)
            if not os.access(sh_file, os.X_OK):
                errors.append(f"[script-perm] {rel} is not executable")
            res = subprocess.run(["bash", "-n", str(sh_file)], capture_output=True, text=True)
            if res.returncode != 0:
                errors.append(f"[script-syntax] {rel}: {res.stderr.strip()}")

    # 4. Scan repository text files for personal paths / secret leaks
    for path in sorted(REPO_ROOT.rglob("*")):
        if not path.is_file() or ".git" in path.parts:
            continue
        if path.resolve() == pathlib.Path(__file__).resolve():
            continue
        if path.suffix.lower() not in {".md", ".sh", ".py", ".js", ".json", ".yml", ".yaml", ".txt"}:
            continue
        rel_str = path.relative_to(REPO_ROOT).as_posix()
        allowed = LEAK_ALLOWLIST.get(rel_str, ())
        for lineno, line in enumerate(path.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
            if any(tok in line for tok in allowed):
                continue
            for label, pattern in LEAK_PATTERNS:
                if pattern.search(line):
                    errors.append(f"[leak:{label}] {rel_str}:{lineno}: {line.strip()[:80]}")

    if warnings:
        print(f"Warnings ({len(warnings)}):", file=sys.stderr)
        for warn in warnings:
            print(f"  - {warn}", file=sys.stderr)

    if errors:
        print(f"Validation FAILED ({len(errors)} issue(s)):", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    print(
        f"Validation PASSED: {len(skill_names)} skill(s) ({', '.join(skill_names)}), "
        f"{len(rule_names)} rule(s) ({', '.join(rule_names) or 'none'}), "
        f"{len(global_names)} global(s) ({', '.join(global_names) or 'none'})."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
