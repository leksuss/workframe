# owner-led-project-start Specification

## Purpose

Describe the owner-facing path from a project idea to an approved first implementation.

## Requirements

### Requirement: Owner-led initialization guidance
Workframe README files MUST describe a first-project journey in which the owner runs the scaffold, opens the target project in an AI agent, discusses the product idea, and confirms the product decisions that the agent records.

#### Scenario: Owner starts from an idea
- **WHEN** an owner follows the quick-start documentation for a new project
- **THEN** it instructs them to discuss users, value, boundaries and anti-goals with the agent before serious implementation

#### Scenario: Agent records agreed direction
- **WHEN** the initial discovery conversation reaches agreed product decisions
- **THEN** documentation identifies the agent, not the owner, as the party that writes `docs/CONCEPTS.md` from those confirmed decisions

#### Scenario: Agent proposes the first change
- **WHEN** the product direction is recorded
- **THEN** the agent proactively offers to prepare the first OpenSpec change
- **AND** documentation states that implementation needs explicit approval after the owner reviews its plan

### Requirement: Архитектура и пилот первого OpenSpec

Поставляемый `docs/AGENT_WORKFLOW.md` MUST описывать подготовку первого OpenSpec после согласования концепции продукта. Порядок включает определение архитектуры, её запись в `design.md` и выбор сквозного пилота для проверки взаимодействия компонентов.

#### Scenario: Подготовка первой реализации

- **WHEN** агент готовит первый OpenSpec после согласования концепции
- **THEN** он определяет основные компоненты, их связи и ключевые технические решения и фиксирует их в `design.md`
- **AND** затем выбирает сквозной пилот, указывает его ожидаемый результат и способ проверки при планировании каркаса в `tasks.md`

#### Scenario: Проверка каркаса

- **WHEN** владелец явно одобрил реализацию первого OpenSpec
- **THEN** агент строит каркас и выполняет сквозной пилот, чтобы проверить совместную работу блоков
- **AND** переходит к «Углублению» после построения и проверки всего каркаса
