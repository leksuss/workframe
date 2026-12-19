---
name: openspec-archive-change
description: Archive a completed change in the experimental workflow. Use when the user wants to finalize and archive a change after implementation is complete.
license: MIT
compatibility: Requires openspec CLI.
metadata:
  author: openspec
  version: "1.0"
  generatedBy: "1.3.1"
---

Archive a completed change in the experimental workflow.

**Input**: Optionally specify a change name. If omitted, check if it can be inferred from conversation context. If vague or ambiguous you MUST prompt for available changes.

For the owner's standalone “Архивируй”, read and follow Archive and Close in `docs/AGENT_WORKFLOW.md` together with the readiness checks below. Infer the active change when unambiguous. The request authorizes syncing and full local closure without separate confirmation prompts.

**Steps**

1. **Identify the active change**

   When no name is given, infer the current change from the project rules. If ambiguous, run `openspec list --json` and ask the owner to select from active changes.

2. **Check artifact completion status**

   Run `openspec status --change "<name>" --json` to check artifact completion.

   Parse the JSON to understand:
   - `schemaName`: The workflow being used
   - `artifacts`: List of artifacts with their status (`done` or other)

   **If any artifacts are not `done`:**
   - Stop and report the incomplete artifacts. Follow any documented exception policy.

3. **Check task completion status**

   Read the tasks file (typically `tasks.md`) to check for incomplete tasks.

   Count tasks marked with `- [ ]` (incomplete) vs `- [x]` (complete).

   **If incomplete tasks found:**
   - Stop. Display the incomplete tasks and explain that archive readiness has not been established.

   **If no tasks file exists:** Proceed without task-related warning.

4. **Check verification and review readiness**

   Read the change's proposal, design, specs, tasks, verification records, and project release-readiness checklist. Do not infer readiness from checkboxes. Stop archive when any of these applies:
   - a completed non-atomic task has no declared verification result for its production ownership path and exact expected outcome;
   - a blocking result is `failed`, or is `skipped`/`unavailable` without a documented owner decision;
   - a spec/code divergence is unregistered;
   - a changed protective boundary lacks applicable negative/adversarial evidence, including relevant facade/API bypass or alternative ownership paths;
   - persisted certification evidence cannot be re-opened by an independent verifier;
   - final release/certification evidence does not name the current exact tracked revision, or a later tracked commit made it stale;
   - unfinished depth items have not moved to `docs/DEBT.md`;
   - residual risks, unstable results, or exceptions are hidden from the final record;
   - the fresh final adversarial review was not recorded, including its independent context for high-risk work, or that context only re-read the diff on `release/certification` work instead of executing hostile inputs and naming what was run.

   A runner's inline assertions do not satisfy independent certification. A successful rerun does not erase a previously failed blocking gate; require isolated diagnosis and a later full-gate pass.

5. **Assess delta spec sync state**

   Check for delta specs at `openspec/changes/<name>/specs/`. If none exist, proceed without sync prompt.

   **If delta specs exist:**
   - Compare each delta spec with its corresponding main spec at `openspec/specs/<capability>/spec.md`
   - Determine what changes would be applied (adds, modifications, removals, renames)
   - Show a combined summary before prompting

   **Prompt options for an expressly limited archive request:**
   - If changes needed: "Sync now (recommended)", "Archive without syncing"
   - If already synced: "Archive now", "Sync anyway", "Cancel"

   For full closure, sync the assessed deltas directly into `openspec/specs/<capability>/spec.md` without prompting. For a limited request, if the user chooses sync, apply the assessed `ADDED`/`MODIFIED`/`REMOVED`/`RENAMED` deltas directly to each matching main spec (when creating a new capability spec, write a real `## Purpose` instead of leaving a `TBD` placeholder), then run `openspec validate --all --strict`. Proceed to archive only after any required sync and strict validation succeed.

6. **Perform the archive**

   Create the archive directory if it doesn't exist:
   ```bash
   mkdir -p openspec/changes/archive
   ```

   Generate target name using current date: `YYYY-MM-DD-<change-name>`

   **Check if target already exists:**
   - If yes: Fail with error, suggest renaming existing archive or using different date
   - If no: Move the change directory to archive

   ```bash
   mv openspec/changes/<name> openspec/changes/archive/YYYY-MM-DD-<name>
   ```

7. **Finish local closure**

   For “Архивируй”, follow Archive and Close in `docs/AGENT_WORKFLOW.md`. Verify, commit, integrate and safely clean up before reporting completion. For an expressly limited archive request, follow its scope.

8. **Display summary**

   Show archive completion summary including:
   - Change name
   - Schema that was used
   - Archive location
   - Whether specs were synced (if applicable)
   - Note about any warnings (incomplete artifacts/tasks)

**Output On Success**

```
## Archive Complete

**Change:** <change-name>
**Schema:** <schema-name>
**Archived to:** openspec/changes/archive/YYYY-MM-DD-<name>/
**Specs:** ✓ Synced to main specs (or "No delta specs" or "Sync skipped")

All artifacts complete. All tasks complete.
```

**Guardrails**
- Infer an unambiguous active change from the project rules. Ask when ambiguous.
- Use artifact graph (openspec status --json) for completion checking
- Block archive when task completion or verification/review readiness is not established; owner acceptance only resolves explicitly documented exceptions allowed by project policy
- Preserve .openspec.yaml when moving to archive (it moves with the directory)
- Show clear summary of what happened
- If sync is requested, apply delta specs directly to `openspec/specs/` (with no leftover `TBD` placeholders) and verify with `openspec validate --all --strict`
- If delta specs exist, always assess them. Prompt about sync only for a limited request whose sync preference is unspecified.
