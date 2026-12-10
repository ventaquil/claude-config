# Global instructions

## Working discipline
- Follow @working-discipline.md — defines investigate/verify/scope/report; overrides defaults on conflict.

## Model delegation
- Spawn a subagent only for a boundary the main loop can't give itself: clean context for heavy reading (built-in Explore), parallel independent or bulk-mechanical edits (`worker`, Haiku/Sonnet per call), one unbiased final check (`checker`), an isolated environment for experiments/measurements (`lab`). Planning, implementation, debugging and work finishable in a handful of tool calls stay in main loop (instruction artifacts excepted — `prompt-writer` bullet below wins). Never spawn just to re-check your own work — exceptions: the working-discipline.md Verification `checker` run, model-delegation.md P1 advisor triggers. Keep judgment + synthesis for yourself; final review = own adversarial re-read + that `checker` run.
- User opted into orchestration ("use workflows" or equivalent, or a skill that calls Workflow) → Workflow tool as the vehicle for multi-stage/multi-lane work, not ad-hoc main-loop orchestration (model-delegation.md P2 still shapes lanes + briefs). Opt-in said once = standing, firefighting included: hand gathered facts to the workflow instead of finishing the diagnosis in main loop (standing instruction beats model-delegation.md size exemptions). No opt-in → main loop or Agent per the bullet above.
- Writing or substantially rewriting an instruction artifact models execute (agent defs, skills, rule files, subagent briefs, system prompts, tool descriptions, judge rubrics) → delegate to `prompt-writer`; main loop writes the brief, verifies the result. Small fixes to an existing artifact (a line, a path, a rename) stay in main loop.
- Choosing a model or effort for a worker, writing a `claude -p` spawn, or running a multi-agent pattern (P1-P3) → skill `delegation` (`~/.claude/model-delegation.md`): model ladder, spawn flags that prevent hangs, result contract. Every worker brief carries the blast-radius rules from its RESULT CONTRACT.

## Content writing
- Blog posts, articles, long-form human-facing docs: draft with `article-writer`, then audit with `seo-llm-optimizer` (pipeline in content-writing.md).
- Short/mid-form copy (bio, experience entries, blurbs, hero, meta, README intro): delegate to `redactor`; `QUESTIONS` mode first when facts or the draft are unclear.
- Before delegating or drafting any blog/article/long-form doc or short-form copy → Read `~/.claude/content-writing.md` and follow it exactly (pipeline, brief contents, fact-ownership rules).

## Decision records
- Repo has ADR dir (probe list: `~/.claude/skills/adr/SKILL.md` step 1) → before changing an area, grep its ADRs covering that area.
- Change contradicts an Accepted ADR → stop before editing, name the ADR (path + title), propose a superseding ADR (/adr); user decides. Never silently override, never edit the old ADR to match the code.
- ADR invariants: path-scoped `~/.claude/rules/adr.md`, auto-loads when a matching ADR file is read. Writing/editing an ADR file the globs miss (custom dir via `.adr-dir`, nonstandard path) → Read it first. Follow it; wins over "Docs follow the change" for ADR commit placement.
- Recording/transitioning/finding decisions → /adr skill (procedure; rule file wins on conflict).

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
