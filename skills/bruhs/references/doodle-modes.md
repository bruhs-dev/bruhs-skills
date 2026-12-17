## Mode: `pr`

PR-aware diagram. Shows changed files, their modules, edges that were added/removed/preserved.

### Pipeline

```
1. PR detect: arg | current branch | TICKET-ID | URL
2. gh api .../pulls/{n}/files (paginate) → file list with status
3. gh pr diff {n} → patch text for content-aware analysis
4. Group files into modules:
   - Workspace member > layer dir > top-level src/ > extension fallback
5. Parse imports old vs new (rg over use|import|from)
   - "old" via git show <base>:<path>
   - Diff edge sets → added / removed / preserved
6. Build shapes (frames=modules, geo=files, arrows=edges)
   - Colors by file status; arrow style by edge change
7. Call MCP create_diagram → PNG
8. Use the delivery and authorization rules in commands/doodle.md
```

### Defaults
- Output: post as PR comment if a PR is detected, otherwise print path
- Comment format includes legend (added/modified/deleted) in `<details>`

---

## Mode: `module`

Show the internal structure of one module/package and its 1-hop external boundary.

### Pipeline

```
1. Resolve <path> to a module root:
   - workspace member with package.json | Cargo.toml
   - directory containing index.ts | mod.rs | lib.rs
2. List files (rg --files <path> | filter by source extension)
3. Parse intra-module imports (file → file within <path>)
4. Parse extra-module imports (file → external module name) — keep top 10 by count
5. Shapes:
   - Outer frame: <path>
   - Inner geo per file
   - Bound arrows for internal imports
   - "External" frame to the right with the top external dependencies
6. Render
```

### Use cases
- "What's actually inside `packages/store`?"
- "How do files in `bruhs-core/src/models` reference each other?"

---

## Mode: `deps`

Forward dependency graph: starting at `<file>`, walk direct outgoing imports unless
the user supplies `--depth`.

### Pipeline

```
1. Resolve <file> to absolute path
2. Walk imports BFS to depth N
3. Annotate each node with module it belongs to
4. Shapes:
   - Highlight starting file (heavier outline)
   - Color nodes by depth (saturation decreases with distance)
   - Solid arrows for direct imports
5. Render
```

---

## Mode: `dependents`

Reverse: who imports `<file>`?

### Pipeline

```
1. Build a reverse import index over the repo:
   - For TS/JS: rg "from ['\"]<resolved-path-or-alias>" --type ts,tsx,js,jsx
   - For Rust: rg "use\s+<crate-or-path>"
   - For Python: rg "from\s+<module>" or "import\s+<module>"
2. Walk back to depth N
3. Same shape construction as deps mode, arrows reversed
```

### Use cases
- "If I change `auth.rs`, what breaks?"
- "Find every consumer of `useAuth`"

---

## Mode: `compare`

Architecture delta between two arbitrary refs (branches, tags, commits). Like `pr` mode but freed from the PR concept.

### Pipeline

```
1. git diff --name-status <ref1>..<ref2> → file list with status
2. Otherwise identical to pr mode (group, parse old/new imports, render)
```

### Use cases
- `compare main release/v0.5` — what's heading to the next release
- `compare HEAD~10 HEAD` — last 10 commits' architectural impact
- `compare main feat/refactor-auth` — preview of a feature branch

---

## Mode: `map`

Full codebase or subtree map. Coarsest view: every module as a box, edges = aggregated cross-module imports (thicker = more imports).

### Pipeline

```
1. Discover modules:
   - Workspace members from pnpm-workspace.yaml | Cargo.toml [workspace]
   - Else: top-level src/ subdirs as modules
   - If <path> given: use that as the root, modules = its subdirs
2. For each pair (mod_a, mod_b): count imports a→b
3. Shapes:
   - One geo per module, sized by file count
   - Arrows weighted by import count (stroke width)
   - Optional: layer-band coloring if conventional layers detected
4. Render
```

### Use cases
- New collaborator onboarding
- Pre-refactor "what are we working with"

---

## Mode: `freeform`

Natural language → diagram. No source-code introspection. Useful for ad-hoc sketching.

### Pipeline

```
1. Parse the freeform description ("auth flow with refresh tokens", "data flow from upload to S3")
2. Author shape JSON directly (the agent does this — no rg/gh involvement)
3. Render
```

### Use cases
- Sketches for design docs
- Whiteboard alternative when you're already in the terminal
- Cooking up explanations for a teammate
