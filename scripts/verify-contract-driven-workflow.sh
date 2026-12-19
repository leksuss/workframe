#!/usr/bin/env bash
set -euo pipefail

WORKFRAME_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

require_phrase() {
  local file="$1"
  local phrase="$2"
  if ! grep -qF "$phrase" "$file"; then
    echo "Missing contract phrase in $file: $phrase" >&2
    return 1
  fi
}

probe_root_address() {
  require_phrase "$1" "source/canonical-rules/verification.md"
  require_phrase "$1" "Before designing non-atomic tasks"
}

probe_payload_address() {
  require_phrase "$1" "docs/AGENT_WORKFLOW.md"
  require_phrase "$1" "docs/QUALITY.md"
  require_phrase "$1" "docs/checklists/feature-change.md"
}

# The executable-evidence methods, probed by the clause that carries their
# countable requirement. A synonym is not a substitute: each phrase names what a
# reviewer counts, so losing it loses the method.
probe_methods_file() {
  require_phrase "$1" "one hostile case per field"
  require_phrase "$1" "must cite an executed probe"
  require_phrase "$1" "not an adversarial pass"
}

probe_execution_methods_file() {
  require_phrase "$1" "not reasoning about control flow"
  require_phrase "$1" "failing with its guard removed"
}

# Evidence form: the kind of data, not its size, decides where evidence lives;
# success is an observation, and raw output is addressed rather than committed.
probe_evidence_form_file() {
  require_phrase "$1" "by the kind of data, not by file size"
  require_phrase "$1" "is not an observation of success"
  require_phrase "$1" "addressed by content hash"
}

probe_spec_placeholders() {
  local file="$1"
  # Ignore backtick-quoted token mentions (e.g. specs describing the placeholder check itself),
  # while rejecting unquoted leftover placeholders in spec prose or Purpose sections.
  if sed -E 's/`[^`]*`//g' "$file" | grep -nE '\b(TBD|TODO|FIXME)\b|Update Purpose after archive' >/dev/null 2>&1; then
    echo "Placeholder found in spec $file:" >&2
    sed -E 's/`[^`]*`//g' "$file" | grep -nE '\b(TBD|TODO|FIXME)\b|Update Purpose after archive' >&2
    return 1
  fi
}

find_openspec_bin() {
  if command -v openspec >/dev/null 2>&1; then
    command -v openspec
    return 0
  fi
  local candidate
  candidate="$(ls -1t "$HOME"/.npm/_npx/*/node_modules/.bin/openspec 2>/dev/null | head -n 1 || true)"
  if [[ -n "$candidate" && -x "$candidate" ]]; then
    printf '%s\n' "$candidate"
    return 0
  fi
  return 1
}

if [[ "${1:-}" == "--probe-spec-placeholders" ]]; then
  probe_spec_placeholders "${2:-}"
  exit
fi

if [[ "${1:-}" == "--probe-evidence-form" ]]; then
  probe_evidence_form_file "${2:-}"
  exit
fi

if [[ "${1:-}" == "--probe-root-address" ]]; then
  probe_root_address "${2:-}"
  exit
fi

if [[ "${1:-}" == "--probe-payload-address" ]]; then
  probe_payload_address "${2:-}"
  exit
fi

if [[ "${1:-}" == "--probe-methods" ]]; then
  probe_methods_file "${2:-}"
  exit
fi

if [[ "${1:-}" == "--probe-execution-methods" ]]; then
  probe_execution_methods_file "${2:-}"
  exit
fi

TEMP_ROOT="$(mktemp -d)"
cleanup() {
  rm -rf "$TEMP_ROOT"
}
trap cleanup EXIT

