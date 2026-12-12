# Agent Interface Checklist

Use this when designing, changing, or verifying an AI agent interface and its thin operation dispatcher over a database.

## Three Instruction Layers

Keep the three layers strictly separated so prompts do not drift from code and user data does not corrupt release artifacts:

- **Layer A — Operation mechanics & contract (backend/dispatcher code):** operation lists, required/optional fields, `null` semantics, and actionable errors that point to the exact next step (field name, expected format, allowed `null`, next operation) live in dispatcher code (`--help`, `schema`, error responses). Do not duplicate field mechanics in `.md` prompts — they drift from code and bloat always-loaded context, whereas `--help` and errors load on demand.
- **Layer B — Dialogue constitution & multi-step choreography (read-only Git release artifacts):** behavioral rules that a JSON schema cannot express:
  - *Constitution* (such as `SOUL.md`, concise at ~15–30 lines, always in context): agent role, entry point (`<app> --help`), and hard global dialogue invariants (never substitute `0` or synthetic placeholders for unknown values — use `null` or ask; never write unconfirmed assumptions during discussion; after writes, re-read and explicitly list what was saved and what remains to clarify).
  - *Multi-step procedures* (such as `SKILL.md`, loaded on demand): reserved for multi-step dialogue SOPs; simple atomic operations do not need separate skills.
  - These files are versioned, read-only release code in the project's Git repository; the runtime agent does not edit its own skills on disk. Wanting to save a workaround into a skill is a signal to fix the backend contract or error response instead.
- **Layer C — Live rules, preferences & decision context (service database, push delivery):** user preferences, entity notes, classification rules, and precedents live in the service database rather than skill files, keeping Git code clean, database backups complete, and user context visible in UIs.
  - **Push, not Pull:** do not rely on the runtime model remembering to query a separate rules table before answering; deliver relevant preferences, notes, and rules push-style inside the JSON response of the relevant domain read operation.
  - Creating or updating such rules happens only through an explicit allowed backend write operation after user confirmation.

## Dispatcher Contract Invariants

- All operations follow a single `stdin → stdout` JSON contract.
- Write operations are idempotent under retries or repeated calls.
- Missing or unknown values use explicit `null` instead of placeholder values such as `0`, empty strings, or synthetic dates.
- Read operations used during discussion are strictly separated from write operations, which record only confirmed facts.

## Verification Criteria

- **Integrated bundle & model parity:** test the full bundle (`constitution + skills + --help/errors + backend responses`) together on the target production model of the interface, not prompt text in isolation and not only on a substitute model.
- **Raw trace + final DB invariants:** inspect the raw call trace (confirming no blind-guessing loops and no mutations before user confirmation) alongside the final database state; assert database and trace invariants rather than verbatim reply wording.
- **Two modes & quality policy:** use exploratory runs with colloquial/incomplete user phrasing during development, and capture real operational failures as committed regression scenarios; declare the scenario-run command in `docs/QUALITY.md`.
