# contract-driven-verification Specification

## Purpose
Определить пропорциональный contract-driven процесс, который связывает requirements и tasks с реальными production ownership paths, точными positive и risk-based adversarial results, независимой certification и финальным archive decision.
## Requirements
### Requirement: Пропорциональные уровни contract-driven verification
Workframe MUST классифицировать change как `atomic low-risk`, обычный `behavior`, `high-risk boundary` или `release/certification` и MUST требовать минимальную глубину traceability и review, соответствующую максимальному риску затронутых surfaces.

#### Scenario: Atomic low-risk change
- **WHEN** change является typo, cosmetic или иной атомарной правкой без изменения поведения и защитных границ
- **THEN** достаточно очевидной связи change → result → check в задаче или итоговом review
- **AND** отдельная traceability matrix и release audit не требуются

#### Scenario: Обычный behavior change
- **WHEN** change изменяет наблюдаемое поведение без high-risk boundary
- **THEN** каждое изменённое requirement или scenario связывается с production path, verification evidence и result
- **AND** positive verification доказывает требуемый outcome

#### Scenario: High-risk boundary change
- **WHEN** change создаёт или изменяет защитную границу
- **THEN** traceability записывается явно
- **AND** выполняются применимые positive и negative/adversarial scenarios, bypass review и независимый final review context

#### Scenario: Release или certification change
- **WHEN** change заявляет release readiness или сертифицируемый persisted evidence
- **THEN** он выполняет требования high-risk уровня
- **AND** evidence независимо перепроверяется и привязывается к финальной tracked revision

### Requirement: Task completion основан на контракте результата
Workframe MUST запрещать отмечать неатомарную задачу выполненной, пока её ожидаемый результат, production path, ограничения и verification method не определены и метод не выполнен (или owner не принял исключение `skipped`/`unavailable`). Утверждение, что нечто никогда не происходит, MUST подтверждаться наблюдением (счётчиком, пробой, артефактом), а не рассуждением о коде.

#### Scenario: Общий suite зелёный, нужного scenario нет
- **WHEN** общий test suite проходит, но заявленный task verification scenario в нём отсутствует
- **THEN** suite не считается доказательством этой задачи
- **AND** checkbox остаётся незакрытым до выполнения method или owner exception

#### Scenario: Mock не достигает production ownership path
- **WHEN** задача требует loopback integration path, а test выполняет только mock fetch
- **THEN** traceability выявляет отсутствие evidence для требуемого path
- **AND** задача не считается выполненной

#### Scenario: Test подтверждает другой outcome
- **WHEN** spec требует два успешных append-only observation, а test ожидает `EEXIST`
- **THEN** reviewer сопоставляет exact expected outcome с assertion и обнаруживает расхождение
- **AND** failed requirement не сертифицируется зелёным test result

#### Scenario: Утверждение об отсутствии двойной отправки
- **WHEN** задача утверждает, что действие не отправляется дважды, и опирается на чтение потока управления
- **THEN** утверждение не принимается без счётчика, пробы или зафиксированного отсутствия в артефакте
- **AND** задача остаётся незакрытой до появления наблюдения

### Requirement: Requirement traceability
Для `behavior`, `high-risk boundary` и `release/certification` changes Workframe MUST связывать requirement/spec scenario, production implementation/ownership path, проверяющий test/check/evidence и result `passed`, `failed`, `skipped` или `unavailable`. Для крупного, security-sensitive или release-boundary change связь MUST быть явной в change artifacts.

#### Scenario: Requirement не имеет реализации или проверки
- **WHEN** traceability содержит requirement без production path либо без evidence
- **THEN** final review помечает change неготовым к archive

#### Scenario: Public default path не покрыт
- **WHEN** внутренний facade покрыт test, но public, server, API или embedding default ownership path отсутствует в traceability
- **THEN** review выявляет обход или пробел покрытия
- **AND** optimistic readiness не принимается без evidence

### Requirement: Adversarial verification защитных границ
Workframe MUST требовать risk-based adversarial verification при затрагивании защитных границ: secrets/redaction, auth/allow-lists, network/adapters, timeouts/limits, streaming/bounded payloads, persistence/rollback, idempotency/CAS/leases/restart, public API/defaults, certified evidence и irreversible side effects.

