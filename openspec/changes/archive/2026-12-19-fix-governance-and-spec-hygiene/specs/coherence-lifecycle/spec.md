## ADDED Requirements

### Requirement: Гранулярность capabilities по подсистемам продукта

`openspec/config.yaml` (в корне Workframe и в `template/base/`), `template/base/docs/AGENT_WORKFLOW.md` и `openspec-propose/SKILL.md` MUST закреплять, что capabilities в `openspec/specs/` описывают устойчивые подсистемы продукта, а не названия отдельных задач; по умолчанию MUST отдаваться приоритет `Modified Capabilities`, а `New Capability` создаётся только для новой самостоятельной области поведения.

#### Scenario: Агент готовит предложение для новой задачи в существующей области

- **WHEN** агент создаёт `proposal.md` с использованием `openspec/config.yaml` и `openspec-propose`
- **THEN** правила направляют его обновить существующую capability (`Modified Capabilities`), а не создавать новую под имя задачи

#### Scenario: В продукте появляется самостоятельная подсистема

- **WHEN** изменение вводит новую самостоятельную область поведения, не покрытую существующими capabilities
- **THEN** создание `New Capability` допускается с осмысленным именем подсистемы
