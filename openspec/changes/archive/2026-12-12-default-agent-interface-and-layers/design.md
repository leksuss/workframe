## Context

В релизе `v0.10.0` (`2026-12-08-add-agent-interface-module`) в Workframe появился опциональный модуль `template/modules/agent-interface/` с кратким чек-листом `docs/checklists/agent-interface.md`, условным триггером в `template/base/AGENTS.md` и поддержкой `--with agent-interface` в `scripts/init-project.sh`.

На этапе позиционирования Workframe (задачи 4.1 и 4.2) потребовались два согласованных изменения:
1. Перевернуть модель по умолчанию: `agent-interface` должен ставиться по умолчанию при инициализации нового проекта, а для проектов без агентского интерфейса добавляется явный флаг `--without agent-interface`. При этом уже существующие проекты без модуля не должны внезапно получать новый файл или `missing`-ошибки при обновлении.
2. Зафиксировать в спецификации и чек-листе полную архитектуру «трёх слоёв инструкций интерфейса», восстановленную из исходного обсуждения (`46672162-4a4c-4970-8e16-691d7d91e980`, позиция 182), сохраняя провайдер-, модель- и стек-нейтральность Workframe.

Оценка по `docs/CONCEPTS.md`:
- `docs/CONCEPTS.md` не переписывается;
- `agent-interface` остаётся отдельным модулем с явным `--without agent-interface`, поэтому проектам без агентского интерфейса он не навязывается (соответствует anti-goal `Workframe should not require every project to use every optional module`);
- чек-лист и спецификация не содержат привязок к конкретным AI-провайдерам, моделям, раннерам или прикладным проектам;
- `template/base/AGENTS.md` остаётся компактным и в пределах бюджета `scripts/verify-instruction-budget.sh`.

## Goals / Non-Goals

**Goals:**
- сделать `agent-interface` включённым по умолчанию в `scripts/init-project.sh` и добавить `--without agent-interface`;
- сохранить обратную совместимость `--with agent-interface` (без дублирования в `.project-workframe-version`) и обратную совместимость `scripts/check-workframe-update.sh` для проектов `v0.10.0` и старше без `agent-interface`;
- зафиксировать полную спецификацию трёх слоёв инструкций интерфейса (Слой А / Слой Б / Слой В + интегральная проверка связки и два режима тестирования) в `openspec/specs/agent-interface-module/spec.md` и `template/modules/agent-interface/docs/checklists/agent-interface.md`;
- обновить позиционирование Workframe в `README.md`, `README.en.md`, `template/modules/agent-interface/README.md` и `docs/UPGRADING.md`;
- покрыть все новые и обратно совместимые сценарии в `scripts/verify-contract-driven-workflow.sh`.

**Non-Goals:**
- переносить `docs/checklists/agent-interface.md` в `template/base/` (это сломало бы обратную совместимость и навязало бы файл проектам `v0.10.0` без модуля при апгрейде);
- переписывать `docs/CONCEPTS.md` или root `AGENTS.md`;
- добавлять в Workframe имена конкретных раннеров, моделей, гипервизоров или прикладных сервисов.

## Decisions

1. **Сохранить `agent-interface` в `template/modules/agent-interface/` (как `agent-skills`), но включать по умолчанию в `scripts/init-project.sh`.**
   - Альтернатива (перенести чек-лист в `template/base/`) отклонена: `scripts/check-workframe-update.sh` всегда сравнивает весь `template/base/`, поэтому перенос в `template/base/` заставил бы каждый существующий проект без агентского интерфейса видеть `docs/checklists/agent-interface.md: missing` и либо принимать лишний файл, либо фиксировать исключение в `notes`.
   - Размещение в `template/modules/agent-interface/` гарантирует, что `check-workframe-update.sh` включает этот файл в сверку **только** если `agent-interface` указан в `modules:` маркера `.project-workframe-version` (либо при `modules: unknown` файл уже существует на диске). Проекты `v0.10.0` без модуля (`modules: agent-skills`) остаются полностью незатронутыми.

2. **Семантика флагов `scripts/init-project.sh`.**
   - `INCLUDE_AGENT_INTERFACE=1` по умолчанию.
   - `--without <module>`: поддерживает `agent-interface` (`INCLUDE_AGENT_INTERFACE=0`); любой неизвестный модуль или пустой аргумент завершается кодом `1` и сообщением в `stderr`.
   - `--with <module>`:
     - `agent-interface` — идемпотентно устанавливает `INCLUDE_AGENT_INTERFACE=1` (обратная совместимость для существующих команд/скриптов);
     - `design-pencil`, `frontend-quality` — добавляются в список дополнительных модулей без дубликатов;
     - любой неизвестный модуль или пустой аргумент завершается кодом `1`.
   - Формирование `modules:` в `.project-workframe-version`: всегда начинается с `agent-skills`, затем `agent-interface` (если `INCLUDE_AGENT_INTERFACE=1`), затем уникальные дополнительные модули из `--with`.

