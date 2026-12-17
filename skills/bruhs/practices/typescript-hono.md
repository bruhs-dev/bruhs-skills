# Hono

Match the target runtime. Prefer Web APIs, typed bindings through `c.env`
and typed request variables. Protect secrets. Check runtime-specific
capabilities before using Node modules on an edge target.

- Keep route registration chained where RPC relies on inference. Mount
  resource apps via `.route()` and export the final inferred AppType.
- Validate bodies, parameters and queries at ingress. Keep middleware order
  explicit and ensure protected paths authenticate before handlers run.
  Scope resource access to the authenticated principal.
- Preserve status-specific return types. Map domain failures centrally
  through `onError` without exposing internals or swallowing errors.
- Test via `app.request` with representative bindings. Exercise failure
  paths and check RPC type inference where clients depend on it. Use a
  worker runtime for worker-specific behavior.

For route chains, validation, middleware, RPC, deployment and performance
use the relevant section of [Hono examples](../references/typescript-hono-examples.md).
