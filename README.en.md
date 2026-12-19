# Workframe

[Русский](README.md)

**Workframe helps you start a new project quickly and build it with AI using clear, simple rules.**

The core idea is straightforward: many services no longer need screens full of buttons and input forms. **Instead of a coded frontend, a chat agent talks to the user** and works with the database through a small, safe layer of allowed commands. If a web page exists at all, it stays a simple read-only view.

For a project like that to stay healthy past week two, you need order in two places:

- the **chat agent inside your product** must not make up numbers, save guesses before the user agrees, or mess up its own instruction files;
- the **coding agent building the project** must not jump into edits without a plan, forget earlier decisions in the next chat, or say “done” before testing a real conversation.

Workframe drops a ready-made set of rules into your repository for both jobs. If you are building a regular website or tool without a chat agent inside, you can turn the agent-interface rules off with a single flag: `--without agent-interface`.

| Without rules | With Workframe |
| --- | --- |
| Every instruction is crammed into one giant prompt | Three clear places: command hints in code, dialogue rules in Git, user habits in the DB |
| The chat agent puts `0` at random and saves too early | Unknown values stay `null`, and writes happen only after confirmation |
| Unit tests pass, yet the live chat agent gets confused | Scenarios run on the real chat model and check both the call log and the DB |
| The coding agent jumps into code and forgets everything next chat | Plan first, code second; goals and decisions live in project files |
| “Done” means “code written”, and small bugs get lost | A task closes only after checks pass, and deferred ideas go to a debt list |
| Code and docs slowly start saying different things | Every task ends with a quick check, plus a full-project review when needed |

Workframe is not tied to any AI provider, model, client, or programming language. You talk about your project in plain words and make the decisions, while the AI reads the files in your repository. Rules will not make an AI flawless, but they make its work easy to steer and verify.

## 1. The project pyramid: from foundation to daily tasks

### The idea

A solid project is built from the bottom up, like a pyramid. At the bottom sits the foundation: why the product exists and which core rules must never be broken. That base rarely changes. Above it sit your technical choices — database, language, and how commands work. At the very top are the concrete tasks you are building today.

![Project pyramid: daily tasks rest on technical choices, which rest on core product principles](docs/images/readme/layers.en.svg)

Suppose you are building a personal finance assistant. Your foundation states one non-negotiable rule: the agent saves typing, but never makes up money figures for the user. From that rule comes a technical choice: the agent never touches the database directly — it calls allowed commands where an unknown balance is stored as `null`. Only on top of that do you build specific commands for deposits or expenses. If a coding agent quietly defaults missing amounts to `0` for convenience, it breaks the foundation of the product, even if the code runs without errors.

### How Workframe sets this up

- `docs/CONCEPTS.md` is the foundation: who the product is for, why it matters, and what it must never do. At the start, the agent helps you phrase it, writes it down once you agree, and re-reads it before major work. The agent is never allowed to change this file on its own.
- `design.md` inside the current task describes technical choices and architecture.
- Requirements and task lists define today's concrete work. Local project habits live in `docs/PROJECT_RULES.md`, and test commands live in `docs/QUALITY.md`.

If the code ever disagrees with the requirements, the agent does not quietly rewrite the docs to match a bug — it asks you how the product should behave.

## 2. A chat agent instead of a frontend: three places for instructions

### The idea

When a chat agent talks to the user, its instructions do the job of UI code. Trouble starts when people call everything “a prompt” and mix three different things in one place:

- command fields and flags get copied into `.md` files — a week later the code changes, and the text is wrong;
- the live agent edits its own skill files on the server, piling up workarounds instead of fixing a broken check in backend code;
- a user's personal habits get written into project files — wiped out on the next deploy, or hidden in a side table that a fast chat model forgets to check.

![Three instruction layers: command mechanics in code, dialogue rules in Git, user preferences in the DB](docs/images/readme/agent-interface.en.svg)

### How Workframe sets this up

By default, your project gets `docs/checklists/agent-interface.md`. The main rules file (`AGENTS.md`) tells the coding agent to read that checklist in full whenever it changes backend commands or chat-agent instructions.

