# Design: fix-governance-and-spec-hygiene

## Классификация риска

Уровень изменения: **`behavior`** (исправление поведенческих дефектов корневых/канонических скиллов, спецификаций, правил планирования и блокирующих проверочных скриптов без введения новых сетевых/криптографических/авторизационных границ). Для проверочных скриптов дополнительно добавляются негативные фикстуры в `--self-test`, доказывающие, что новые гейты действительно падают на дефектных артефактах.

## Граница Root vs Template Payload

- **Только корень Workframe:**
  - `openspec/specs/{instruction-budget,agent-interface-module,contract-driven-verification,project-upgrade-check}/spec.md` — механическое исправление заглушки `TBD` и длины формулировок требований (`<= 500` символов) без изменения нормативного смысла;
  - `.codex/skills/{openspec-explore,openspec-propose,openspec-apply-change,openspec-archive-change,coherence-audit}/SKILL.md` — тонкие адаптеры (`<= 20` строк) к `template/modules/agent-skills/.agents/skills/<skill>/SKILL.md` с явным указанием применять корневой `AGENTS.md` (маппинг путей `docs/...` и релизные правила Workframe);
  - `openspec/config.yaml` — правило гранулярности capabilities для самого Workframe;
  - `scripts/verify-agent-adapters.sh`, `scripts/verify-contract-driven-workflow.sh` — механические проверки корня и канона;
  - `VERSION`, `CHANGELOG.md`, `docs/UPGRADING.md`.
- **Генерируемый payload (`template/`):**
  - `template/base/openspec/config.yaml` — правило гранулярности capabilities для новых проектов;
  - `template/base/docs/AGENT_WORKFLOW.md` — краткое закрепление правила подсистем в `Change Lifecycle`;
  - `template/modules/agent-skills/.agents/skills/openspec-archive-change/SKILL.md` — удаление ссылок на `openspec-sync-specs` и Claude-специфичного вызова `Task tool`/`Skill tool`; провайдер-нейтральная синхронизация дельта-спек с проверкой `## Purpose` и `openspec validate --all --strict`;
  - `template/modules/agent-skills/.agents/skills/openspec-apply-change/SKILL.md` — замена ссылки на несуществующий `openspec-continue-change` на завершение недостающих артефактов через `openspec-propose` или напрямую;
  - `template/modules/agent-skills/.agents/skills/openspec-propose/SKILL.md` — правило гранулярности capabilities в `Artifact Creation Guidelines`.

## Ключевые технические решения

1. **Корневые `.codex/skills/` как тонкие адаптеры с корневой оговоркой.**
   В отличие от сгенерированных проектов, где `.codex/skills/` ссылается на `.agents/skills/`, в корне Workframe канонические файлы лежат в `template/modules/agent-skills/.agents/skills/`. Каждый корневой адаптер (7–8 строк) указывает путь к каноническому `SKILL.md` и требует применять его вместе с корневым `AGENTS.md` (который задаёт маппинг путей payload и релизные шаги Workframe). `scripts/verify-agent-adapters.sh` проверяет все 5 скиллов в корне наравне с клиентскими адаптерами шаблона.

2. **Проверка висящих ссылок на `openspec-*` скиллы.**
   `scripts/verify-agent-adapters.sh` извлекает все токены вида `openspec-[a-z-]+` из канонических `template/modules/agent-skills/.agents/skills/*/SKILL.md` и падает с ошибкой, если найденный идентификатор не входит в массив поставляемых `SKILLS`. Также добавляется режим `--probe-canonical-skill <file>` / `--self-test` для проверки негативной фикстуры.

3. **Проверка `openspec/specs/` на плейсхолдеры и строгая валидация OpenSpec.**
   `scripts/verify-contract-driven-workflow.sh` получает:
   - детерминированную проверку `probe_spec_placeholders <file>` (отклоняет `TBD`, `TODO`, `FIXME`, `Update Purpose after archive` в `openspec/specs/*/spec.md`), вызываемую для всех корневых спек и проверяемую негативной фикстурой в `--self-test`;
   - поиск `openspec` CLI (`command -v openspec`, а при отсутствии в `PATH` — самый свежий кэшированный бинарник `~/.npm/_npx/*/node_modules/.bin/openspec`) и обязательный запуск `openspec validate --all --strict`. Если `openspec` недоступен, скрипт завершается с явной ошибкой, не маскируя пропущенную проверку под `passed`.

4. **Исправление 4 падающих корневых спек без потери требований.**
   - `instruction-budget`: заполняется осмысленный `## Purpose` на русском.
   - `agent-interface-module`, `contract-driven-verification`, `project-upgrade-check`: длинные абзацы (`>500` символов) разбиваются на компактные сфокусированные `### Requirement:` (по одному поведению на требование, с сохранением всех сценариев и нормативных условий), как рекомендует сам OpenSpec CLI.

5. **SemVer-версия релиза.**
   Выбран `PATCH` (`0.12.0` → `0.12.1`): исправление дефектов корневых/канонических скиллов, спецификаций и добавление гигиенических проверок полностью обратно совместимо с существующим payload и workflow (по прецеденту `0.6.1`, `0.7.1`, `0.8.1`).
