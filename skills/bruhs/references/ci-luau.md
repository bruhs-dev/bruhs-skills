**Luau / Rojo projects:**

For Roblox projects scaffolded with Rojo, use this workflow template in place of the TypeScript workflow. It uses Aftman (the Luau toolchain manager) to install `selene`, `stylua`, and `rojo` from `aftman.toml`, then runs lint + format-check + build.

```yaml
name: CI

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

concurrency:
  group: ci-${{ github.workflow }}-${{ github.event_name == 'pull_request' && github.ref || github.sha }}
  cancel-in-progress: true

jobs:
  ci:
    runs-on: blacksmith-2vcpu-ubuntu-2204

    steps:
      - uses: actions/checkout@v4

      - uses: ok-nick/setup-aftman@v0.4.2

      - run: aftman install
      - run: selene src
      - run: stylua --check src
      - run: rojo build default.project.json -o <name>.rbxlx
```

Replace `<name>` with the project name. If the project uses `ubuntu-latest` instead of the Blacksmith runner, use `ubuntu-latest` here too for consistency.

The `concurrency` block cancels a PR's in-progress run when a newer commit is pushed, since a run for a superseded commit proves nothing anyone will merge. Each push to `main` gets its own group (keyed on the commit SHA), so no merged commit's run is cancelled or dropped from the queue. When the project grows beyond one job, put path gates in the job's `if:` condition (or a cheap upstream changes job) rather than in a step after checkout, so skipped work never allocates a runner. See `practices/testing-infrastructure.md` → CI cycle time.
