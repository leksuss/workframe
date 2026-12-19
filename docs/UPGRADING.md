# Upgrading Projects Created From Workframe

Workframe does not auto-update existing projects. A project created from an older Workframe version keeps that version until the owner intentionally upgrades it. Root `VERSION` is the canonical current Workframe version and uses Semantic Versioning (`MAJOR.MINOR.PATCH`): a `PATCH` is a compatible fix, a `MINOR` adds a compatible capability, and a `MAJOR` changes required payload or workflow incompatibly.

This protects active projects from hidden workflow changes.

## Principle

Treat a Workframe upgrade as a normal project change.

If the target project uses OpenSpec, create an OpenSpec change inside that project before changing its agent rules, checklists, skills, or workflow docs.

## Local Task Closure

Adopt the updated `AGENTS.md`, `docs/AGENT_WORKFLOW.md`, and installed archive skill together. The owner’s “Архивируй” authorizes a local archive commit, integration into the project’s main branch, and safe cleanup of the task branch and temporary worktree. Keep any project-specific main branch naming or merge policy in `docs/PROJECT_RULES.md`.

## High-Risk Verification Checklist (0.13.0+)

Version `0.13.0` moves heavy `high-risk boundary` and `release/certification` procedures into `docs/checklists/high-risk-verification.md` (loaded on demand when any of the 10 protective boundaries applies) and removes duplicated checklist prose from `AGENT_WORKFLOW.md`, `feature-change.md`, `release-readiness.md`, and `.agents/skills/`. During upgrade, copy all updated canonical files whole — including the new `docs/checklists/high-risk-verification.md` — while preserving project-owned documents (`docs/CONCEPTS.md`, `docs/QUALITY.md`, `docs/DEBT.md`, `docs/PROJECT_RULES.md`).

## When To Upgrade

Upgrade when a newer Workframe version contains something the project actually benefits from:

- better agent safety rules;
- a smaller always-loaded instruction footprint with detailed procedures routed by trigger;
- clearer OpenSpec workflow and subsystem-level capability hygiene in `openspec/config.yaml`;
- a stack-neutral verification lifecycle that can make the project's existing quality pipeline explicit;
- a coherence lifecycle for a project that has accumulated drift across many changes;
- a defined evidence form that keeps raw verification output out of version control;
- improved design or frontend checklists;
- new AI-client adapter files;
- useful adaptation examples for a project type;
- bug fixes in `scripts/init-project.sh` payload behavior;
- better documentation for future maintenance.

Do not upgrade just because a newer version exists.

## Before Upgrading

In the target project:

1. Check git status.
2. Read `.project-workframe-version`.
3. Read the current project's `AGENTS.md` and `docs/CONCEPTS.md`.
4. Read Workframe `VERSION` and review `CHANGELOG.md` between the project's version and that target version.
5. Decide which changes are useful for this project.

If the project has uncommitted work, do not mix the upgrade with unrelated changes.

## Check Before Changing

From the Workframe checkout, run:

```bash
scripts/check-workframe-update.sh --target /path/to/project
```

The command is read-only. It reports the version and modules recorded by the project, the version of this Workframe checkout, the level the installed content actually matches, release notes to review, and the state of every payload file against the template: `equal`, `differs`, or `missing`. A file that differs also names the newest release it does match, so a copy written from memory is visible as matching no released template at all.

The marker is not evidence. It records what an upgrade intended to apply; the content level is computed by comparing the project's canonical files with the templates of released versions. The two disagreeing is the normal reason to run this check.

Files the project owns — `docs/CONCEPTS.md`, `docs/QUALITY.md`, `docs/DEBT.md`, `docs/PROJECT_RULES.md`, and the marker — are reported separately, because their divergence is expected. A difference anywhere is review material, not permission to overwrite project-specific rules.

Then give the agent this request:

```text
Run the Workframe upgrade check for this project. Create the project-local OpenSpec change upgrade-workframe-guidance, review the reported differences and release notes, apply only relevant updates, preserve project-specific rules, and update .project-workframe-version only after verification.
```

## Recommended OpenSpec Change

