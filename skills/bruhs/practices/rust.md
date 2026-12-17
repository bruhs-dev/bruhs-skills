# Rust

Follow the workspace edition, MSRV and lint policy. Check public APIs,
feature flags and target platforms before changing types or dependencies.

- Borrow inputs that stay local. Own values that outlive the caller. Check
  cloning, shared ownership and lifetimes against real data flow.
- Preserve typed errors and sources at library boundaries. Reserve panics
  for proven invariants. Use checked conversion and indexing on external
  data. Favor newtypes for domain units and enums for exclusive states.
- Keep blocking work and synchronous locks away from await points.
  Bound concurrent work from actual resource limits. Verify cancellation,
  backpressure and shutdown. Keep connection pools owned by the runtime.
- Verify affected targets with workspace check, clippy and tests. Test the
  public contract. Keep generated code separate from authored changes.

For workspace lints, tooling, module examples or performance consult only
the relevant heading in [Rust examples](../references/rust-examples.md).

For a specific difficult decision choose the applicable practice:
[borrowing](rust-ownership-and-borrowing.md), [errors](rust-error-design.md),
[async](rust-async-patterns.md), [types](rust-type-state-and-newtypes.md),
[Axum](rust-axum-patterns.md), [Leptos](rust-leptos-patterns.md) or
[GPUI](rust-gpui-patterns.md).
