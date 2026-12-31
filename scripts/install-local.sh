#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS_SRC="${REPO_ROOT}/skills"
RULES_SRC="${REPO_ROOT}/rules"
GLOBAL_SRC="${REPO_ROOT}/global"
TARGETS=()
SELECTED_SKILLS=()
MODE="symlink"
FORCE=0
LIST_ONLY=0
WITH_RULES=0
RULES_TARGET="${HOME}/.gemini/config/rules"
WITH_GLOBAL=0
GLOBAL_TARGET="${HOME}/.gemini/config"

usage() {
  cat <<'EOF'
Usage: ./scripts/install-local.sh [options]

Installs skills under ./skills/<name> (containing SKILL.md) into one or more
local agent skills directories (default: ~/.gemini/config/skills via symlink).

Options:
  --skill <name>        Install only the specified skill (repeatable; default: all)
  --list                List available skills, rules, and global instructions and exit
  --target <dir>        Destination skills directory (repeatable; e.g. ~/.codex/skills)
  --all                 Install skills into both Antigravity (~/.gemini/config/skills)
                        and Codex (~/.codex/skills)
  --with-rules          Also install ./rules/*.md into ~/.gemini/config/rules
  --rules-target <dir>  Custom destination directory for --with-rules
  --with-global         Also install ./global/*.md (e.g. GEMINI.md) into ~/.gemini/config
                        (skips existing non-symlink files unless --force is set)
  --global-target <dir> Custom destination directory for --with-global
  --copy                Copy files/directories instead of symlinking
  --force               Replace existing non-symlink targets (backs up with .bak in symlink mode)
  -h, --help            Show this help message
EOF
}

require_arg() {
  if [[ $# -lt 2 || -z "$2" || "$2" == -* ]]; then
    echo "Error: option '$1' requires a value." >&2
    usage >&2
    exit 1
  fi
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --skill)
      require_arg "$@"
      SELECTED_SKILLS+=("$2")
      shift 2
      ;;
    --list)
      LIST_ONLY=1
      shift
      ;;
    --target)
      require_arg "$@"
      TARGETS+=("$2")
      shift 2
      ;;
    --all)
      TARGETS+=("${HOME}/.gemini/config/skills" "${HOME}/.codex/skills")
      shift
      ;;
    --with-rules)
      WITH_RULES=1
      shift
      ;;
    --rules-target)
      require_arg "$@"
      WITH_RULES=1
      RULES_TARGET="$2"
      shift 2
      ;;
    --with-global)
      WITH_GLOBAL=1
      shift
      ;;
    --global-target)
      require_arg "$@"
      WITH_GLOBAL=1
      GLOBAL_TARGET="$2"
      shift 2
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

list_available_rules() {
  [[ -d "${RULES_SRC}" ]] || return 0
  for rule_file in "${RULES_SRC}"/*.md; do
    [[ -f "${rule_file}" ]] || continue
    basename "${rule_file}"
  done
}

list_available_globals() {
  [[ -d "${GLOBAL_SRC}" ]] || return 0
  for global_file in "${GLOBAL_SRC}"/*.md; do
    [[ -f "${global_file}" ]] || continue
    basename "${global_file}"
  done
}

if [[ "${LIST_ONLY}" -eq 1 ]]; then
  echo "Skills:"
  list_available_skills | sed 's/^/  - /'
  if [[ -d "${RULES_SRC}" ]]; then
    echo "Rules:"
    list_available_rules | sed 's/^/  - /'
  fi
  if [[ -d "${GLOBAL_SRC}" ]]; then
    echo "Global:"
    list_available_globals | sed 's/^/  - /'
  fi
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

install_item() {
  local src="$1"
  local dest="$2"
  local label="$3"

  if [[ "${MODE}" == "copy" ]]; then
    if [[ -L "${dest}" ]]; then
      rm -f "${dest}"
    elif [[ -e "${dest}" ]]; then
      if [[ "${FORCE}" -eq 1 ]]; then
        rm -rf "${dest}"
      else
        echo "[skip]    ${dest} already exists (re-run with --copy --force to overwrite)" >&2
        return 1
      fi
    fi
    cp -R "${src}" "${dest}"
    echo "[copied]  ${label} -> ${dest}"
    return 0
  fi

  if [[ -L "${dest}" ]]; then
    local current_target
    current_target="$(readlink "${dest}")"
    if [[ "${current_target}" == "${src}" ]]; then
      echo "[ok]      ${label} -> ${src}"
    else
      ln -sfn "${src}" "${dest}"
      echo "[updated] ${label} -> ${src}"
    fi
  elif [[ -e "${dest}" ]]; then
    if [[ "${FORCE}" -eq 1 ]]; then
      local backup="${dest}.bak.$(date +%Y%m%d%H%M%S)"
      mv "${dest}" "${backup}"
      ln -s "${src}" "${dest}"
      echo "[linked]  ${label} -> ${src} (backed up existing to ${backup})"
    else
      echo "[skip]    ${dest} already exists and is not a symlink (re-run with --force to replace)" >&2
      return 1
    fi
  else
    ln -s "${src}" "${dest}"
    echo "[linked]  ${label} -> ${src}"
  fi
  return 0
}

install_into_target() {
  local target_dir="$1"
  mkdir -p "${target_dir}"

  local count=0
  for skill_dir in "${SKILL_DIRS[@]}"; do
    local skill_name
    skill_name="$(basename "${skill_dir}")"
    if install_item "${skill_dir}" "${target_dir}/${skill_name}" "${skill_name}"; then
      count=$((count + 1))
    fi
  done

  echo "Done (${MODE}). Processed ${count} skill(s) into ${target_dir}."
}

install_rules() {
  [[ -d "${RULES_SRC}" ]] || return 0
  mkdir -p "${RULES_TARGET}"
  local count=0
  for rule_file in "${RULES_SRC}"/*.md; do
    [[ -f "${rule_file}" ]] || continue
    local rule_name
    rule_name="$(basename "${rule_file}")"
    if install_item "${rule_file}" "${RULES_TARGET}/${rule_name}" "rule:${rule_name}"; then
      count=$((count + 1))
    fi
  done
  echo "Done (${MODE}). Processed ${count} rule(s) into ${RULES_TARGET}."
}

install_globals() {
  [[ -d "${GLOBAL_SRC}" ]] || return 0
  mkdir -p "${GLOBAL_TARGET}"
  local count=0
  for global_file in "${GLOBAL_SRC}"/*.md; do
    [[ -f "${global_file}" ]] || continue
    local global_name
    global_name="$(basename "${global_file}")"
    if install_item "${global_file}" "${GLOBAL_TARGET}/${global_name}" "global:${global_name}"; then
      count=$((count + 1))
    fi
  done
  echo "Done (${MODE}). Processed ${count} global instruction file(s) into ${GLOBAL_TARGET}."
}

for t in "${TARGETS[@]}"; do
  install_into_target "${t}"
done

if [[ "${WITH_RULES}" -eq 1 ]]; then
  install_rules
fi

if [[ "${WITH_GLOBAL}" -eq 1 ]]; then
  install_globals
fi
