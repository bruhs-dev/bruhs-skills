# Python

Follow the interpreter, package manager and checks pinned in the project.
For a new Python project prefer uv, pyproject.toml, Ruff, ty or strict mypy,
and pytest. Avoid syntax the supported Python version cannot parse.

- Type public contracts. Keep validation at external boundaries. Distinguish
  an omitted field from an explicit null. Use Pydantic for validated inputs
  when already present and simple dataclasses for internal values.
- Preserve causes with domain-specific exceptions. Treat cancellation
  separately from recoverable errors. Keep resource ownership visible via
  context managers.
- In async paths identify blocking calls, per-request client creation,
  accidental serial waits and unbounded fan-out. Share clients within the
  correct event loop and close them on shutdown. Bound independent work
  by measured capacity. Keep cursor or order-dependent operations sequential.
- Exercise public behavior through pytest fixtures and parameterized cases.
  Check failure paths and isolation between cases.

For web routes see [FastAPI](python-fastapi.md) when applicable. For code
samples consult only the relevant heading in [Python examples](../references/python-examples.md)
on tools, types, models, errors, async, testing, layout or performance.
