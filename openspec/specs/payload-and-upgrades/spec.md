# payload-and-upgrades Specification

## Purpose

Определить правила поставки и эволюции payload Workframe в целевых проектах: обязательную адресуемость каждого файла без пересказа, измеримый бюджет always-loaded и on-demand инструкций, разделение канонических файлов и `docs/PROJECT_RULES.md`, маркер `.project-workframe-version` и read-only побайтовую проверку обновлений.

## Requirements

### Requirement: Адресуемость файлов payload без пересказа

Workframe MUST NOT поставлять файл payload без входящего адреса (путь и точный триггер) в правилах, приезжающих в тот же проект. Указатели и канонические `SKILL.md` MUST ссылаться на чек-листы и обеспечивать гейты, не дублируя их полное содержание.

#### Scenario: Новый чек-лист добавлен в payload

- **WHEN** change добавляет файл payload (например, `docs/checklists/high-risk-verification.md`) или опциональный модуль
- **THEN** в том же change появляется его точный адрес и триггер (условный `if installed` для опционального модуля) без пересказа содержания

### Requirement: Измеримый бюджет always-loaded и on-demand инструкций

`scripts/verify-instruction-budget.sh` MUST проверять always-loaded entry points (`AGENTS.md`, `CLAUDE.md`) в raw UTF-8 bytes против абсолютных потолков, проверять наличие fail-closed триггеров и адресов и раздельно выводить размеры on-demand наборов для обычных `behavior`-задач и для `high-risk / audit / design`.

#### Scenario: Проверка бюджета и адресов

- **WHEN** запускается `scripts/verify-instruction-budget.sh` (или `--self-test`)
- **THEN** превышение потолка байт или пропавший адрес завершают проверку ошибкой
- **AND** отчёт показывает фактические размеры always-loaded и раздельных on-demand групп

### Requirement: Разделение канонических файлов и `docs/PROJECT_RULES.md`

Собственные правила целевого проекта MUST храниться в `docs/PROJECT_RULES.md` (поставляется пустым), а канонические файлы payload MUST копироваться целиком без пересказа, оставаясь побайтово равными шаблону после завершения апгрейда (намеренные пропуски фиксируются в `notes` маркера).

#### Scenario: Проект ведёт собственные правила и обновляет Workframe

- **WHEN** проект добавляет локальные правила и позже выполняет project-local OpenSpec upgrade
- **THEN** локальные правила и project-owned документы (`docs/CONCEPTS.md`, `docs/QUALITY.md`, `docs/DEBT.md`, `docs/PROJECT_RULES.md`) сохраняются побайтово
- **AND** канонические файлы совпадают с шаблоном целевой версии побайтово

### Requirement: Маркер версии и read-only проверка обновлений

`scripts/init-project.sh` MUST записывать в `.project-workframe-version` версию из root `VERSION`, дату и фактически установленные модули. `scripts/check-workframe-update.sh --target <path>` MUST выполнять read-only пофайловое сравнение, вычислять фактический уровень содержимого по тегам релизов и отделять project-local файлы, не изменяя целевой проект.

#### Scenario: Проверка обновлений существующего проекта

- **WHEN** владелец запускает `scripts/check-workframe-update.sh --target <path>`
- **THEN** отчёт выводит версию marker, вычисленный уровень содержимого, релизные заметки и состояние каждого файла (`equal`, `differs`, `missing`) без модификации целевого проекта
- **AND** существующие проекты никогда не обновляются автоматически
