# Agent Interface Checklist

Use this when designing, changing, or verifying an AI agent interface and its thin operation dispatcher over a database.

## Instruction Layer Separation

- Operation mechanics, field formats, allowed `null` values, and actionable errors that point to the next step (key name, expected format, allowed `null`) live in the dispatcher code (`--help`, `schema`, error responses) rather than being duplicated in prompts.
- The agent's constitution and multi-step dialogue procedures (such as `SOUL.md` and `SKILL.md`) are versioned, read-only release artifacts in the project's Git repository; the runtime agent does not edit its own skills.
- Live user preferences, notes, and decision rules are stored in the service database and delivered push-style inside relevant read operation responses, never mixed into skill files.

## Dispatcher Contract Invariants

- All operations follow a single `stdin → stdout` JSON contract.
- Write operations are idempotent under retries or repeated calls.
- Missing or unknown values use explicit `null` instead of placeholder values such as `0`, empty strings, or synthetic dates.
- Read operations used during discussion are strictly separated from write operations, which record only confirmed facts.

## Verification Criteria

- Model parity: scenario checks run on the target production model of the interface, not only on a substitute model.
- Verification inspects the raw call trace (confirming no blind-guessing loops and no mutations before user confirmation) alongside the final database state.
- The scenario-run command is declared in `docs/QUALITY.md`, and real operational failures are captured as regression scenarios.
