# Agent Interface Module

Included by default by `scripts/init-project.sh` (opt out with `--without agent-interface` for projects without an AI agent interface).

Use this module for projects where an AI agent serves as the user-facing interface and the backend is a thin layer of allowed operations over a database. It adds a provider- and stack-neutral checklist for three-layer instruction separation, dispatcher contract invariants, and scenario verification.

Copy `docs/checklists/agent-interface.md` into the target project when applying manually. Do not copy this `README.md`.
