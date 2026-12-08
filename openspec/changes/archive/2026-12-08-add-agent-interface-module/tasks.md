## 1. Модуль `agent-interface` и адресация в базовом payload

- [x] 1.1 Создать `template/modules/agent-interface/README.md` и `template/modules/agent-interface/docs/checklists/agent-interface.md` по требованиям спецификации `agent-interface-module` (3 слоя инструкций, инварианты контракта диспетчера, критерии проверки; строго без привязки к конкретным провайдерам, моделям, раннерам и стекам).
  - Поверхность: `template/modules/agent-interface/`.
  - Ожидаемый результат: оба файла созданы; каждый пункт спецификации отражён в чек-листе; `README.md` описывает ручное копирование только `docs/checklists/agent-interface.md`.
  - Проверка: сверка чек-листа по пунктам спецификации + негативная проверка нейтральности (`grep -iE 'hermes|deepseek|proxmox|perkflow' template/modules/agent-interface/*` возвращает 0 совпадений).

- [x] 1.2 Добавить однострочный условный триггер для `docs/checklists/agent-interface.md` в раздел `Load Detailed Rules Only At Their Trigger` файла `template/base/AGENTS.md`.
  - Поверхность: `template/base/AGENTS.md`.
  - Ожидаемый результат: одна строка называет путь `docs/checklists/agent-interface.md`, момент применения и условие `if installed`, не дублируя пункты чек-листа; размер `template/base/AGENTS.md` остаётся ниже `MAX_PAYLOAD_BYTES` (10 000 байт).
  - Проверка: `scripts/verify-instruction-budget.sh` и `scripts/verify-instruction-budget.sh --self-test` проходят (записать фактический размер до/после).

## 2. Поддержка в скриптах инициализации, проверки обновлений и верификации

- [x] 2.1 Добавить поддержку `--with agent-interface` в `scripts/init-project.sh` (справка `usage()`, ветка `agent-interface)` без копирования `README.md`) и файловую детекцию `agent-interface` в fallback-ветке `scripts/check-workframe-update.sh`.
  - Поверхность: `scripts/init-project.sh`, `scripts/check-workframe-update.sh`.
  - Ожидаемый результат: `init-project.sh --target <tmp> --with agent-interface` копирует `docs/checklists/agent-interface.md`, не создаёт `<tmp>/README.md` и записывает `agent-interface` в `.project-workframe-version`; `check-workframe-update.sh` корректно сверяет модуль как по маркеру, так и при `modules: unknown`.
  - Проверка: выполнить прогоны на временных каталогах — позитивные (init с `--with agent-interface`, `check-workframe-update.sh` → `equal`, fallback `modules: unknown` → детекция из файлов) и негативные (init без флага не ставит чек-лист; `README.md` модуля не копируется; изменённый чек-лист даёт `differs`; удалённый при заявленном модуле даёт `missing`; `bash -n` для обоих скриптов).

- [x] 2.2 Добавить проверку установки и сверки `--with agent-interface` и наличия адреса `docs/checklists/agent-interface.md` в `scripts/verify-contract-driven-workflow.sh` (при сохранении всех существующих проверок).
  - Поверхность: `scripts/verify-contract-driven-workflow.sh`.
  - Ожидаемый результат: скрипт проверяет адрес `docs/checklists/agent-interface.md` в `template/base/AGENTS.md` и smoke-инициализацию с `--with agent-interface` (наличие чек-листа, отсутствие `README.md` модуля, `equal` в `check-workframe-update.sh`).
  - Проверка: `scripts/verify-contract-driven-workflow.sh` и `scripts/verify-contract-driven-workflow.sh --self-test` проходят с exit 0.

## 3. Документация, выпуск и финальная сверка

- [x] 3.1 Обновить `README.md`, `README.en.md` и `docs/UPGRADING.md` упоминанием опционального модуля `agent-interface` (список модулей, пример установки, `Files To Compare`, пример ручного `diff` и инструкция подключения в существующем проекте).
  - Поверхность: `README.md`, `README.en.md`, `docs/UPGRADING.md`.
  - Ожидаемый результат: документация согласована между русским и английским README и руководством обновления; привязок к конкретным стекам и продуктам нет.
  - Проверка: ревью diff документации и `grep -iE 'hermes|deepseek|proxmox|perkflow'` по изменённым файлам — 0 совпадений.

- [x] 3.2 Подготовить релизные артефакты (после согласования базовой ветки и номера MINOR-версии с владельцем): обновить `VERSION` и перенести записи из `Unreleased` в датированный раздел `CHANGELOG.md`.
  - Поверхность: `VERSION`, `CHANGELOG.md`.
  - Ожидаемый результат: `VERSION` и `CHANGELOG.md` согласованы; `docs/CONCEPTS.md` и `openspec/changes/archive/` не изменены.
  - Проверка: проверка соответствия `VERSION` и верхнего раздела `CHANGELOG.md`.

- [x] 3.3 Запустить полный набор проверок (`scripts/verify-agent-adapters.sh`, `scripts/verify-instruction-budget.sh`, `scripts/verify-instruction-budget.sh --self-test`, `scripts/verify-contract-driven-workflow.sh`, `scripts/verify-contract-driven-workflow.sh --self-test`, `git diff --check`), записать сводку результатов в `evidence.md`, выполнить независимое перечитывание и reconcile перед предложением archive.
  - Ожидаемый результат: все blocking-проверки завершились успешно, таблица трассировки «требование → путь → проверка → результат» заполнена, расхождений нет.
  - Проверка: положительные итоги всех команд и завершённый reconcile в `evidence.md`.
