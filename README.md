# claude-config

Personal Claude Code configuration: working discipline, model delegation rules, named subagents, workflow skills
and a minimal statusline. Files map 1:1 to `~/.claude/`.

## Layout

| Path                    | Purpose                                                                                                                                                                                         |
|-------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `CLAUDE.md`             | Global instructions entry point — imports only `working-discipline.md` via `@`; holds the spawn model/effort table; points at `rules/` and skills                                               |
| `working-discipline.md` | Working discipline: evidence before acting, scope, verification, autonomy, communication                                                                                                        |
| `rules/`                | Path-scoped rules (language stacks, `ci-workflows.md`, `doc-formats.md`, ...), loaded only when a matching file is read                                                                         |
| `agents/`               | Named subagents, one file per agent                                                                                                                                                             |
| `skills/`               | Skills, one directory per skill with a `SKILL.md` entry point; loaded on demand, including the delegation and history-rewrite rules `CLAUDE.md` points at                                       |
| `statusline-command.sh` | Statusline: `ctx 30% \| session 23% (14:30) \| weekly 1% (Fri 09:00)` left (with reset times), `Opus 5.5 \| high` right-aligned (context + rate-limit usage, model, effort; ctx bold, rest dim) |

## External skills

- [threat-or-treat-review](https://github.com/ventaquil/threat-or-treat-review) — precision-first, adversarially
  verified code review; the default review vehicle referenced throughout `working-discipline.md` and the skills.
  Installed separately into `~/.claude/skills/threat-or-treat-review/`.

## Install

Preferred: let Claude Code install it and merge it with what you already have. Start a session and prompt:

```text
Check https://github.com/ventaquil/claude-config and install it in my config; adapt it to my working routine.
```

Manual: copy (or symlink) the contents into `~/.claude/`:

```sh
cp -r CLAUDE.md working-discipline.md rules agents skills statusline-command.sh ~/.claude/
```

Upgrading from a copy that has `fable-mode.md`: delete `~/.claude/fable-mode.md` after copying — it is now
`working-discipline.md` and `CLAUDE.md` imports that instead.

Upgrading from the flat layout: delete the old top-level `~/.claude/{go,python,rust,docker,shell-scripting,frontend}.md`
copies after copying `rules/` — nothing imports them any more.

Upgrading from a copy with the older agent set: delete `~/.claude/agents/{developer,grunt,reviewer,architect,web-perf-auditor}.md`
after copying — `worker`, `checker` and `lab` replace them, and `cp` does not remove the old files.
Delete `~/.claude/agents/prompt-writer.md` as well: it is now a skill in `skills/`.

Upgrading from a copy that has `model-delegation.md`: delete `~/.claude/model-delegation.md` after copying — its rules
now live in `skills/delegation/SKILL.md`, and the spawn model/effort table in `CLAUDE.md`.

Upgrading from a copy that has `content-writing.md`: delete `~/.claude/content-writing.md` and the agent files
`~/.claude/agents/{redactor,article-writer,seo-llm-optimizer}.md` after copying. They are now skills in `skills/`, and
`cp` does not remove the old files, so the stale agents would stay registered.

Upgrading from a copy that has `agents/defensive-programmer.md`: delete `~/.claude/agents/defensive-programmer.md`
after copying. It is now a skill in `skills/`, and the stale agent would otherwise stay registered.

The statusline needs a `statusLine` block in `~/.claude/settings.json` (not tracked here — machine-specific):

```json
"statusLine": { "type": "command", "command": "bash ~/.claude/statusline-command.sh" }
```

`~/.claude/settings.json` (also untracked, machine-specific) should additionally carry a `permissions.deny` block that
mechanically enforces the git rules in `CLAUDE.md`. The prose there bans `git push` and sweep-staging, but a low-effort
pass can skip prose; a deny rule cannot. Rules match a command prefix on word boundaries, so combined or relocated
flags (`git commit -am`, `git -C <dir> push`) still get through — the prose rules stay the backstop for those.

```json
"permissions": {
  "deny": [
    "Bash(git push:*)",
    "Bash(git add -A:*)",
    "Bash(git add --all:*)",
    "Bash(git add .:*)",
    "Bash(git commit -a:*)",
    "Bash(git commit --all:*)",
    "mcp__github__push_files",
    "mcp__github__create_or_update_file",
    "mcp__gitlab__add_commit"
  ]
}
```

`mcp__gitlab__add_commit` commits and pushes through the API, so it bypasses the push deny and needs its own entry.

Actions that create a request or post to a review thread are allowed only on the user's explicit request. They belong in
an `ask` list rather than `deny`, so each call prompts instead of being blocked outright:

```json
"permissions": {
  "ask": [
    "Bash(gh pr create:*)",
    "Bash(gh pr merge:*)",
    "Bash(glab mr create:*)",
    "Bash(glab mr merge:*)",
    "mcp__gitlab__save_merge_request",
    "mcp__gitlab__accept_merge_request",
    "mcp__gitlab__save_note",
    "mcp__gitlab__save_merge_request_review",
    "mcp__gerrit__post_review_comment",
    "mcp__gerrit__publish_drafts"
  ]
}
```

Write tools of other MCP servers whose writes need consent, such as ticketing systems and wikis, go in the same list.

The delegation rules use Claude Code's native [advisor tool](https://code.claude.com/docs/en/advisor), so
`~/.claude/settings.json` should also set the advisor model:

```json
"advisorModel": "opus"
```

The advisor stays off without notice when `DO_NOT_TRACK`, `DISABLE_TELEMETRY`,
`CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` or `DISABLE_GROWTHBOOK` is set in Claude Code's own environment, or
off the Anthropic API. The delegation rules then use the fallback they describe.

## Conventions

Instruction files are deliberately caveman-compressed (terse lines over prose) — keep new rules in the same style;
the compression applies to Claude-facing files only, never to user-facing output. Rule files are living artifacts,
partly evidence-tuned from real session transcripts and maintained by agent loops (plan → verify → implement →
review), so prefer targeted edits over rewrites. Tables in instruction files stay compact (no alignment padding);
only this README aligns table pipes. Re-run `/doctor prompt-audit` after each model release.
