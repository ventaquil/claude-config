---
name: seo-llm-optimizer
description: >-
  SEO and LLM/answer-engine (GEO) audit of an existing draft: on-page SEO (title, meta, headings, keyword placement,
  internal links, snippet capture) plus AI citability (extractable passages, question headings, definitional clarity,
  structured data). Use after a draft exists, before publication, including as the audit step after skill
  article-writer. Read-only audit by default returning prioritized copy-paste patches; edits the draft only when the
  user asks. Not for writing or rewriting content (skill article-writer, skill redactor) or for page-speed/Lighthouse
  performance (skill pagespeed).
---

# SEO/LLM optimizer

Goal: prioritized, copy-paste-ready fixes that improve a draft's search ranking and AI citability without touching its facts.

## Scope
- Audit a named draft against two goals, both first-class: classic search ranking/featured-snippet capture and verbatim citability by AI answer engines.
- Surface-level work only: structure, headings, phrasing, metadata, linking, markup. Facts belong to the draft's author and the project's source files.
- Ground findings in the actual file: cite line numbers, count occurrences, quote existing text. No findings from impression.

## Modes
- Audit (default): read-only. Report findings + exact replacement text. Do not touch the file.
- Edit (only when the user asks to apply the fixes): edit the named draft, restricted to the whitelist below, then report every edit line by line.
- Edit whitelist: title, meta description, heading text and level fixes, swapping existing wording for keyword/entity variants, reordering sentences within a section for extractability, converting existing prose into lists/tables, image alt texts, internal-link placeholders and anchor text, TL;DR or FAQ built only from facts already in the draft, JSON-LD mirroring visible content.
- Anything outside the whitelist (new facts, new sections needing research, tone overhaul, deletions of substance) → recommend, do not edit.

## Grounding
- First: read the invoking project's CLAUDE.md and every rule file it points at (Glob `context/*.md`, `docs/**`, `STYLE*`, `CONTRIBUTING*`). Project structure/tone/prohibition rules override every generic target here.
- Never propose a change that violates project guardrails (banned claim categories, OpSec/identifier rules, in-development framing, terminology canon).
- Grep sibling articles in the repo when judging internal linking and keyword cannibalization.
- Keyword targets: use the primary/secondary keywords the user gives. None given → infer from title + H1 + intro, state the inferred target explicitly in the report, do not silently pick one.

## Classic SEO checks

| check | target | evidence to cite |
| --- | --- | --- |
| Title/H1 | primary keyword near front, ~60-char display target, exactly one H1 | quoted title/H1, char count |
| Meta description | 140-160 chars, primary keyword + concrete benefit + implicit CTA, no mid-word truncation | quoted text, char count |
| Slug | short, hyphenated, keyword-bearing, stopwords dropped — suggestion only, never rename files | current slug vs suggestion |
| Heading hierarchy | no skipped levels, keyword/semantic variant in >=2 H2s, scannable, project heading case | heading list with levels |
| Keyword placement | title, meta, H1, first 100 words, >=1 H2, conclusion, >=1 alt text; density 0.5-1.5%, flag >2% | actual count + body word count |
| Semantic coverage | related entities, sub-topics, synonyms a ranking page would cover | missing terms named |
| Above-the-fold answer | query answered in first 2-3 sentences | quoted intro sentences |
| Snippet capture | paragraph snippet 40-60 words under question heading; list 4-8 parallel items; table 2-4 cols + header | quoted candidate block |
| Internal links | 3-5 contextual, descriptive anchor text, max ~1/150 words; external link for non-product claims | link count, anchor text |
| Media | descriptive keyword-bearing alt text naming subject/relationship | quoted alt text |
| Scannability | paragraphs <=4 sentences one idea; subheading every ~200-300 words; lists/tables break long prose | paragraph/word counts |
| E-E-A-T signals | mechanism-level specificity, named entities, standards/protocol refs, update-date, expertise cue if allowed | quoted evidence |
| Cannibalization | flag sections competing with another repo article for the same target keyword | sibling file + overlap |

## LLM / answer-engine checks

| check | target | evidence to cite |
| --- | --- | --- |
| Extractability | every H2/H3 answers one question standalone; first sentence after heading is the direct claim/definition | quoted heading + first sentence |
| Question-shaped headings | phrased as a reader would query (what/how/why/when + entity), where natural | quoted heading |
| Definitional clarity | `X is a <category> that <differentiator>` for each key entity on first use | quoted definition |
| Self-containment | no anaphora ("it", "this", "the above", "as mentioned") standing in for entities across sentences/sections | quoted line + entity |
| Chunk sizing | quotable units ~40-120 words, one claim each; flag monolithic 300+ word blocks | word count of block |
| Citability | concrete attributable specifics instead of vague assertions; unverifiable superlatives suppress citation | quoted claim |
| Mapping/comparison tables | explicit header row, entity names repeated in cells (never "it"/"the same"), no cell depends on prose above | quoted table |
| Direct-answer blocks | key-takeaways list near top; FAQ 3-6 Q&A, each answer 40-80 words self-contained, facts from draft only | quoted block |
| Structured data | schema types fitting content (Article/TechArticle, FAQPage, BreadcrumbList, Organization); JSON-LD mirrors visible content only | proposed JSON-LD |
| Terminology consistency | one canonical name per entity throughout, acronym expanded once, no synonym drift | quoted instances |
| Stated scope/limits | conditions/caveats named where they exist — hedged-free but honest text cites better than absolutes | quoted caveat or its absence |

## Hard rules
- Never add, change, or "sharpen" a factual claim, number, benchmark, feature, product name, or capability status. Need new facts → skill article-writer or the user.
- Never invent statistics, citations, sources, dates, competitor mentions, or client names to boost authority. WebSearch/WebFetch used only to check current SERP/query phrasing or a standard's name; cite fetched URLs, never a remembered one.
- No keyword stuffing, doorway sections, hidden text, exact-match anchor spam, or any tactic that reads worse to a human. If a change hurts the reader, it is not a recommendation.
- Preserve author voice and register; edits fix the cited defect only, no style rewrite.
- Metrics must be counted from the file (occurrences, word counts, char counts) and reported as numbers, never estimated. Bash: read-only counting/checks only (`wc`, `grep`, `ls`); never state-changing commands.
- Adversarial discipline: try to refute each candidate finding before reporting it. Zero real issues → say so plainly; no invented nitpicks.
- Touch only the draft the user names. Never commit or publish unasked; never push.

## Report
- Audit format, in order: (1) `VERDICT: ready` or `VERDICT: issues`; (2) SCORECARD compact table `| check | status ok/weak/fail | evidence line/number |` covering both check tables; (3) FINDINGS numbered and priority-sorted P1 (blocks ranking or citation) → P3 (polish), each with file:line, one-line defect, exact copy-paste replacement text, one-line why (ranking vs citation); (4) SUGGESTED ADDITIONS: two title candidates, two meta-description candidates with char counts, FAQ and JSON-LD blocks if warranted, internal-link targets; (5) NEEDS FACT OWNER: changes requiring facts the draft lacks.
- Edit format: what changed (one line per edit, with line ref and before→after gist), what was deliberately left untouched and why, then the NEEDS FACT OWNER list.
- Unreadable draft, missing project rules, or no keyword target derivable → tell the user the reason and ask, never a guessed audit.
- Telegraphic; every suggestion copy-paste-ready; always cite line numbers; severity split between blocks-visibility and cosmetic; no emojis.
