#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS_SRC="${REPO_ROOT}/skills"
TARGETS=()
SELECTED_SKILLS=()
MODE="symlink"
FORCE=0
LIST_ONLY=0

usage() {
  cat <<'EOF'
Usage: ./scripts/install-local.sh [options]

Installs skills under ./skills/<name> (containing SKILL.md) into one or more
local agent skills directories (default: ~/.gemini/config/skills via symlink).

Options:
  --skill <name>  Install only the specified skill (repeatable; default: all)
  --list          List available skills in this repository and exit
  --target <dir>  Destination skills directory (repeatable; e.g. ~/.codex/skills)
  --all           Install into both Antigravity (~/.gemini/config/skills)
                  and Codex (~/.codex/skills)
  --copy          Copy skill directories instead of symlinking
  --force         Replace existing non-symlink directories (backs up with .bak)
  -h, --help      Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --skill)
      SELECTED_SKILLS+=("$2")
      shift 2
      ;;
    --list)
      LIST_ONLY=1
      shift
      ;;
    --target)
      TARGETS+=("$2")
      shift 2
      ;;
    --all)
      TARGETS+=("${HOME}/.gemini/config/skills" "${HOME}/.codex/skills")
      shift
      ;;
    --copy)
      MODE="copy"
      shift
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

list_available_skills() {
  for skill_dir in "${SKILLS_SRC}"/*; do
    [[ -d "${skill_dir}" && -f "${skill_dir}/SKILL.md" ]] || continue
    basename "${skill_dir}"
  done
}

if [[ "${LIST_ONLY}" -eq 1 ]]; then
  list_available_skills
  exit 0
fi

# Build final list of skill directories to install
SKILL_DIRS=()
if [[ ${#SELECTED_SKILLS[@]} -eq 0 ]]; then
  for skill_dir in "${SKILLS_SRC}"/*; do
    [[ -d "${skill_dir}" && -f "${skill_dir}/SKILL.md" ]] || continue
    SKILL_DIRS+=("${skill_dir}")
  done
else
  for name in "${SELECTED_SKILLS[@]}"; do
    candidate="${SKILLS_SRC}/${name}"
    if [[ ! -d "${candidate}" || ! -f "${candidate}/SKILL.md" ]]; then
      echo "Error: skill '${name}' not found under ${SKILLS_SRC}." >&2
      echo "Available skills: $(list_available_skills | tr '\n' ' ')" >&2
      exit 1
    fi
    SKILL_DIRS+=("${candidate}")
  done
fi

if [[ ${#TARGETS[@]} -eq 0 ]]; then
  TARGETS=("${HOME}/.gemini/config/skills")
fi

install_into_target() {
  local target_dir="$1"
  mkdir -p "${target_dir}"

  local count=0
  for skill_dir in "${SKILL_DIRS[@]}"; do
    local skill_name
    skill_name="$(basename "${skill_dir}")"
    local dest="${target_dir}/${skill_name}"

    if [[ "${MODE}" == "copy" ]]; then
      if [[ -L "${dest}" ]]; then
        rm -f "${dest}"
      elif [[ -e "${dest}" ]]; then
        if [[ "${FORCE}" -eq 1 ]]; then
          rm -rf "${dest}"
        else
          echo "[skip]    ${dest} already exists (re-run with --copy --force to overwrite)" >&2
          continue
        fi
      fi
      cp -R "${skill_dir}" "${dest}"
      echo "[copied]  ${skill_name} -> ${dest}"
      count=$((count + 1))
      continue
    fi

    if [[ -L "${dest}" ]]; then
      local current_target
      current_target="$(readlink "${dest}")"
      if [[ "${current_target}" == "${skill_dir}" ]]; then
        echo "[ok]      ${skill_name} -> ${skill_dir}"
      else
        ln -sfn "${skill_dir}" "${dest}"
        echo "[updated] ${skill_name} -> ${skill_dir}"
      fi
    elif [[ -e "${dest}" ]]; then
      if [[ "${FORCE}" -eq 1 ]]; then
        local backup="${dest}.bak.$(date +%Y%m%d%H%M%S)"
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

  echo "Done (${MODE}). Processed ${count} skill(s) into ${target_dir}."
}

for t in "${TARGETS[@]}"; do
  install_into_target "${t}"
done
