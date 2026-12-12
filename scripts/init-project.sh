#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKFRAME_VERSION="$(< "$ROOT_DIR/VERSION")"

if [[ ! "$WORKFRAME_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Invalid Workframe version in $ROOT_DIR/VERSION: $WORKFRAME_VERSION" >&2
  exit 1
fi

usage() {
  cat <<'USAGE'
Usage:
  scripts/init-project.sh --target /path/to/project [--without agent-interface] [--with design-pencil] [--with frontend-quality]

Examples:
  scripts/init-project.sh --target ../ai-service
  scripts/init-project.sh --target ../new-bot --without agent-interface
  scripts/init-project.sh --target ../web-app --without agent-interface --with design-pencil --with frontend-quality

Notes:
  - The target directory must already exist.
  - Modules agent-skills and agent-interface are included by default; pass --without agent-interface for projects without an AI agent interface.
  - --with agent-interface is accepted for backward compatibility.
  - Files are copied with cp -R and may overwrite files with the same names.
  - Review the result before committing.
USAGE
}

TARGET=""
INCLUDE_AGENT_INTERFACE=1
EXTRA_MODULES=()

add_extra_module() {
  local candidate="$1"
  local existing
  for existing in "${EXTRA_MODULES[@]}"; do
    if [[ "$existing" == "$candidate" ]]; then
      return 0
    fi
  done
  EXTRA_MODULES+=("$candidate")
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target)
      if [[ $# -lt 2 || -z "${2:-}" ]]; then
        echo "Missing value for --target" >&2
        usage >&2
        exit 1
      fi
      TARGET="$2"
      shift 2
      ;;
    --with)
      if [[ $# -lt 2 || -z "${2:-}" ]]; then
        echo "Missing value for --with" >&2
        usage >&2
        exit 1
      fi
      case "$2" in
        agent-interface)
          INCLUDE_AGENT_INTERFACE=1
          ;;
        design-pencil|frontend-quality)
          add_extra_module "$2"
          ;;
        *)
          echo "Unknown module: $2" >&2
          exit 1
          ;;
      esac
      shift 2
      ;;
    --without)
      if [[ $# -lt 2 || -z "${2:-}" ]]; then
        echo "Missing value for --without" >&2
        usage >&2
        exit 1
      fi
      case "$2" in
        agent-interface)
          INCLUDE_AGENT_INTERFACE=0
          ;;
        *)
          echo "Unknown or non-removable module for --without: $2" >&2
          exit 1
          ;;
      esac
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ -z "$TARGET" ]]; then
  echo "Missing --target" >&2
  usage >&2
  exit 1
fi

if [[ ! -d "$TARGET" ]]; then
  echo "Target directory does not exist: $TARGET" >&2
  exit 1
fi

cp -R "$ROOT_DIR/template/base/." "$TARGET/"
# Copy the module payload only. The module README documents the module for whoever
# applies Workframe; it is not part of a generated project.
for payload_dir in .agents .claude .codex .qwen; do
  cp -R "$ROOT_DIR/template/modules/agent-skills/$payload_dir" "$TARGET/"
done

if [[ "$INCLUDE_AGENT_INTERFACE" -eq 1 ]]; then
  cp -R "$ROOT_DIR/template/modules/agent-interface/docs/." "$TARGET/docs/"
fi

for module in "${EXTRA_MODULES[@]}"; do
  case "$module" in
    design-pencil)
      cp -R "$ROOT_DIR/template/modules/$module/.codex" "$TARGET/"
      ;;
    frontend-quality)
      cp -R "$ROOT_DIR/template/modules/$module/docs/." "$TARGET/docs/"
      ;;
  esac
done

if [[ -f "$TARGET/.project-workframe-version" ]]; then
  marker_modules="agent-skills"
  if [[ "$INCLUDE_AGENT_INTERFACE" -eq 1 ]]; then
    marker_modules+=",agent-interface"
  fi
  for module in "${EXTRA_MODULES[@]}"; do
    marker_modules+=",$module"
  done
  sed -i.bak "s/workframe: VERSION/workframe: $WORKFRAME_VERSION/" "$TARGET/.project-workframe-version"
  sed -i.bak "s/modules: MODULES/modules: $marker_modules/" "$TARGET/.project-workframe-version"
  rm -f "$TARGET/.project-workframe-version.bak"
fi

if command -v date >/dev/null 2>&1; then
  applied_at="$(date +%Y-%m-%d)"
  if [[ -f "$TARGET/.project-workframe-version" ]]; then
    sed -i.bak "s/applied-at: YYYY-MM-DD/applied-at: $applied_at/" "$TARGET/.project-workframe-version"
    rm -f "$TARGET/.project-workframe-version.bak"
  fi
fi

echo "Workframe scaffold applied to: $TARGET"
echo "Next: open the project in an AI agent, discuss the product idea, and ask it to record confirmed decisions in docs/CONCEPTS.md."
