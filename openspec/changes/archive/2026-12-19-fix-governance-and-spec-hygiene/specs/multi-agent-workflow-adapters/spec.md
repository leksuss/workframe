## ADDED Requirements

### Requirement: Ссылочная целостность канонических скиллов и корневых адаптеров

Канонические скиллы в `template/modules/agent-skills/.agents/skills/` MUST NOT ссылаться на непоставляемые `openspec-*` скиллы. `scripts/verify-agent-adapters.sh` MUST проверять как клиентские адаптеры payload и корневой `.codex/skills/`, так и отсутствие висящих `openspec-*` ссылок в канонических `SKILL.md`.

#### Scenario: Канонический скилл ссылается на отсутствующий скилл

- **WHEN** файл в `template/modules/agent-skills/.agents/skills/*/SKILL.md` упоминает `openspec-sync-specs` или `openspec-continue-change`
- **THEN** `scripts/verify-agent-adapters.sh` завершается с ошибкой

#### Scenario: Корневой адаптер устарел или отсутствует

- **WHEN** в корневом `.codex/skills/` отсутствует один из поставляемых скиллов либо адаптер превышает лимит строк и не ссылается на канонический `SKILL.md`
- **THEN** `scripts/verify-agent-adapters.sh` завершается с ошибкой
