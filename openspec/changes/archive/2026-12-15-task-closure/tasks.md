## Задачи

- [x] 1. Связать команду «Архивируй» с процедурой локального закрытия в корневых правилах (`AGENTS.md`, `source/canonical-rules/workflow.md`), базовом payload (`template/base/AGENTS.md`, `template/base/docs/AGENT_WORKFLOW.md`) и навыке `template/modules/agent-skills/.agents/skills/openspec-archive-change/SKILL.md`. Ожидаемый результат: все три маршрута (корень Workframe, базовый проект без модуля и проект с модулем `agent-skills`) адресуют единый порядок `Archive and Close`, сохраняют лимит `instruction-budget` и явно ограничивают разрешение локальными артефактами задачи. Проверка: сверка маршрутов и сценариев спецификации + `scripts/verify-instruction-budget.sh` + `scripts/verify-agent-adapters.sh` + проба в одноразовом Git-репозитории (merge, ancestry, отказ удаления грязного worktree с untracked-файлом и безопасное удаление чистого worktree и влитой ветки).
- [x] 2. Обновить документацию релиза (`README.md`, `README.en.md`, `docs/UPGRADING.md`, `CHANGELOG.md`) и поднять `VERSION` до `0.12.0`. Ожидаемый результат: документация отражает команду «Архивируй» в стиле актуального `README` (`0.11.1`), `docs/UPGRADING.md` описывает переход на локальное закрытие, `VERSION` и `CHANGELOG.md` готовы к релизу `0.12.0`. Проверка: `openspec validate task-closure --strict`, `scripts/verify-contract-driven-workflow.sh`, `scripts/verify-instruction-budget.sh --self-test`, `git diff --check`.

## Трассировка и проверка

| Требование / сценарий | Путь реализации | Проверка / доказательство | Результат |
| --- | --- | --- | --- |
| `task-closure` / Задача готова к закрытию | `AGENTS.md`, `source/canonical-rules/workflow.md` (`Archive and Close`), `template/base/AGENTS.md`, `template/base/docs/AGENT_WORKFLOW.md`, `template/modules/agent-skills/.agents/skills/openspec-archive-change/SKILL.md` | Сверка маршрутов с модулем `agent-skills` и без него; проба в одноразовом Git-репозитории (`ancestry_ok=1`, `clean_cleanup_ok=1`, exit 0) | passed |
| `task-closure` / Закрытие заблокировано | `source/canonical-rules/workflow.md` (шаги 1, 3–5), `template/base/docs/AGENT_WORKFLOW.md` (`Archive and Close`), `openspec-archive-change/SKILL.md` (шаги 1–4, 7) | Сверка условий остановки и возобновления; проба в одноразовом Git-репозитории (`dirty_worktree_blocked=1`, `untracked_preserved=1`, exit 0) | passed |
| `task-closure` / Границы разрешения | `AGENTS.md`, `source/canonical-rules/workflow.md`, `template/base/AGENTS.md`, `template/base/docs/AGENT_WORKFLOW.md`, `docs/UPGRADING.md` | Сверка явного ограничения локальными артефактами задачи и отдельного разрешения на push/PR | passed |

### Сводка проверок

- `scripts/verify-agent-adapters.sh` — `Agent adapters verified.`, exit 0 (`passed`).
- `scripts/verify-instruction-budget.sh` — `root AGENTS.md: 6658 / 10000`, `payload AGENTS.md: 6410 / 10000`, `payload CLAUDE.md: 380 / 1000`, `Instruction budget verified.`, exit 0 (`passed`).
- `scripts/verify-instruction-budget.sh --self-test` — `Instruction-budget hostile fixtures rejected.`, exit 0 (`passed`).
- `scripts/verify-contract-driven-workflow.sh` — `Contract-driven workflow verified.`, exit 0 (`passed`).
- `openspec validate task-closure --strict` (OpenSpec CLI 2.4.1) — `Change 'task-closure' is valid`, exit 0 (`passed`).
- `openspec status --change task-closure --json` — все 4 артефакта (`proposal`, `specs`, `design`, `tasks`) в статусе `done`, `isComplete: true` (`passed`).
- `openspec validate --all --strict` (OpenSpec CLI 2.4.1) — `9 passed, 4 failed (13 items)`: `change/task-closure` прошла; 4 предупреждения относятся к ранее существовавшим незатронутым спецификациям (`spec/agent-interface-module`, `spec/contract-driven-verification`, `spec/instruction-budget`, `spec/project-upgrade-check`) — вне области этого изменения.
- `git diff --check` — пустой вывод, exit 0 (`passed`).
- Проба в одноразовом Git-репозитории (`mktemp -d`) — `ancestry_ok=1`, `dirty_worktree_blocked=1`, `untracked_preserved=1`, `clean_cleanup_ok=1`, `PROBE_PASSED`, exit 0 (`passed`).
