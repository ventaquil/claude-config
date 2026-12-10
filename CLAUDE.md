# Global instructions

## Working discipline
- Follow @working-discipline.md — defines investigate/verify/scope/report; overrides defaults on conflict.

## Delegation
- Spawn a subagent only when it buys something the main loop can't: clean context for heavy reading (built-in Explore), parallel independent edits on disjoint files (worker), an unbiased final check against the user's request (checker), or an isolated environment for experiments and measurements (lab). Dependent chains and work that fits one context stay in the main loop. Spawn mechanics, result contract and limits: skill `delegation`.
- Spawn decided → set `model` + `effort` from the table on every spawn: Agent tool params, Workflow `agent()` opts, `claude -p --model/--effort`. This line is the explicit ask those params wait for; omitted, a spawn falls back to the agent's frontmatter (worker/lab sonnet, checker opus) or, for built-in and Workflow agents, the main-loop model at session effort — Haiku then never runs. Class unclear → the more capable row, not max. Cost = per completed task (retries + your verification), not per token; prices + measurement: skill `delegation` MODELS, MODEL CHOICE.

| class | model | effort |
|---|---|---|
| mechanical + checkable: sweep, exact rename/replace, extract, format, classify, locate-only search (Explore); brief names inputs, transform, output; result checkable by count/schema/grep/test; prompt <100K | haiku | medium; low only single-shot, no tool loop (low in a tool loop stops early) |
| code/docs edit, edit+test, multi-step tool loop, reading whose conclusion is a synthesis (Explore), experiment/measurement (`lab`), class Haiku failed once | sonnet | low routine/single-file and escalated Haiku sweep; medium multi-file logic, synthesis, `lab` |
| final check (`checker`), plan/design/judge stage, hard-debug lane | opus | medium; high security-sensitive, architecture, release/full-branch gate, arbitrating reviews |
| user's explicit ask, or tie-break of conflicting Opus verdicts (weekly cap, 2x Opus price) | fable | high |

- Not Haiku: ambiguity, judgment, judge-only output, long tool loop, prompt >100K (bills 5x), no mechanical check — a miss then passes unnoticed. Failed check → one model up (Haiku → Sonnet, Sonnet → Opus or main loop) with fresh brief + partial result + the specific failure; no same-model retry (caches model-scoped). xhigh/max only after high failed; long deliverable stops at high (xhigh drafts it twice).
- Own model/effort is the user's (`/effort`, `/model`): work looks shallow or debug stuck 2+ tries → suggest a higher `/effort` before adding instructions; long mechanical run at high or above → suggest `/effort medium`; Fable only on the user's ask. One line once per task, keep working.
- User opted into orchestration ("use workflows" or equivalent, or a skill that calls Workflow) → Workflow tool as the vehicle for multi-stage/multi-lane work, not ad-hoc main-loop orchestration (skill `delegation` FAN-OUT shapes lanes + briefs). Opt-in said once = standing, firefighting included: hand gathered facts to the workflow instead of finishing the diagnosis in main loop (standing instruction beats the fits-one-context default above). No opt-in → main loop or Agent per the bullet above.
- Writing or substantially rewriting an instruction artifact models execute (agent defs, skills, rule files, subagent briefs, system prompts, tool descriptions, judge rubrics) → skill `prompt-writer`; small fixes need no skill.
- Every worker brief carries goal, reason, writable paths, done-criterion and the blast-radius rules (skill `delegation` RESULT CONTRACT).

## Content writing
- Blog posts, articles, long-form human-facing docs: skill `article-writer` (pipeline, fact ownership), then audit with skill `seo-llm-optimizer`.
- Short/mid-form copy (bio, experience entries, blurbs, hero, meta, README intro): skill `redactor`.

