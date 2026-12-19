# Release Readiness Checklist

Use this before publishing, deploying, merging, or archiving meaningful work. For `high-risk boundary` or `release/certification` work, also verify every item in `docs/checklists/high-risk-verification.md`.

- The implemented behavior matches the active OpenSpec change, and specs and tasks reflect the final behavior.
- The chosen verification level matches the highest-risk affected surface.
- Every completed non-atomic task has a recorded `passed`, `failed`, `skipped`, or `unavailable` result for its declared method and real production ownership path.
- Every changed requirement/scenario at `behavior` level or above maps to implementation and evidence for the exact required outcome; no aggregate green result hides a missing scenario.
- `docs/QUALITY.md` matches the implemented pipeline and current canonical commands.
- Declared blocking checks passed; any `skipped` or `unavailable` result has an explicit reason and owner decision about its impact.
- A blocking failure followed by a pass retains the first failure, has isolated diagnosis, and is followed by a full blocking-gate rerun; confirmed flakiness is fixed or classified by policy.
- Applicable advisory findings were triaged as `confirmed`, `false positive`, or `deferred`.
- For `high-risk boundary` or `release/certification` work: every applicable requirement in `docs/checklists/high-risk-verification.md` passed (uncontrolled-field cases, guard-removal probes, bypass/alternative paths, independent verifier, independent adversarial review, and final tracked revision binding with no tracked commit following that evidence).
- Evidence follows `docs/AGENT_WORKFLOW.md`, `Evidence Form`: version control holds summaries with positive outcomes, first-failure excerpts, deciding metrics, and minimal certification evidence; raw outputs were removed during reconcile and are not tracked.
- Important manual verification was performed where automated checks are insufficient.
- A fresh final review re-read proposal, design, specs, tasks, final diff, and results without trusting checkboxes.
- Documentation close to the changed behavior was updated.
- When the change upgraded this project's Workframe payload: canonical files are byte-identical to the target version's template, and any deliberately skipped part is named in `.project-workframe-version` notes.
- No placeholder remains in any artifact this change created or modified, including specs synced during archive.
- Entities this change removed are gone from every reference across the repository.
- Unfinished `## Фаза 2. Углубление` items were moved to `docs/DEBT.md` before archive.
- `semantic` and `structural` findings noticed during the change were recorded in `docs/DEBT.md` rather than silently repaired.
- Current-change regressions are fixed and verified, or explicitly deferred by the owner with documented consequences.
- No unrelated user changes were reverted or mixed in.
- Known risks, accepted exceptions, deferred findings, residual risks, and follow-up work are visible in the final report.
- The user has explicitly requested any merge, archive, push, deployment, or destructive operation.
