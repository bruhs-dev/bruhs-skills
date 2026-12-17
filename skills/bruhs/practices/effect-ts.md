# Effect TypeScript

Check the installed Effect version before choosing an API. Keep the
service requirements, success type and domain errors visible. Compose
layers at the application boundary and run the runtime there. Keep
resources scoped and ensure interruption releases them.

- For [services](effect-service-patterns.md) and [layers](effect-layer-patterns.md),
  use the project's service convention, named functions for tracing, typed
  dependencies and test layers. Avoid rebuilding pools per request.
- Use [schema](effect-schema-patterns.md) for parsing and branded IDs and
  [tagged errors](effect-error-patterns.md) for distinct failure modes.
  Recover selectively by tag. Handle absent values explicitly.
- Use validated configuration and [structured observability](effect-observability-patterns.md).
  Batch independent lookups and bound parallelism with capacity evidence.
- Consult [RPC and clustering](effect-rpc-cluster-patterns.md) or
  [Atom](effect-atom-patterns.md) only for those subsystems. For a suspected
  misuse check the corresponding [anti-pattern](effect-anti-patterns.md)
  and confirm its impact in the locked version.