**Instructions are split into three clean layers:**

1. **Command mechanics and helpful errors — in backend code.** Which commands exist, which fields are required, and what to do when something is wrong — all of that lives right in the command layer (`--help`, `schema`, and error replies). A good error tells the agent its exact next step: which field is missing, what format is expected, and which command to call first. None of this is copied into `.md` prompts, so it never drifts from code and never bloats memory up front.
2. **Rules for talking to people — in Git files (read-only).** Only human-dialogue behavior that data schemas cannot express belongs here:
   - a *short main file* (such as `SOUL.md`, 15–30 lines, always in view) sets the agent's role, entry point (`<app> --help`), and hard rules: never write `0` for an unknown value, never save guesses before the user agrees, and after saving, re-read the record and briefly report what was saved and what still needs clarifying;
   - *step-by-step guides* (such as `SKILL.md`, loaded only when needed) are reserved for multi-step conversations where order matters; simple one-step commands do not need their own skills.
   On the server, the live agent never edits these files. If it wants to write down a “workaround” in a skill, that is a signal to fix the backend command or error message instead.
3. **User habits and notes — in the database (sent right with the data).** Personal preferences, notes on accounts or clients, and custom rules live in the service's database, so they are included in backups and visible in any web view. And delivery follows one key rule — **send it right away, don't wait to be asked** (*Push, not Pull*): fast chat models regularly forget to query a separate rules table, so the backend attaches relevant notes and preferences directly inside the JSON reply of the read command the agent already called. Saving or changing a rule happens only through a dedicated command after the user agrees.

**Rules for the command layer itself:**

- one consistent format: JSON in, JSON out (`stdin → stdout`);
- repeating a save command does not create duplicates;
- unknown or missing values use explicit `null` — never `0`, an empty string, or a fake date;
- read commands (used while talking things through) are strictly separate from write commands (used only for confirmed facts).

## 3. Development steps: propose → build → close

### The idea

Big changes stay calm and predictable when the coding agent does not immediately edit ten files at once, but follows simple steps: bring a short plan first, write and test the code after you approve, and close the task cleanly at the end.

![Task steps: proposal, approval, build and verify, archive](docs/images/readme/cycle.en.svg)

### How Workframe sets this up

Non-trivial tasks run through **OpenSpec**:

1. **Proposal.** The agent briefly explains what is changing and why, sketches the technical approach (`design.md`), and lists concrete steps (`tasks.md`).
2. **Apply.** Once you say go, the agent works through the steps in order and keeps the plan updated if you decide to adjust something along the way.
3. **Verify.** The agent runs automated checks and live scenarios, writes down what happened, and compares the result against the plan.
4. **Archive.** Say “Архивируй” to sync specs, commit the archive, merge into the project’s main branch, and safely remove the task branch and temporary worktree.

Each substantial task gets its own Git branch, `feature/<change-id>`. Tiny typo fixes skip the ceremony. Working OpenSpec notes default to Russian while keeping filenames, commands, and code names in English.

A new product or big feature is built in two passes. First comes a **thin end-to-end skeleton** across all parts, tested on one real scenario from start to finish. Only after the whole chain works does the agent **deepen** individual pieces. Extra polish ideas noticed along the way are parked in the second pass so today's step stays focused.

## 4. Verification: why “code written” is not “done”

### The idea

Code that runs without crashing still might not solve the user's task. That is doubly true when your interface is a chat agent: a powerful coding model can figure out how to work around an awkward command, while the faster model running in production gets stuck in a loop on the exact same spot.

![Verification chain: requirement, code, check, recorded outcome](docs/images/readme/checks.en.svg)

### How Workframe sets this up

All project check commands live in `docs/QUALITY.md`. A step in the plan is checked off only after its test actually ran and produced a clear result.

**How a chat-agent interface is tested:**

