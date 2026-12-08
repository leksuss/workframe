## Context

Workframe уже поставляет опциональный модуль `frontend-quality` для проектов с классическим UI: каталог `template/modules/frontend-quality/` содержит `README.md` (только для репозитория Workframe) и `docs/checklists/frontend-quality.md` (копируется в целевой проект), а `template/base/AGENTS.md` содержит условную ссылку «if installed, also read `docs/checklists/frontend-quality.md` before handoff».

Проекты, в которых пользовательским интерфейсом выступает ИИ-агент поверх тонкого диспетчера операций над БД, нуждаются в аналогичном опциональном модуле `agent-interface`, который фиксирует универсальные архитектурные и проверочные инварианты без привязки к конкретным инструментам, моделям, рантаймам или инфраструктуре.

Оценка по `docs/CONCEPTS.md`:
- соответствует принципу провайдер- и стек-нейтральности (универсальная методология без имён конкретных продуктов и провайдеров);
- не навязывает модуль проектам, которым он не нужен;
- сохраняет малый и читаемый объём `template/base/AGENTS.md` в рамках `instruction-budget`.

## Goals / Non-Goals

**Goals:**
- оформить опциональный модуль `template/modules/agent-interface/` по образцу `frontend-quality`;
- зафиксировать в `docs/checklists/agent-interface.md` три универсальных блока: разделение 3 слоёв инструкций ИИ-интерфейса, инварианты контракта диспетчера и критерии сценарной проверки;
- адресовать новый файл payload однострочным условным триггером в `template/base/AGENTS.md` без дублирования содержания чек-листа и без нарушения лимита `scripts/verify-instruction-budget.sh`;
- поддержать `--with agent-interface` в `scripts/init-project.sh` и детекцию/сверку модуля в `scripts/check-workframe-update.sh`;
- отразить модуль в `README.md`, `README.en.md` и `docs/UPGRADING.md`.

**Non-Goals:**
- поставлять конкретный CLI-раннер, схемы БД, шаблоны промптов под конкретную модель или инфраструктурные скрипты;
- упоминать конкретные продукты, модели, гипервизоры или языки/фреймворки в каноническом payload;
- менять базовый workflow (`docs/AGENT_WORKFLOW.md`), root `AGENTS.md` или `docs/CONCEPTS.md`;
- делать `agent-interface` обязательным модулем по умолчанию.

## Decisions

1. **Структура модуля по аналогии с `frontend-quality`.**
   - `template/modules/agent-interface/README.md` объясняет назначение модуля и ручное копирование только `docs/checklists/agent-interface.md` (с учётом урока `D-002` — README модуля никогда не копируется в целевой проект).
   - `template/modules/agent-interface/docs/checklists/agent-interface.md` — единственный файл payload, поставляемый в целевой проект. Он написан на английском, как остальные файлы `template/base/` и `template/modules/frontend-quality/docs/checklists/frontend-quality.md`, лаконично и в виде проверяемых пунктов.

2. **Содержание `docs/checklists/agent-interface.md` — три чётких раздела:**
   - **Instruction Layer Separation (3 слоя):**
     1. *Operation mechanics & actionable errors* — форматы полей, допустимые `null`, схемы/справка (`--help` / `schema`) и говорящие ошибки с подсказкой следующего шага живут в коде диспетчера, а не дублируются в промптах.
     2. *Dialogue constitution & multi-step procedures* (`SOUL.md`, `SKILL.md` или эквивалентные артефакты) — версионируемые read-only артефакты релиза в Git проекта; боевой агент не редактирует свои скиллы.
     3. *Live user preferences, notes & decision rules* — хранятся в БД сервиса и доставляются агенту push-способом в ответах профильных операций чтения, не смешиваясь с файлами скиллов.
   - **Dispatcher Contract Invariants:**
     - единый `stdin → stdout` JSON-контракт;
     - идемпотентность операций записи;
     - явный `null` для отсутствующих или неизвестных значений вместо заглушек (`0`, пустых или фиктивных дат);
     - строгое разделение операций чтения при обсуждении и операций записи только подтверждённых фактов.
   - **Verification Criteria:**
     - *Model parity*: сценарные проверки выполняются на целевой боевой модели интерфейса;
     - *Raw trace + final DB state*: проверяется сырой трейс вызовов (отсутствие циклов слепого угадывания и мутаций до подтверждения) и итоговое состояние БД;
     - *Quality pipeline & regression capture*: команда сценарного прогона объявляется в `docs/QUALITY.md`, а реальные сбои из эксплуатации закрепляются как регрессионные сценарии.