3. **Условная адресация в `template/base/AGENTS.md`.**
   - Сохранить однострочный триггер в разделе `Load Detailed Rules Only At Their Trigger`:
     `- Before designing, changing, or verifying an AI agent interface or its dispatcher contract, if installed, read docs/checklists/agent-interface.md in full.`
   - Оговорка `if installed` остаётся обязательной: проекты с `--without agent-interface` и существующие проекты без модуля не должны получать битую ссылку. Бюджет `template/base/AGENTS.md` не увеличивается.

4. **Полная структура трёх слоёв в спецификации и `docs/checklists/agent-interface.md`.**
   - **Layer A — Operation Mechanics & Contract (backend/dispatcher code):**
     - список операций, обязательные/необязательные поля, семантика `null` и говорящие ошибки с подсказкой следующего шага (имя ключа, ожидаемый формат, допустимый `null`, следующее действие) живут в коде диспетчера (`--help`, `schema`, ответы об ошибках);
     - обоснование: описание механики полей в `.md` неизбежно расходится с кодом и засоряет всегда загруженный контекст, тогда как `--help` и ошибки подгружаются по требованию.
   - **Layer B — Dialogue Constitution & Multi-Step Choreography (read-only Git artifacts):**
     - правила поведения с человеком, не выразимые JSON-схемой:
       - *Constitution* (`SOUL.md` или эквивалент): короткий файл (~15–30 строк), всегда в контексте — роль агента, точка входа (`<app> --help`) и жёсткие глобальные инварианты диалога (не подставлять `0` или фиктивные значения вместо неизвестных — использовать `null` или переспросить; не записывать предположения во время обсуждения; после записи перечитывать и явно перечислять сохранённое и оставшееся к уточнению);
       - *Multi-step procedures* (`SKILL.md` или эквивалент): загружаются по задаче только для многошаговых диалоговых регламентов (SOP); для простых атомарных операций отдельные скиллы не нужны.
     - строгий read-only режим: файлы версионируются в Git как код релиза; боевой агент не редактирует свои скиллы на диске (попытка записать обход в скилл — сигнал исправить контракт или текст ошибки в бэкенде).
   - **Layer C — Live Rules, Preferences & Decision Context (service DB with push delivery):**
     - накапливаемые в эксплуатации предпочтения пользователя, заметки по сущностям, правила классификации и прецеденты;
     - обоснование: запись пользовательских данных в файлы скиллов ломает чистоту Git-кода, выводит память из резервного копирования БД и скрывает её от UI;
     - **Push, not Pull:** быстрые боевые модели забывают инструкцию «поищи правила в БД перед ответом», поэтому бэкенд отдаёт релевантные предпочтения/заметки/правила push-способом прямо в JSON-ответе профильной операции чтения;
     - запись или изменение таких правил выполняется только отдельной разрешённой операцией бэкенда после подтверждения пользователя.
   - **Verification Criteria:**
     - интегральная проверка связки `{ constitution + skills + --help/errors + backend responses }` целиком на целевой боевой модели (model parity);
     - анализ сырого трейса вызовов и итогового состояния БД, проверка инвариантов БД и трейса (отсутствие циклов слепого угадывания и мутаций до подтверждения, корректные `null`/сохранённые значения), а не дословного текста ответа;
     - два режима: исследовательский прогон с разговорными/неполными фразами при разработке и регрессионные сценарии в репозитории для закрепления реальных эксплуатационных сбоев, с объявлением команды запуска в `docs/QUALITY.md`.

5. **Позиционирование в `README.md`, `README.en.md` и `docs/UPGRADING.md`.**
   - В введении `README.md` / `README.en.md` явно отразить позиционирование Workframe как набора правил для разработки проектов с ИИ, включая проекты, где интерфейсом выступает сам агент (с встроенной поддержкой `agent-interface` по умолчанию и отказом через `--without agent-interface`).
   - В разделе 7 и в примерах старта разделить встроенные модули по умолчанию (`agent-skills`, `agent-interface`) и дополнительные опциональные модули (`design-pencil`, `frontend-quality`).
   - В `docs/UPGRADING.md` явно объяснить поведение для существующих проектов `v0.10.0` и старше без `agent-interface` (модуль не навязывается при апгрейде).

