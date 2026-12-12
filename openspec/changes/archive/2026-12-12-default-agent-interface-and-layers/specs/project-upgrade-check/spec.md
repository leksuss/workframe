## MODIFIED Requirements

### Requirement: Marker установленных modules
Штатный init Workframe MUST записывать в `.project-workframe-version` все modules, которые он установил: `agent-skills`, `agent-interface` (включённый по умолчанию, если не передан `--without agent-interface`) и выбранные дополнительные optional modules. Marker MUST NOT считаться доказательством фактического состояния проекта: он записывает применённое намерение, а проверка обновления сверяет содержимое.

#### Scenario: Инициализация с optional modules
- **WHEN** владелец запускает init с `design-pencil` и `frontend-quality`
- **THEN** marker содержит `modules: agent-skills,agent-interface,design-pencil,frontend-quality`

#### Scenario: Инициализация без `agent-interface`
- **WHEN** владелец запускает init с `--without agent-interface` и optional modules `design-pencil` и `frontend-quality`
- **THEN** marker содержит `modules: agent-skills,design-pencil,frontend-quality`

#### Scenario: Marker расходится с содержимым
- **WHEN** версия в marker не соответствует уровню установленных файлов
- **THEN** отчёт печатает обе величины: записанную в marker и вычисленную по содержимому
