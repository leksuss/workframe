# Feature Change Checklist

Use this checklist before and during non-trivial product or behavior changes. For `high-risk boundary` or `release/certification` work (any protective boundary listed in `docs/AGENT_WORKFLOW.md`), also read and apply `docs/checklists/high-risk-verification.md` in full.

## Before Proposal

- Read `docs/CONCEPTS.md`.
- Read the current project policy in `docs/QUALITY.md`.
- Check `docs/DEBT.md` for open entries in the affected area.
- Identify the user journey affected by the change.
- Decide whether OpenSpec is required.
- Check the current git branch and uncommitted changes.
- Choose a concise change id.
- Classify the change as `atomic low-risk`, `behavior`, `high-risk boundary`, or `release/certification` by its highest-risk affected surface.

## Proposal

- Explain why the change matters and how it fits or conflicts with `docs/CONCEPTS.md`.
- Define the behavior change concretely and note important non-goals.
- Model capabilities as stable product subsystems; prefer `Modified Capabilities` over `New Capability`.
- Add verifiable tasks: for every non-atomic task, state the expected result, real production ownership path, material constraints, and verification method (or a precise OpenSpec reference).
- For `behavior` and higher levels, plan traceability (`requirement/scenario → production path → test/check/evidence → result`).
- If classified as `high-risk boundary` or `release/certification`, apply `docs/checklists/high-risk-verification.md` (uncontrolled-field enumeration, adversarial scenarios, independent verifier).
- Split large blocks into ordered substeps when this prevents the implementer from inventing a product or architectural decision; do not manufacture microtasks for atomic work.
- If the change introduces or materially changes a technology surface, derive checks from its risks and include pipeline work in design and tasks.

## Implementation

- Confirm the branch matches the active change id and keep changes scoped to the proposal.
- Update OpenSpec artifacts if real decisions change.
- Add or update tests in proportion to risk, exercising the real production ownership path required by each task.
- For `high-risk boundary` or `release/certification` work, enforce all boundary, bypass, and certification requirements from `docs/checklists/high-risk-verification.md`.
- Implement or update declared quality checks early enough for the remaining work to use them, and keep `docs/QUALITY.md` aligned.
- Update nearby documentation when behavior changes.

## Verification

- Run blocking checks declared for the affected surfaces and record each result as `passed`, `failed`, `skipped`, or `unavailable` (explain non-passing blocking checks).
- Record evidence per `docs/AGENT_WORKFLOW.md`, `Evidence Form`: concise summaries with positive outcomes, failure excerpts, and deciding metrics in version control; verbatim logs in the ignored raw-output directory cited by content hash.
- Preserve the first failed result when a rerun passes; diagnose it in isolation, then rerun the complete blocking gate.
- Review applicable advisory checks and triage findings as `confirmed`, `false positive`, or `deferred`.
- Verify every completed task against its exact stated outcome, real production ownership path, and recorded result rather than relying on checkboxes or an aggregate green suite.
- Perform manual verification where automation does not cover the risk.
- Perform a fresh review of proposal, design, specs, tasks, final diff, and results without trusting checkboxes (for `high-risk boundary` / `release/certification`, follow `docs/checklists/high-risk-verification.md`).
- Reconcile artifacts touched by the change; repair `mechanical` findings and record `semantic` or `structural` findings in `docs/DEBT.md`.
- Current-change regressions must be fixed and verified before acceptance or archive, unless the owner explicitly permits deferral with documented consequences.
- Propose archive when complete.
