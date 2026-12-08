# agent-interface-module Specification

## Purpose

Определить опциональный модуль Workframe `--with agent-interface` для проектов, где пользовательским интерфейсом выступает ИИ-агент поверх тонкого слоя разрешённых операций над БД: универсальный чек-лист, его условную адресацию в базовых правилах и поддержку в скриптах инициализации и проверки обновлений.

## Requirements

### Requirement: Универсальный чек-лист модуля `agent-interface`

Workframe MUST поставлять опциональный модуль `template/modules/agent-interface/`, содержащий `README.md` (документация модуля в Workframe) и `docs/checklists/agent-interface.md` (payload целевого проекта). Чек-лист MUST оставаться провайдер-, модель- и стек-нейтральным и не упоминать конкретные продукты, модели, раннеры или инфраструктурные платформы.

Чек-лист MUST фиксировать проверяемые критерии по трём обязательным группам:
1. Разделение 3 слоёв инструкций ИИ-интерфейса:
   - механика операций, форматы полей, допустимые `null` и говорящие ошибки с подсказкой следующего шага живут в коде диспетчера (`--help` / `schema` / ответы об ошибках);
   - конституция и многошаговые регламенты диалога (например, `SOUL.md`, `SKILL.md`) являются read-only артефактами релиза в Git проекта, и боевой агент не редактирует свои скиллы;
   - живые предпочтения, заметки и правила принятия решений пользователя хранятся в БД сервиса и передаются агенту push-способом в ответах профильных операций чтения, не смешиваясь с файлами скиллов.
2. Инварианты контракта диспетчера:
   - единый `stdin → stdout` JSON-контракт;
   - идемпотентность операций записи;
   - явный `null` вместо заглушек вроде `0` или фиктивных дат;
   - разделение операций чтения при обсуждении и операций записи только подтверждённых фактов.
3. Критерии проверки ИИ-интерфейса:
   - паритет модели: сценарные проверки выполняются на целевой боевой модели интерфейса;
   - проверка сырого трейса вызовов (отсутствие циклов слепого угадывания и мутаций до подтверждения) вместе со сверкой итогового состояния БД;
   - команда сценарного прогона объявляется в `docs/QUALITY.md`, а реальные ошибки из эксплуатации закрепляются как регрессионные сценарии.

#### Scenario: Проект использует модуль `agent-interface`

- **WHEN** разработчик или агент проектирует, изменяет или проверяет ИИ-интерфейс и контракт диспетчера в проекте с установленным модулем
- **THEN** `docs/checklists/agent-interface.md` содержит все три группы критериев в проверяемой форме
- **AND** не навязывает конкретный AI-провайдер, модель, раннер или стек

#### Scenario: Проверка нейтральности чек-листа

- **WHEN** выполняется проверка содержимого `template/modules/agent-interface/`
- **THEN** в файлах модуля отсутствуют ссылки на конкретные провайдеры, модели, раннеры или прикладные проекты

### Requirement: Условная адресация чек-листа в `template/base/AGENTS.md`

`template/base/AGENTS.md` MUST содержать однострочный ленивый триггер в разделе `Load Detailed Rules Only At Their Trigger`, указывающий путь `docs/checklists/agent-interface.md`, момент применения и условие установки (`if installed`). Триггер MUST NOT дублировать пункты чек-листа и MUST сохранять размер `template/base/AGENTS.md` в пределах бюджета `scripts/verify-instruction-budget.sh`.

#### Scenario: Модуль установлен в проекте

- **WHEN** агент в проекте с установленным `agent-interface` приступает к проектированию, изменению или проверке ИИ-интерфейса либо контракта диспетчера
- **THEN** правило в `AGENTS.md` направляет его прочитать `docs/checklists/agent-interface.md` полностью

#### Scenario: Модуль не установлен в проекте

- **WHEN** проект инициализирован без `--with agent-interface`
- **THEN** условная формулировка (`if installed`) остаётся корректной и не создаёт ложной ссылки на отсутствующий файл
- **AND** `scripts/verify-instruction-budget.sh` проходит в рамках установленного лимита байт

### Requirement: Поддержка `--with agent-interface` в `init-project.sh` и `check-workframe-update.sh`

`scripts/init-project.sh` MUST принимать `--with agent-interface`, копировать только payload модуля (`docs/checklists/agent-interface.md`) без копирования `template/modules/agent-interface/README.md` и записывать `agent-interface` в поле `modules:` файла `.project-workframe-version`.

`scripts/check-workframe-update.sh` MUST сверять `docs/checklists/agent-interface.md` как канонический файл модуля, когда `agent-interface` указан в маркере `.project-workframe-version` или когда маркер содержит `modules: unknown`, а файл `docs/checklists/agent-interface.md` присутствует в целевом проекте.

#### Scenario: Инициализация нового проекта с `--with agent-interface`

- **WHEN** запускается `scripts/init-project.sh --target <dir> --with agent-interface`
- **THEN** в `<dir>/docs/checklists/agent-interface.md` копируется канонический чек-лист
- **AND** `<dir>/README.md` не создаётся из README модуля
- **AND** `<dir>/.project-workframe-version` содержит `modules: agent-skills,agent-interface`

#### Scenario: Инициализация без `--with agent-interface`

- **WHEN** запускается `scripts/init-project.sh --target <dir>` без флага `--with agent-interface`
- **THEN** `<dir>/docs/checklists/agent-interface.md` не создаётся
- **AND** `<dir>/.project-workframe-version` не содержит `agent-interface`

#### Scenario: Проверка обновлений проекта с `agent-interface`

- **WHEN** запускается `scripts/check-workframe-update.sh --target <dir>` для проекта с `agent-interface` в маркере либо с `modules: unknown` и файлом `docs/checklists/agent-interface.md`
- **THEN** отчёт включает `docs/checklists/agent-interface.md` в список канонических файлов и сообщает его фактическое состояние (`equal`, `differs` или `missing`)
- **AND** не изменяет файлы целевого проекта
