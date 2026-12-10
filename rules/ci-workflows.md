---
paths:
  - "**/.github/workflows/**"
  - "**/.gitlab-ci.yml"
  - "**/.gitlab/**/*.yml"
  - "**/.circleci/**"
  - "**/Jenkinsfile"
  - "**/azure-pipelines.yml"
  - "**/.woodpecker/**"
---
# CI workflows

- CI workflow YAML (only when the task itself is that change — working-discipline.md side-effect-edit ban): third-party actions/orbs/includes pinned to tag or commit SHA, never a moving branch (`@main`); triggers path-filtered to what the job checks; secrets from the CI secret store, never literal in YAML; token permissions least-privilege, declared explicitly.