if [[ "${1:-}" == "--self-test" ]]; then
  mutated="$TEMP_ROOT/root-address.md"
  sed 's#source/canonical-rules/verification.md#source/canonical-rules/missing.md#g' "$WORKFRAME_ROOT/AGENTS.md" > "$mutated"
  if "$0" --probe-root-address "$mutated" >/dev/null 2>&1; then
    echo "Missing root verification address unexpectedly passed." >&2
    exit 1
  fi

  mutated="$TEMP_ROOT/payload-address.md"
  sed 's#docs/AGENT_WORKFLOW.md#docs/MISSING_WORKFLOW.md#g' "$WORKFRAME_ROOT/template/base/AGENTS.md" > "$mutated"
  if "$0" --probe-payload-address "$mutated" >/dev/null 2>&1; then
    echo "Missing payload verification address unexpectedly passed." >&2
    exit 1
  fi
  echo "Negative address fixtures rejected."

  # Each method probe must reject the removal of its own clause. A probe that
  # survives its own mutation certifies nothing.
  method_mutations=(
    "$WORKFRAME_ROOT/source/canonical-rules/verification.md|--probe-methods|one hostile case per field|one plausible case"
    "$WORKFRAME_ROOT/source/canonical-rules/verification.md|--probe-methods|must cite an executed probe|is accepted from documented behavior"
    "$WORKFRAME_ROOT/source/canonical-rules/verification.md|--probe-methods|not an adversarial pass|an adversarial pass"
    "$WORKFRAME_ROOT/template/base/docs/AGENT_WORKFLOW.md|--probe-execution-methods|not reasoning about control flow|accepted from control-flow reasoning"
    "$WORKFRAME_ROOT/template/base/docs/AGENT_WORKFLOW.md|--probe-execution-methods|failing with its guard removed|passing with its guard removed"
    "$WORKFRAME_ROOT/source/canonical-rules/verification.md|--probe-evidence-form|by the kind of data, not by file size|by file size"
    "$WORKFRAME_ROOT/template/base/docs/AGENT_WORKFLOW.md|--probe-evidence-form|is not an observation of success|is enough to report success"
    "$WORKFRAME_ROOT/template/base/docs/AGENT_WORKFLOW.md|--probe-evidence-form|addressed by content hash|committed alongside the summary"
  )
  for mutation in "${method_mutations[@]}"; do
    IFS='|' read -r source probe phrase replacement <<< "$mutation"
    mutated="$TEMP_ROOT/AGENTS-method.md"
    sed "s/$phrase/$replacement/g" "$source" > "$mutated"
    if "$0" "$probe" "$mutated" >/dev/null 2>&1; then
      echo "Method mutation unexpectedly passed probing: $phrase" >&2
      exit 1
    fi
  done
  echo "Negative method fixtures rejected."

  bad_spec="$TEMP_ROOT/bad-spec.md"
  printf '# example Specification\n\n## Purpose\nTBD - created by archiving change example. Update Purpose after archive.\n' > "$bad_spec"
  if "$0" --probe-spec-placeholders "$bad_spec" >/dev/null 2>&1; then
    echo "Placeholder spec fixture unexpectedly passed." >&2
    exit 1
  fi
  quoted_spec="$TEMP_ROOT/quoted-spec.md"
  printf '# example Specification\n\n## Purpose\nReject leftover `TBD` and `Update Purpose after archive` markers.\n' > "$quoted_spec"
  "$0" --probe-spec-placeholders "$quoted_spec" >/dev/null
  echo "Negative spec-placeholder fixture rejected."
  "$WORKFRAME_ROOT/scripts/verify-agent-adapters.sh" --self-test
  exit
fi

