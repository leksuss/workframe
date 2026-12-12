# Verification Evidence — `default-agent-interface-and-layers`

- **Change:** `default-agent-interface-and-layers`
- **Branch:** `feature/default-agent-interface-and-layers`
- **Base revision:** `30f7337` (`v0.10.0`)
- **Evidence level:** `behavior`
- **Date (UTC):** `2026-12-12`

## Traceability Matrix

| Requirement / Scenario | Production Implementation / Ownership Path | Verification Method / Evidence | Result |
| --- | --- | --- | --- |
| Полная модель трёх слоёв инструкций интерфейса (Слои А, Б, В + два режима проверки) | `template/modules/agent-interface/docs/checklists/agent-interface.md`, `openspec/changes/default-agent-interface-and-layers/specs/agent-interface-module/spec.md` | `scripts/verify-contract-driven-workflow.sh` (проверки ключевых фраз `Layer A`, `Layer B`, `Layer C`, `Push, not Pull`, `exploratory runs`, `regression scenarios`) | `passed` |
| Нейтральность чек-листа и документации модуля | `template/modules/agent-interface/docs/checklists/agent-interface.md`, `template/modules/agent-interface/README.md`, `README.md`, `README.en.md`, `docs/UPGRADING.md` | `grep -rniE 'hermes\|deepseek\|proxmox\|perkflow' template/ README.md README.en.md docs/UPGRADING.md` (0 совпадений) + проверка внутри `scripts/verify-contract-driven-workflow.sh` | `passed` |
| Условная адресация в `template/base/AGENTS.md` и бюджет инструкций | `template/base/AGENTS.md:20` | `scripts/verify-instruction-budget.sh` (`payload AGENTS.md: 6233 / 10000`, `root AGENTS.md: 6530 / 10000`, `payload CLAUDE.md: 380 / 1000`, exit 0) + `--self-test` | `passed` |
| Инициализация по умолчанию включает `agent-interface` без копирования `README.md` модуля | `scripts/init-project.sh` | `scripts/verify-contract-driven-workflow.sh` (`fresh_target`: `cmp -s` чек-листа, отсутствие `README.md`, `modules: agent-skills,agent-interface`, `check-workframe-update.sh` → `docs/checklists/agent-interface.md: equal`) | `passed` |
| Отключение через `--without agent-interface` | `scripts/init-project.sh` | `scripts/verify-contract-driven-workflow.sh` (`without_ai_target`: отсутствие `docs/checklists/agent-interface.md`, `modules: agent-skills`, `check-workframe-update.sh` → `0 differ, 0 missing`, без упоминания `agent-interface.md`) | `passed` |
| Обратная совместимость `--with agent-interface` без дублирования | `scripts/init-project.sh` | `scripts/verify-contract-driven-workflow.sh` (`compat_ai_target`: точная строка `modules: agent-skills,agent-interface`) | `passed` |
| Отклонение неизвестного или пустого `--without` без копирования файлов | `scripts/init-project.sh` | `scripts/verify-contract-driven-workflow.sh` (`bad_without_target`: `--without unknown-module` и `--without` возвращают non-zero, `AGENTS.md` не скопирован) | `passed` |
| Обратная совместимость `check-workframe-update.sh` для проектов `v0.10.0` и `modules: unknown` без `agent-interface` | `scripts/check-workframe-update.sh` | `scripts/verify-contract-driven-workflow.sh` (`legacy_v010_target`: `workframe: 0.10.0` + `modules: agent-skills` и вариант без строки `modules:` — `agent-interface.md` не попадает в отчёт и не создаётся) | `passed` |
| Сохранение project-owned документов и обновление канонического `agent-interface.md` при upgrade | `scripts/check-workframe-update.sh`, `docs/UPGRADING.md` | `scripts/verify-contract-driven-workflow.sh` (`upgrade_target`: 4 project-owned документа сохранены побайтово, `Summary: N equal, 0 differ, 0 missing.`) | `passed` |
| Позиционирование, документация и релизные артефакты (`0.11.0`) | `README.md`, `README.en.md`, `docs/UPGRADING.md`, `VERSION`, `CHANGELOG.md` | Ручная сверка diff, `git diff --check` (exit 0), neutrality grep (0 совпадений) | `passed` |

## Command Outcomes

- `bash -n scripts/init-project.sh scripts/check-workframe-update.sh scripts/verify-contract-driven-workflow.sh` — `passed`, exit 0.
- `scripts/verify-contract-driven-workflow.sh` — `passed`, exit 0 (`Contract-driven workflow verified.`).
- `scripts/verify-contract-driven-workflow.sh --self-test` — `passed`, exit 0 (`Negative address fixtures rejected.`, `Negative method fixtures rejected.`).
- `scripts/verify-instruction-budget.sh` — `passed`, exit 0 (`root AGENTS.md: 6530 / 10000`, `payload AGENTS.md: 6233 / 10000`, `payload CLAUDE.md: 380 / 1000`).
- `scripts/verify-instruction-budget.sh --self-test` — `passed`, exit 0 (`Instruction-budget hostile fixtures rejected.`).
- `scripts/verify-agent-adapters.sh` — `passed`, exit 0 (`Agent adapters verified.`).
- `grep -rniE 'hermes|deepseek|proxmox|perkflow' template/ README.md README.en.md docs/UPGRADING.md` — `passed`, exit 1 (0 matches).
- `git diff --check` — `passed`, exit 0.

## Reconcile And Review Notes

- Проверено отсутствие плейсхолдеров (`TBD`, `TODO`, `pending`) во всех изменённых и добавленных файлах.
- Проверена граница root vs payload: `docs/CONCEPTS.md`, root `AGENTS.md`, `source/canonical-rules/*`, `examples/` и `openspec/changes/archive/` не изменялись.
- Сторонние неотслеживаемые каталоги пользователя (`.claude/`, `topics/`) сохранены без изменений.
