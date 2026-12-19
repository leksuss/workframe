## MODIFIED Requirements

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

## ADDED Requirements

### Requirement: Строгая валидация и отсутствие заглушек в корневых спеках

Блокирующая проверка Workframe (`scripts/verify-contract-driven-workflow.sh`) MUST проверять отсутствие архивных заглушек (`TBD`, `TODO`, `FIXME`, `Update Purpose after archive`) в `openspec/specs/*/spec.md` и выполнять `openspec validate --all --strict`.

#### Scenario: В корневой спеке осталась заглушка Purpose

- **WHEN** в `openspec/specs/<capability>/spec.md` присутствует `TBD` или `Update Purpose after archive`
- **THEN** `scripts/verify-contract-driven-workflow.sh` завершается ненулевым кодом возврата

#### Scenario: Все корневые спеки валидны в строгом режиме

- **WHEN** запускается `scripts/verify-contract-driven-workflow.sh`
- **THEN** `openspec validate --all --strict` проходит без ошибок и предупреждений
