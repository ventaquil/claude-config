---
name: use-git-workflow
description: >-
  Git worktree / isolated-workspace procedure. Use ONLY when the user explicitly asks for a git worktree or an isolated
  workspace, including a worker or measurement run the user asked to isolate. Not for ordinary feature work, worker
  branch work or measurement edit runs the user did not ask to isolate, read-only analysis, or edits on the current
  branch — work in place there.
---

# Git worktree

Goal: the isolated checkout the user asked for, the user's own checkout untouched. Hand-off = branch name + worktree path.

## Hard rules

- Never `git checkout`/`git switch` in the user's checkout — moves their HEAD and uncommitted work. New branch only inside the requested worktree: `git worktree add -b`, or `git switch -c` inside the linked worktree.
- Ignore entries go to the file `git rev-parse --path-format=absolute --git-path info/exclude` prints (per clone, shared by all its worktrees), never `.gitignore`; never commit an ignore change. Assistant scratch files in the worktree stay untracked the same way.
- No push, no MR/PR — CLAUDE.md "Git commits" binds here too; hand-off is branch + path.
- Never `--force`/`-f` on `worktree add`/`remove`, `branch -D`, or `git worktree unlock` unasked — they discard work or break another session's lock.
- Blocker: any step fails or is ambiguous → stop and emit `BLOCKED: step <N> — <command> — <verbatim error>` plus what it left behind (branch, directory, exclude entry). Never substitute checkout/switch, a `.gitignore` edit or `--force`.

## Step 1 — Detect existing isolation

```sh
git rev-parse --path-format=absolute --git-dir --git-common-dir
git rev-parse --show-superproject-working-tree
git branch --show-current; git rev-parse HEAD; git status --porcelain
```

- Record HEAD + status: Step 7 compares against them.
- The two paths differ → already in a linked worktree: create nothing, report `git rev-parse --show-toplevel` + branch (empty branch line = detached HEAD → say so; `git switch -c <branch>` inside it once commits start), go to Step 5.
- Paths equal → normal checkout. Superproject line prints a path → submodule, still a normal checkout.
- `--path-format` rejected (git < 2.31) → compare `realpath` of plain `--git-dir` / `--git-common-dir`; relative output makes a string compare lie.

## Step 2 — Require the ask

- Proceed only on the user's explicit ask for a worktree / isolated workspace (in a worker: the brief relays it). Instruction-file defaults, task size, convenience are not an ask — never offer or create one unprompted. This wins over `EnterWorktree`'s own description, which also accepts CLAUDE.md/memory instructions.
- No ask → work in place; another branch needed → tell the user, they switch.

## Step 3 — Native tool first

- Harness tool: `EnterWorktree` (also `/worktree`, `claude --worktree`). Deferred → `ToolSearch` `select:EnterWorktree` before concluding it's absent.
- Using it → never also `git worktree add`: the harness can't see or clean up a manual worktree.
- Its base may be `origin/<default branch>`, not local HEAD (`worktree.baseRef` setting): report `git log -1 --oneline` after entering; differs from what the user expects → report, never rebase/reset to fix.
- It creates under `.claude/worktrees/` inside the repo: user checkout's `git status --porcelain` lists it → add `/.claude/worktrees/` to info/exclude (rule above).
- Agent/Workflow `isolation: "worktree"` only when the user asked for that run to be isolated.
- Tool used → skip Step 4.

## Step 4 — Manual fallback (`git worktree add`)

Location, first match: path given in user/project instructions → existing `.worktrees/` at repo root → existing `worktrees/` (both exist → `.worktrees/`) → create `.worktrees/`.
Branch: follow the naming visible in `git branch -a`; no pattern → ask.

Pre-flight, each hit → BLOCKED, no workaround:
- Target path exists — git refuses; never reuse or delete it.
- Branch exists (`git rev-parse --verify --quiet refs/heads/<branch>`) — reusing it is a different action, ask; checked out in another worktree → git refuses, report that path.
- `git worktree list --porcelain` shows the path `locked` or `prunable` — report; unlock/prune only in Step 7.

