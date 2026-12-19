# Design: streamline-workflow-architecture

## Классификация риска

Уровень изменения: **`behavior`** (архитектурный рефакторинг структуры правил, чек-листов, скиллов, проверочных скриптов и корневых спецификаций). По всем затронутым маршрутам выполняются позитивные проверки и негативные `--self-test` фикстуры (`verify-instruction-budget.sh`, `verify-contract-driven-workflow.sh`, `verify-agent-adapters.sh`, `openspec validate --all --strict`).

## Граница Root vs Template Payload

- **Корень Workframe:**
  - удаление `source/canonical-rules/{workflow,verification,coherence}.md` (сохранение `source/adapters/`);
  - обновление `AGENTS.md`, `docs/DEBT.md`, `docs/UPGRADING.md`, `README.md`, `README.en.md`, `VERSION` (`0.13.0`), `CHANGELOG.md`;
  - консолидация `openspec/specs/` из 13 папок в 7 доменных подсистем (`workframe-governance`, `change-workflow`, `verification-contract`, `coherence-lifecycle`, `payload-and-upgrades`, `multi-agent-workflow-adapters`, `agent-interface-module`);
  - обновление `scripts/verify-instruction-budget.sh` и `scripts/verify-contract-driven-workflow.sh`.
- **Генерируемый payload (`template/`):**
  - новый канонический чек-лист `template/base/docs/checklists/high-risk-verification.md`;
  - обновление `template/base/AGENTS.md` (однострочный триггер `docs/checklists/high-risk-verification.md`);
  - оптимизация `template/base/docs/AGENT_WORKFLOW.md` (перенос тяжёлых процедур в `high-risk-verification.md` с сохранением таблицы 4 уровней риска, списка 10 защитных поверхностей и `Evidence Form`, плюс перенос advisory-правила для `Archscope`);
  - дедупликация `template/base/docs/checklists/feature-change.md`, `template/base/docs/checklists/release-readiness.md` и канонических скиллов `openspec-propose`, `openspec-apply-change`, `openspec-archive-change` (остаются гейты и ссылки на чек-листы вместо 5-кратного повторения одних и тех же абзацев).

## Ключевые архитектурные решения

1. **Единый нейтральный канон без `source/canonical-rules/`.**
   `template/base/docs/AGENT_WORKFLOW.md` и `template/base/docs/checklists/*.md` уже написаны провайдер- и стек-нейтрально и всегда присутствуют в репозитории Workframe. Корневой `AGENTS.md` ссылается на них напрямую (с существующей оговоркой про маппинг `docs/QUALITY.md` и корневую дельту релизов `VERSION`/`CHANGELOG.md`/`v<VERSION>`). `scripts/verify-instruction-budget.sh` и `scripts/verify-contract-driven-workflow.sh` проверяют единый канон без двойного грепа двух параллельных деревьев.

2. **Fail-closed разделение контекста для `behavior` vs `high-risk boundary` / `release/certification`.**
   - Обычная `behavior`-задача загружает `docs/AGENT_WORKFLOW.md` + `docs/checklists/feature-change.md` (без сертификационных и adversarial-деталей) и компактные `SKILL.md`.
   - Классификация 4 уровней риска и полный перечень 10 защитных поверхностей остаются в `AGENT_WORKFLOW.md` (а также в триггере `AGENTS.md`), чтобы агент не мог пропустить защитную границу. При срабатывании (или сомнении — fail closed) агент обязан прочитать `docs/checklists/high-risk-verification.md` полностью.
   - `scripts/verify-contract-driven-workflow.sh` проверяет все исполнимые методы (`one hostile case per field`, `failing with its guard removed`, `must cite an executed probe`, `not reasoning about control flow`, `not an adversarial pass`, `independent verifier`, `exact tracked revision`, `after full materialization`, `public defaults fail closed`, `capability allow-list`, `stalled dependency`, `direct API bypass`) в их единственном каноническом доме (`template/base/docs/checklists/high-risk-verification.md`) и проверяет наличие обязательного адреса этого чек-листа в `AGENTS.md`, `AGENT_WORKFLOW.md`, `feature-change.md`, `release-readiness.md` и канонических скиллах!
   - `scripts/verify-instruction-budget.sh` отдельно отчитывает размер `behavior` on-demand набора vs `high-risk / audit / design` on-demand набора, чтобы экономия на обычных задачах была измерима.

3. **Консолидация 13 корневых спек в 7 подсистем.**
   - `workframe-governance` ← `workframe-governance` + корневые SemVer-релизы из `semantic-release-versioning`.
   - `change-workflow` ← `owner-led-project-start` + `agent-sequencing` + `task-closure`.
   - `verification-contract` ← `verification-lifecycle` + `contract-driven-verification` + привязка release evidence к ревизии из `semantic-release-versioning`.
   - `coherence-lifecycle` ← `coherence-lifecycle` (без изменений структуры).
   - `payload-and-upgrades` ← `payload-addressing` + `instruction-budget` + `project-upgrade-check` + маркер версии и явный upgrade из `semantic-release-versioning`.
   - `multi-agent-workflow-adapters` ← без слияния.
   - `agent-interface-module` ← без слияния.
   - Устаревшие 8 директорий удаляются после переноса всех их требований и сценариев; `openspec validate --all --strict` проверяет итоговые 7 спек.

4. **SemVer-версия релиза.**
   Выбран `MINOR` (`0.12.1` → `0.13.0`): добавляется новый канонический файл payload (`docs/checklists/high-risk-verification.md`) и перестраивается on-demand маршрутизация, при этом существующие проекты продолжают работать без автообновления и переходят на новую структуру явным project-local upgrade по `docs/UPGRADING.md`.
