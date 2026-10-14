---
name: git-history
description: >-
  Rules for history rewrite: amend, rebase, reset, squash, fixup, split, cherry-pick, soft-reset rebuild, git commit-tree, and any repo with Gerrit Change-Id trailers or a .git/hooks/commit-msg hook. Use BEFORE running any of these.
---

# Git history rewrite

- History rewrite of >1 commit → confirm target granularity with the user, backup ref first; rewrite verified → ask keep-or-delete it, never delete unasked, never skip creating one to dodge the question.
- Soft-reset rebuild — later commits' files sit loose where a blanket add catches them: reset index between commits, diff each about-to-be-committed tree against the original commit's tree.
- Gerrit repos (`.git/hooks/commit-msg` present / `Change-Id:` trailers in log): any amend/rebase/rewrite MUST carry the original `Change-Id` trailer verbatim — a new Change-Id orphans the Gerrit review. Split/merge makes the mapping ambiguous → ask which Change-Id survives. Never let the hook mint a new one silently. Never rebuild commits via hook-skipping plumbing (`git commit-tree`, `hash-object` + `update-ref`) — use `git commit`/`--amend`/`rebase` so commit-msg runs; plumbing unavoidable → re-add the original `Change-Id` trailer, verify present in every rewritten commit before handover.
