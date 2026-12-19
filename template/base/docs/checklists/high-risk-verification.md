# High-Risk And Certification Verification Checklist

Load this checklist in full whenever a change is classified as `high-risk boundary` or `release/certification`, touches any protective boundary listed in `docs/AGENT_WORKFLOW.md`, or when its applicability is uncertain (fail closed).

This file is the single canonical home for high-risk adversarial, certification, and independent-review procedures. Ordinary `behavior` changes do not need to load it.

## Protective Boundaries And Adversarial Coverage

Negative or adversarial verification is mandatory when a change affects:

- credentials, secrets, and redaction;
- authentication, authorization, permissions, and allow-lists;
- network requests and external adapters;
- timeouts, cancellation, budgets, and resource limits;
- streaming and bounded payloads;
- persistent storage, atomic writes, and rollback;
- idempotency, compare-and-swap, leases, and restart/resume;
- public APIs, server boundaries, and embedding defaults;
- certified evidence, manifests, digests, and revision binding;
- irreversible or externally visible side effects.

Apply these countable methods in proportion to the actual risk:

1. **Trace all ownership paths:** make `requirement/scenario | production implementation/ownership path | test/check/evidence | passed/failed/skipped/unavailable` explicit in change artifacts, covering direct API bypass around a disabled UI, public/default paths, and alternate CLI, API, console, supervisor/child, restart/resume, or embedding paths. A mock does not satisfy a required loopback or production integration path.
2. **Enumerate uncontrolled inputs:** when a decision reads data the code does not control, list every field of that data the decision reads in the change artifacts and produce one hostile case per field. Adversarial coverage is judged against that list, not against the author's sense of completeness.
3. **Select risk-driven hostile cases:** consider missing or undeclared fields, missing headers/permissions or `capability allow-list` entries, a body without `content-length`, a stalled dependency, retry/collision, stale or tampered persisted state, an optimistic default, and partial write/rollback.
4. **Enforce boundary invariants strictly:**
   - bounded behavior must be enforced while data is consumed, not only after full materialization;
   - readiness and public defaults fail closed when their dependency is absent or unknown;
   - a permission check does not substitute for a required capability allow-list;
   - assertions must verify the exact required outcome (a rejection test does not certify a required success path);
   - a claim that something never happens requires an observation — a counter, a probe, or a recorded absence in an artifact — not reasoning about control flow.
5. **Prove guards are non-vacuous:** for a protective boundary, show each adversarial test failing with its guard removed, and record that outcome in the evidence summary.
6. **Prove runtime/library safety claims:** a design claim that a library, runtime, or platform guarantees X, when a safety decision rests on it, must cite an executed probe; reasoning about documented behavior is not evidence.

## Execution And Independent Certification

When a change produces a certifiable persisted evidence artifact, execution and certification are separate responsibilities:

- An independent verifier must be able to re-open the saved artifact and check applicable schema/version, provenance, exact tracked revision or identity binding, digest, scope/tier, internal consistency, absence of forbidden sensitive fields, tampering or stale state, and fail-closed behavior.
- Runner inline assertions or a stored-but-unchecked digest do not make the runner an independent verifier.
- If a separate verifier is disproportionate to the risk, `design.md` explains why and names the independent check used instead.
- Final release or certification evidence records the exact tracked revision it covers and applicable artifact digests. A later tracked commit makes that evidence stale (`no tracked commit followed that evidence` is required before claiming readiness).
- A random successful rerun does not erase the first failure: keep the first failure excerpt in version control, cite its raw log by content hash, diagnose it in isolation, and repeat the full blocking gate.

## Independent Final Adversarial Review

Before proposing archive on `high-risk boundary` or `release/certification` work:

- Use another agent/model or an equivalent isolated review context that starts from repository artifacts and final diff rather than the implementation narrative, and record which context was used.
- Re-read proposal, design, specs, tasks, final diff, and recorded results without trusting checkboxes. Look for spec/code mismatch, unverified claims, wrong-outcome tests, unreachable doubles, optimistic defaults, bypass paths, unbounded operations, runner/verifier conflation, and stale evidence.
- A re-reading of the diff is not an adversarial pass. For `release/certification` work the independent context executes code — builds hostile inputs, runs them, records their output — and the record names what was run.
- Repair `mechanical` findings immediately; classify `semantic` and `structural` findings under `docs/AGENT_WORKFLOW.md`, `Coherence`.