#### Scenario: UI скрывает обход server API
- **WHEN** UI запрещает действие, но прямой API path может выполнить его
- **THEN** adversarial review проверяет facade и direct server path
- **AND** change не проходит, если `POST` или эквивалентный bypass разрешён

#### Scenario: Выбор adversarial scenarios по риску
- **WHEN** change затрагивает одну защитную границу
- **THEN** design выбирает применимые сценарии из missing/extra fields, headers/permissions/allow-list, body without length, stalled dependency, retry/collision, stale/tampered artifact, optimistic default, partial write/rollback и alternative ownership paths
- **AND** не требует выполнения неприменимого универсального списка

### Requirement: Исполнимые критерии полноты adversarial-покрытия
Когда решение читает неконтролируемые данные, Workframe MUST требовать перечислить в change artifacts каждое читаемое поле и дать по одному враждебному случаю на поле. Для защитной границы каждый adversarial-тест MUST быть показан падающим при снятом предохранителе с записью этого факта.

#### Scenario: Перечисление доверяемых полей
- **WHEN** решение читает `thresholds`, состав корпуса результатов и признак включённого tier из артефакта, который сам же проверяется
- **THEN** change artifacts содержат список этих полей и по одному враждебному случаю на каждое
- **AND** adversarial-покрытие считается неполным, пока какое-либо перечисленное поле не имеет своего случая

#### Scenario: Вакуумный adversarial-тест
- **WHEN** adversarial-тест защитной границы проходит и при снятом предохранителе
- **THEN** тест не считается доказательством границы
- **AND** запись о прогоне со снятым предохранителем является обязательной частью evidence

#### Scenario: Bounded response проверяется после загрузки
- **WHEN** implementation проверяет размер только после полной materialization body
- **THEN** resource-boundary review классифицирует operation как unbounded
- **AND** positive test полного ответа не закрывает negative bounded-payload requirement

#### Scenario: Allow-list обойдён
- **WHEN** permissions присутствуют, но обязательная capability отсутствует в allow-list
- **THEN** negative verification проверяет именно allow-list denial path
- **AND** наличие permissions само по себе не считается доказательством authorization contract

#### Scenario: Dependency зависает до readiness
- **WHEN** external или browser/runtime dependency не отвечает до открытия service port
- **THEN** timeout/cancellation verification доказывает bounded fail-closed outcome
- **AND** happy-path startup test недостаточен

### Requirement: Независимая certification persisted evidence
Если change создаёт сертифицируемый persisted evidence artifact, Workframe MUST требовать verifier, способный повторно проверить уже сохранённый artifact независимо от runner. Inline assertions runner не делают его verifier.

#### Scenario: Verifier перепроверяет artifact
- **WHEN** runner сохранил certification artifact
- **THEN** verifier в применимой степени проверяет schema/version, provenance, exact revision или identity, digest, scope/tier, internal consistency, отсутствие sensitive fields, tampering/stale state и fail-closed behavior

#### Scenario: Runner только сохраняет digest
- **WHEN** runner записывает digest, но ни один независимый path его не сверяет
- **THEN** evidence считается непроверяемым
- **AND** change не готов к certification или archive

#### Scenario: Отдельный executable verifier непропорционален
- **WHEN** risk не оправдывает отдельный verifier
- **THEN** design явно объясняет непропорциональность
- **AND** называет эквивалентную независимую проверку вместо молчаливого отказа от неё

### Requirement: Независимый финальный adversarial review
Перед archive Workframe MUST требовать новый review-pass артефактов, final diff и результатов без доверия checkbox (для high-risk — другой моделью/агентом или в отдельном контексте). Гарантия рантайма, на которой держится безопасность, MUST ссылаться на выполненную пробу, а для `release/certification` независимый контекст MUST исполнять враждебные входы и записывать запущенное.

#### Scenario: Final review обнаруживает неподтверждённое утверждение
- **WHEN** checkbox выставлен, но final diff или evidence не доказывает task claim
- **THEN** reviewer возвращает задачу в non-complete state
- **AND** не принимает checkbox как доказательство

#### Scenario: Review находит semantic или structural mismatch
- **WHEN** final pass находит spec/code divergence или structural finding
- **THEN** finding записывается по coherence policy и не разрешается молча
- **AND** mechanical finding исправляется до archive proposal

