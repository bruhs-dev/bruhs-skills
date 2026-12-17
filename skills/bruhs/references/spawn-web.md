**If shadcn/ui was selected, initialize it via the shadcn skill / current CLI — do NOT hard-code flags:**

The shadcn CLI's init flags change between releases (e.g. `--style base-mira --base-color neutral` has since become `--preset mira`), so never assume flag names from this document.

1. If a `shadcn` skill or MCP server is available, use it for up-to-date init/add guidance and let it drive the commands.
2. Otherwise, discover the current flags first:

```bash
pnpm dlx shadcn@latest init --help
```

3. Then run init from the app directory (e.g. `apps/web` in a monorepo), non-interactively, using whatever current flags express these defaults: **mira** preset, CSS variables enabled. For example, as of shadcn 4.x:

```bash
cd apps/web && pnpm dlx shadcn@latest init --preset mira --css-variables --no-monorepo -y
```

Gotcha: `init` fails without a `@/*` import alias — if the scaffolder didn't create one, add `"baseUrl": "."` and `"paths": { "@/*": ["./*"] }` to the app's `tsconfig.json` first.

The `mira` preset provides a clean, modern aesthetic. If user wants a different preset, they can specify via "Other" in the styling selection.

**If auth.md (Agent Access) was selected, expose the manifest at an unauthenticated path:**

The manifest is a static Markdown file an app serves so AI agents can discover its registration flows. Drop it at `/auth.md` (or `/.well-known/auth.md`) — it layers on top of the chosen auth provider, it does not replace it.

| Framework | Where the manifest lives |
|-----------|--------------------------|
| Next.js (App Router) | `app/auth.md/route.ts` returning `text/markdown`, or a static `public/.well-known/auth.md` |
| Hono | `app.get('/auth.md', (c) => c.text(MANIFEST, 200, { 'Content-Type': 'text/markdown' }))` |
| Astro | `src/pages/auth.md.ts` endpoint, or `public/auth.md` |
| FastAPI | `@app.get('/auth.md')` returning `PlainTextResponse(MANIFEST, media_type='text/markdown')` |

```ts
// Next.js — app/auth.md/route.ts
export function GET() {
  return new Response(MANIFEST, {
    headers: { "Content-Type": "text/markdown; charset=utf-8" },
  })
}
```

Keep the manifest's declared flows/scopes in sync with what the backend enforces, and issue agents scoped, revocable credentials — not the broad session a human browser gets. Protocol + manifest format: github.com/workos/auth.md (early access via WorkOS AuthKit: authmd@workos.com).