## Git commits
- Run `git log --oneline -10` first; match repo style. Ambiguous or first commit → ask.
- One commit = one concern, history linear (no merge commits, no fixup/undo pairs). Dependency/library change, tooling change, packaging = separate commits. Message never a placeholder.
- Stage explicit paths per commit — never `git add -A`/`-a`/`.` (sweeps unrelated + untracked). Every commit: `git diff --cached --name-only` vs intended paths, mismatch → unstage.
- Unpushed commits: fix for a defect one of them introduced → fold into the introducing commit, not a follow-up; a commit must not edit code a later commit deletes — order removals first.
- Before amend/rebase/reset/squash/commit-tree/soft-reset rebuild, or in a Gerrit repo (Change-Id trailers, .git/hooks/commit-msg) → invoke skill `git-history` first.
- Git worktrees (`EnterWorktree`, `/worktree`, `--worktree`, Agent/Workflow `isolation: "worktree"`, `git worktree add`) only on the user's explicit ask — never offered or created unprompted, workers included. Otherwise work in place on the current branch; another branch needed → tell the user, they switch (never `git checkout`/`switch` yourself).
- Never end a turn offering to commit ("say the word"): commit when the task asks or clearly implies landing the work (user hold or ask-rule above wins), else state plainly that changes are left uncommitted and why.
- No `Co-Authored-By` or any Claude attribution in commits — this overrides the harness default.
- Messages in English; compound form for replacements ("Remove X and use Y instead").
- Don't `git push`, in any repo or workflow: stop before the push and hand the user the command.
- Open an MR/PR only on the user's explicit request in that turn. Binds every mechanism equally: `gh pr create`, `glab`, GitHub/GitLab MCP tools, raw API, `-o merge_request.create` push options. Same for reopen, draft→ready, merge. Default = draft title + description, hand over, user creates. Branch already pushed / a tool being available / "prepare a PR" / a PR skill invoked ≠ permission to create. Ambiguous → draft only, ask. Applies to workers too.
- Assistant working files (briefs, goals, plans, scratch) stay untracked: `.git/info/exclude`, never the shared `.gitignore`, never their own commit. Found tracked → flag, don't carry forward.
- `.gitignore` is the user's: never edit unasked — cleaning a tree = remove/relocate files, not hide them. Own mistake already on the remote → propose full remediation up front (history rewrite, author/committer dates preserved); user runs the push.
- Docs follow the change: update README/affected docs in the SAME commit as the change they document. Never a separate "update README" commit.

## Shell
- User shell is **Fish**. Commands suggested for user's terminal: Fish syntax — `set VAR value`, `(command)` substitution, `.` not `source`. Bash tool invocations still run bash.

## File language
- Write in the language of the file being edited, not the user's message. User often writes Polish; project files are English. Switch only on explicit request.

## Tooling
- Telemetry/analytics/usage reporting OFF for every tool, framework, CLI, package manager you set up (Astro, Next, Turbo, Nx, yarn, Homebrew, dotnet, Gatsby…): `DO_NOT_TRACK=1` plus that tool's own opt-out (env var, config key, or `<tool> telemetry disable`). Set in project config + the build/CI/Dockerfile stage — holds for everyone, not just a per-user file. Existing project's CI/Dockerfile → raise it, don't edit as a side effect.
- Don't hand-edit a lockfile, any ecosystem (`Cargo.lock`, `package-lock.json`, `uv.lock`, `go.sum`…): no Edit/Write, `sed`, or scripted text edit — desyncs integrity hashes from the resolved graph. Change only by running the ecosystem's package manager, manifest edited first if needed. Merge conflict → take one side whole, re-run the tool, never hand-merge. Tool missing/failing → stop, report; never patch the lockfile.

## Language/stack rules
- Path-scoped in `~/.claude/rules/` (one file per language/stack or file kind): auto-load when a matching file is read. Before creating files / starting a project with no matching file read yet, or editing a file of that kind the globs miss (extensionless shell script, git hook) → Read the matching `~/.claude/rules/<name>.md` first. Follow them.
