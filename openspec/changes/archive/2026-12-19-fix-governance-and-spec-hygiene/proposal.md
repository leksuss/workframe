# Proposal: fix-governance-and-spec-hygiene

## Зачем

В `main` накопились три дефекта внутренней согласованности Workframe (плюс вторая висящая ссылка в каноническом скилле), которые не ловились существующими скриптами проверки:

1. `openspec validate --all --strict` падает на 4 из 13 корневых спецификаций: в `openspec/specs/instruction-budget/spec.md` осталась архивная автозаглушка `TBD`, а в `agent-interface-module`, `contract-driven-verification` и `project-upgrade-check` семь требований превышают строгий лимит длины (`>500` символов).
2. Корневой `.codex/skills/` содержит устаревшие полные копии четырёх скиллов (без `coherence-audit`, без гейта `Check verification and review readiness` и без команды «Архивируй»), прямо противоречащие активным спецификациям `contract-driven-verification` и `task-closure`.
3. Канонические скиллы в `template/modules/agent-skills/.agents/skills/` ссылаются на несуществующие в модуле скиллы: `openspec-sync-specs` (в `openspec-archive-change/SKILL.md`) и `openspec-continue-change` (в `openspec-apply-change/SKILL.md`).
4. В `openspec/config.yaml` (корня и шаблона) и в `openspec-propose` отсутствует правило гранулярности `capabilities`, из-за чего агенты склонны заводить `New Capability` под имя каждой задачи вместо развития устойчивых подсистем через `Modified Capabilities`.

Это изменение относится к самому репозиторию Workframe, базовому payload (`template/base/`), модулю `agent-skills` и скриптам проверки (`scripts/`).

## Соответствие `docs/CONCEPTS.md`

Изменение напрямую усиливает принципы `docs/CONCEPTS.md`:
- сохраняет провайдер-нейтральность канонических скиллов (убирает Claude-специфичный вызов `Task tool` / `Skill tool` и несуществующие имена скиллов);
- делает самопроверку Workframe и генерируемый OpenSpec-процесс воспроизводимыми и защищёнными от дрейфа;
- не автообновляет существующие проекты (обновление остаётся явным project-local change).

## Что меняется

- **Корневые спецификации (`openspec/specs/`):** заполняется `## Purpose` в `instruction-budget/spec.md`; длинные требования в `agent-interface-module`, `contract-driven-verification` и `project-upgrade-check` разбиваются/сокращаются до соблюдения `openspec validate --all --strict` без потери нормативных условий.
- **Корневые скиллы (`.codex/skills/`):** четыре устаревшие полные копии заменяются на пять тонких адаптеров (включая `coherence-audit`), ссылающихся на `template/modules/agent-skills/.agents/skills/<skill>/SKILL.md` в связке с корневым `AGENTS.md`.
- **Канонические скиллы (`template/modules/agent-skills/.agents/skills/`):** удаляются ссылки на несуществующие `openspec-sync-specs` и `openspec-continue-change`; синхронизация дельта-спек описывается провайдер-нейтрально (включая заполнение реального `## Purpose` для новых capability и строгую валидацию).
- **Гигиена `capabilities`:** в `openspec/config.yaml`, `template/base/openspec/config.yaml`, `template/base/docs/AGENT_WORKFLOW.md` и `openspec-propose/SKILL.md` добавляется правило гранулярности capabilities (устойчивые подсистемы, приоритет `Modified Capabilities`).
- **Механические гейты в `scripts/`:**
  - `scripts/verify-agent-adapters.sh` дополнительно проверяет корневой `.codex/skills/` (все 5 скиллов, `<= 20` строк, ссылка на канон) и запрещает ссылки на непоставляемые `openspec-*` скиллы внутри канонических `SKILL.md`;
  - `scripts/verify-contract-driven-workflow.sh` проверяет `openspec/specs/*/spec.md` на архивные плейсхолдеры (`TBD`, `TODO`, `FIXME`, `Update Purpose after archive`) и запускает `openspec validate --all --strict` (включая негативные фикстуры в `--self-test`).
- **Релиз `0.12.1` (`PATCH`):** обновление `VERSION`, `CHANGELOG.md` и `docs/UPGRADING.md`.

## Границы и Non-Goals

- Архитектурное удаление слоя `source/canonical-rules/`, выделение `high-risk/certification` в отдельный чек-лист и ретроспективная консолидация 13 корневых спек в 7 доменных подсистем вынесены в следующее отдельное изменение (`streamline-workflow-architecture`), чтобы сначала восстановить исправный инструментарий и зелёный `openspec validate --all --strict`.
- Существующие сгенерированные проекты не затрагиваются; архив `openspec/changes/archive/` не редактируется.

## Capabilities

### Modified Capabilities
- `workframe-governance` — тонкие корневые адаптеры `.codex/skills/` и обязательная проверка `openspec/specs/` в блокирующем скрипте Workframe.
- `multi-agent-workflow-adapters` — запрет ссылок на непоставляемые `openspec-*` скиллы в канонических `SKILL.md` и проверка корневых `.codex/skills/` в `verify-agent-adapters.sh`.
- `coherence-lifecycle` — правило гранулярности `capabilities` в `openspec/config.yaml` и workflow планирования.