Use a change id like:

```text
upgrade-workframe-guidance
```

Proposal should explain:

- current Workframe version in the project;
- target Workframe version;
- why the upgrade matters;
- which files will be updated;
- which Workframe changes are intentionally skipped.

Write the OpenSpec artifacts in Russian by default.

## Files To Compare

`scripts/check-workframe-update.sh` enumerates the payload itself, so this guide does not repeat the list: a second copy of it would drift from the template it describes. Read the report in four groups.

- Base rules and workflow documents, checklists, and `openspec/config.yaml` — canonical, and equality with the template is the goal.
- Workflow skills installed in every project: `.agents/skills/` and the `.codex/`, `.claude/`, `.qwen/` adapters that load them — canonical.
- Module files compared when the module is recorded in `.project-workframe-version` (or detected on disk when `modules: unknown`): `docs/checklists/agent-interface.md` with `agent-interface` (included by default for new projects since `0.11.0`, opt-out via `--without agent-interface`), `.codex/skills/design-orchestration/` with `design-pencil`, `docs/checklists/frontend-quality.md` with `frontend-quality` — canonical when installed.
- `docs/CONCEPTS.md`, `docs/QUALITY.md`, `docs/DEBT.md`, `docs/PROJECT_RULES.md`, and `.project-workframe-version` — the project's own. They are expected to differ.

Do not overwrite project-specific `docs/CONCEPTS.md` with the Workframe template. Use the template only as a reference if the project constitution needs deliberate improvement.

## Adopting The Verification Lifecycle

An existing project already has a stack, and may already have scripts, CI jobs, conventions, and exceptions. Do not copy the pending `docs/QUALITY.md` row as if the project had no pipeline.

In the project-local upgrade change:

1. Inventory the executable surfaces and the checks that actually run today.
2. Connect each check to a risk and classify it as `blocking`, `advisory`, or `not applicable`.
3. Record canonical commands, triggers, prerequisites, exclusions, and any environment constraints in `docs/QUALITY.md`.
4. Preserve project-specific commands and CI behavior unless the change explicitly replaces them.
5. Use baselines, changed-scope enforcement, or staged advisory rollout when a new analyzer would expose unrelated legacy backlog.
6. Record skipped or unavailable blocking checks as non-passing results unless the owner explicitly accepts the documented exception.

The upgrade may document an existing pipeline without changing its tools. Adding a new analyzer or tightening a gate should be justified by project risks, not by the Workframe template.

### Adopting Contract-Driven Gates

The upgraded canonical files add a risk-based evidence contract; they do not choose product commands for the project. During the project-local upgrade change:

1. Preserve `docs/CONCEPTS.md`, `docs/QUALITY.md`, `docs/DEBT.md`, and `docs/PROJECT_RULES.md` byte-for-byte before copying canonical files. These four documents remain project-owned.
2. Copy canonical rules, checklists, and `.agents/skills/` whole, together with the thin `.codex/`, `.claude/`, and `.qwen/` adapters. Do not paraphrase the new gates into a private workflow.
3. Classify the upgrade itself by its highest-risk surface. A workflow-only adoption is normally `behavior`; an upgrade that also changes credentials, permissions, external I/O, persistence, public APIs, resource bounds, or release evidence may be `high-risk boundary` or `release/certification`.
4. Add project-specific verification commands and prerequisites to the existing `docs/QUALITY.md`. Keep product rules, allow-lists, deployment constraints, and stack-specific exceptions in `docs/PROJECT_RULES.md` or `docs/QUALITY.md`.
5. Trace each adopted requirement to the installed canonical file and the verification that proves it is present. For high-risk product changes, extend that traceability to real production ownership paths and applicable adversarial scenarios.
6. Run the project's full blocking gate after the final tracked change. If a failure passes on rerun, retain the first failure, diagnose it, and repeat the complete gate.

Do not replace the project-owned `docs/QUALITY.md` with the template's pending version. Merge the contract into the project's existing policy while preserving its commands and history.

## Adopting The Coherence Lifecycle

An existing project has already accumulated whatever drift it has. The first audit after adoption will therefore find far more than a routine one, and that backlog is not the upgrade's job to clear.

