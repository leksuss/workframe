## MODIFIED Requirements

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

## ADDED Requirements

### Requirement: Каноническая версия и SemVer-релизы Workframe

Workframe MUST хранить текущую версию в root `VERSION` (`MAJOR.MINOR.PATCH`). Каждый завершённый нетривиальный change MUST обновлять `VERSION`, переносить записи в датированную секцию `CHANGELOG.md` до предложения archive и получать аннотированный тег `v<version>` на release commit.

#### Scenario: Завершение обратно совместимой возможности

- **WHEN** Workframe change добавляет обратно совместимую возможность
- **THEN** агент повышает `MINOR`, обновляет `CHANGELOG.md` и создаёт аннотированный тег `v<version>` на release commit
