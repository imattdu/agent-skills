#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS_SRC="${REPO_ROOT}/skills"
TARGET_DIR="${HOME}/.gemini/config/skills"
FORCE=0

usage() {
  cat <<'EOF'
Usage: ./scripts/install-local.sh [--target <skills-dir>] [--force]

Symlinks every skill under ./skills/<name> (containing SKILL.md) into the target
agent skills directory (default: ~/.gemini/config/skills).

Options:
  --target <dir>  Destination skills directory (e.g. ~/.claude/skills)
  --force         Replace existing non-symlink directories (backs up with .bak)
  -h, --help      Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target)
      TARGET_DIR="$2"
      shift 2
      ;;
    --force)
      FORCE=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

mkdir -p "${TARGET_DIR}"

count=0
for skill_dir in "${SKILLS_SRC}"/*; do
  [[ -d "${skill_dir}" && -f "${skill_dir}/SKILL.md" ]] || continue
  skill_name="$(basename "${skill_dir}")"
  dest="${TARGET_DIR}/${skill_name}"

  if [[ -L "${dest}" ]]; then
    current_target="$(readlink "${dest}")"
    if [[ "${current_target}" == "${skill_dir}" ]]; then
      echo "[ok]      ${skill_name} -> ${skill_dir}"
    else
      ln -sfn "${skill_dir}" "${dest}"
      echo "[updated] ${skill_name} -> ${skill_dir}"
    fi
  elif [[ -e "${dest}" ]]; then
    if [[ "${FORCE}" -eq 1 ]]; then
      backup="${dest}.bak.$(date +%Y%m%d%H%M%S)"
      mv "${dest}" "${backup}"
      ln -s "${skill_dir}" "${dest}"
      echo "[linked]  ${skill_name} -> ${skill_dir} (backed up existing to ${backup})"
    else
      echo "[skip]    ${dest} already exists and is not a symlink (re-run with --force to replace)" >&2
      continue
    fi
  else
    ln -s "${skill_dir}" "${dest}"
    echo "[linked]  ${skill_name} -> ${skill_dir}"
  fi
  count=$((count + 1))
done

echo "Done. Processed ${count} skill(s) into ${TARGET_DIR}."
