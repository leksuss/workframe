# Agent Workflow

This document describes the neutral project workflow. `AGENTS.md` loads it before non-trivial change work; tool-specific entry points should route here without copying it or loading it for unrelated requests.

## Operating Model

The project is guided by three layers:

1. `docs/CONCEPTS.md` defines what the project is for.
2. OpenSpec changes define intentional product and behavior changes.
3. Code, tests, documentation, and design artifacts implement those decisions.

The order matters. Do not let implementation convenience quietly rewrite product direction.

## Starting From An Idea

The owner starts by describing the product idea in ordinary language. The agent helps clarify purpose, audience, value, boundaries and anti-goals. Once the owner confirms those decisions, the agent writes them into `docs/CONCEPTS.md` on the owner's behalf and proactively offers to prepare the first OpenSpec change.

Prepare that change in this order.

1. Outline the main system components, their responsibilities and interactions, and the key technical decisions needed to connect them.
2. Record the components, their interactions, and the technical decisions in the first change's `design.md`. Then choose an end-to-end pilot scenario that exercises those interactions.
3. In `tasks.md`, use the pilot to plan the large blocks in `Фаза 1. Каркас` and specify the scenario's observable expected result and verification method. Follow [Task Design And Handoffs](#task-design-and-handoffs) when writing the tasks.

