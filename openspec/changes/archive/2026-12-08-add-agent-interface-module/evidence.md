# Verification Evidence: `add-agent-interface-module`

- Branch: `feature/add-agent-interface-module` (based on `main` @ `9d686ed`, uncommitted working tree)
- Evidence level: `behavior`
- Date: `2026-12-08`

## Traceability Matrix

| Requirement / Scenario | Production Implementation / Ownership Path | Verification Method | Result |
| --- | --- | --- | --- |
| Универсальный чек-лист модуля `agent-interface` (3 слоя инструкций, инварианты диспетчера, критерии проверки) | `template/modules/agent-interface/docs/checklists/agent-interface.md`, `template/modules/agent-interface/README.md` | Сверка пунктов спецификации + `grep -iE 'hermes\|deepseek\|proxmox\|perkflow'` | `passed` (0 совпадений) |
| Условная адресация чек-листа в `template/base/AGENTS.md` без нарушения бюджета | `template/base/AGENTS.md:20` | `scripts/verify-instruction-budget.sh` + `--self-test` + `scripts/verify-contract-driven-workflow.sh` | `passed` (`6233 / 10000` bytes) |
| `init-project.sh --with agent-interface` (копирует чек-лист, не копирует README модуля, пишет маркер; без флага не ставит) | `scripts/init-project.sh:15-20,80-82` | `scripts/verify-contract-driven-workflow.sh` + `bash -n` | `passed` |
| `check-workframe-update.sh` (`equal`, fallback `modules: unknown`, `differs`, `missing`) | `scripts/check-workframe-update.sh:125-127` | Fixture-прогоны (3 сценария) + `scripts/verify-contract-driven-workflow.sh` + `bash -n` | `passed` |
| Документация и релизные артефакты | `README.md`, `README.en.md`, `docs/UPGRADING.md`, `VERSION` (`0.10.0`), `CHANGELOG.md` | Ревью diff + neutrality grep + `git diff --check` | `passed` |

## Check Outcomes

- `bash -n scripts/init-project.sh scripts/check-workframe-update.sh scripts/verify-contract-driven-workflow.sh` → `exit 0`
- `scripts/verify-agent-adapters.sh` → `Agent adapters verified.`, `exit 0`
- `scripts/verify-instruction-budget.sh` → `payload AGENTS.md: 6233 / 10000`, `root AGENTS.md: 6530 / 10000`, `payload CLAUDE.md: 380 / 1000`, `Instruction budget verified.`, `exit 0`
- `scripts/verify-instruction-budget.sh --self-test` → `Instruction-budget hostile fixtures rejected.`, `exit 0`
- `scripts/verify-contract-driven-workflow.sh` → `Contract-driven workflow verified.`, `exit 0`
- `scripts/verify-contract-driven-workflow.sh --self-test` → `Negative address fixtures rejected.`, `Negative method fixtures rejected.`, `exit 0`
- Fixture-прогоны `check-workframe-update.sh` (`unknown-fallback`, `differs`, `missing`) → `Fixture tests passed: unknown-fallback=OK, differs=OK, missing=OK`, `exit 0`
- Neutrality grep (`hermes|deepseek|proxmox|perkflow`) по `template/modules/agent-interface/`, `template/base/AGENTS.md`, `README.md`, `README.en.md`, `docs/UPGRADING.md`, `CHANGELOG.md` → `0 matches`, `exit 0`
- `git diff --check` → `exit 0`
- `openspec validate` → `unavailable` (`openspec` CLI не установлен в текущей среде; структура артефактов сверена вручную со схемой `spec-driven` и существующими архивами).

## Reconcile

- Все пункты `proposal.md`, `design.md`, `specs/agent-interface-module/spec.md` и `tasks.md` согласованы с фактическим diff.
- `docs/CONCEPTS.md`, root `AGENTS.md`, `source/canonical-rules/*` и `openspec/changes/archive/` не изменялись.
- Открытых регрессий и новых записей в `docs/DEBT.md` нет.
- Изменение готово к коммиту, тегу `v0.10.0` и архивации по явному разрешению владельца.
