# agent-interface-module Specification

## Purpose

Определить модуль Workframe `agent-interface` (включённый по умолчанию с возможностью отключения через `--without agent-interface`) для проектов, где пользовательским интерфейсом выступает ИИ-агент поверх тонкого слоя разрешённых операций над БД: универсальный чек-лист с полной моделью трёх слоёв инструкций, его условную адресацию в базовых правилах и поддержку в скриптах инициализации и проверки обновлений.

## Requirements

### Requirement: Универсальный чек-лист модуля `agent-interface`

Workframe MUST поставлять модуль `template/modules/agent-interface/` (включённый по умолчанию с опцией `--without agent-interface`), содержащий `README.md` (документация модуля) и `docs/checklists/agent-interface.md` (payload проекта). Чек-лист MUST быть провайдер-, модель- и стек-нейтральным, не упоминать конкретные продукты, модели или раннеры и описывать три слоя инструкций (Слой А — контракт в коде, Слой Б — read-only конституция и SOP в Git, Слой В — правила в БД с Push-подачей).

#### Scenario: Проект использует модуль `agent-interface`

- **WHEN** разработчик или агент проектирует, изменяет или проверяет ИИ-интерфейс и контракт диспетчера в проекте с установленным модулем
- **THEN** `docs/checklists/agent-interface.md` содержит проверяемые критерии для слоёв А (контракт, `--help`/`schema` и говорящие ошибки в коде без дублирования в `.md`), Б (короткая `SOUL.md` ~15–30 строк, on-demand `SKILL.md` для SOP, read-only в Git) и В (живые правила и предпочтения в БД, принцип `Push, not Pull`, запись только через разрешённую операцию после подтверждения)
- **AND** не навязывает конкретный AI-провайдер, модель, раннер или стек

#### Scenario: Проверка нейтральности чек-листа

- **WHEN** выполняется проверка содержимого `template/modules/agent-interface/`
- **THEN** в файлах модуля отсутствуют ссылки на конкретные провайдеры, модели, раннеры или прикладные проекты

### Requirement: Инварианты диспетчера и проверка ИИ-интерфейса

Чек-лист `docs/checklists/agent-interface.md` MUST фиксировать инварианты контракта диспетчера (`stdin → stdout` JSON, идемпотентность записи, явный `null` вместо заглушек, разделение чтения при обсуждении и записи подтверждённых фактов) и критерии комплексной проверки всей связки на целевой модели с анализом трейса вызовов и итогового состояния БД в исследовательском и регрессионном режимах.

#### Scenario: Проверка контракта диспетчера и сценарных тестов

- **WHEN** команда проверяет ИИ-интерфейс по `docs/checklists/agent-interface.md`
- **THEN** чек-лист требует проверять связку `{ конституция + скиллы + --help/ошибки + ответы бэкенда }` целиком на целевой модели, сверять сырой трейс и инварианты БД (а не дословные формулировки ответа) и объявлять команду прогона в `docs/QUALITY.md`

### Requirement: Условная адресация чек-листа в `template/base/AGENTS.md`

`template/base/AGENTS.md` MUST содержать однострочный ленивый триггер в разделе `Load Detailed Rules Only At Their Trigger`, указывающий путь `docs/checklists/agent-interface.md`, момент применения и условие установки (`if installed`). Триггер MUST NOT дублировать пункты чек-листа и MUST сохранять размер `template/base/AGENTS.md` в пределах бюджета `scripts/verify-instruction-budget.sh`.

#### Scenario: Модуль установлен в проекте

- **WHEN** агент в проекте с установленным `agent-interface` (по умолчанию или после апгрейда) приступает к проектированию, изменению или проверке ИИ-интерфейса либо контракта диспетчера
- **THEN** правило в `AGENTS.md` направляет его прочитать `docs/checklists/agent-interface.md` полностью

#### Scenario: Модуль отключён или не установлен в проекте

- **WHEN** проект инициализирован с `--without agent-interface` или создан на более ранней версии Workframe без `agent-interface`
- **THEN** условная формулировка (`if installed`) остаётся корректной и не создаёт ложной ссылки на отсутствующий файл
- **AND** `scripts/verify-instruction-budget.sh` проходит в рамках установленного лимита байт

### Requirement: Поддержка `agent-interface` по умолчанию в `init-project.sh`

`scripts/init-project.sh` MUST устанавливать `agent-interface` по умолчанию (копируя `docs/checklists/agent-interface.md` без `README.md` и записывая `agent-interface` в `modules:`), принимать `--without agent-interface` для отключения и `--with agent-interface` для обратной совместимости без дублирования. Неизвестный модуль в `--with` или `--without` MUST завершаться ошибкой.

#### Scenario: Инициализация нового проекта по умолчанию

- **WHEN** запускается `scripts/init-project.sh --target <dir>` без флагов модулей
- **THEN** в `<dir>/docs/checklists/agent-interface.md` копируется канонический чек-лист
- **AND** `<dir>/README.md` не создаётся из README модуля
- **AND** `<dir>/.project-workframe-version` содержит `modules: agent-skills,agent-interface`

#### Scenario: Инициализация с `--without agent-interface`

- **WHEN** запускается `scripts/init-project.sh --target <dir> --without agent-interface`
- **THEN** `<dir>/docs/checklists/agent-interface.md` не создаётся
- **AND** `<dir>/.project-workframe-version` содержит `modules: agent-skills` (без `agent-interface`)

#### Scenario: Обратная совместимость `--with agent-interface`

- **WHEN** запускается `scripts/init-project.sh --target <dir> --with agent-interface`
- **THEN** в `<dir>/docs/checklists/agent-interface.md` копируется канонический чек-лист
- **AND** `<dir>/.project-workframe-version` содержит `modules: agent-skills,agent-interface` без дублирования

#### Scenario: Неизвестный модуль в `--without`

- **WHEN** запускается `scripts/init-project.sh --target <dir> --without unknown-module`
- **THEN** скрипт завершается с ошибкой и не копирует файлы в `<dir>`

### Requirement: Обратно совместимая проверка `agent-interface` в `check-workframe-update.sh`

`scripts/check-workframe-update.sh` MUST сверять `docs/checklists/agent-interface.md` только если `agent-interface` указан в маркере `.project-workframe-version` либо при `modules: unknown` файл присутствует в целевом проекте. Ранее созданные проекты без `agent-interface` MUST NOT получать этот файл как `missing`.

#### Scenario: Проверка обновлений проекта без `agent-interface` (обратная совместимость)

- **WHEN** запускается `scripts/check-workframe-update.sh --target <dir>` для проекта `v0.10.0` с `modules: agent-skills` (или `modules: unknown` без файла `docs/checklists/agent-interface.md`)
- **THEN** отчёт не включает `docs/checklists/agent-interface.md` как `missing`
- **AND** скрипт не создаёт и не изменяет файлы целевого проекта

#### Scenario: Проверка обновлений проекта с `agent-interface`

- **WHEN** запускается `scripts/check-workframe-update.sh --target <dir>` для проекта с `agent-interface` в маркере либо с `modules: unknown` и файлом `docs/checklists/agent-interface.md`
- **THEN** отчёт включает `docs/checklists/agent-interface.md` в список канонических файлов и сообщает его фактическое состояние (`equal`, `differs` или `missing`)
- **AND** не изменяет файлы целевого проекта
