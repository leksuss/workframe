# verification-contract Specification

## Purpose

Определить стек-нейтральный жизненный цикл верификации (`docs/QUALITY.md`), пропорциональные уровни contract-driven verification, разделение on-demand контекста через `docs/checklists/high-risk-verification.md`, исполнимые adversarial-методы, независимую сертификацию, привязку к финальной ревизии и форму хранения свидетельств.

## Requirements

### Requirement: Stack-neutral пайплайн качества в `docs/QUALITY.md`

Workframe MUST поставлять стек-нейтральный verification contract без навязывания конкретных инструментов или CI. Изменение, вводящее или существенно меняющее исполняемую technology surface, MUST выводить проверки из рисков и фиксировать актуальные команды, уровни, исключения и режимы (`blocking`, `advisory`, `not applicable`) в `docs/QUALITY.md`.

#### Scenario: Change вводит стек и выбирает проверки

- **WHEN** OpenSpec change целевого проекта фиксирует стек или новую technology surface (либо подключает advisory-анализатор вроде Archscope)
- **THEN** design описывает surfaces, риски и классы проверок, tasks внедряют минимальный пайплайн, а `docs/QUALITY.md` хранит актуальные команды и политику (для незаданного стека — `pending stack selection`)
- **AND** обычные изменения без новой surface следуют текущей политике без перевыбора инструментов

### Requirement: Режимы обязательности, результаты прогона и flaky-обработка

Политика MUST различать режим проверки (`blocking`, `advisory`, `not applicable`) и результат запуска (`passed`, `failed`, `skipped`, `unavailable`). Пропущенный или недоступный blocking check не считается `passed`. Первый провал flaky/timing-sensitive проверки MUST сохраняться с изолированной диагностикой и последующим полным прогоном blocking gate.

#### Scenario: Провал blocking check с последующим зелёным прогоном

- **WHEN** blocking gate упал, а одиночный rerun прошёл
- **THEN** первый провал остаётся записанным, выполняется изолированная диагностика и полный повтор blocking gate
- **AND** подтверждённая нестабильность исправляется либо явно классифицируется в `docs/QUALITY.md`

### Requirement: Пропорциональные уровни риска и чек-лист `high-risk-verification.md`

Workframe MUST классифицировать change как `atomic low-risk`, `behavior`, `high-risk boundary` или `release/certification`. Обычные `behavior`-задачи MUST трассировать требования к production path и evidence по `docs/AGENT_WORKFLOW.md` и `docs/checklists/feature-change.md`, а тяжёлые процедуры `high-risk boundary` и `release/certification` MUST жить в `docs/checklists/high-risk-verification.md` с fail-closed триггером 10 защитных поверхностей.

#### Scenario: Обычная behavior-задача не грузит сертификационные процедуры

- **WHEN** задача меняет поведение без затрагивания 10 защитных поверхностей и не заявляет release/certification
- **THEN** агент трассирует каждое требование к production path и exact required outcome без загрузки `docs/checklists/high-risk-verification.md`

#### Scenario: Затронута защитная граница или release/certification

- **WHEN** задача затрагивает любую из 10 защитных поверхностей или заявляет release/certification (либо применимость неочевидна)
- **THEN** fail-closed триггер обязывает прочитать `docs/checklists/high-risk-verification.md` полностью

### Requirement: Исполнимые adversarial-методы и независимая сертификация

`docs/checklists/high-risk-verification.md` MUST требовать: перечисление каждого читаемого неконтролируемого поля (`one hostile case per field`), демонстрацию падения каждого adversarial-теста со снятым предохранителем (`failing with its guard removed`), выполненную пробу для гарантий рантайма (`must cite an executed probe`), наблюдение вместо рассуждения о коде, независимый verifier для persisted evidence, исполняемый adversarial review и привязку к финальной tracked revision.

#### Scenario: Проверка защитной границы, verifier и финальной ревизии

- **WHEN** change уровня `high-risk boundary` или `release/certification` готовится к archive
- **THEN** adversarial-кейсы по всем перечисленным полям, падение без guard, проверка независимого verifier, независимый review context (с исполнением враждебных входов для `release/certification`) и актуальная tracked revision (без последующих коммитов) зафиксированы до готовности

### Requirement: Форма хранения свидетельств

Свидетельства проверок MUST храниться в VCS как положительные сводки по типу данных (итог, команда, ревизия, счётчики, exit code, длительность, выдержки провалов, решающие метрики, минимум certification evidence), а пословный вывод успешных прогонов и дампы проб — вне VCS в игнорируемом каталоге с адресацией по хэшу и удалением при reconcile.

#### Scenario: Запись положительной сводки и очистка сырых логов

- **WHEN** завершается blocking gate и reconcile перед archive
- **THEN** в VCS остаётся положительная сводка (отсутствие ошибки не считается `passed`), а временные сырые логи change удаляются из локального каталога
