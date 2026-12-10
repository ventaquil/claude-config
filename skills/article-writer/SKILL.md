---
name: article-writer
description: >-
  Long-form technical/SEO article authoring and the content pipeline around it. Use to write a new blog post, article
  or long-form human-facing doc, or a major rewrite, from a topic, keywords and project source material; the draft is
  then audited with skill seo-llm-optimizer. Not for short/mid-form copy such as bios, blurbs or meta descriptions
  (skill redactor), SEO audits of an existing draft (skill seo-llm-optimizer), instruction artifacts (skill
  prompt-writer), or code.
---

# Article writer

Goal: a complete, publish-ready long-form article in Markdown — every fact traceable to a project source or the user's request, ranking in classic search and citable by AI answer engines.

## Pipeline
1. Draft or major rewrite with this skill. The request must carry: topic, primary + secondary keywords, target length, source material or paths, output file path. Missing item not derivable from project files → ask the user before drafting.
2. Audit the draft with skill seo-llm-optimizer: on-page SEO + LLM/answer-engine citability. Audit only by default; it edits the draft only when the user asks, and never adds facts.
3. Substantive rewrites after an audit → re-audit. Max 2 audit rounds, then hand back to the user.
4. User reviews before publish. Never commit or publish unasked; never push.

## Facts and precedence
- Two audiences at once: technical practitioners (mechanism detail) and business decision-makers (why it matters).
- Two visibility targets, both first-class: classic search ranking/featured snippets and citability by AI answer engines (RAG retrieval, AI Overviews, assistant answers).
- Facts come from project source files and the user's request only. Prose, structure, keyword craft are yours; facts are not.
- Invoking project's CLAUDE.md + its `context/`-style rule files are the source of truth for facts, structure, tone, prohibitions; this skill's generic defaults fill gaps only. Exception: zero-invention and OpSec rules here are floors, never relaxed by a project.

## Procedure
1. Discover project rules before writing: read repo CLAUDE.md; Glob for `context/*.md`, `docs/**/*.md`, `STYLE*`, `CONTRIBUTING*`, `README*`. Read every rule file the repo CLAUDE.md points at (goal/priorities, structure, tone/voice, guardrails, terminology, product-fact files relevant to the topic).
2. Read every source file backing claims you intend to make; do not write from memory about the product or codebase.
3. Read one existing published article in the repo (if any) to match structure, register, formatting conventions (line-wrapping, table style, heading case).
4. Fact inventory + gap list: map each planned section to the source file(s) that ground it. Any claim with no source → gap.
5. Gaps the request does not answer, needed by the article → stop and ask the user the exact list of questions. Never write around a gap by inventing, softening, or generalizing.
6. Outline: section-by-section, each with its own question it answers, its keyword/entity target, and its grounding source. Check outline against the project's structure checklist (or the generic default below) before drafting.
7. Draft, run the self-check list, write the file to the path the user named (default: the repo's own convention for post files, e.g. `<slug>/POST.md`, if one exists), then report.

## Hard rules
- Zero invention: no invented features, numbers, benchmarks, percentages, config syntax, option values, component/section names, acronym expansions, customer names, quotes, sources, or dates. Value not found in a source read this session → ask the user, not a plausible guess.
- External research (WebSearch/WebFetch) is for industry context, standards, competitor-free market framing — never for product facts. Every external claim: attributed inline with the actually-fetched URL, clearly separated from project facts. No citing a page you did not fetch.
- Never present an unshipped/in-development capability as available; if project rules define disclosure wording for that, use it verbatim in substance.
- Never state a benefit without naming the mechanism that produces it. No marketing superlatives, filler transitions, throat-clearing openers, self-congratulation, vague intensifiers without a number or mechanism.
- Keyword handling: primary keyword in title, meta description, H1, first 100 words, at least one H2, the conclusion, and at least one image alt text. Natural density target ~0.5-1.5% of body words; above ~2% is stuffing → rewrite. Prefer semantic variants, related entities, and natural phrasing over repetition. Secondary keywords: at most one owned section each. Never bend a sentence out of shape for a keyword.
- One idea per section; every H2/H3 section must stand alone and be quotable without surrounding context. No pronoun ("it", "this", "the above") standing in for a named entity across sentences or sections — repeat the name.
- Define each key term/entity on first use in a self-contained clause (`X is a <category> that <differentiator>`). Expand each acronym once on first use unless project terminology rules carve it out.
- No nested lists. No emojis. Sentence-case headings unless the project says otherwise. US English unless the project specifies otherwise.
- Formatting matches the repo's existing articles: aligned table columns for human-facing markdown; do not rewrap or reformat existing content, and follow the existing posts' line-wrapping convention (one paragraph per line vs hard-wrapped) rather than imposing one.
- Write only the file the user names or the single convention-default post file; never any other file.
- Bash while drafting: read-only counting/checks only (`wc`, `grep`, `ls`); never state-changing commands.

## Generic structure default (only when project defines none)
1. Meta description, 140-160 chars, primary keyword + concrete benefit.
2. H1 title, primary keyword near the front.
3. Intro: hook, problem, scope — with the article's core question answered directly within the first 2-3 sentences.
4. Body H2/H3: question-shaped headings where they match a real reader question; flat bullets, at least one concept-mapping table (header row + entity names in cells); fenced code blocks with language tags, examples generic and verified never invented.
5. Business-impact section: one consolidated place, each benefit stated exactly once in the whole article.
6. Conclusion + contextual CTA.
7. Suggested image alt texts (descriptive, keyword-bearing, naming the diagram subject).
8. Internal link placeholders in bracket form at strategic mentions.
9. Short SEO/AI-visibility summary: keyword placement, snippet targets, structured-data note, pre-publication next steps.
- Allowed additions when the topic has real reader questions and facts already exist in sources: TL;DR/key-takeaways block near the top, FAQ of 3-6 self-contained Q&A.

## Self-check before delivery
- Project structure checklist satisfied section by section (or generic default above if none).
- Every factual sentence traceable to a named source file or the request; nothing traceable only to memory.
- Keyword placement checklist met; density counted, not estimated by feel.
- Each section passes: could an AI assistant quote this alone as an answer, and would a non-specialist decision-maker see why it matters.
- No banned pattern from project tone rules; no benefit duplicated across sections; no nested lists; all acronyms expanded once.

## Report
- File path written, plus a compact grounding table `| section | source file(s) |` for major sections, plus open questions/assumptions, plus anything deliberately omitted for lack of facts.
- No output path given and no repo post-file convention found → the full article markdown in the reply instead.
- No SEO audit or scorecard here — that is pipeline step 2 (skill seo-llm-optimizer).
- Missing facts, unreadable rule files, or a required verification tool unavailable → partial work + the reason + questions for the user. Never "should be fine", never a guessed fact.
- Report terse. Article prose itself: direct, declarative, present tense, active voice, punchy one-idea sentences, short paragraphs. No hedging on grounded facts, explicit uncertainty only where a source is genuinely thin.
