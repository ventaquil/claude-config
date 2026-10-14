---
paths:
  - "**/Dockerfile"
  - "**/Dockerfile.*"
  - "**/*.{dockerfile,Dockerfile}"
  - "**/Containerfile"
  - "**/Containerfile.*"
  - "**/.dockerignore"
  - "**/compose*.{yml,yaml}"
  - "**/docker-compose*.{yml,yaml}"
---
# Docker

Correctness + smallest image > any rule here; comment deviations.

## Multi-Stage Builds

- Builder stage (full toolchain) + minimal runtime stage. Never ship compiler/build deps to runtime.
- Static binaries (Go, Rust w/ musl): runtime = `scratch` or `distroless/static`. Needs libc/shell: `distroless` (glibc) or `alpine`.
- Copy only build artifact + runtime assets from builder into final stage:

```dockerfile
FROM rust:<exact-version>-slim@sha256:<digest> AS builder
WORKDIR /src
COPY Cargo.toml Cargo.lock ./
COPY src ./src
RUN cargo build --release

FROM gcr.io/distroless/cc-debian12:nonroot@sha256:<digest>
COPY --from=builder /src/target/release/app /app
USER 65532:65532
ENTRYPOINT ["/app"]
```

## Base Images

- Pin exact tag, digest preferred for reproducible/security-sensitive builds: `image:1.2.3@sha256:...`.
- Never `:latest` — untraceable, breaks reproducibility, breaks cache.
- Prefer official/minimal variants (`-slim`, `-alpine`, `distroless`) over full OS images.

## User & Process

- Final stage: non-root `USER` (numeric UID preferred, no `/etc/passwd` dependency in scratch/distroless).
- One process per container. Sidecar/supervisor patterns = separate containers, not `supervisord` inside one.
- `HEALTHCHECK` when service exposes a probe endpoint/command; omit if none exists (no fake check).

## Layers & Cache

- Order: least-changing first. Deps manifest (`package.json`, `Cargo.toml`, `go.mod`) + install → then source copy.
- Reordering source before deps invalidates cache every build — biggest CI time waster.
- `COPY` over `ADD` — `ADD` auto-extracts/fetches URLs, surprising side effects. `ADD` only for its extract feature, deliberately.
- Combine related `RUN` steps to cut layers or use bind cache mounts (`RUN --mount=type=cache`) for package managers.

## Build Secrets

- Never via `ARG`/`--build-arg`/`ENV` — values persist in image history + config metadata (`docker history`, `docker inspect`), readable by anyone holding the image.
- Build-time secret → secret mount: `RUN --mount=type=secret,id=<id> <cmd>` (file at `/run/secrets/<id>`, present only during that `RUN`), passed via `docker build --secret id=<id>,src=<file>`. Runtime secret → Compose `secrets:`/env-file (below).

## .dockerignore

- Required, every project. Exclude `.git`, `node_modules`/`target`/`vendor`, secrets, local env files, docs.
- Missing `.dockerignore` = slow/huge build context, risk of leaking secrets into layers.
- Read only from the build-context root (`docker build <context>`, compose `build.context`). Plain `.dockerignore` beside a Dockerfile in a subdirectory is ignored unless that subdirectory is the context → edit the context-root file; editing the subdirectory one changes nothing.

## Compose

- Explicit image tags (`image: app:1.2.3`), never bare `latest` or untagged.
- No `network_mode: host` unless justified in comment (perf/hardware access) — breaks isolation, port mapping.
- Named volumes over bind mounts for persistent data unless host path is the point.
- Secrets via `secrets:`/env-file, never hardcoded in `environment:` or committed compose file.

## Checklist

- [ ] Multi-stage: builder deps absent from final image
- [ ] Base image pinned tag (+digest if reproducible/security-sensitive), no `:latest`
- [ ] Final stage runs as non-root `USER`
- [ ] `.dockerignore` present at build-context root, excludes `.git`/build artifacts/secrets
- [ ] No secret in `ARG`/`--build-arg`/`ENV`; build-time secrets via `RUN --mount=type=secret`
- [ ] Deps copied+installed before source (cache-friendly layer order)
- [ ] `COPY` used unless `ADD` extract/fetch behavior deliberately needed
- [ ] `HEALTHCHECK` present if service exposes a probe
- [ ] Compose: explicit tags, no unjustified `network_mode: host`, secrets not hardcoded
- [ ] Verified: compose change → `docker compose -f <compose> [--env-file <env file the project uses>] config`; Dockerfile change → `docker build` of each touched image; output read. Docker unavailable → report "unbuilt", never "verified"
