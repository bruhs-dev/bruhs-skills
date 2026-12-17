**Rust projects:**

Write the lint setup before the first commit, so the rules are enforced from the start:

1. Copy the `[workspace.lints.rust]` / `[workspace.lints.clippy]` block from `references/rust-examples.md` (Pillar 6) into the root `Cargo.toml`. A single crate uses `[lints.rust]` / `[lints.clippy]`. A workspace member adds `[lints] workspace = true`.
2. Write `clippy.toml` at the root with `allow-unwrap-in-tests`, `allow-expect-in-tests` and `allow-panic-in-tests` set to `true`.
3. If cargo-deny was selected, run `cargo deny init`, then set `[licenses] allow` to the licenses the project accepts. A fresh `cargo new` crate has no `license` field, so the license check rejects the project's own crate. Either set `license` in `Cargo.toml` (crates meant for crates.io), or set `publish = false` in `Cargo.toml` and `ignore = true` under `[licenses.private]` in `deny.toml` (apps).
4. Run `cargo clippy --all-targets -- -D warnings` (and `cargo deny check` if selected) once to confirm the scaffold passes its own checks.

```yaml
name: CI

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  ci:
    runs-on: blacksmith-2vcpu-ubuntu-2204

    steps:
      - uses: actions/checkout@v4

      - uses: dtolnay/rust-toolchain@stable
        with:
          components: clippy, rustfmt
      - uses: Swatinem/rust-cache@v2
      - uses: taiki-e/install-action@v2
        with:
          tool: cargo-nextest,cargo-deny,cargo-machete

      - run: cargo fmt --all --check
      - run: cargo clippy --all-targets --all-features --locked -- -D warnings
      - run: cargo nextest run --all-features --workspace --locked --no-tests=warn
      - run: cargo test --doc --all-features --workspace --locked  # libraries only
      - run: cargo deny check
      - run: cargo machete
```

Drop the `install-action` tools and the steps for anything the user didn't select. If nextest wasn't selected, replace both test steps with `cargo test --all-features --workspace --locked`. For a binary-only crate (a CLI or app with no `lib.rs`), drop the `--doc` step: `cargo test --doc` errors with "no library targets found". `--no-tests=warn` keeps a fresh scaffold with no tests yet from failing nextest, which exits with code 4 by default when it finds no tests.
