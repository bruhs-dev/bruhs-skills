# FastAPI

Use [Python conventions](python.md) and check installed FastAPI, Pydantic
and database versions. Focus on the boundary the feature touches.

- Mount resource routers. Share typed dependencies for authentication,
  tenant scoping and request-scoped sessions. Keep service errors independent
  of HTTP and translate them once at the API boundary.
- Keep writable fields and response data explicit. Test unexpected input,
  unauthorized access, cross-tenant object IDs and response redaction.
  Restrict CORS to intended callers. Use typed settings without logging secrets.
- Scope DB transactions to the operation. Parameterize SQL. Use eager loading
  where relationships would issue N+1 queries. Avoid implicit lazy I/O or
  sharing one mutable session across concurrent tasks.
- Own pooled clients in application lifespan. Use nonblocking libraries on
  the event loop. Use durable queues for jobs that must finish. Include
  request context in failures. Test actual dependency wiring and lifespan.

For patterns on routers, schemas, DI, SQLAlchemy, error handling, settings,
jobs, tests or observability select the matching heading in
[FastAPI examples](../references/python-fastapi-examples.md).
