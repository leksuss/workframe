## Фаза 1. Каркас и реализация

- [x] 1.1 Обновить канонический чек-лист `template/modules/agent-interface/docs/checklists/agent-interface.md` и `template/modules/agent-interface/README.md`: зафиксировать полную модель трёх слоёв инструкций интерфейса (Слой А — механика и говорящие ошибки в коде диспетчера, не в `.md`; Слой Б — короткая конституция `SOUL.md` vs многошаговые регламенты `SKILL.md` только для SOP, строгий read-only в Git; Слой В — живые предпочтения и правила в БД с принципом Push, not Pull и записью после подтверждения), инварианты диспетчера и комплексную проверку связки в двух режимах (исследовательский + регрессионный).
  - Поверхность: `template/modules/agent-interface/docs/checklists/agent-interface.md`, `template/modules/agent-interface/README.md`.
  - Ожидаемый результат: чек-лист содержит проверяемые критерии всех трёх слоёв и двух режимов тестирования; README отражает установку по умолчанию и `--without agent-interface`; файлы провайдер-, модель- и стек-нейтральны.
  - Проверка: чтение файлов + `grep -iE 'hermes|deepseek|proxmox|perkflow'` возвращает 0 совпадений.

- [x] 1.2 Обновить `scripts/init-project.sh`: включить `agent-interface` по умолчанию, добавить `--without agent-interface`, сохранить обратную совместимость `--with agent-interface` (без дублирования в `modules:`), отклонять неизвестные модули и пустые аргументы, обновить `usage()`.
  - Поверхность: `scripts/init-project.sh`.
  - Ожидаемый результат: `init-project.sh --target <dir>` устанавливает `docs/checklists/agent-interface.md` и записывает `modules: agent-skills,agent-interface`; `--without agent-interface` не устанавливает файл и записывает `modules: agent-skills`; `--with agent-interface` идемпотентен; неизвестный модуль в `--without` или `--with` возвращает exit != 0.
  - Проверка: `bash -n scripts/init-project.sh` + прогон положительных и негативных фикстур в `scripts/verify-contract-driven-workflow.sh`.

- [x] 1.3 Обновить `scripts/verify-contract-driven-workflow.sh`: проверить дефолтную установку `agent-interface`, отказ `--without agent-interface`, обратную совместимость `--with agent-interface`, отклонение неизвестного `--without`, обратную совместимость `scripts/check-workframe-update.sh` на фикстуре проекта `v0.10.0` без `agent-interface` (и `modules: unknown` без файла), а также наличие ключевых положений трёх слоёв и нейтральность чек-листа.
  - Поверхность: `scripts/verify-contract-driven-workflow.sh`, `scripts/check-workframe-update.sh`.
  - Ожидаемый результат: `scripts/verify-contract-driven-workflow.sh` и `--self-test` проходят с exit 0 и явно проверяют все перечисленные положительные и негативные сценарии.
  - Проверка: запуск `scripts/verify-contract-driven-workflow.sh`, `scripts/verify-contract-driven-workflow.sh --self-test`, `scripts/verify-instruction-budget.sh`, `scripts/verify-instruction-budget.sh --self-test`, `scripts/verify-agent-adapters.sh`.

- [x] 1.4 Обновить документацию и релизные артефакты: позиционирование и примеры запуска в `README.md`, `README.en.md`, секцию обновления и обратной совместимости в `docs/UPGRADING.md`, версию `0.11.0` в `VERSION` и датированную секцию `0.11.0 - 2026-12-12` в `CHANGELOG.md`.
  - Поверхность: `README.md`, `README.en.md`, `docs/UPGRADING.md`, `VERSION`, `CHANGELOG.md`.
  - Ожидаемый результат: документация последовательно описывает Workframe как набор правил для разработки проектов с ИИ-агентом (включая агентский интерфейс по умолчанию и `--without agent-interface`), обратную совместимость старых проектов и отсутствие привязок к конкретным инструментам; `VERSION` = `0.11.0`, `CHANGELOG.md` содержит секцию `0.11.0 - 2026-12-12`.
  - Проверка: `git diff --check`, проверка нейтральности `grep`, полный прогон верификационных скриптов и запись сводки в `evidence.md`.

## Фаза 2. Углубление

Нет отложенных задач.
