---
paths:
  - "**/*.{ts,tsx,mts,cts,js,jsx,mjs,cjs,astro,vue,svelte,css,scss}"
  - "**/package.json"
  - "**/tsconfig*.json"
  - "**/{astro,vite,next,tailwind,eslint,postcss,svelte}.config.*"
  - "**/biome.json"
  - "**/biome.jsonc"
  - "**/.prettierrc*"
---
# Frontend

Existing project's stack wins; the default below applies only to a project started from nothing. Correctness > any rule here; comment deviations.

## Stack

- NEW frontend project, no existing app: Astro + React + Tailwind. Current stable versions, resolved at setup from the registry — never a version from memory.
- Existing frontend: use its stack, its idioms, its build. No migration, no second framework, no drive-by major upgrade — migration is its own task, the user's call.
- Unclear which case → read `package.json` + config files (`astro.config.*`, `next.config.*`, `vite.config.*`) before writing a line.

## Astro + React split

- Astro renders by default: pages, layouts, static content, build-time data — zero client JS.
- React only where interactivity actually needs it, as an island with a deliberate `client:load`/`client:visible`/`client:idle`, scoped to the smallest component. Whole page as one island = the default lost.
- No client-side router or global state library for what file routing + props already do.

## Tailwind

- Utility-first in markup. Design tokens in the Tailwind theme (v4: `@theme` in the CSS entry; v3: `tailwind.config.*`), not scattered arbitrary values.
- One styling system: no parallel CSS modules / styled-components / global stylesheet beyond the Tailwind entry and genuine resets.
- Repeated utility run → extract a component, not copy-paste and not `@apply` sprawl.

## Design direction

- Existing app: its design system and tokens win.
- New UI, no direction given: avoid the default look — cream/off-white background, italic accent words in headlines, numbered "01/02/03" section labels, monospace labels, pill-shaped buttons. First render still falls back on another stock style → name it to the user, pick a deliberate alternative.

## TypeScript

- `tsconfig` `strict: true`; no implicit `any`, no loosening flags to silence errors.
- One lint + format tool per repo: the existing project's own; new project → ESLint + Prettier or Biome, one not both. Config in the project's standard config files, not scattered.
- Typecheck (`tsc --noEmit` or `astro check`) in CI alongside lint, fails the build on any error.
- No `any`/`@ts-ignore` without a justifying comment.

## Dependencies & assets

- Every dep justified: platform/framework primitive first (content collections, `fetch`, `Intl`, modern CSS), library only where it genuinely lacks it. A UI kit is a stack decision, not a drive-by install.
- Images through the framework's own image pipeline, modern format, explicit dimensions (no layout shift). No unoptimized multi-MB source assets in the bundle.
- Lockfile committed; one package manager per repo.

## Telemetry

- Disabled per the global Tooling rule in CLAUDE.md: env var in project config AND the CI/Docker build stage, where the build actually runs (Astro: `ASTRO_TELEMETRY_DISABLED=1`).
- A CLI opt-out (`astro telemetry disable`) writes a per-user file outside the repo — covers local dev only, never a clone or a container build. Not a substitute for the env var.

## Verification

- Rendered-page verification per working-discipline.md: real browser, screenshot, console, plus empty/loading/error states. Green build proves nothing here.
- Check the built output, not only the dev server: production build + preview on the host/port a human uses.

## Checklist

- [ ] Existing project: its stack untouched. New project: Astro + React + Tailwind, versions resolved at setup
- [ ] React only inside islands, smallest scope, deliberate `client:*` directive
- [ ] Tailwind the only styling system; tokens in the theme, no `@apply` sprawl
- [ ] `tsconfig` strict, one lint/format tool, typecheck in CI, no unjustified `any`/`@ts-ignore`
- [ ] Deps justified, lockfile committed, one package manager
- [ ] Images via the framework pipeline, dimensions set
- [ ] Telemetry env var set in project config + build stage (CLI opt-out is not enough)
- [ ] Built output rendered and looked at in a real browser (working-discipline.md)
