#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS=(openspec-explore openspec-propose openspec-apply-change openspec-archive-change coherence-audit)

# An adapter carries frontmatter plus one instruction to read the canonical file.
# A canonical skill carries the full procedure. The gap between them is large, so a
# generous threshold separates the two without depending on any skill's wording.
MAX_ADAPTER_LINES=20

is_known_skill() {
  local candidate="$1"
  local known
  for known in "${SKILLS[@]}"; do
    if [[ "$candidate" == "$known" ]]; then
      return 0
    fi
  done
  return 1
}

probe_canonical_skill_refs() {
  local file="$1"
  local ref
  while IFS= read -r ref; do
    [[ -n "$ref" ]] || continue
    if ! is_known_skill "$ref"; then
      echo "Canonical skill $file references unshipped skill: $ref" >&2
      return 1
    fi
  done < <(grep -oE 'openspec-[a-z-]+' "$file" | sort -u || true)
}

probe_adapter_file() {
  local adapter="$1"
  local expected_target="$2"
  local label="$3"

  test -f "$adapter"
  if ! grep -qF "$expected_target" "$adapter"; then
    echo "Adapter $label does not reference canonical path: $expected_target" >&2
    return 1
  fi

  local adapter_lines
  adapter_lines="$(wc -l < "$adapter")"
  if [[ "$adapter_lines" -gt "$MAX_ADAPTER_LINES" ]]; then
    echo "Adapter $label is $adapter_lines lines; it should reference the canonical workflow, not restate it." >&2
    return 1
  fi
}

case "${1:-}" in
  --probe-canonical-refs)
    probe_canonical_skill_refs "${2:-}"
    exit
    ;;
  --probe-adapter)
    probe_adapter_file "${2:-}" "${3:-}" "${4:-fixture}"
    exit
    ;;
  --self-test)
    temp_root="$(mktemp -d)"
    trap 'rm -rf "$temp_root"' EXIT

    bad_skill="$temp_root/dangling-skill.md"
    cp "$ROOT_DIR/template/modules/agent-skills/.agents/skills/openspec-archive-change/SKILL.md" "$bad_skill"
    printf '\nInvoke openspec-sync-specs here.\n' >> "$bad_skill"
    if "$0" --probe-canonical-refs "$bad_skill" >/dev/null 2>&1; then
      echo "Dangling openspec-* skill reference unexpectedly passed." >&2
      exit 1
    fi

    bloated_adapter="$temp_root/bloated-adapter.md"
    cp "$ROOT_DIR/template/modules/agent-skills/.agents/skills/openspec-explore/SKILL.md" "$bloated_adapter"
    if "$0" --probe-adapter "$bloated_adapter" "template/modules/agent-skills/.agents/skills/openspec-explore/SKILL.md" "root/.codex/openspec-explore" >/dev/null 2>&1; then
      echo "Bloated root adapter unexpectedly passed." >&2
      exit 1
    fi

    echo "Agent-adapter hostile fixtures rejected."
    exit
    ;;
  "")
    ;;
  *)
    echo "Usage: scripts/verify-agent-adapters.sh [--self-test]" >&2
    exit 1
    ;;
esac

for skill in "${SKILLS[@]}"; do
  canonical="$ROOT_DIR/template/modules/agent-skills/.agents/skills/$skill/SKILL.md"
  test -f "$canonical"

  canonical_lines="$(wc -l < "$canonical")"
  if [[ "$canonical_lines" -le "$MAX_ADAPTER_LINES" ]]; then
    echo "Canonical skill $skill is only $canonical_lines lines; the adapter check would be meaningless." >&2
    exit 1
  fi

  probe_canonical_skill_refs "$canonical"

  # Verify Workframe root .codex/skills/ adapters against canonical skills.
  root_adapter="$ROOT_DIR/.codex/skills/$skill/SKILL.md"
  probe_adapter_file \
    "$root_adapter" \
    "template/modules/agent-skills/.agents/skills/$skill/SKILL.md" \
    "root/.codex/$skill"

  # Verify generated-project client adapters inside template/modules/agent-skills/.
  for client in .codex .claude .qwen; do
    adapter="$ROOT_DIR/template/modules/agent-skills/$client/skills/$skill/SKILL.md"
    probe_adapter_file \
      "$adapter" \
      ".agents/skills/$skill/SKILL.md" \
      "$client/$skill"
  done
done

target="$(mktemp -d)"
trap 'rm -rf "$target"' EXIT
"$ROOT_DIR/scripts/init-project.sh" --target "$target" >/dev/null
for skill in "${SKILLS[@]}"; do
  test -f "$target/.agents/skills/$skill/SKILL.md"
  test -f "$target/.codex/skills/$skill/SKILL.md"
  test -f "$target/.claude/skills/$skill/SKILL.md"
  test -f "$target/.qwen/skills/$skill/SKILL.md"
done

echo "Agent adapters verified."