- **Same model as production.** You test the whole working bundle together — dialogue rules, skills, `--help` hints, and backend replies — running on the exact chat model that talks to users in production.
- **Call log and database state, not just a polite reply.** In chat, an agent can cheerfully say “all saved!” even after hitting five errors in a row or writing the wrong field. Verification inspects the raw log of command calls (checking for blind retries or writes before confirmation) alongside the final rows in the database.
- **Messy trial chats plus saved regression tests.** While building, the coding agent tests conversations using casual, incomplete phrases; whenever a real mistake happens in daily use, it becomes a permanent scenario test.

**General check rules:**

- required checks must pass; if a check cannot be run, the agent reports that honestly instead of counting it as green;
- if a test fails once and passes on a retry, the first failure is kept — the agent finds out why before re-running the full set;
- around sensitive areas (permissions, secrets, money, saved data, external calls), bad-input tests are added — and checked with the guard temporarily removed to prove the test actually catches a missing check;
- to keep Git clean, only a short summary (command, code version, counts, outcome) is committed, while long raw logs stay in a local ignored folder until the task closes.

## 5. Memory across chats: pick up anywhere

### The idea

Chat history scrolls away fast. Whether you open a fresh chat window tomorrow or bring in another agent for review, it should understand the project from its files in a minute — without making you explain everything from scratch.

![Passing context between agents through repository files](docs/images/readme/context.en.svg)

### How Workframe sets this up

At the start of a session, the agent checks Git status, the current branch, and any active OpenSpec task. It reads product goals from `docs/CONCEPTS.md`, local rules from `docs/PROJECT_RULES.md`, the current plan and test summaries from the task folder, and check commands from `docs/QUALITY.md`.

You can start a feature in one AI client, continue in another, and hand final review to a third model (just avoid letting two agents edit the same folder at the same time). Your own uncommitted edits are always treated as yours and kept safe; deleting files, rewriting Git history, merging branches, tagging, or publishing always require your clear permission.

## 6. Deferred ideas: nothing disappears, and bugs cannot hide

### The idea

Good ideas for later do not have to be built today — they just need a reliable home so they do not vanish when a chat closes. At the same time, if today's edit broke something that used to work, logging a note for “someday” is not an excuse to ship the bug.

![Deferred ideas move from the current task into a permanent debt list and future plans](docs/images/readme/debt.en.svg)

### How Workframe sets this up

Nice-to-have improvements noticed mid-task go into the second phase of the current task list. Anything you choose not to finish before closing the task moves into `docs/DEBT.md` — a permanent list of deferred work and open questions. Next time you plan work in that area, the agent checks `docs/DEBT.md` and offers to tackle matching items.

Fresh breakage caused by the current task follows a stricter rule: fix it and re-test before closing, unless you explicitly decide to defer it with the trade-offs written down.

## 7. Project checkup: clean up accumulated drift

### The idea

Over months of work, small mismatches quietly pile up: a link points to a moved file, a doc lags behind a command change, or two files explain the same rule differently. Single-feature tests never look at the whole picture.

![Task check before closing plus an on-demand full-project review](docs/images/readme/audit.en.svg)

### How Workframe sets this up

Before closing any task, the agent does a quick check over the files it touched: making sure code matches specs, test summaries are recorded, no `TODO` placeholders remain, and leftover backlog items were moved.

Whenever you want a broader look, you can ask for a full **coherence audit** across the repository — from broken links and unfinished stubs to mismatches between code, specs, and docs. Obvious mechanical typos get fixed right away; real questions about product behavior are logged in `docs/DEBT.md` for you to decide. Past tasks in `openspec/changes/archive/` stay untouched as project history.

## 8. How rules load and upgrade

### The idea

It is great to carry the same working habits from project to project — as long as those rules do not eat up half the AI's memory on every simple question, and new template releases never rewrite your existing projects behind your back.

![A short entry file points to detailed guides; upgrades go through your review](docs/images/readme/rules.en.svg)

### How Workframe sets this up

The main `AGENTS.md` file is kept deliberately short. It holds only safety boundaries and pointers telling the agent which guide or checklist to open when planning, testing, or working on the chat interface.

Any AI client that reads project files can use these rules, and ready-made entry files are included for **Codex, Claude Code, Cursor, Qwen Code, and Kimi Code**.

**Included by default:**