3. **Условная адресация в `template/base/AGENTS.md` (одна строка).**
   - В раздел `Load Detailed Rules Only At Their Trigger` добавляется одна строка по образцу `frontend-quality`:
     `- Before designing, changing, or verifying an AI agent interface or its dispatcher contract, if installed, read docs/checklists/agent-interface.md in full.`
   - Это соблюдает `payload-addressing` (точный путь, trigger, условность «if installed», без пересказа содержания) и добавляет ~155 байт при текущем бюджете `template/base/AGENTS.md` (~5.8 KB / 10 KB).

4. **Интеграция в скрипты Workframe.**
   - `scripts/init-project.sh`:
     - обновить `usage()` с `[--with agent-interface]`;
     - добавить ветку `agent-interface)` в `case "$module"`: `cp -R "$ROOT_DIR/template/modules/$module/docs/." "$TARGET/docs/"` (аналогично `frontend-quality`, без копирования `README.md`);
     - автоматическая запись `agent-interface` в `modules:` файла `.project-workframe-version` уже работает через общий цикл по `MODULES`.
   - `scripts/check-workframe-update.sh`:
     - для проектов с `modules:` в маркере `PAYLOAD_ROOTS` уже динамически подключает `template/modules/$module` и игнорирует `template/modules/*/README.md`;
     - для fallback-ветки `INSTALLED_MODULES == "unknown"` добавить обнаружение по файлу `if [[ -f "$TARGET/docs/checklists/agent-interface.md" ]]; then ...`.

5. **Документация и обновление существующих проектов.**
   - `README.md` и `README.en.md`: добавить `agent-interface` в список дополнительных модулей (раздел 7) и в пример `init-project.sh` при необходимости.
   - `docs/UPGRADING.md`: упомянуть `docs/checklists/agent-interface.md` в `Files To Compare`, примере ручного `diff` и короткой заметке о подключении опционального модуля в существующем проекте (добавить `agent-interface` в `modules:` маркера `.project-workframe-version` при принятии).

## Verification

Уровень риска: `behavior` (изменение template payload, shell-скриптов инициализации и проверки обновлений, документации).

Поверхности и проверки:
1. **Fresh init (`scripts/init-project.sh --with agent-interface`)**:
   - положительная проверка: создаётся `docs/checklists/agent-interface.md`, совпадает побайтово с шаблоном; `.project-workframe-version` содержит `agent-interface` в `modules:`;
   - негативная проверка: `README.md` модуля НЕ скопирован в корень target; без `--with agent-interface` файл `docs/checklists/agent-interface.md` НЕ создаётся; неизвестный модуль по-прежнему завершается ошибкой.
2. **Upgrade check (`scripts/check-workframe-update.sh`)**:
   - положительная проверка: проект с `modules: agent-skills,agent-interface` видит `docs/checklists/agent-interface.md: equal`; при `modules: unknown` и наличии файла `docs/checklists/agent-interface.md` скрипт определяет `agent-interface` из файлов;
   - негативная проверка: при изменении `docs/checklists/agent-interface.md` в target отчёт фиксирует `differs`; при отсутствии файла с заявленным модулем — `missing`.
3. **Instruction budget & addressing (`scripts/verify-instruction-budget.sh`, `scripts/verify-contract-driven-workflow.sh`, `scripts/verify-agent-adapters.sh`)**:
   - `template/base/AGENTS.md` остаётся в пределах `MAX_PAYLOAD_BYTES` (10 000 байт);
   - адрес `docs/checklists/agent-interface.md` присутствует в `template/base/AGENTS.md`;
   - все существующие проверки и `--self-test` зелёные; `git diff --check` чистый.
4. **Нейтральность методологии**:
   - явная проверка `grep -iE 'hermes|deepseek|proxmox|perkflow'` по новым файлам payload и документации Workframe — 0 совпадений.

## Risks / Trade-offs

- **Риск смешения с конкретным инструментом:** если в чек-лист попадут имена раннеров или моделей, нарушится принцип нейтральности `docs/CONCEPTS.md`. Митигация: формулировать в терминах ролей (целевая боевая модель, диспетчер операций, БД сервиса, сырой трейс) и проверить grep-пробой.
- **Риск расхождения при обновлении:** если `check-workframe-update.sh` не определяет модуль при `modules: unknown`, старые проекты с ручным копированием чек-листа не увидят его в сверке. Митигация: добавить файловую детекцию и проверить на fixture.
- **Риск конфликта веток/версии:** `feature/archive-task` имеет тег `v0.9.0` вне `main`. Митигация: фиксировать это явно в proposal и решить с владельцем до релиза/тега.

## Migration Plan

MINOR-релиз Workframe (совместимое добавление опционального модуля и одной условной строки в `template/base/AGENTS.md`). Существующие проекты не меняются автоматически; проекты с ИИ-интерфейсом подключают модуль через свой `upgrade-workframe-guidance` change, копируя `docs/checklists/agent-interface.md`, обновляя `AGENTS.md` и добавляя `agent-interface` в `modules:` файла `.project-workframe-version`.