#### Scenario: Гарантия рантайма принята рассуждением
- **WHEN** обоснование безопасности опирается на утверждение, что рантайм гарантирует определённый порядок или отсутствие эффекта
- **THEN** review блокирует принятие claim до выполненной пробы
- **AND** проба применяется и к предложенному исправлению, а не только к исходной реализации

#### Scenario: Независимый контекст только перечитал дифф
- **WHEN** change уровня `release/certification` записывает финальный review, состоявший из перечитывания диффа
- **THEN** review не считается adversarial pass
- **AND** archive блокируется до прогона враждебных входов с записью того, что было запущено

### Requirement: Archive readiness закрывается доказательствами
Workframe MUST запрещать объявлять change готовым к archive при task без verification result; blocking `skipped`/`unavailable` без owner decision; незарегистрированном spec/code mismatch; boundary без negative tests; stale revision evidence; неперепроверяемом certification artifact; непренесённом depth backlog; либо скрытом residual risk.

Для уровня `release/certification` archive MUST также блокироваться, когда финальный независимый контекст не исполнял код и запись не называет запущенное.

#### Scenario: Evidence соответствует предыдущему commit
- **WHEN** final evidence записан для revision, отличной от текущей tracked revision
- **THEN** evidence получает stale/non-passing status
- **AND** blocking gate повторяется на final revision до archive readiness

#### Scenario: После evidence появился tracked commit
- **WHEN** после final evidence создаётся новый tracked commit
- **THEN** прежний evidence перестаёт считаться final
- **AND** change не объявляется ready на его основании

### Requirement: Форма хранения свидетельств
Workframe MUST требовать хранить свидетельства в VCS как сводку по типу данных (а не размеру): итог проверки (команда, ревизия, счётчики, exit code, длительность), выдержки провалов, решающие метрики и минимум certification-свидетельств. Пословный вывод успешных прогонов и дампы проб MUST оставаться вне VCS в игнорируемом каталоге с адресацией по хэшу и удаляться при reconcile.

#### Scenario: Успешный полный gate
- **WHEN** агент записывает свидетельство прохождения полного gate
- **THEN** в VCS попадает сводка с командой, ревизией, счётчиками, exit code и длительностью
- **AND** пословный вывод остаётся вне VCS

### Requirement: Положительная запись и пропорциональность формы свидетельств
Успех MUST записываться положительно (отсутствие ошибки не считается `passed`). Инструмент генерации сводки, формат и каталог сырых выводов MUST определяться в `docs/QUALITY.md` проекта. Глубина свидетельств MUST следовать уровню риска: для tooling/внутренних `behavior`-changes достаточно сводки «было/стало + зелёный gate».

#### Scenario: Отсутствие ошибки выдаётся за успех
- **WHEN** сводка не содержит ошибок, но не содержит и положительного итога
- **THEN** проверка не считается записанной как `passed`
- **AND** задача остаётся незакрытой до положительной записи

#### Scenario: Первый провал при повторном зелёном прогоне
- **WHEN** blocking check упал, а повторный прогон прошёл
- **THEN** выдержка первого провала, достаточная для диагноза, хранится в сводке в VCS
- **AND** полный лог лежит вне VCS и упоминается в сводке по хэшу содержимого

#### Scenario: Проба снятия защиты
- **WHEN** adversarial-тест защитной границы показан падающим без guard
- **THEN** итог пробы записывается в сводке
- **AND** сырой вывод пробы в VCS не коммитится

#### Scenario: Certification evidence
- **WHEN** change создаёт persisted evidence для независимого verifier
- **THEN** artifact в минимальном объёме, нужном verifier, остаётся в VCS
- **AND** удаление сырых выводов при reconcile его не затрагивает

#### Scenario: Сырые выводы перед archive
- **WHEN** reconcile готовит change к archive
- **THEN** сырые выводы change удалены или находятся вне VCS, а в VCS только сводки с положительными итогами

#### Scenario: Изменение тулинга уровня behavior
- **WHEN** change оптимизирует тестовый тулинг без защитной границы
- **THEN** достаточно сводки «было/стало» по метрикам решения и зелёного полного gate
- **AND** сырые профили и логи всех прогонов не попадают в VCS
