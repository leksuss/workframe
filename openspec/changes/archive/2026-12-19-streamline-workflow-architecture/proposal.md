# Proposal: streamline-workflow-architecture

## Зачем

После исправления конкретных дефектов в `0.12.1` остаются три накопленные архитектурные проблемы, усложняющие поддержку Workframe и перегружающие контекст агентов на обычных продуктовых задачах:

1. **Дублирующий слой `source/canonical-rules/`:** `source/canonical-rules/{workflow,verification,coherence}.md` (~32 КБ) и `template/base/docs/AGENT_WORKFLOW.md` (~24 КБ) + чек-листы дублируют одни и те же нормы разными словами. Любое изменение правил приходится вносить в два дерева и синхронизировать фразами в `scripts/verify-contract-driven-workflow.sh`.
2. **Высокий on-demand контекст на обычных `behavior`-задачах (~50–54 КБ):** при старте любой нетривиальной задачи агент обязан загружать тяжёлые процедуры `high-risk boundary` и `release/certification` (враждебные кейсы на каждое поле, снятие guard'ов, независимый verifier, исполняемый adversarial pass), причём эти абзацы дословно повторяются в 5 файлах одного payload (`AGENT_WORKFLOW.md`, `feature-change.md`, `release-readiness.md`, `openspec-propose`, `openspec-apply-change`).
3. **Фрагментация корневых `openspec/specs/` по истории фич:** 13 корневых директорий спек отражают хронологию прошлых задач, а не подсистемы Workframe, из-за чего нормы верификации, релизов и workflow дублируются сразу в нескольких спеках.

Изменение затрагивает корень Workframe (`AGENTS.md`, `openspec/specs/`, `source/`, `scripts/`, `docs/`, `README*`) и базовый payload + скиллы (`template/base/`, `template/modules/agent-skills/`).

## Соответствие `docs/CONCEPTS.md`

Изменение напрямую усиливает принципы `docs/CONCEPTS.md`:
- удерживает payload компактным, понятным и вручную редактируемым, не утяжеляя процесс сверх оправданного риском;
- убирает дублирование канонических источников без потери провайдер-нейтральности;
- оставляет обновление существующих проектов явным project-local change через `docs/UPGRADING.md`.

## Что меняется

- **Единый нейтральный канон (`template/base/docs/`):** удаляется `source/canonical-rules/*.md` (сохраняется `source/adapters/`). Корневой `AGENTS.md` маршрутизирует работу над Workframe на `template/base/docs/AGENT_WORKFLOW.md` и `template/base/docs/checklists/*` с корневой дельтой (граница root/payload и SemVer-релизы). Единственная деталь из `source/canonical-rules/verification.md`, отсутствовавшая в payload (advisory-режим для `Archscope`), переносится в `template/base/docs/AGENT_WORKFLOW.md`.
- **Разделение on-demand контекста по уровню риска и дедупликация скиллов:**
  - добавляется новый адресованный чек-лист `template/base/docs/checklists/high-risk-verification.md`, содержащий все строгие процедуры `high-risk boundary` и `release/certification`;
  - в `template/base/AGENTS.md` и `template/base/docs/AGENT_WORKFLOW.md` остаются классификация 4 уровней риска и полный перечень 10 защитных поверхностей (fail-closed маршрутизация) с обязательным триггером загрузки `docs/checklists/high-risk-verification.md`;
  - из `AGENT_WORKFLOW.md`, `feature-change.md`, `release-readiness.md` и канонических `SKILL.md` убирается многократный пересказ тяжёлых процедур — остаются чёткие гейты и ссылки на чек-листы.
- **Консолидация корневых `openspec/specs/`:** 13 хронологических корневых спек сводятся в 7 устойчивых подсистем (`workframe-governance`, `change-workflow`, `verification-contract`, `coherence-lifecycle`, `payload-and-upgrades`, `multi-agent-workflow-adapters`, `agent-interface-module`) без потери нормативных требований и сценариев, со строгим прохождением `openspec validate --all --strict`.
- **Скрипты проверки и релиз `0.13.0` (`MINOR`):** обновляются `scripts/verify-instruction-budget.sh`, `scripts/verify-contract-driven-workflow.sh`, `README.md`, `README.en.md`, `docs/DEBT.md`, `docs/UPGRADING.md`, `VERSION` и `CHANGELOG.md`.

## Границы и Non-Goals

- Архив `openspec/changes/archive/` не редактируется.
- Существующие сгенерированные проекты не изменяются автоматически.
- Защитные гарантии `high-risk boundary` и `release/certification` не ослабляются — они выносятся в единый адресованный чек-лист с fail-closed триггером.

## Capabilities

### New Capabilities
- `change-workflow` — консолидированная спецификация жизненного цикла изменений (старт от идеи и `CONCEPTS.md`, первый OpenSpec и пилот, двухфазное построение каркас/углубление, декомпозиция задач и закрытие по «Архивируй»).
- `verification-contract` — консолидированная спецификация пайплайна качества и contract-driven verification (включая выделение `high-risk-verification.md` и привязку release evidence к финальной ревизии).
- `payload-and-upgrades` — консолидированная спецификация адресации payload, бюджета инструкций, `PROJECT_RULES.md`, маркера версии и побайтовой проверки обновлений.

### Modified Capabilities
- `workframe-governance` — переход корневого `AGENTS.md` на единый нейтральный канон `template/base/docs/` без слоя `source/canonical-rules/` и включение корневых правил SemVer-релизов.
