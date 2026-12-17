# Type-driven design

Use this for contracts, state transitions and external data. Prioritize
observable failures and unsafe boundaries over annotation churn.

- Give public functions precise inputs and outputs. Expose nullability,
  asynchronous work, mutation and failure through project idioms. Keep useful
  local inference. Preserve causes and handle errors at a boundary that can act.
- Parse unknown input once at ingress. Avoid unchecked casts, non-null
  assertions and `any` that defeat validation. Keep trusted internal paths
  simple. When state should be impossible, repair its producer.
- Encode mutually exclusive states as discriminated variants. Exhaust changes
  at consumers. Distinguish interchangeable-looking IDs when confusion would
  cross domains. Pass dependencies explicitly where ownership matters.
- Keep derivations pure where practical. Mark shared inputs read-only and
  confine mutation to its owner. Avoid copying large structures solely to
  satisfy a style preference.
- Verify contracts at public interfaces. Exercise invalid inputs, state
  transitions and observable side effects. Follow the language and framework
  in use before adding wrappers, validation libraries or generic abstractions.