## Verification

Уровень риска: `behavior` (изменение CLI-флагов `scripts/init-project.sh`, канонического чек-листа `docs/checklists/agent-interface.md`, спецификаций, проверочных скриптов и документации).

Поверхности и проверки:
1. **Default init (`scripts/init-project.sh --target <dir>`):**
   - `docs/checklists/agent-interface.md` создаётся и побайтово совпадает с `template/modules/agent-interface/docs/checklists/agent-interface.md`;
   - `README.md` модуля НЕ копируется в корень target;
   - `.project-workframe-version` содержит `modules: agent-skills,agent-interface`;
   - `scripts/check-workframe-update.sh --target <dir>` печатает `docs/checklists/agent-interface.md: equal` и `0 differ, 0 missing`.
2. **Opt-out init (`scripts/init-project.sh --target <dir> --without agent-interface`):**
   - `docs/checklists/agent-interface.md` НЕ создаётся;
   - `.project-workframe-version` содержит `modules: agent-skills` (без `agent-interface`);
   - `scripts/check-workframe-update.sh --target <dir>` печатает `0 differ, 0 missing` и НЕ упоминает `docs/checklists/agent-interface.md`.
3. **Compatibility & hostile CLI flags:**
   - `scripts/init-project.sh --target <dir> --with agent-interface` проходит без ошибок и НЕ дублирует `agent-interface` в `modules:` (`modules: agent-skills,agent-interface`);
   - `scripts/init-project.sh --target <dir> --without unknown-module` завершается ненулевым кодом;
   - `scripts/init-project.sh --target <dir> --without` (без значения) завершается ненулевым кодом.
4. **Backward compatibility on upgrade (`v0.10.0` project without `agent-interface`):**
   - фикстура с `workframe: 0.10.0`, `modules: agent-skills` и без `docs/checklists/agent-interface.md`: `scripts/check-workframe-update.sh` НЕ сообщает `docs/checklists/agent-interface.md: missing` и НЕ создаёт файл;
   - фикстура с `modules: unknown` и без `docs/checklists/agent-interface.md`: `scripts/check-workframe-update.sh` НЕ добавляет `agent-interface`.
5. **Three-layer checklist completeness & neutrality:**
   - наличие ключевых формулировок слоёв А, Б (constitution vs multi-step SOP, read-only), В (Push, not Pull; DB-backed) и двух режимов проверки в `template/modules/agent-interface/docs/checklists/agent-interface.md`;
   - `grep -iE 'hermes|deepseek|proxmox|perkflow'` по `template/`, `README.md`, `README.en.md`, `docs/UPGRADING.md` — 0 совпадений.
6. **Repository gates:**
   - `scripts/verify-contract-driven-workflow.sh` и `--self-test`;
   - `scripts/verify-instruction-budget.sh` и `--self-test`;
   - `scripts/verify-agent-adapters.sh`;
   - `bash -n scripts/init-project.sh scripts/check-workframe-update.sh scripts/verify-contract-driven-workflow.sh`;
   - `git diff --check`.

## Risks / Trade-offs

- **Риск поломки старых проектов при апгрейде:** если `agent-interface` перенести в `template/base/`, все существующие проекты без агента начнут получать `missing` в `check-workframe-update.sh`. Митигация: оставить в `template/modules/agent-interface/` и включать по умолчанию только в `init-project.sh`, подтвердив это фикстур-тестом.
- **Риск дублирования модуля в `.project-workframe-version`:** старые инструкции вызывают `--with agent-interface`. Митигация: сделать `--with agent-interface` идемпотентным и проверять отсутствие дубликатов в `modules:`.
- **Риск перегрузить чек-лист или потерять нейтральность:** перенос деталей из обсуждения Perkflow/Hermes может занести конкретные имена. Митигация: формулировать в нейтральных ролях и проверять `grep`-пробой.

## Migration Plan

MINOR-релиз `0.11.0`:
- новые проекты по умолчанию получают `agent-interface` (отказ через `--without agent-interface`);
- существующие проекты с `modules: agent-skills` (без `agent-interface`) не затрагиваются автоматически и не получают `missing` при проверке обновлений;
- существующие проекты с установленным `agent-interface` обновляют `docs/checklists/agent-interface.md` через штатный `upgrade-workframe-guidance`.
