# TypeScript and React

Use the installed framework and version. Match the existing router, data
layer and state ownership. Check locked source before relying on versioned
APIs. See [implementation examples](../references/react-examples.md) only
for Next.js caching, server actions or React forms and optimistic updates.

## Contracts

Follow [type-driven design](type-driven-design.md) at boundaries. Preserve
literal types with `satisfies` or const inference when useful. Parse requests,
search params, form data and third-party responses. Keep secrets server-side.
Authorize mutations on the server and scope object access to the caller's
tenant even when UI controls are hidden.

## Data and rendering

- On the App Router keep server data and rendering on the server by default.
  Put client boundaries at interactive leaves. Pass only safe serializable
  data. Check the actual cache mode and invalidation path. Never share
  personalized results under a public cache key.
- Fetch with the route or established query layer. Batch joins and independent
  requests within capacity. Stream slow regions where supported. Avoid client
  waterfalls, N+1 queries and per-request client construction.
- Derive values during render and handle user actions in event handlers.
  Reserve effects for synchronization with external systems. Clean up
  subscriptions and handle races. Keep shareable filters in the URL.
- For optimistic writes cover failure, rollback and duplicate submissions.
  Check loading, empty, error and stale states. Use stable keys, accessible
  controls and focus handling.
- Measure render and bundle issues before adding memoization or virtualization.
  Size images for the layout, defer heavy optional UI and avoid blocking I/O.
  Check local framework rules before introducing a dependency or directive.
