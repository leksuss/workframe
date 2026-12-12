## Why

1. **Переворот модели `agent-interface` (задача 4.1):** сейчас модуль `agent-interface` опционален (`--with agent-interface`), а Workframe позиционируется как универсальный набор правил для любых проектов. На практике основная ценность Workframe в новых проектах — разработка систем, где пользовательским интерфейсом выступает ИИ-агент поверх тонкого слоя разрешённых операций над БД. Поддержка агентского интерфейса должна быть включена по умолчанию с явным отказом `--without agent-interface` для проектов без агента — при полной обратной совместимости для уже существующих проектов без этого модуля.
2. **Полная фиксация «трёх слоёв инструкций интерфейса» (задача 4.2):** в `v0.10.0` в спецификацию и чек-лист `agent-interface` попала только краткая выжимка, тогда как исходное архитектурное обсуждение (тред `46672162-4a4c-4970-8e16-691d7d91e980`, позиция 182) сформулировало критичные детали разделения слоёв — обоснование каждого слоя, внутреннее деление слоя Б на короткую конституцию (`SOUL.md`, 15–30 строк) и многошаговые регламенты (`SKILL.md` только для SOP, без скиллов на атомарные операции), принцип «Push, а не Pull» для слоя В, запрет на правку скиллов боевым агентом и два режима сквозного тестирования всей связки с проверкой инвариантов БД и сырого трейса.

## What Changes

- **Сделать `agent-interface` включённым по умолчанию в `scripts/init-project.sh` и добавить `--without agent-interface`:**
  - `scripts/init-project.sh --target <dir>` по умолчанию копирует `docs/checklists/agent-interface.md` (без `README.md` модуля) и записывает `modules: agent-skills,agent-interface` в `.project-workframe-version`.
  - Флаг `--without agent-interface` отключает установку модуля (`docs/checklists/agent-interface.md` не копируется, в маркере `modules: agent-skills`).
  - Флаг `--with agent-interface` сохраняется как обратно совместимый идемпотентный флаг (не дублирует запись в `modules:`).
  - Неизвестный модуль в `--with` или `--without` завершается ошибкой.
- **Сохранить обратную совместимость `scripts/check-workframe-update.sh`:**
  - Проекты, инициализированные на `v0.10.0` (или ранее) без `agent-interface` (`modules: agent-skills` либо `modules: unknown` без файла `docs/checklists/agent-interface.md`), НЕ получают неожиданных `missing`-файлов и новых файлов при проверке/апгрейде.
- **Зафиксировать полную модель «трёх слоёв инструкций интерфейса» в спецификации и чек-листе:**
  - Расширить `openspec/specs/agent-interface-module/spec.md` и `template/modules/agent-interface/docs/checklists/agent-interface.md` полными правилами и обоснованиями слоёв А, Б и В, принципом «Push, а не Pull», разделением конституции и многошаговых регламентов, а также критериями комплексной проверки связки и двумя режимами тестирования (исследовательский + регрессионный), сохраняя строгую провайдер-, модель- и стек-нейтральность.
- **Обновить позиционирование и документацию Workframe:**
  - `README.md`, `README.en.md`, `template/modules/agent-interface/README.md`, `docs/UPGRADING.md`.
  - Обновить проверки в `scripts/verify-contract-driven-workflow.sh` (дефолтная установка `agent-interface`, отказ `--without agent-interface`, обратная совместимость `--with agent-interface`, отклонение неизвестного `--without`, регрессионный фикстур-тест для проекта `v0.10.0` без модуля, проверка ключевых фраз трёх слоёв и нейтральности).
  - Подготовить MINOR-релиз `0.11.0` (`VERSION` и `CHANGELOG.md`).

## Capabilities

### New Capabilities

Нет.

### Modified Capabilities

- `agent-interface-module`: модуль становится встроенным по умолчанию с явным `--without agent-interface`, сохраняя совместимость с `--with agent-interface` и обратную совместимость при апгрейде старых проектов; спецификация и чек-лист дополняются полной моделью трёх слоёв инструкций интерфейса и критериями комплексной проверки.
- `project-upgrade-check`: уточняется состав поля `modules:` при штатной инициализации по умолчанию (`agent-skills,agent-interface`) и при `--without agent-interface` (`agent-skills`), с подтверждением того, что существующие проекты без `agent-interface` не получают навязанный модуль при проверке обновлений.

## Impact

- **Module payload:** `template/modules/agent-interface/docs/checklists/agent-interface.md`, `template/modules/agent-interface/README.md`.
- **Base payload:** `template/base/AGENTS.md` (триггер `docs/checklists/agent-interface.md` проверяется на актуальность и бюджет; условная оговорка `if installed` сохраняется ради `--without agent-interface` и старых проектов).
- **Scripts & verification:** `scripts/init-project.sh`, `scripts/verify-contract-driven-workflow.sh`; `scripts/check-workframe-update.sh` проверяется на обратную совместимость.
- **Documentation & release:** `README.md`, `README.en.md`, `docs/UPGRADING.md`, `VERSION` (`0.10.0` → `0.11.0`), `CHANGELOG.md`.
- **Не затрагиваются:** root `AGENTS.md`, `docs/CONCEPTS.md` (конституция не переписывается без явного запроса владельца), `source/canonical-rules/*`, `examples/`, `openspec/changes/archive/`.
- **Открытые записи `docs/DEBT.md`:** отсутствуют (все записи `D-001`–`D-007` имеют статус `resolved`).