After the owner reviews the plan and explicitly approves implementation, build the skeleton and run the pilot to verify that the blocks work together. Follow [Work Sequencing](#work-sequencing) and start `Фаза 2. Углубление` after the whole skeleton is built and verified.

## Switching AI Clients

The owner may continue the same project sequentially in different AI clients or ask one client to review another's work. Do not assume access to a previous chat. Before changing files, follow always-loaded `AGENTS.md` and inspect `git status`, the current branch, and active OpenSpec changes. Read this document when `AGENTS.md` routes non-trivial planning, implementation, review, or resumption here.

Use the repository state as the handoff. Do not work concurrently on the same worktree from multiple agents.

## Change Size

Tiny changes can be made directly:

- typo fixes;
- comments and internal cleanup;
- small cosmetic adjustments;
- dependency bumps that do not change behavior.

Non-trivial changes should go through OpenSpec:

- feature work;
- behavior changes;
- integrations;
- refactors that affect public or cross-module behavior;
- database, schema, routing, protocol, or data contract changes;
- visual redesigns that change product experience.

## Language

Write OpenSpec artifacts in Russian by default.

Keep these in English when clearer:

- commands;
- file paths;
- branch names;
- code symbols;
- API names;
- capability ids;
- model names;
- framework terms.

## Change Lifecycle

1. Explore the idea, consult `docs/CONCEPTS.md`, and check `docs/DEBT.md` for open entries in the affected area.
2. Create an OpenSpec change and matching `feature/<change-id>` branch.
3. Write proposal, design notes when useful, spec deltas, and tasks. Model capabilities as stable product subsystems rather than individual change names; prefer `Modified Capabilities` and add a `New Capability` only for a genuinely independent domain of behavior.
4. Implement only after the user asks to proceed.
5. Keep OpenSpec artifacts aligned with real decisions.
6. Run blocking checks and review advisory checks declared in `docs/QUALITY.md`.
7. Reconcile the artifacts this change touched.
8. Propose archive when complete.
9. Close the task when the owner says “Архивируй”. See Archive and Close below.

## Archive and Close

Treat the owner’s standalone “Архивируй” (ignoring case, surrounding whitespace and terminal punctuation) as explicit authorization for the whole local closure. Follow any expressly narrower request. Push, remote branch deletion, and PR creation require separate authorization.

1. Identify the active change, its feature branch, the project’s main branch and any temporary worktree for this task. Ask if the task is ambiguous. Read the applicable verification and reconcile rules, check Git state across the affected worktrees, and pass the readiness gate before archiving.
2. Sync delta specs, move the change to the UTC-dated OpenSpec archive, and run strict OpenSpec validation and applicable project checks. Commit the archive, synced specs and remaining verified changes belonging to this task. Stage only scoped paths. Preserve existing unrelated changes.
3. Switch the primary checkout to the project’s main branch, merge the task branch using the project’s merge policy, and verify that the archive commit is an ancestor of the main branch. Resolve safely within task scope or report the blocker.
4. Inspect tracked, untracked and ignored files before removing a temporary worktree. Remove only a task-owned worktree with no data that needs preserving, using ordinary non-forced removal. Remove the merged local task branch using safe Git deletion. Preserve unrelated worktrees, files and branches. Leave the primary checkout on the main branch.
5. Report the archive path, commit, integration and cleanup results. If a step is blocked, report what remains and why. On retry, inspect existing state and resume from the first unfinished step without duplicating an archive or commit.

## Quality Pipeline

`docs/QUALITY.md` is the current source of truth for project checks and canonical commands. OpenSpec changes record why the policy changes; the quality document records how verification works now.

Derive the pipeline instead of copying a standard tool list:

```
technology surface → failure modes and risks → check classes → tools and commands
```

When a change first introduces or materially changes an executable language, runtime, component, storage system, public contract, deployment surface, or similar technology surface:

1. Describe the affected surfaces and risks in the change design.
2. Decide which checks are `blocking`, `advisory`, or `not applicable`.
3. Add implementation and documentation of the smallest useful pipeline to the same change tasks.
4. Build those checks early enough that the rest of the change can use them.
5. Update `docs/QUALITY.md` with canonical commands, triggers, prerequisites, and exclusions.

A normal change that does not alter the technology surface follows the existing policy without selecting tools again.

Keep policy modes separate from run results. A run is `passed`, `failed`, `skipped`, or `unavailable`; skipped or unavailable blocking checks require a reason and are not passing by default. Review advisory findings as `confirmed`, `false positive`, or `deferred` before proposing archive.

Advisory classification does not waive the current-change regression gate in the Coherence section below.

Use verification levels in proportion to the project:

- fast local checks during implementation;
- change checks for affected surfaces;
- full or release checks for the integrated project;
- periodic audits for broad, slow, or heuristic advisory analysis.

Small projects may combine levels. Legacy projects may adopt baselines or changed-scope enforcement. Polyglot repositories may need per-surface commands and an aggregate entry point. Generated, vendored, temporary, environment-dependent, slow, or flaky checks require explicit handling in `docs/QUALITY.md`.

## Task Design And Handoffs

Treat `tasks.md` as a handoff contract: one agent plans the change, another can implement it, and a reviewer can verify the result without reconstructing unstated decisions.

For every non-atomic task, state the expected result, affected area, material constraints, and verification method. A short precise reference to a settled decision in `proposal.md`, `design.md`, or a spec is sufficient; do not duplicate the whole design. If completing a task would require a new product or architectural choice, record that choice in the relevant OpenSpec artifact before implementation.

Keep a large block as the top-level unit, then split its dependent work into ordered substeps when this reduces ambiguity. Normally put contracts and skeleton work first, implementation next, then checks and documentation. Do not manufacture microtasks for an atomic change.

For example:

```
## 1. Session authentication

- [ ] 1.1 Define the session model and login contract in `design.md` and `specs/session-auth/spec.md`; verify both artifacts describe expiry and invalid credentials.
- [ ] 1.2 Implement the login endpoint in `src/auth/`; use the approved session contract; verify successful and invalid-credential tests.
- [ ] 1.3 Protect the account route in `src/routes/`; verify unauthenticated access is rejected.
- [ ] 1.4 Update public API documentation; verify documented responses match the endpoint tests.
```

Do not mark a task complete until its stated verification method has actually run and the result is recorded, or the owner has accepted a documented exception. A green aggregate suite is not evidence for a scenario it did not execute. When reviewing a completed change, check each task against its stated result, production ownership path, exact expected outcome, and verification evidence, not only whether its checkbox is marked.

## Contract-Driven Verification

Use `docs/QUALITY.md` for project commands and the feature/release checklists for the steps. The evidence chain is:

```text
requirement → production ownership path → positive verification
→ risk-based negative/adversarial verification → recorded result
→ independent review → archive decision
```

Scale it to the highest risk:

- `atomic low-risk`: record an obvious change → result → check link; no separate matrix;
- `behavior`: trace each changed requirement or scenario to its production path, evidence, and result;
- `high-risk boundary`: make traceability explicit, cover applicable bypass and alternative ownership paths, and use an independent final review context;
- `release/certification`: also re-verify persisted evidence independently and bind final evidence to the exact tracked revision or equivalent identity.

For behavior and higher levels, record `requirement/scenario | production implementation/ownership path | test/check/evidence | passed/failed/skipped/unavailable` in the change artifacts, in the form described in `Evidence Form` below. Missing implementation, missing evidence, evidence for a different outcome, or coverage limited to a UI/facade when a direct public/server/default path exists means the contract is incomplete. A claim that something never happens requires an observation — a counter, a probe, a recorded absence in an artifact — not reasoning about control flow.

Protective boundaries include credentials/secrets/redaction; authentication/authorization/permissions/allow-lists; network/external adapters; timeouts/cancellation/budgets/resource limits; streaming/bounded payloads; persistence/atomic writes/rollback; idempotency/CAS/leases/restart; public API/server/embedding defaults; certified evidence/manifests/digests/revision binding; and irreversible or externally visible side effects. Choose negative scenarios from the actual risk rather than running every possible check. When a decision reads data the code does not control, list every field of that data the decision reads and produce one hostile case per field. That list belongs in the change artifacts; adversarial coverage is judged against it, not against the author's sense of completeness. For a protective boundary, show each adversarial test failing with its guard removed, and record that it did.

When certification artifacts exist, the verifier must re-open saved evidence and check applicable schema/version, provenance, revision/identity, digest, scope/tier, consistency, sensitive fields, tampering/staleness, and fail-closed behavior. Runner inline assertions do not make the runner independent. If a separate verifier is disproportionate, design explains why and names the independent check used instead.

Before archive, re-read proposal, design, specs, tasks, final diff, and results without trusting checkboxes. Look for wrong-outcome tests, unreachable doubles, optimistic defaults, bypasses, unbounded operations, runner/verifier conflation, and stale evidence. A design claim that a library, runtime, or platform guarantees X, when a safety decision rests on it, must cite an executed probe; reasoning about documented behavior is not evidence. High-risk work uses another agent/model or an equivalent isolated review context and records the method. A re-reading of the diff is not an adversarial pass. For `release/certification` work the independent context executes code — builds hostile inputs, runs them, records their output — and the record names what was run.

A tracked commit after final evidence makes that evidence stale. If a blocking check fails and one rerun passes, retain the first failure, diagnose it in isolation, then repeat the full blocking gate. Fix or explicitly classify confirmed flakiness under `docs/QUALITY.md`.

### Evidence Form

Evidence is valuable for its conclusion and its binding to a revision, not for the verbatim output behind it. A result is recorded when it appears in the change's evidence summary; committing raw output is not what makes it recorded.

Choose where evidence lives by the kind of data, not by file size:

| Data | Location |
| --- | --- |
| Check outcome: command, revision, per-stage counts, exit code, duration | version control, always |
| Failures, including the first failure: an excerpt sufficient for diagnosis | version control, every failure |
| Metrics a decision rests on, such as timings or the slowest tests | version control, in the summary |
| Verbatim output of passing checks, profiles, reruns, probe dumps | outside version control |
| Release/certification evidence an independent verifier re-opens | version control, at the minimum the verifier needs |
| Product and test data: fixtures, media, recorded external responses | not evidence logs; this rule does not apply |

Record success positively. A summary without an error line is not an observation of success, and a check without a positive outcome is not recorded as `passed`.

Raw outputs live in a local directory ignored by version control and are addressed by content hash. When a conclusion relies on a raw file, the summary cites its hash, so a reviewer can open the file and confirm it is unchanged while the change is open. Raw outputs are kept until archive: removing the raw outputs the change produced is a reconcile step, after the summary carries every conclusion they supported. Release/certification evidence is not raw output and is not removed.

Prefer a summary generated by the project's verification tooling over one written by hand, so every agent produces the same format. `docs/QUALITY.md` names the generator, the summary format, and the raw-output directory.

Example summaries:

```text
full gate | rev 3f2a91c | lint 0 issues; unit 412 passed, 0 failed, 3 skipped (reasons listed);
integration 38 passed, 0 failed | exit 0 | 4m12s | raw sha256:9c1e…

full gate | rev 3f2a91c | unit 411 passed, 1 failed | exit 1 | 3m58s | raw sha256:b4d0…
first failure: tests/test_export.py::test_bounded_stream
  AssertionError: read 1048577 bytes, limit 1048576 (export/stream.py:88)
diagnosis: limit checked after the final chunk; fixed in 5e7b2d0; the full-gate rerun on 5e7b2d0 is recorded as its own summary
```

The form does not relax any rule above: the first failure stays in version control as an excerpt with its full log cited by hash, the outcome of a guard-removal probe is recorded in the summary, and certification evidence remains independently re-verifiable. Depth still follows the evidence level: for tooling and internal changes at `behavior` level, a before/after summary of the deciding metrics plus a green full gate is enough; independent review, guard-removal probes, and revision binding belong to protective boundaries and certification.

## Work Sequencing

Build a system or a large feature in two phases.

**Skeleton phase.** Build large blocks in sequence, each with minimal functionality — enough that the block exists and connects to the next one. Reach an end-to-end skeleton of the whole system before any block is deepened.

**Depth phase.** Fill blocks with features, polish them, and address deferred improvements.

When choosing the next work, follow the plan: take the next unfinished `tasks.md` item in order, and size each step to a whole block rather than a small edit. When you notice a flaw in a finished block, append it to the backlog instead of fixing it inline; fix it immediately only when it blocks building the next block.

For a system or a large task, `tasks.md` uses two explicit sections:

```
## Фаза 1. Каркас
- [ ] 1. Block A — minimal functionality
- [ ] 2. Block B — minimal functionality

## Фаза 2. Углубление
- [ ] 1.x  Deepen and polish block A
- [ ] (accumulates during work)
```

The depth section doubles as the backlog for deferred improvements and may start empty. A small change that does not build a system may keep `tasks.md` as a flat list.

This sequencing does not waive the current-change regression gate below: backlog placement alone never permits acceptance or archive with an unfixed regression.

That backlog belongs to one change and is archived with it. Items still unfinished when the change is archived move to `docs/DEBT.md` first, so deferred work keeps an address after the change is gone.

## Coherence

Everything above governs one change. Nothing above observes what a long series of changes leaves behind: dead artifacts, contradictory statements, duplicated documentation, and code that has drifted from its specification. Each change can satisfy every rule while the sum of them grows incoherent.

Two levels address that, at very different cost.

### Current-Change Regressions

A regression is a deterioration of existing required behavior introduced by the current change. Its origin is separate from its finding class. Regressions must be fixed and the restored behavior verified with a recorded result before the change is accepted or proposed for archive, unless the owner explicitly permits deferral with the consequences documented.

If fixing a regression requires a product decision, record the problem and ask the owner; do not silently choose between spec and code. If it is unclear whether a mismatch is a regression or an intentional change, ask for a decision and do not claim readiness while it is unresolved.

Recording a finding in `docs/DEBT.md`, assigning `accepted` status or a future change, marking it advisory, or moving it to the depth backlog does not authorize deferral. For an owner-permitted deferral, record the explicit owner decision, consequences, and current change id in the debt entry; link that decision from the change evidence. All other readiness conditions still apply.

### Level One: Reconcile

Runs before every proposed archive. Scope is limited to what the change touched, so it costs minutes.

Confirm that specs describe the final behavior; every completed task maps to its production path and recorded result; protective boundaries have applicable negative evidence; persisted certification evidence can be independently re-verified; final evidence covers the current tracked revision; no placeholder survives in artifacts the change created or modified, including specs it synced during archive; entities the change removed are gone from every reference; and unfinished `## Фаза 2. Углубление` items have moved to `docs/DEBT.md`.

Remove the raw verification outputs the change produced once its evidence summary carries their conclusions (`Evidence Form`). Moving deferred work preserves its address after archive. Also verify the current-change regression gate above: registration alone does not establish readiness.

Project rules and `docs/checklists/release-readiness.md` remain the complete reconcile source. Canonical Workframe workflow skills enforce its entry and exit gates and point back to the project files instead of duplicating the full checklist. Do not hand-edit third-party cache or generated skill copies; update through a Workframe payload upgrade.

### Level Two: Audit

Covers the whole repository. Runs on the owner's decision — an agent may propose one after noticing accumulated drift, but does not start one on its own.

How an audit is filed depends on what it changed. One that alters documented behavior is an ordinary OpenSpec change. One that changed no requirements and repaired only `mechanical` findings is purely internal cleanup and is filed directly, without proposal artifacts that would have no decision to record. Either way it stays on its own branch as its own commit, so its repairs remain reviewable and revertible.

`docs/checklists/coherence-audit.md` holds the procedure: seven slices ordered from objectively verifiable to requiring judgement. That order is deliberate — when attention or context runs out, the slices abandoned should be the subjective ones. Slices one through three are always required; the rest apply in proportion to the project.

### Resolving Conflicts

Artifacts do not carry equal authority. Code and passing checks describe what the system does. `openspec/specs/` describes what it should do. `docs/CONCEPTS.md` describes why it exists. Everything else describes how it is verified and explained.

Descriptive documentation that contradicts behavior is repaired to match. A spec that contradicts the code is not repaired by the agent at all: either the spec is stale or the code drifted, and choosing between them is a product decision. A conflict with `docs/CONCEPTS.md` always goes to the owner.

`openspec/changes/archive/` is history, not a set of standing statements. It is never edited, and its disagreement with current specs is not a finding.

### The Register

`docs/DEBT.md` is the durable record for findings the agent must not resolve and for deferred work that outlived its change.

Use the register for existing problems outside the current scope and deliberately deferred improvements with understood consequences. Recording a current-change regression awaiting an owner decision does not authorize leaving it unfixed.

It is filled by reconcile and audits, and spent during planning: before starting a change, check for open entries in the area that change will touch anyway. Repairing debt while already inside the relevant code is the only way it gets repaid.

Every audit revalidates open entries and marks the overtaken ones `stale`, so the register does not grow monotonically. An entry that survives several audits without movement is put to the owner for an explicit decision — a register nobody reads has become the problem it was meant to solve.

## Existing Work

Agents must assume uncommitted changes may belong to the user.

Never discard, reset, overwrite, or revert user changes unless explicitly requested. When a user change intersects the current work, adapt to it and ask only if progress would be unsafe or ambiguous.

## Design Work

Design work can involve code, images, design tools, screenshots, or written design decisions.

When a design artifact exists, treat it as the visual source of truth for layout, hierarchy, sizing, spacing, tokens, and approved content. Quality guidance may improve polish, accessibility, responsiveness, and state completeness without silently changing the approved design direction.

When no design artifact exists, use existing product UI, `docs/CONCEPTS.md`, user direction, and target audience as the source of truth.
