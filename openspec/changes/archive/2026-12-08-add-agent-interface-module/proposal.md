## Why

В проектах, где пользовательским фронтендом выступает ИИ-агент, а бэкенд представляет собой тонкий слой разрешённых операций над БД, возникают повторяющиеся классы отказов:
- смешение операционной механики, регламентов диалога и пользовательских предпочтений в одном слое (боевой агент переписывает свои инструкции или не получает живые правила при чтении);
- хрупкие контракты диспетчера (подстановка `0` или фиктивных дат вместо `null`, неидемпотентные записи, мутации БД до подтверждения пользователя);
- ложная уверенность от юнит-тестов или проверок на другой модели вместо сквозного прогона на целевой боевой модели с анализом сырого трейса вызовов и итогового состояния БД.

Базовый Workframe не содержит универсальной методологии для этого класса проектов, а перенос такой практики через базовый payload перегрузил бы проекты без ИИ-интерфейса. Опциональный модуль `--with agent-interface` (по аналогии с `--with frontend-quality`) закрепляет универсальные правила без привязки к конкретным провайдерам, моделям, раннерам, ОС или стекам.

## What Changes

- Добавить опциональный модуль `template/modules/agent-interface/`:
  - `README.md` (документация модуля в репозитории Workframe, не копируется в целевой проект);
  - `docs/checklists/agent-interface.md` — компактный универсальный чек-лист для проектов с ИИ-интерфейсом:
    1. разделение 3 слоёв инструкций (механика и говорящие ошибки в коде диспетчера; конституция и регламенты диалога как read-only артефакты релиза в Git; живые предпочтения и правила принятия решений в БД с push-выдачей в ответах профильных операций чтения);
    2. инварианты контракта диспетчера (`stdin → stdout` JSON-контракт, идемпотентность записи, явный `null` вместо заглушек, разделение чтения при обсуждении и записи только подтверждённых фактов);
    3. критерии проверки (паритет целевой боевой модели, анализ сырого трейса вызовов без слепого угадывания и преждевременных мутаций + сверка итогового состояния БД, объявление команды сценарного прогона в `docs/QUALITY.md` и закрепление эксплуатационных ошибок как регрессионных сценариев).
- Добавить однострочный условный триггер в `template/base/AGENTS.md` (раздел `Load Detailed Rules Only At Their Trigger`) с соблюдением бюджета инструкций (`scripts/verify-instruction-budget.sh`) и требования адресуемости (`openspec/specs/payload-addressing/spec.md`).
- Добавить поддержку `--with agent-interface` в `scripts/init-project.sh` (копирование `docs/checklists/agent-interface.md`, без копирования `README.md` модуля, запись `agent-interface` в `.project-workframe-version`) и в `scripts/check-workframe-update.sh` (определение модуля по файлу при `modules: unknown` и пофайловая сверка при установленном модуле).
- Обновить документацию Workframe: `README.md`, `README.en.md`, `docs/UPGRADING.md`, а при выпуске — `VERSION` (MINOR) и `CHANGELOG.md`.

## Capabilities

### New Capabilities
- `agent-interface-module`: опциональный модуль `--with agent-interface` с универсальным чек-листом для проектов с ИИ-интерфейсом, условной маршрутизацией в `template/base/AGENTS.md` и поддержкой в скриптах инициализации и проверки обновлений.

### Modified Capabilities

Нет (существующие требования `payload-addressing`, `instruction-budget` и `project-upgrade-check` соблюдаются без изменения их контрактов).

## Impact

- **Optional module payload:** `template/modules/agent-interface/README.md`, `template/modules/agent-interface/docs/checklists/agent-interface.md`.
- **Base payload:** `template/base/AGENTS.md` (одна строка условного триггера).
- **Scripts & verification:** `scripts/init-project.sh`, `scripts/check-workframe-update.sh`, `scripts/verify-contract-driven-workflow.sh` (проверка установки и обновления с `--with agent-interface`).
- **Documentation & release:** `README.md`, `README.en.md`, `docs/UPGRADING.md`, `CHANGELOG.md`, `VERSION` (MINOR).
- **Не затрагиваются:** root `AGENTS.md`, `docs/CONCEPTS.md`, `source/canonical-rules/*`, `examples/`, `openspec/changes/archive/`.
- **Открытые записи `docs/DEBT.md`:** отсутствуют (все записи `D-001`–`D-007` имеют статус `resolved`).
- **Примечание по базовой ветке и версии:** `main` сейчас на `0.8.1`, тогда как невлитая ветка `feature/archive-task` содержит коммит с тегом `v0.9.0` и незаархивированный `openspec/changes/archive-task/`. Перед выпуском релиза нужно определить порядок интеграции (`0.10.0` поверх влитого `0.9.0` либо отдельный выбор версии без конфликта с существующим тегом `v0.9.0`).
