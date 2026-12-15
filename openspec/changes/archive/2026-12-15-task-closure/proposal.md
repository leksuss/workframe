## Why

Команда «Архивируй» должна завершать задачу целиком, без оставления архива и синхронизированных спецификаций в незакоммиченном состоянии. Изменение ранее было подготовлено в ветке `feature/archive-task` (`v0.9.0`), но не попало в `main`; требуется интегрировать его поверх `0.11.1` новым минорным релизом `0.12.0`.

## What Changes

- Закрепить однословную команду «Архивируй» и порядок полного локального завершения OpenSpec-задачи в корневых правилах Workframe (`AGENTS.md`, `source/canonical-rules/workflow.md`), базовом payload (`template/base/AGENTS.md`, `template/base/docs/AGENT_WORKFLOW.md`) и каноническом навыке архивирования (`template/modules/agent-skills/.agents/skills/openspec-archive-change/SKILL.md`).
- Описать безопасную очистку только ветки и временного worktree завершённой задачи без потери данных и без автоматической отправки в remote.
- Обновить `README.md`, `README.en.md`, `docs/UPGRADING.md`, `VERSION` (`0.12.0`) и `CHANGELOG.md`.

## Capabilities

### New Capabilities
- `task-closure`: закрытие OpenSpec-изменения локально по одной команде «Архивируй».

### Modified Capabilities

## Impact

Корневые правила, базовый payload, опциональный модуль `agent-skills` (навык `openspec-archive-change`), руководство обновления `docs/UPGRADING.md`, `README.md`, `README.en.md`, `VERSION`, `CHANGELOG.md`. Открытых записей в `docs/DEBT.md` нет.