- `agent-skills` — OpenSpec step-by-step skills plus thin wrappers for supported clients.
- `agent-interface` — the checklist for chat-agent projects: three instruction layers, safe database command rules, and live model checks. Turn it off with `--without agent-interface` if your project has no chat agent.

**Optional add-ons (`--with`):**

- `design-pencil` — structured design notes and Pencil file support.
- `frontend-quality` — a web UI quality checklist before handoff.

The template version and installed modules are saved in `.project-workframe-version`. An upgrade check compares template files byte-for-byte while leaving your own project documents (`docs/CONCEPTS.md`, `docs/QUALITY.md`, `docs/DEBT.md`, `docs/PROJECT_RULES.md`) alone. Older projects created without `agent-interface` never get extra files forced on them during an upgrade.

## Quick start for a new project

You will need Git, Bash, and an AI agent client (plus the OpenSpec CLI and your stack's test tools when working through tasks).

Start a project with a chat agent as its interface (everything needed is enabled by default):

```bash
mkdir /path/to/my-service
git init /path/to/my-service

/path/to/workframe/scripts/init-project.sh \
  --target /path/to/my-service
```

If you are building a traditional web app without a chat agent inside, turn `agent-interface` off and add design or frontend checklists if useful:

```bash
/path/to/workframe/scripts/init-project.sh \
  --target /path/to/my-web-app \
  --without agent-interface \
  --with design-pencil \
  --with frontend-quality
```

The script copies the starter files into your folder. Check `git status` and make your first commit (if you are adding Workframe to an existing project, read [docs/UPGRADING.md](docs/UPGRADING.md) first). Then open the folder in your AI client and say in plain words:

> I want to build a service for … where a chat agent talks to the user instead of input forms and works with the database through a small layer of allowed commands. Do not write code yet. Help me define who it is for, the main value, which commands are allowed, and what the agent must never do.

The agent will help sharpen the idea, save the foundation in `docs/CONCEPTS.md`, and propose the first task plan: outlining the architecture, database commands, and one end-to-end test conversation for the initial skeleton. Approve the plan, and start building.

## Upgrading rules in an existing project

First, run a read-only check (this never changes files in your project):

```bash
/path/to/workframe/scripts/check-workframe-update.sh --target /path/to/project
```

It prints your current version, the latest template version, what changed, and which template files differ. Next, ask an agent inside that project to create an `upgrade-workframe-guidance` task, copy updated shared files whole, keep your `docs/CONCEPTS.md`, `docs/QUALITY.md`, `docs/DEBT.md`, and `docs/PROJECT_RULES.md` intact, run checks, and update `.project-workframe-version`. See [docs/UPGRADING.md](docs/UPGRADING.md) for details.

## What is in this repository

| Folder | What it holds |
| --- | --- |
| `template/base/` | Core rule files copied into every new project |
| `template/modules/` | Default modules (`agent-skills`, `agent-interface`) and optional add-ons (`design-pencil`, `frontend-quality`) |
| `source/` | Setup and adapter notes for different AI clients (`source/adapters/`) |
| `examples/` | Sample adaptation notes for common project types (not copied automatically) |
| `scripts/` | Scripts to initialize a project, check upgrades, and verify Workframe itself |
| `docs/` | Workframe's own docs, upgrade guide, and README diagrams |
| `openspec/` | Active specs and archived history of Workframe's own development |

In a generated project, the main entry files are `AGENTS.md` (plus `CLAUDE.md` for Claude Code), `docs/AGENT_WORKFLOW.md`, your project docs under `docs/`, and checklists in `docs/checklists/`, including `docs/checklists/agent-interface.md`. OpenSpec skills live in `.agents/skills/`, with short client wrappers in `.codex/skills/`, `.claude/skills/`, and `.qwen/skills/`.

The current version is in [VERSION](VERSION) and release history is in [CHANGELOG.md](CHANGELOG.md). Versioning follows SemVer (`PATCH` for compatible fixes and wording improvements, `MINOR` for compatible new capabilities, `MAJOR` for breaking changes to core rules), with an annotated Git tag on every release.
