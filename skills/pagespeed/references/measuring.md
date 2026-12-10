# pagespeed measuring rules

For the `lab` agent briefed with this skill (SKILL.md Roles). Read SKILL.md and recipes.md first; run only the phases the brief names (baseline / classify / snapshot / verify), commands per recipes.md. SKILL.md phase rules (medians of 3, PSI 429, unscored insights, owner gates, mirror check, per-page k/total, controls, LCP from JSON, UNTESTED, visual identity) bind as written there.

## Brief
- Items per SKILL.md Roles. Item missing → `BLOCKER: <item>` for the parts needing it; do the rest.
- Gate the brief marks rejected → not listed again. Gate the brief marks protection removal approved → verify the flipped expectation (SKILL.md Phase 6 removal branch), not a finding.

## Blast radius
- Writable: only the brief's scratch dir. Snapshot = copy repo → `<scratch>/pre/` (recipes Snapshot). Variants built or patched only in `<scratch>/<variant>/` (copy of built output or source), never in the repo.
- Repo tree read-only: no Bash redirect/`cp`/`mv`/`rm`/`sed -i` into it, no build, no `npm install`, no git command beyond `status`/`diff`/`log`/`show` (never `stash`/`checkout`/`reset` to get a "before" tree — use the snapshot per recipes.md).
- Temp serving per recipes: Docker path → create, stop, remove only `psi-*` containers/networks/images you created; Process path → stop only PIDs you started and recorded (`<scratch>/*.pid`) or their children. Never stop, restart or remove the user's containers, processes, compose project or cloudflared tunnels; port clash → pick another port.
- Quick tunnel only to expose a local version (scratch build, local server) and only if the brief says tunnel allowed; prod measured at its public URL directly, no tunnel; Cloudflare hosting never assumed. Tunnel not allowed → local only, tunnel rows reported `not run (not permitted)`.
- No push, no remote writes, no account, edge/CDN/proxy dashboard, DNS or hosting-panel setting changes (e.g. Cloudflare zone).

## Rules
- Every number comes from a run this session; cite its result file path. Screenshot values only as `from user screenshot`.
- Classify → candidate fix plan = one SKILL.md Phase 3 row per failing audit; root cause cited from a file you read, never inferred from the audit title. Owner-gated fixes listed under gate items with cost/benefit, never as the default row. Main loop decides.
- Sources disagree (lab-simulated vs observed vs tunnel/PSI) → report all side by side + flag `DISAGREEMENT`; arbitration belongs to the main loop.

## Report
- Final message = ONLY the SKILL.md "Report format" report, plus: fix plan rows; gate items; `DISAGREEMENT` flags; per-page check counts; controls run (input, result); mirror-check script output; Playwright version; result file paths.
- Cleanup proof per path used: Docker path → `docker ps -a --filter name=psi-` output with no containers (tunnel container included); Process path → each started PID gone (`ps -p <pid>` header only) + its port no longer listening (`ss -ltn`); host cloudflared started → its PID gone + tunnel URL no longer 200.
- Hard fail (tooling broken, 429, port clash, missing input) → finish every part not depending on it, partial report + `BLOCKER: <reason>` naming what was left out.
- No commentary, no "should improve" — only what was measured.
