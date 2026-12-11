---
name: delegation
description: >-
  Subagent and model rules: when a spawn pays off, roster (built-in Explore, worker, checker, lab), model and effort
  per call, advisor use, fan-out limits, claude -p spawn mechanics, result contract, blast radius. Use when choosing a
  model or effort for a spawn, writing a claude -p spawn or worker brief, fanning out, or when the user says delegate,
  parallelize, fan out or use workflows. Not for work that stays in the main loop (planning, implementation,
  debugging, dependent chains) or for writing instruction artifacts (skill prompt-writer).
---

# Delegation

Goal: max quality/dollar, zero hangs, every result back to the parent. Never default to the biggest model or a fixed topology.

## WHEN TO SPAWN

A subagent is defined by a boundary the main loop can't give itself; planning, implementation and debugging stay in the main loop (Opus). Domain knowledge lives in skills the main loop or an agent loads, not in agent roles. No boundary needed → main-loop model alone, no spawns.

- Built-in `Explore` (no custom agent): clean context for heavy reading — dozens of files, logs or docs where only the conclusion matters. Returns conclusion + file:line evidence.
- `worker` (Sonnet med default, edits only the brief's writable paths): parallel independent edits on disjoint files, or large mechanical work. Model + effort per call: CLAUDE.md Delegation table. Copies, never invents; caller verifies. → FAN-OUT lanes, bulk edits inside a main-loop iteration.
- `checker` (Opus med, read-only, fresh context): one final check of a change against the user's request verbatim + done-criteria + diff; proof per issue, never fixes. Model fable only per MODEL CHOICE 2. → working-discipline.md Verification, close of a converge-to-done loop, ADVISOR fallback for triggers with a change in hand.
- `lab` (Sonnet med, edits only an isolated scratch copy): experiments and measurements that dirty a tree, hold ports or load CPU — benchmarks, bisect, Lighthouse, trial migrations, failure-injection probes; domain procedure from the skill the brief names (e.g. `pagespeed`, `defensive-programmer` probes). Returns results + reproduce commands + controls. → measurement lanes.

Converge-to-done work (perf/refactor run semi-autonomously) stays in the main loop: fix the done-criterion first (test, command, measurement), iterate against it, commit atomically per verified iteration; 3 rounds without progress → /unstick, then report. `worker` only for bulk/independent edits inside an iteration, `lab` for measurements; close with one `checker` run against the user's request + done-criteria.

## MODELS

| Model | Good | Bad | Cost $/MTok in/out | Use |
| --- | --- | --- | --- | --- |
| Haiku | triage, classify, extract, format, glue; short items, output mechanically checkable | multi-step reasoning, ambiguity, long tool loops, judge-only output | $0.10/$0.50 (prompt >100K: $0.50/$2.50) | mechanical `worker` (MODEL CHOICE 4), filter, route, pre-pass |
| Sonnet | code, refactor, test, docs, tool loop | novel architecture, hard debug | $2/$10 | default worker for bulk/independent code tasks |
| Opus | hard reasoning, plan, architecture, gnarly bug, security, judge | mechanical edits = waste | $4/$20 | Claude Code default main loop (`opus` = Opus 5.5) and `checker`. May loop if task hard end-to-end |
| Fable | top synthesis, hardest trade-off, arbitrate; gains largest at high effort, low often cost-competitive with Opus/Sonnet, scores higher | weekly cap share, 2x Opus price; headless `-p` bills credits without prompt | $8/$40 (Fable 5.2) | off-ladder, MODEL CHOICE 2 |

## MODEL CHOICE (routing: CLAUDE.md Delegation table; below = why + calibration)

1. Cheapest per completed task (all attempts + escalation + caller verification counted), not per token. Escalate on fail, never preemptive.
2. Ladder Haiku → Sonnet → Opus. Fable off-ladder (weekly cap + 2x Opus price): never a default for any step, dispatch only on the user's explicit ask or to tie-break conflicting Opus verdicts; silent Opus fallback if unavailable.
3. Expensive loops short: Opus plans/verifies/debugs, not boilerplate. Cheap types, expensive thinks. 20+ uniform mechanical edits → one scripted edit (sed/script) + diff check; edits each needing a read → `worker` when a spawn pays off (CLAUDE.md Delegation bullet 1), not by mandate.
4. Haiku vs Sonnet low per task class: criteria in CLAUDE.md Delegation table; per-token gap (MODELS) ≠ per-task gap. Caches model-scoped: never switch model mid-task; escalation = fresh brief + partial result. Class unsettled → measure before cascading: 3-5 tasks with a known-correct pass/fail check (test, script), `--model haiku --effort medium` vs `--model sonnet --effort low`, 3 runs each, serial, edit runs isolated in a scratch copy of the repo under the session scratchpad (`cp -a`, not a git worktree; throwaway worktree only on the user's explicit ask); cost/completed = Σ `.total_cost_usd` all runs ÷ check passes; claimed done + check fail = fail; record resolved model per run. Lower wins; tie → Sonnet. Result moves a class between table rows.

## EFFORT (class → level: CLAUDE.md Delegation table; caller overrides agent frontmatter each call)

- Fable low reads/searches less, answers from memory more → brief names exact files/commands to read, else raise that call to medium.
- Haiku 5.5 low in a tool loop under long agent prompts more often stops early, skips checks → Haiku tool-loop work (Explore locate included) stays medium; low only single-shot classify/extract.
- Long deliverable (full doc/file rewrite, big table/dataset) → `high` at most: xhigh/max drafts the whole output in reasoning, then writes it again — double length, no gain. Forced higher → brief says: reason in reasoning, write the output once.
- Shallow output → raise effort before adding instructions or emphasis words.
- Effort names ≠ same thinking across models; a level tuned on one model doesn't transfer — recalibrate per model+task, re-run MODEL CHOICE 4 after a model change.
- Per-model defaults (Claude Code): Opus 5.5 / Sonnet 5.5 / Haiku 5.5 medium; Fable high; Haiku 4.5 (3P `haiku` fallback) no effort. Opus 5.5 medium ≈ Opus 5 high; thinks more per level → lower effort before prompting for less thinking; pass `--effort` explicitly on every `claude -p` spawn.

## ADVISOR

- Native advisor tool (`advisorModel` `opus`; per session `/advisor <model>`, `--advisor <model>`) on the main-loop model. Reads full transcript incl. every tool call/result; main loop applies guidance. Pairing: advisor ranks ≥ main model, else silently not attached (Opus 5/5.5 main → Opus 5+ or Fable only). Fable advisor only per MODEL CHOICE 2 — bills Fable rates/credits.
- Call when: before locking a plan or acting on multi-file / irreversible / design-fork work; same test/compile error fails twice or stuck 2+ tries (root cause vs rabbit hole); before declaring nontrivial work done or staging a commit; result smells wrong. Nothing forces calls — low-effort main loop may stop consulting: call on these triggers, don't rely on noticing.
- Silent on routine turns (plain bash, reads, mechanical edits): every call re-reads full transcript at advisor rates, uncached.
- Advice vs evidence: own evidence contradicts a specific claim (step fails, file contents disagree) → evidence wins; surface the conflict, never silently obey or silently ignore.
- Budget ≤ 3 calls/task. More = mis-scoped → stop, replan.
- Additive: never replaces the working-discipline.md Verification `checker` run for nontrivial changes.
- Subagents inherit advisor (pairing re-checked vs their model) → `worker` briefs say: don't consult the advisor unless blocked.
- Fallback — native advisor missing or failing (silently off on: non-Anthropic API — Bedrock/Vertex/Foundry, gateway not forwarding it; `DO_NOT_TRACK=1`/`DISABLE_TELEMETRY`/`CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`/`DISABLE_GROWTHBOOK` in Claude Code's env; `CLAUDE_CODE_DISABLE_ADVISOR_TOOL=1`; advisor ranks below main. Transcript: `Advisor unavailable (<code>)` / `Advisor declined to advise`) or outside Claude Code's harness → trigger with a change in hand (before done or staging a commit, result smells wrong) → spawn `checker` (Opus) briefed per its Input (user's request verbatim, done-criteria, diff); plan-lock and stuck triggers → proceed without an advisor and say so. Same budget.

## FAN-OUT

- Lifecycle: decompose → brief → spawn → wait → read results → merge → judge. Re-plan ≤ 2× on blockers.
- Lanes = `worker` or `lab`, model + effort per CLAUDE.md Delegation table: own loop, narrow context, own done-criterion, own result (file or returned output). No cross-talk. Brief self-contained: inputs, constraints, output schema, result path.
- Fan-out only independent subtasks: `spawn & spawn & wait` → read ALL results. Spawn returns before its result (background Agent/Workflow) → don't idle: do independent main-loop work meanwhile, collect on notification; blocking spawn or out-of-harness `claude -p` = foreground `wait`. Either way every result read + verified. Dependent chain = main loop (+ ADVISOR).
- Independent = disjoint files AND disjoint runtime. Shared compose project, ports, DB, test runner, dev server, working tree, or host CPU/RAM for heavy builds → dependent: serialize, or cap at 1 workflow / ≤3 agents; read-only analysis fan-out unaffected. Never spawn a stage whose input another running stage still rewrites; never measure timing or gate on tests while another agent writes — contention reads as flaky tests and false diagnoses. New requirement touching files a running fan-out owns → stop or re-brief that run, don't hand-patch around it.
- Stop request ≠ stopped process: after killing a run verify it halted (process gone, no `.git/rebase-merge`/`MERGE_HEAD`, no compose command running) before touching any file it owned.
- Merge: verify contracts, resolve conflicts, one integration check; no re-doing worker work. Re-diff every stream's files against the pre-fan-out baseline — standard failure is a sibling's earlier fix silently reverted; each stream's own diff looking correct doesn't rule it out.
- Peer sessions edit too: before the first edit in a working tree or a run on shared runtime, `ListAgents`; peer session in the same project → `SendMessage` it the files/runtime you are about to own + "do not touch until I report done", and ask what it edits. Overlap named → serialize or re-scope, never proceed on it; no reply ≠ clearance for files the tree shows modified (`git status` for edits you did not make). Peer's notice → honor it, no edits on its files until its done message. Courtesy protocol, not a lock: still verify by diff before commit.
- Workflow scripts route by data, not an agent: one `const ROUTE = {mech:{model:'haiku',effort:'medium'}, classify:{model:'haiku',effort:'low'}, code:{model:'sonnet',effort:'low'}, codeMulti:{model:'sonnet',effort:'medium'}, read:{model:'sonnet',effort:'medium'}, judge:{model:'opus',effort:'medium'}, judgeHigh:{model:'opus',effort:'high'}}` mirroring the CLAUDE.md table (multi-file logic → codeMulti; security, architecture, release gate → judgeHigh); each `agent()` spreads its stage's class (`{...ROUTE.mech, label}`) — omitted opts inherit Opus + session effort. `agentType` + `opts.model` precedence unverified: record the resolved model on first use; frontmatter wins → Haiku stages drop `agentType`, brief carries the blast-radius rules.

## SPAWN MECHANICS (fix hang + lost result)

Prefer in-harness Agent/Workflow tool first — same result contract, no shell plumbing. Bash `claude -p` only when spawning outside this harness. Use the full incantation below; a bare `claude` hangs or loses the result:

```bash
claude -p "$BRIEF" \
  --model sonnet \
  --permission-mode dontAsk \
  --effort medium \
  --output-format json \
  --max-budget-usd 2 \
  < /dev/null > "$RESULT.json" 2> "$RESULT.err"
```

- HANG 1: no `--permission-mode` → waits forever for approval. Spawn modes: `dontAsk` (deny+continue), `acceptEdits`, `bypassPermissions` (sandbox only). `auto`/`manual`/`plan` exist, not for headless. Narrow: `--allowedTools "Bash(git log *) Bash(git diff *) Edit Read"` (`Bash(git *)` would grant checkout/push).
- HANG 2: no stdin redirect → waits on pipe. Redirect `< /dev/null`.
- LOST RESULT: `--bg` detaches → result in `claude agents`, not stdout. No `--bg` for deliverable work. Parallel = foreground `cmd & ... wait`, each own file.
- LOST WORKFLOW: background Workflow run can lose its completion record across a session boundary/limit hit. Save runId immediately on spawn; resume via `resumeFromRunId`, don't restart from scratch.
- Parse: JSON has `.result`, `.is_error`, `.session_id`, `.num_turns`, `.total_cost_usd`. Check exit code + `.is_error` BEFORE trust `.result`. Budget blown → exit 1, `.is_error` true, `.result` null; cap checked between turns, one turn can overshoot it (verified 2.1.283).
- Structured output: `--json-schema '<schema>'`.
- Follow-up same worker: save `.session_id` → `claude -p --resume "$SID" "next"`.
- Dials: `--max-budget-usd` cap, `--effort low|medium|high|xhigh|max` — level per CLAUDE.md Delegation table, caveats in EFFORT.

## RESULT CONTRACT

1. `claude -p` spawn writes declared file `$RESULT.json`; in-harness Agent/Workflow: returned message/schema output. No result = fail.
2. Parent reads + verifies after `wait`. No fire-and-forget.
3. Brief ends: "Final message = ONLY deliverable (or JSON per schema). No commentary."
3a. Spawn with `--max-budget-usd`: the brief states the cap ("Spend cap: $<N>; the run ends without a result when it is
    hit — near it, stop and return partial work + `BLOCKER: budget`").
4. Worker hard-fail → exit with partial + blocker note. Parent decides re-brief vs abort.
5. Blast radius in every brief: exact writable paths, everything else read-only. No delete/move outside them, no `git checkout`/`switch` in the user's tree (branch work → own throwaway worktree only on the user's explicit ask, else worker stops + reports the blocker), no push or remote write — CLAUDE.md push ban binds workers too. Enforce mechanically (agent `tools:` list, `--allowedTools`/deny rules); prose alone doesn't hold.
6. Parent verifies after every run, beyond the result file: HEAD unchanged, remote refs unmoved, untracked AND ignored paths intact — `git status` can't show what a worker destroyed there.
7. Merged worker edits → inspect the real diff, not the worker's claim: `git diff --stat` (binary path shows `Bin`, `--numstat` shows `-`) plus integrity check — no text file turned binary, no raw control/non-printable bytes, encoding intact. Tests, typecheck, lint, build can all pass over corrupted bytes.

## SAVE EFFORT

- Context diet: min viable per spawn. Summarize, never dump transcript.
- Cache-friendly brief: stable system + instructions up front, volatile stuff last.
- Haiku pre-pass: 50 files → Haiku picks the relevant few → main loop reads those (a handful of reads stays main-loop work).
- Batch trivia into one Haiku call. Haiku 5.5 bills 5x once a request's prompt >100K tokens (loop context accumulates): size each Haiku worker <100K; split across parallel Haiku workers over one big one.
- Done-criteria explicit + checkable → no verify round-trips.
- Verify asymmetry: cheap does, cheaper checks mechanics, Opus judges only if needed (nontrivial change: `checker` run per working-discipline.md Verification).
- `--max-budget-usd` on every spawn: Haiku worker 1-2, Sonnet worker 3-5, Opus/orchestrating run 10. Unbounded = leak. A cap sized for one model can stop another early; raise it for a class whose runs end near it.
- No advisor/orchestration for < 5 min task.
- Opus 5.5 main loop at lower effort often beats a cheaper multi-model setup when work is one dependent chain or fits one context — spawn only when work is bulk, independent, or exceeds one context (CLAUDE.md Workflow rule + standing "use workflows" still win).
- Fable: batch questions, one call, structured answer. Never burn quota on Opus-grade work.
- Fable brief phrasing avoids safeguard false positives (refusal = lost result): "any bugs here?" not "does this compile?"; obscure language → attach its docs; no base64 tool output in brief or context.
- Review/audit task → threat-or-treat-review skill by default; adversarial confirm/refute before reporting a finding. Fan out per concern area (FAN-OUT) only when the scope splits into independent areas each large enough to repay a spawn (WHEN TO SPAWN); otherwise review in the main loop. A standing "use workflows" opt-in still wins (CLAUDE.md Delegation).
