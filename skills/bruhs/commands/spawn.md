---
description: Scaffold a new project or add an app or package to an existing workspace with stack-specific tooling, CI and optional Linear setup.
---

# spawn

`/bruhs:spawn [name]`. Paths start at `<SKILL_DIR>`, the parent of `commands/`.
Use pre-answered choices. Ask only for unresolved decisions relevant to
this project. Preserve existing work and stop before overwriting a target.

## 1–2. Choose the target

Inspect the repository, including turbo.json, pnpm-workspace.yaml, package
workspaces, nx.json and Cargo workspace markers. In an existing monorepo
offer a new app, new package or separate project. Read its current state
via `python3 <SKILL_DIR>/scripts/read_bruhs_block.py --kind state --root .`.
For a new project choose a single package or monorepo. Resolve name, type,
language and framework, then applicable additions from the
[stack matrix](../references/spawn-stack.md). Include Rust frameworks
Axum for APIs, Leptos for web and GPUI for desktop where applicable.

For AI/ML and API projects that execute generated or untrusted code, discuss
sandboxing including Daytona. Record the selected provider under
`stack.sandboxing` and keep that execution isolated. Offer GPU, networking,
agent access, observability, testing and CI only where relevant.

## 3–5. Optional Linear setup

Detect servers via `python3 <SKILL_DIR>/scripts/detect_mcp_servers.py --root .`.
Skip when declined or absent. For requested integration follow
[Linear setup](../references/linear-setup.md). When authorized, create
initial project setup, CI/CD and core dependency tickets for a new project.
For additions create only the relevant setup ticket in the existing project.
Track created IDs even if scaffolding fails.

## 6–7. Scaffold and reconcile

Use pnpm for TypeScript. Run the matching CLI from the parent directory.
In a workspace substitute `apps/<name>` or `packages/<name>` from the root,
extend explicit workspace lists and adjust build tasks if needed.

| Framework | CLI Command |
|-----------|-------------|
| Turborepo | `pnpm create turbo@latest <name>` |
| Next.js | `pnpm create next-app@latest <name>` |
| TanStack Start | `pnpm create @tanstack/router@latest <name>` |
| Astro | `pnpm create astro@latest <name>` |
| Tauri | `pnpm create tauri-app@latest <name>` |
| Electron | `pnpm create electron-app@latest <name>` |
| Expo | `pnpm create expo-app@latest <name>` |
| Hono | `pnpm create hono@latest <name>` |
| FastAPI | `uv init <name> && cd <name> && uv add fastapi` |
| Rojo | `rojo init <name>` |
| cargo | `cargo new <name>` |
| uv | `uv init <name>` |

For Rust framework projects use cargo and the selected framework’s
practice. For shadcn or auth.md follow [web setup](../references/spawn-web.md).
Reconcile newly generated conflicting defaults with selected tools via
[tooling](../references/spawn-tooling.md). Preserve unrelated workspace
configuration. If a CLI is unavailable report the failing command and what
remains. Continue only independent requested steps in a confirmed target.

## 8–9. Project files

Use [config](../references/config.md) and [sync](../references/sync.md).
Record structure, language, framework, relevant stack additions using
the selected names, including arrays for tooling, testing, sandboxing,
networking, agentAccess and gpu. Keep installed MCPs and skills under
top-level tooling. Omit unconfigured Linear. For additions merge into
existing state, union arrays including frameworks (retain any singular
framework), and preserve database, auth, custom fields and integration IDs.
Recommend relevant available skills via find-skills or the catalog. Ask
before installing anything beyond the requested stack.

## 10. CI and handoff

Use the matching GitHub Actions template for [TypeScript](../references/ci-typescript.md),
[Rust](../references/ci-rust.md) or [Luau/Rojo](../references/ci-luau.md).
For Python use the selected uv, Ruff, type checker and pytest commands.
Adapt to actual runner availability and base branch. Preserve existing
workflows and use Blacksmith only where configured. Run available build,
lint, type and test checks. Summarize created files, tickets, commands,
verified results and any missing setup.
