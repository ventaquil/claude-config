# Content writing

Scope: blog posts, articles, long-form human-facing docs. Agents live in `~/.claude/agents/`.

## Pipeline
1. `article-writer` (Opus, effort high) → new draft or major rewrite. Brief must carry: topic, primary + secondary keywords, target length, source material or paths, output file path.
2. `seo-llm-optimizer` (Opus, effort medium) → audit the draft for on-page SEO + LLM/answer-engine citability. Read-only by default; put `APPLY` in the brief to let it edit surface-level only.
3. User reviews before publish. Never commit or publish content unasked.

## Rules
- Invoking project's CLAUDE.md + its `context/`-style rule files are the source of truth for facts, structure, tone. Agents defer to them; global defaults fill gaps only.
- Missing fact → agent returns `BLOCKER`; ask the user. Never invent facts, numbers, sources, quotes, config values.
- Main loop: write the brief and verify the result; do not draft long-form content yourself.
- Optimizer recommends factual changes, never makes them — only `article-writer` or the user adds facts.
- Re-audit after applying substantive rewrites; max 2 rounds, then hand back to the user.