In the project-local upgrade change:

1. Copy the rules and the checklist, and create an empty `docs/DEBT.md`.
2. Do not run a full audit inside the upgrade change. Adopting the rules and exercising them are separate changes.
3. Move any deferred work already sitting in active changes' `## Фаза 2. Углубление` sections into the register, so it stops depending on those changes staying unarchived.
4. Run the first audit as its own change afterward, and treat its result as a baseline rather than a defect list to clear at once.
5. Expect the first audit to produce mostly recordings, not repairs. Recording a contradiction is progress; resolving it is a separate decision.

A project with a long history may reasonably keep dozens of `open` entries after its first audit. The register earns its place by being spent during later planning, not by being emptied on the day it is created.

### Adopting The Regression Deferral Gate

Version 0.7.1 separates recording debt from permission to defer a current-change regression. Adopt the gate through the project-local upgrade: copy canonical `AGENTS.md`, `docs/AGENT_WORKFLOW.md`, and checklists whole. Preserve the existing project-owned `docs/DEBT.md` and its entries; do not replace it with the empty template. The canonical workflow supplies the gate even when the register retains its older introduction. If that introduction conflicts with the gate, explicitly reconcile only that guidance in the upgrade scope while preserving all entries.

Verify that current-change regressions require a recorded successful fix or an explicit owner decision permitting deferral with documented consequences. DEBT status, advisory classification, and depth-backlog placement do not grant that permission. Record an allowed deferral and its consequences in the debt entry with the current change id, and link the decision from change evidence. Existing debt outside the upgrade scope remains separate.

### Adopting The Evidence Form

Version 0.8.0 defines the form in which verification evidence is stored. Adopt it through the project-local upgrade change:

1. Copy canonical `docs/AGENT_WORKFLOW.md` and checklists whole; they carry the rule, its table, and example summaries.
2. `docs/QUALITY.md` is project-owned and is not replaced. Add an `Evidence Form` section by hand, as in the template, naming the project's summary generator (or `manual` until one exists), the summary format and location, and a raw-output directory that version control ignores. Add that directory to the project's ignore file.
3. If the project already adapted the rule in `docs/PROJECT_RULES.md` as a temporary measure, remove that adaptation and keep only what is genuinely project-specific — typically the concrete paths and tools, which belong in `docs/QUALITY.md`.
4. Do not rewrite history or delete raw evidence already committed by earlier changes. The rule applies to changes made after the upgrade; archived evidence is history.

Verify that the canonical files report `equal`, that `docs/QUALITY.md` names a generator, format, and directory, and that the directory is ignored by version control.

## Adopting The First OpenSpec Guidance

Copy canonical `docs/AGENT_WORKFLOW.md` whole through the project-local upgrade if the project is preparing its first OpenSpec. The updated `Starting From An Idea` section links architecture decisions in `design.md` to an end-to-end pilot for the skeleton phase. Continue an already approved change using its existing OpenSpec artifacts.

## Adopting Or Updating The Agent Interface Module

Starting with `0.11.0`, `scripts/init-project.sh` includes `agent-interface` by default (`--without agent-interface` opts out). Existing projects initialized on `0.10.0` or earlier without `agent-interface` are **not** forced to add it during an upgrade: `scripts/check-workframe-update.sh` compares `docs/checklists/agent-interface.md` only when `agent-interface` is listed in `.project-workframe-version` (or when `modules: unknown` and the file already exists on disk).

If an existing project uses an AI agent as its user-facing interface over a thin database operation dispatcher, adopt or update `agent-interface` through a project-local `upgrade-workframe-guidance` change:

1. Copy canonical `AGENTS.md` (which carries the conditional trigger) and `template/modules/agent-interface/docs/checklists/agent-interface.md` into `docs/checklists/agent-interface.md`. Do not copy the module's `README.md`.
2. Ensure `agent-interface` is listed in the `modules:` field in `.project-workframe-version`.
3. Declare the project's scenario-run command in project-owned `docs/QUALITY.md`, keeping real operational failures as regression scenarios.