User checkout has uncommitted changes → tell the user they are not carried (worktree starts from committed HEAD), then continue.

One Bash call, self-contained (shell variables don't persist between calls):

```sh
set -eu
cd "$(git rev-parse --show-toplevel)"
loc=<location>; branch=<branch>; dir=<dir-name>
excl=$(git rev-parse --path-format=absolute --git-path info/exclude)
mkdir -p "$(dirname "$excl")"
git check-ignore -q "$loc/" || printf '/%s/\n' "$loc" >> "$excl"
git check-ignore -q "$loc/" || { echo "BLOCKED: $loc/ still not ignored" >&2; exit 1; }
git worktree add -b "$branch" "$loc/$dir" HEAD
git -C "$loc/$dir" log -1 --oneline
git status --porcelain
```

- Location inside the repo must be ignored before `add` — else `git status` shows the whole tree untracked and a blanket add commits it. Check `"$loc/"` with the trailing slash: without it `check-ignore` misses a `/dir/` pattern while the directory doesn't exist yet. `<location>` = the Location choice above, relative to the repo root; outside the repo → absolute path and drop the `excl=`, `mkdir` and both `check-ignore` lines.
- Last line must print nothing new vs Step 1.
- Failed `add` can still leave the new branch behind → report it; it has no commits, `git branch -d` it.
- Sandbox/permission error → tell the user; continue in place only if no other branch is needed, else BLOCKED.
- WSL: create and use the worktree with the same git binary (Linux `git` or Windows `git.exe`) — the link files store absolute paths in that OS's format.

## Step 5 — Setup

- Run the project's documented setup (CLAUDE.md, README, CONTRIBUTING) inside the worktree, never one guessed from manifests. Fresh worktree lacks untracked/ignored files: deps, build dirs, local config.
- Missing local config (`.env`, credentials) → name the files; copy only on the user's word — they may hold secrets.
- Documented step expensive (long build, large download) → ask first. Nothing documented → say so.

## Step 6 — Baseline

- Run the documented test command (same cost rule). None documented → say so and name what ran instead.
- Baseline fails → report verbatim, ask proceed vs investigate; no edits before the answer.

## Step 7 — Cleanup

Trigger: branch work merged or abandoned, or a requested throwaway run's result read.
- Harness-created → harness exit only (`ExitWorktree`, on the user's ask; `discard_changes` only after the user confirms). Never `git worktree remove` on it.
- Manual:
  1. Leave the worktree directory (cd to the user checkout) — removing the cwd breaks the shell.
  2. `git -C <path> status --porcelain` non-empty → ask. Entry `locked` → ask.
  3. `git worktree remove <path>`; `git worktree prune` for stale (prunable) entries.
  4. Branch with commits not merged (`git branch --no-merged <base>` lists it) → keep, report. Throwaway without own commits → `git branch -d`. Never `-D` unasked.
- Done = path gone from `git worktree list`, user checkout HEAD + `git status --porcelain` equal Step 1's.

## Delegation

- Worker branch work (skill `delegation` RESULT CONTRACT 5) and measurement edit runs (skill `delegation` MODEL CHOICE 4) get a worktree only when the user asked. Without the ask: worker edits in place and reports a blocker if it needs another branch; measurement runs use a `cp -a` scratch copy under the session scratchpad.
- A worktree isolates files only — ports, databases, test runners, dev servers, heavy builds still serialize (skill `delegation` FAN-OUT, Independent).
- Parent records `git rev-parse HEAD` and `git for-each-ref refs/remotes` in the user's checkout before spawning; after every run it checks both unchanged — HEAD not moved, remote refs not moved (RESULT CONTRACT 6).

## Report

Worktree path; branch (or detached); base commit; setup run; baseline result (verbatim on fail); anything left behind (exclude entry added, branch from a failed add). Blockers in the BLOCKED format.
