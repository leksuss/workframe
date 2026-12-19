# workframe-governance Specification

## Purpose
Определить, как Workframe управляет собственной разработкой: какие файлы задают правила работы над самим репозиторием, где проходит граница между ними и payload для генерируемых проектов, через какой процесс Workframe меняет сам себя и почему изменения шаблона не затрагивают уже созданные проекты.
## Requirements
### Requirement: Root Governance

Workframe MUST provide root governance files for work on the Workframe repository itself. Root `AGENTS.md` MUST keep always-loaded scope, safety, release rules, and exact triggers routing detailed procedures directly to the single neutral canonical sources in `template/base/docs/` without maintaining a parallel `source/canonical-rules/` layer.

#### Scenario: Agent works on Workframe

- **WHEN** AI agent работает в репозитории Workframe
- **THEN** agent следует root `AGENTS.md`, а не `template/base/AGENTS.md`
- **AND** читает подробные нейтральные процедуры из `template/base/docs/AGENT_WORKFLOW.md` и `template/base/docs/checklists/` по точным триггерам

#### Scenario: Agent evaluates non-trivial Workframe change

- **WHEN** change влияет на Workframe behavior, generated payload, optional modules, adapters, examples или upgrade policy
- **THEN** agent читает `docs/CONCEPTS.md` и оценивает соответствие Workframe purpose, principles, anti-goals и feature fit criteria
- **AND** до planning или implementation читает названные нейтральные workflow sources в `template/base/docs/`

#### Scenario: Agent выполняет простой запрос

- **WHEN** запрос не достигает trigger подробного workflow
- **THEN** root `AGENTS.md` не заставляет загружать полные verification, coherence и sequencing procedures
- **AND** обязательные safety invariants продолжают действовать из always-loaded файла

### Requirement: Root OpenSpec

Workframe MUST use a root `openspec/` directory for its own future non-trivial changes. Each completed non-trivial Workframe change MUST update the canonical SemVer version and dated changelog section before archive.

#### Scenario: Workframe change starts

- **WHEN** owner начинает non-trivial Workframe change после bootstrap governance
- **THEN** change создается в root `openspec/changes/<change-id>/`
- **AND** работа ведется на matching branch `feature/<change-id>`

#### Scenario: Workframe change is ready to archive

- **WHEN** агент завершил и проверил non-trivial Workframe change
- **THEN** он выбирает SemVer-уровень, обновляет root `VERSION` и добавляет датированную секцию в `CHANGELOG.md` до предложения archive

#### Scenario: Template OpenSpec payload exists

- **WHEN** agent видит `template/base/openspec/`
- **THEN** agent treats it as generated project payload
- **AND** agent does not use it as the active OpenSpec directory for Workframe repo changes

### Requirement: Root And Template Boundary

Workframe MUST keep repository governance files separate from files copied into target projects. Root `.codex/skills/` MUST stay thin discovery adapters pointing to `template/modules/agent-skills/.agents/skills/` under root `AGENTS.md`, rather than diverging full copies.

#### Scenario: Root agent rule changes

- **WHEN** change affects how agents work on Workframe itself
- **THEN** agent updates root `AGENTS.md`
- **AND** agent updates `template/base/AGENTS.md` only if generated project payload behavior should also change

#### Scenario: Generated project rule changes

- **WHEN** change affects rules copied into new projects
- **THEN** agent updates files under `template/base/` or `template/modules/`
- **AND** agent considers whether root docs, `source/`, README files, `docs/UPGRADING.md` or AI-client adapters need updates

#### Scenario: Local workflow skills

- **WHEN** Workframe repo provides project-local Codex skills in root `.codex/skills/`
- **THEN** every shipped workflow skill (including `coherence-audit`) has a thin adapter pointing to `template/modules/agent-skills/.agents/skills/<skill>/SKILL.md` with root `AGENTS.md` governance
- **AND** generated-project workflow skills remain in `template/modules/agent-skills/`

#### Scenario: Adaptation material for a project type

- **WHEN** an owner adapts Workframe to a particular kind of project
- **THEN** `examples/` is the single place holding that adaptation material
- **AND** it is documentation rather than payload copied into a new project

### Requirement: Bootstrap Exception

Workframe MUST document that the initial scaffold existed before root OpenSpec governance.

#### Scenario: Reviewing initial history

- **WHEN** owner reviews Workframe history
- **THEN** initial scaffold commit is understood as a bootstrap exception
- **AND** `bootstrap-workframe-governance` is the transition point to normal Workframe self-governance

#### Scenario: Future changes after bootstrap

- **WHEN** bootstrap governance is complete
- **THEN** future non-trivial changes follow root OpenSpec workflow

### Requirement: Existing Project Stability

Workframe MUST NOT automatically update projects created from older versions.

#### Scenario: Workframe governance changes

- **WHEN** Workframe changes its root governance or generated payload
- **THEN** existing target projects remain unchanged
- **AND** upgrading a target project remains an explicit project-local change guided by `docs/UPGRADING.md`

### Requirement: Строгая валидация и отсутствие заглушек в корневых спеках

Блокирующая проверка Workframe (`scripts/verify-contract-driven-workflow.sh`) MUST проверять отсутствие архивных заглушек (`TBD`, `TODO`, `FIXME`, `Update Purpose after archive`) в `openspec/specs/*/spec.md` и выполнять `openspec validate --all --strict`.

#### Scenario: В корневой спеке осталась заглушка Purpose

- **WHEN** в `openspec/specs/<capability>/spec.md` присутствует `TBD` или `Update Purpose after archive`
- **THEN** `scripts/verify-contract-driven-workflow.sh` завершается ненулевым кодом возврата

#### Scenario: Все корневые спеки валидны в строгом режиме

- **WHEN** запускается `scripts/verify-contract-driven-workflow.sh`
- **THEN** `openspec validate --all --strict` проходит без ошибок и предупреждений

### Requirement: Каноническая версия и SemVer-релизы Workframe

Workframe MUST хранить текущую версию в root `VERSION` (`MAJOR.MINOR.PATCH`). Каждый завершённый нетривиальный change MUST обновлять `VERSION`, переносить записи в датированную секцию `CHANGELOG.md` до предложения archive и получать аннотированный тег `v<version>` на release commit.

#### Scenario: Завершение обратно совместимой возможности

- **WHEN** Workframe change добавляет обратно совместимую возможность
- **THEN** агент повышает `MINOR`, обновляет `CHANGELOG.md` и создаёт аннотированный тег `v<version>` на release commit

