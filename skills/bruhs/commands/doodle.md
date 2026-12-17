---
description: Render architecture as tldraw diagrams — PRs, modules, dependency graphs, before/after comparisons, module maps, freeform. Use when visualizing code structure, explaining a PR's scope, or diagramming dependencies.
---

# doodle - Architecture Visualization

## Invocation

| Form | Mode | Behavior |
|------|------|----------|
| `/bruhs:doodle` | interactive | asks the user to pick a mode |
| `/bruhs:doodle pr [PR# \| TICKET-ID \| URL]` | **pr** | Diagram a PR's changed files + dependency edges |
| `/bruhs:doodle module <path>` | **module** | Internal structure of a module/package |
| `/bruhs:doodle deps <file>` | **deps** | What this file imports (transitive depth N) |
| `/bruhs:doodle dependents <file>` | **dependents** | What imports this file (reverse) |
| `/bruhs:doodle compare <ref1> <ref2>` | **compare** | Architecture delta between two refs |
| `/bruhs:doodle map [path]` | **map** | Full codebase or subtree architecture map |
| `/bruhs:doodle "<freeform>"` | **freeform** | NL prompt → diagram (e.g. "auth flow") |

### Output flags (all modes)

| Flag | Effect |
|------|--------|
| `--out <path>` | Write image to a specific path |
| `--format png\|svg` | Image format (default `png`) |
| `--open` | Open the image after render |
| `--commit` | Commit image into `.bruhs/diagrams/` on current branch |
| `--gist` | Upload to a gist, print URL |
| `--pr-comment [PR#]` | Post into a PR comment (default: current branch's PR) |
| `--no-render` | Stop after generating shape JSON (`/tmp/bruhs-doodle-shapes.json`) |
| `--depth N` | User-chosen edge depth for `deps`/`dependents`; otherwise show direct dependencies |

## Prerequisites

- **For rendering:** an MCP server providing `create_diagram` (or equivalent). Recommended:
  - `bruhs-dev/tldraw-mcp` (recommended) — `claude mcp add --scope user --transport stdio tldraw -- npx -y tldraw-mcp`
  - `bassimeledath/tldraw-render` — `claude mcp add --scope user --transport stdio tldraw -- npx -y tldraw-render` (drop-in alternative)
- **For `pr` / `--pr-comment`:** GitHub CLI (`gh`) authenticated
- **For `--gist`:** `gh` with default scopes
- **For `freeform` mode:** no extra deps — the agent authors shapes directly

## MCP Contract

The single tool `doodle` depends on:

```typescript
{
  name: "create_diagram",
  input: {
    shapes: ShapeJson[],   // tldraw shape array
    format: "png" | "svg", // default "png"
    width?: number,        // canvas width, default 1920
    height?: number,       // canvas height, default 1080
  },
  output: {
    path: string,          // local file path of rendered image
    format: "png" | "svg",
  }
}
```

Some MCPs also expose `tldraw_read_me` (or similar) returning the exact shape spec — call it first if available so the shapes match the renderer's schema.

## Visual Vocabulary (shared across modes)

| Element | Visual |
|---------|--------|
| File / module | Geo box (rectangle), labeled |
| Module group | Frame containing files |
| Layer (e.g., `api`, `db`, `ui`) | tldraw page or labeled frame band |
| Import edge | Solid arrow |
| Re-export edge | Solid arrow, lighter color |
| Cross-module call | Bound arrow with label |
| Added (in diff modes) | Green fill |
| Modified (in diff modes) | Yellow fill |
| Deleted (in diff modes) | Red fill, dashed border |
| Removed edge (in diff modes) | Dashed red arrow |
| Added edge (in diff modes) | Solid green arrow |
| Highlighted focus (`deps`/`dependents`) | Heavier outline, bold label |

Keep it under ~30 nodes by default; collapse beyond that ("see full diagram with `--depth` higher").

---

## Workflow

Ask for the mode if missing. Verify the configured renderer before gathering
data unless `--no-render`. Use only the chosen section of
[mode pipelines](../references/doodle-modes.md). For compare also use the PR
edge algorithm. Build shapes per [shape examples](../references/doodle-shapes.md).
With `--no-render`, save JSON locally and stop before rendering.

### Step 4: Render

```javascript
const { path, format } = mcp__tldraw__create_diagram({
  shapes,
  format: opts.format || "png",
  width: 1920,
  height: 1080,
});
```

## Output

Explicit flags win over configured mode and delivery defaults. Default to
a local path except for PR mode, which defaults to a gist and PR comment
with a legend, subject to authorization.
Use [delivery and config](../references/doodle-delivery.md) for requested
hosting, comments or commits. Confirm external writes unless already authorized.
Do not change destination or push on a local-only request. Honor `--open`.
Report the mode, nodes, edges, simplifications and actual path or URL.

## Edge Cases

- **PR / compare exceeds the renderer or readable-canvas budget** — collapse to
  module-level only and report what was omitted. Derive the budget from renderer
  errors, output dimensions, or an explicit user setting.
- **`map` of a large monorepo** — rank modules by relevance to the requested scope;
  group the remainder as "other" only when the full render fails its readability or
  renderer tripwire.
- **Renamed files** — render as one box with both names, label the arrow with the rename
- **Cross-repo PRs (forks)** — `gh pr view` resolves the head repo automatically
- **Cyclic dependencies** — render as bidirectional arrows; tldraw auto-routes
- **No detectable imports** — fall back to "files only" diagram with no edges and a note
- **Diff cannot be rendered readably in `pr`/`compare`** — render headline modules
  and edges, state the simplification, and offer `--full`.

---

## Failure modes

| Error | Action |
|-------|--------|
| MCP not installed | Print install command, abort |
| `gh` not authenticated | Print `gh auth login` hint, abort (only for modes that need it) |
| PR not found (in `pr` mode) | Confirm PR# / Linear ID, abort |
| Diagram render failed | Save shape JSON to `/tmp/bruhs-doodle-shapes.json`, print path, abort |
| Gist creation failed | Ask before changing delivery mode; otherwise save locally, report the failure, and print the recoverable path |
| Comment post failed | Print the gist URL so user can paste manually |
| Module path doesn't exist (in `module`/`map`) | List candidate paths from the workspace, abort |