if [[ $# -gt 0 ]]; then
  echo "Usage: scripts/verify-contract-driven-workflow.sh [--self-test]" >&2
  exit 1
fi

# Contract presence and acceptance-scenario vocabulary. These checks prove that
# the shipped surfaces carry the agreed gates; they do not replace semantic review.
probe_root_address "$WORKFRAME_ROOT/AGENTS.md"
probe_payload_address "$WORKFRAME_ROOT/template/base/AGENTS.md"
require_phrase "$WORKFRAME_ROOT/template/base/AGENTS.md" "docs/checklists/feature-change.md"
require_phrase "$WORKFRAME_ROOT/template/base/AGENTS.md" "docs/checklists/release-readiness.md"
require_phrase "$WORKFRAME_ROOT/template/base/AGENTS.md" "docs/checklists/coherence-audit.md"
require_phrase "$WORKFRAME_ROOT/template/base/AGENTS.md" "docs/checklists/agent-interface.md"
require_phrase "$WORKFRAME_ROOT/template/base/docs/AGENT_WORKFLOW.md" "requirement → production ownership path"
require_phrase "$WORKFRAME_ROOT/template/base/docs/QUALITY.md" "release/certification"
require_phrase "$WORKFRAME_ROOT/source/canonical-rules/verification.md" "required loopback"
require_phrase "$WORKFRAME_ROOT/source/canonical-rules/verification.md" "exact required outcome"
require_phrase "$WORKFRAME_ROOT/source/canonical-rules/verification.md" "direct API bypass"
require_phrase "$WORKFRAME_ROOT/source/canonical-rules/verification.md" "after full materialization"
require_phrase "$WORKFRAME_ROOT/source/canonical-rules/verification.md" "public defaults fail closed"
require_phrase "$WORKFRAME_ROOT/source/canonical-rules/verification.md" "independent verifier"
require_phrase "$WORKFRAME_ROOT/source/canonical-rules/verification.md" "capability allow-list"
require_phrase "$WORKFRAME_ROOT/source/canonical-rules/verification.md" "stalled dependency"
require_phrase "$WORKFRAME_ROOT/source/canonical-rules/verification.md" "exact tracked revision"
require_phrase "$WORKFRAME_ROOT/source/canonical-rules/verification.md" "does not erase the first failure"
require_phrase "$WORKFRAME_ROOT/template/base/docs/checklists/feature-change.md" "real production ownership path"
require_phrase "$WORKFRAME_ROOT/template/base/docs/checklists/release-readiness.md" "no tracked commit followed that evidence"
require_phrase "$WORKFRAME_ROOT/template/base/docs/checklists/coherence-audit.md" "Requirement traceability reaches the real production ownership path"
require_phrase "$WORKFRAME_ROOT/template/modules/agent-skills/.agents/skills/openspec-propose/SKILL.md" "Build the verification contract"
require_phrase "$WORKFRAME_ROOT/template/modules/agent-skills/.agents/skills/openspec-apply-change/SKILL.md" "Verify contract traceability"
require_phrase "$WORKFRAME_ROOT/template/modules/agent-skills/.agents/skills/openspec-archive-change/SKILL.md" "Check verification and review readiness"

# Executable-evidence methods, per surface. Each phrase turns a judgment about
# completeness into something a reviewer can count without knowing the system.
for surface in \
  "$WORKFRAME_ROOT/template/base/docs/AGENT_WORKFLOW.md" \
  "$WORKFRAME_ROOT/source/canonical-rules/verification.md"; do
  probe_methods_file "$surface"
done
for surface in \
  "$WORKFRAME_ROOT/template/base/docs/AGENT_WORKFLOW.md" \
  "$WORKFRAME_ROOT/template/base/docs/checklists/feature-change.md" \
  "$WORKFRAME_ROOT/template/base/docs/checklists/release-readiness.md" \
  "$WORKFRAME_ROOT/source/canonical-rules/verification.md"; do
  probe_execution_methods_file "$surface"
done
for surface in \
  "$WORKFRAME_ROOT/template/base/docs/AGENT_WORKFLOW.md" \
  "$WORKFRAME_ROOT/source/canonical-rules/verification.md"; do
  probe_evidence_form_file "$surface"
done
require_phrase "$WORKFRAME_ROOT/template/base/docs/checklists/feature-change.md" "Evidence Form"
require_phrase "$WORKFRAME_ROOT/template/base/docs/checklists/release-readiness.md" "Evidence Form"
require_phrase "$WORKFRAME_ROOT/template/base/docs/QUALITY.md" "Raw-output directory"
require_phrase "$WORKFRAME_ROOT/template/base/docs/checklists/feature-change.md" "one hostile case per field"
require_phrase "$WORKFRAME_ROOT/template/base/docs/checklists/feature-change.md" "not an adversarial pass"
require_phrase "$WORKFRAME_ROOT/template/base/docs/checklists/release-readiness.md" "one hostile case per field"
require_phrase "$WORKFRAME_ROOT/template/base/docs/checklists/release-readiness.md" "not an adversarial pass"
apply_skill="$WORKFRAME_ROOT/template/modules/agent-skills/.agents/skills/openspec-apply-change/SKILL.md"
require_phrase "$apply_skill" "not reasoning about control flow"
require_phrase "$apply_skill" "failing with its guard removed"
require_phrase "$apply_skill" "must cite an executed probe"
require_phrase "$apply_skill" "not an adversarial pass"
require_phrase "$WORKFRAME_ROOT/template/modules/agent-skills/.agents/skills/openspec-propose/SKILL.md" "one hostile case per field"
require_phrase "$WORKFRAME_ROOT/template/modules/agent-skills/.agents/skills/openspec-archive-change/SKILL.md" "instead of executing hostile inputs and naming what was run"

"$WORKFRAME_ROOT/scripts/verify-agent-adapters.sh" >/dev/null
"$WORKFRAME_ROOT/scripts/verify-instruction-budget.sh" >/dev/null

# Verify all root OpenSpec specs are free of leftover archive placeholders and
# pass strict OpenSpec validation.
for spec_file in "$WORKFRAME_ROOT"/openspec/specs/*/spec.md; do
  probe_spec_placeholders "$spec_file"
done
openspec_bin="$(find_openspec_bin)" || {
  echo "openspec CLI not found in PATH or npx cache; cannot verify strict OpenSpec validation." >&2
  exit 1
}
(cd "$WORKFRAME_ROOT" && "$openspec_bin" validate --all --strict >/dev/null)

# Fresh installation must deliver the universal skill plus thin client adapters,
# every addressed checklist used by the contract, and agent-interface by default.
fresh_target="$TEMP_ROOT/fresh"
mkdir -p "$fresh_target"
"$WORKFRAME_ROOT/scripts/init-project.sh" --target "$fresh_target" >/dev/null
probe_payload_address "$fresh_target/AGENTS.md"
require_phrase "$fresh_target/docs/AGENT_WORKFLOW.md" "requirement → production ownership path"
require_phrase "$fresh_target/.agents/skills/openspec-apply-change/SKILL.md" "Verify contract traceability"
probe_methods_file "$fresh_target/docs/AGENT_WORKFLOW.md"
probe_evidence_form_file "$fresh_target/docs/AGENT_WORKFLOW.md"
for client in .codex .claude .qwen; do
  require_phrase "$fresh_target/$client/skills/openspec-apply-change/SKILL.md" ".agents/skills/openspec-apply-change/SKILL.md"
done
cmp -s "$WORKFRAME_ROOT/template/modules/agent-interface/docs/checklists/agent-interface.md" \
  "$fresh_target/docs/checklists/agent-interface.md" || {
  echo "Default init did not install matching agent-interface checklist." >&2
  exit 1
}
if [[ -e "$fresh_target/README.md" ]]; then
  echo "Default init unexpectedly copied module README.md." >&2
  exit 1
fi
require_phrase "$fresh_target/.project-workframe-version" "modules: agent-skills,agent-interface"
ai_report="$("$WORKFRAME_ROOT/scripts/check-workframe-update.sh" --target "$fresh_target")"
if ! grep -qF "docs/checklists/agent-interface.md: equal" <<< "$ai_report"; then
  echo "Upgrade check did not report default agent-interface checklist as equal." >&2
  printf '%s\n' "$ai_report" >&2
  exit 1
fi

# Verify three-layer instruction separation and neutrality in agent-interface checklist.
ai_checklist="$WORKFRAME_ROOT/template/modules/agent-interface/docs/checklists/agent-interface.md"
require_phrase "$ai_checklist" "Layer A"
require_phrase "$ai_checklist" "Layer B"
require_phrase "$ai_checklist" "Layer C"
require_phrase "$ai_checklist" "Push, not Pull"
require_phrase "$ai_checklist" "exploratory runs"
require_phrase "$ai_checklist" "regression scenarios"
if grep -qiE 'hermes|deepseek|proxmox|perkflow' \
  "$WORKFRAME_ROOT/template/modules/agent-interface/README.md" \
  "$ai_checklist"; then
  echo "agent-interface module files contain provider/product-specific names." >&2
  exit 1
fi

# Opt-out init (--without agent-interface) omits the checklist and marker entry.
without_ai_target="$TEMP_ROOT/without-agent-interface"
mkdir -p "$without_ai_target"
"$WORKFRAME_ROOT/scripts/init-project.sh" --target "$without_ai_target" --without agent-interface >/dev/null
if [[ -e "$without_ai_target/docs/checklists/agent-interface.md" ]]; then
  echo "--without agent-interface unexpectedly installed agent-interface checklist." >&2
  exit 1
fi
if ! grep -qxF "modules: agent-skills" "$without_ai_target/.project-workframe-version"; then
  echo "--without agent-interface wrote unexpected modules marker." >&2
  cat "$without_ai_target/.project-workframe-version" >&2
  exit 1
fi
without_ai_report="$("$WORKFRAME_ROOT/scripts/check-workframe-update.sh" --target "$without_ai_target")"
if grep -qF "docs/checklists/agent-interface.md" <<< "$without_ai_report"; then
  echo "Upgrade check unexpectedly included agent-interface for --without agent-interface project." >&2
  printf '%s\n' "$without_ai_report" >&2
  exit 1
fi
if ! grep -Eq '^Summary: [0-9]+ equal, 0 differ, 0 missing\.$' <<< "$without_ai_report"; then
  echo "Upgrade check failed for --without agent-interface project." >&2
  printf '%s\n' "$without_ai_report" >&2
  exit 1
fi

# Backward-compatible --with agent-interface succeeds without duplicating marker entry.
compat_ai_target="$TEMP_ROOT/compat-agent-interface"
mkdir -p "$compat_ai_target"
"$WORKFRAME_ROOT/scripts/init-project.sh" --target "$compat_ai_target" --with agent-interface >/dev/null
if ! grep -qxF "modules: agent-skills,agent-interface" "$compat_ai_target/.project-workframe-version"; then
  echo "--with agent-interface duplicated or altered modules marker." >&2
  cat "$compat_ai_target/.project-workframe-version" >&2
  exit 1
fi

# Hostile CLI flags: unknown --without module and missing value must fail without copying.
bad_without_target="$TEMP_ROOT/bad-without"
mkdir -p "$bad_without_target"
if "$WORKFRAME_ROOT/scripts/init-project.sh" --target "$bad_without_target" --without unknown-module >/dev/null 2>&1; then
  echo "Unknown --without module unexpectedly succeeded." >&2
  exit 1
fi
if [[ -e "$bad_without_target/AGENTS.md" ]]; then
  echo "Failed --without invocation unexpectedly copied files into target." >&2
  exit 1
fi
if "$WORKFRAME_ROOT/scripts/init-project.sh" --target "$bad_without_target" --without >/dev/null 2>&1; then
  echo "Missing --without value unexpectedly succeeded." >&2
  exit 1
fi

# Backward compatibility: a v0.10.0 project initialized without agent-interface
# (modules: agent-skills, or modules: unknown without the file) must not see
# agent-interface reported as missing on upgrade check.
legacy_v010_target="$TEMP_ROOT/legacy-v010"
mkdir -p "$legacy_v010_target"
"$WORKFRAME_ROOT/scripts/init-project.sh" --target "$legacy_v010_target" --without agent-interface >/dev/null
sed -i.bak 's/^workframe: .*/workframe: 0.10.0/' "$legacy_v010_target/.project-workframe-version"
rm -f "$legacy_v010_target/.project-workframe-version.bak"
legacy_report="$("$WORKFRAME_ROOT/scripts/check-workframe-update.sh" --target "$legacy_v010_target")"
if grep -qF "docs/checklists/agent-interface.md" <<< "$legacy_report"; then
  echo "Backward-compatibility regression: v0.10.0 project without agent-interface saw agent-interface in upgrade report." >&2
  printf '%s\n' "$legacy_report" >&2
  exit 1
fi
if [[ -e "$legacy_v010_target/docs/checklists/agent-interface.md" ]]; then
  echo "check-workframe-update.sh unexpectedly created agent-interface.md in legacy project." >&2
  exit 1
fi
sed -i.bak '/^modules:/d' "$legacy_v010_target/.project-workframe-version"
rm -f "$legacy_v010_target/.project-workframe-version.bak"
legacy_unknown_report="$("$WORKFRAME_ROOT/scripts/check-workframe-update.sh" --target "$legacy_v010_target")"
if grep -qF "docs/checklists/agent-interface.md" <<< "$legacy_unknown_report"; then
  echo "Backward-compatibility regression: modules: unknown project without file saw agent-interface." >&2
  printf '%s\n' "$legacy_unknown_report" >&2
  exit 1
fi

# Model an existing project with local policy. The canonical upgrade procedure
# copies canonical files whole but skips project-owned documents and the marker.
upgrade_target="$TEMP_ROOT/upgrade"
owned_backup="$TEMP_ROOT/owned"
mkdir -p "$upgrade_target" "$owned_backup"
"$WORKFRAME_ROOT/scripts/init-project.sh" --target "$upgrade_target" >/dev/null
project_owned=(docs/CONCEPTS.md docs/QUALITY.md docs/DEBT.md docs/PROJECT_RULES.md)
for relative in "${project_owned[@]}"; do
  mkdir -p "$owned_backup/$(dirname "$relative")"
  printf 'project-owned fixture: %s\n' "$relative" > "$upgrade_target/$relative"
  cp "$upgrade_target/$relative" "$owned_backup/$relative"
done
printf '\nstale canonical fixture\n' >> "$upgrade_target/AGENTS.md"
printf '\nstale agent-interface fixture\n' >> "$upgrade_target/docs/checklists/agent-interface.md"

while IFS= read -r template_file; do
  relative="${template_file#"$WORKFRAME_ROOT/template/base/"}"
  case "$relative" in
    .project-workframe-version|docs/CONCEPTS.md|docs/QUALITY.md|docs/DEBT.md|docs/PROJECT_RULES.md)
      continue
      ;;
  esac
  mkdir -p "$upgrade_target/$(dirname "$relative")"
  cp "$template_file" "$upgrade_target/$relative"
done < <(find "$WORKFRAME_ROOT/template/base" -type f | sort)

for payload_dir in .agents .claude .codex .qwen; do
  cp -R "$WORKFRAME_ROOT/template/modules/agent-skills/$payload_dir" "$upgrade_target/"
done
cp -R "$WORKFRAME_ROOT/template/modules/agent-interface/docs/." "$upgrade_target/docs/"

for relative in "${project_owned[@]}"; do
  cmp -s "$owned_backup/$relative" "$upgrade_target/$relative" || {
    echo "Upgrade overwrote project-owned document: $relative" >&2
    exit 1
  }
done

update_report="$("$WORKFRAME_ROOT/scripts/check-workframe-update.sh" --target "$upgrade_target")"
if ! grep -Eq '^Summary: [0-9]+ equal, 0 differ, 0 missing\.$' <<< "$update_report"; then
  echo "Upgrade fixture did not end with a consistent canonical payload." >&2
  printf '%s\n' "$update_report" >&2
  exit 1
fi
for relative in "${project_owned[@]}"; do
  if ! grep -qF "$relative: differs" <<< "$update_report"; then
    echo "Upgrade report did not separate project-owned document: $relative" >&2
    exit 1
  fi
done

echo "Contract-driven workflow verified."