## Suggested Process

1. Create or switch to a feature branch for the upgrade.
2. Create the OpenSpec change.
3. Compare files manually or with `diff`.
4. Apply only relevant changes.
5. Move project-specific additions out of the canonical files into `docs/PROJECT_RULES.md`, copying their text verbatim. Canonical files end up byte-identical to the template; the project's own rules keep their wording and gain an address.
6. If adopting the verification lifecycle, create or update `docs/QUALITY.md` for the real stack rather than leaving it in the template's pending state.
7. If adopting the coherence lifecycle, create an empty `docs/DEBT.md` and leave the first audit to a separate change.
8. Re-run `check-workframe-update.sh` and confirm every canonical file reports `equal`, except parts the change deliberately skipped.
9. Verify that `docs/CONCEPTS.md`, `docs/QUALITY.md`, `docs/DEBT.md`, and `docs/PROJECT_RULES.md` still contain the project-owned content captured before the upgrade.
10. Update `.project-workframe-version`, naming any deliberately skipped part in `notes`.
11. Run lightweight verification:
   - review links in docs;
   - run shellcheck or syntax checks for changed scripts when applicable;
   - run a smoke copy to a temporary directory if init behavior changed.
12. Record task-level verification results and perform the final adversarial review required by the chosen risk level.
13. Mark OpenSpec tasks complete only after their declared methods pass or an allowed owner exception is recorded.
14. Commit the upgrade.
15. Run final revision-bound gates when the project claims release/certification readiness, then propose archive when verified.

## Manual Diff Example

From the target project root:

```bash
diff -u AGENTS.md /path/to/workframe/template/base/AGENTS.md
diff -u docs/AGENT_WORKFLOW.md /path/to/workframe/template/base/docs/AGENT_WORKFLOW.md
diff -u docs/QUALITY.md /path/to/workframe/template/base/docs/QUALITY.md
diff -u openspec/config.yaml /path/to/workframe/template/base/openspec/config.yaml
```

For optional module payloads:

```bash
diff -ru .agents/skills /path/to/workframe/template/modules/agent-skills/.agents/skills
diff -ru .codex/skills /path/to/workframe/template/modules/agent-skills/.codex/skills
diff -ru .claude/skills /path/to/workframe/template/modules/agent-skills/.claude/skills
diff -ru .qwen/skills /path/to/workframe/template/modules/agent-skills/.qwen/skills
diff -ru docs/checklists /path/to/workframe/template/modules/frontend-quality/docs/checklists
diff -ru docs/checklists /path/to/workframe/template/modules/agent-interface/docs/checklists
```

Use these diffs as review material, not as automatic replacement commands.

## What Not To Do

- Do not overwrite `docs/CONCEPTS.md` with the template.
- Do not overwrite `docs/DEBT.md` with the template. The template register ships empty; copying it over a project's register destroys every recorded finding.
- Do not copy `source/` or `examples/` into the target project.
- Do not mix the upgrade with unrelated feature work.
- Do not remove project-specific rules just because the base template does not contain them. Move them to `docs/PROJECT_RULES.md` instead.
- Do not add a project rule by editing a canonical file. The comparison cannot tell that edit apart from a paraphrase, and one benign difference makes every real one unreadable.
- Do not restate a canonical file in your own words. Copy it whole, however well you understand what it says. A paraphrase passes review as an upgrade and leaves the project running a private fork of the rules.
- Do not auto-merge old projects to a new Workframe version.

## Version Marker

After upgrading, update:

```text
.project-workframe-version
```

Example:

```text
workframe: 0.2.0
applied-at: 2026-05-18
notes: Upgraded AGENTS.md, OpenSpec config, and frontend checklist. Kept project-specific deployment rules.
```

The marker records what was applied, not merely what exists upstream. If the project intentionally skips parts of a newer release, name both the target Workframe version and the skipped parts in `notes` rather than claiming the project received an unreviewed automatic upgrade.

`modules` records the modules installed by `init-project.sh`, for example `agent-skills,frontend-quality`. Older markers may not contain it; treat the value as `unknown` and identify modules during review.
