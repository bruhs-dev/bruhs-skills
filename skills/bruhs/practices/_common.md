# Shared conventions

Respect local naming, layout, tooling and lockfiles. Prefer domain names and
one owner per invariant. Explain non-obvious constraints, contracts and
workarounds with durable references. Delete narration, commented-out code,
and stale notes. Keep process history, people, line numbers and plan IDs
in commits or PRs. Link deferred work to its ticket.

Apply [engineering principles](engineering-principles.md) for errors,
operational bounds, performance and retained tests. Check actual dependency
behavior per [source guidance](source-ground-truth.md). Prefer existing tools.

## Git Practices

### Commit Messages (Conventional Commits)

Follow the [Conventional Commits](https://www.conventionalcommits.org/) specification:

```
<type>(<scope>): <description>

[optional body]

[optional footer]
```

**Format rules:**
- Type and description are **required**
- Scope is optional but recommended for larger codebases
- Description should be lowercase, imperative mood ("add" not "added" or "adds")
- No period at end of description
- Body provides context on the "why" (wrap at 72 chars)

**Types:**

| Type | Description | Example |
|------|-------------|---------|
| `feat` | New feature | `feat(auth): add OAuth2 login flow` |
| `fix` | Bug fix | `fix(api): handle null response from server` |
| `refactor` | Code restructuring (no behavior change) | `refactor(utils): extract date formatting` |
| `chore` | Maintenance, config, deps | `chore(deps): update effect to 3.15` |
| `docs` | Documentation only | `docs(readme): add setup instructions` |
| `test` | Adding/updating tests | `test(auth): add login edge case coverage` |
| `style` | Formatting, whitespace (no logic change) | `style: fix indentation in config files` |
| `perf` | Performance improvement | `perf(query): add database index for users` |
| `ci` | CI/CD changes | `ci: add automated release workflow` |
| `build` | Build system changes | `build: update webpack config` |

**Breaking changes:**
- Add `!` after type/scope: `feat(api)!: change response format`
- Or add `BREAKING CHANGE:` in footer

### AI Attribution

Append an `Assisted-by:` trailer to commits an agent wrote, per the [kernel coding-assistants convention](https://docs.kernel.org/process/coding-assistants.html). It documents the tool rather than crediting a person, so never add `Co-Authored-By` for the agent.

```
Assisted-by: AGENT_NAME:MODEL_ID [tool ...]
```

- `MODEL_ID` is the model the agent actually ran on, never a CLI or package version: `Assisted-by: Claude:claude-opus-5-5`, `Assisted-by: Codex:gpt-5.6-sol`, not `Codex (codex-cli 0.142.5)`. For a CLI agent, read its configured model (Codex: `model` in `~/.codex/config.toml`).
- The tool list is optional and only for specialized analysis tools (`semgrep`, `coccinelle`), never git or editors.
- `Signed-off-by` stays human-only.

### Branch Names

```
<type>/<ticket-id>-<short-description>

feat/proj-123-user-auth
fix/proj-456-login-redirect
chore/update-dependencies
```

### PR Size

- **Small PRs** are easier to review and less likely to have bugs
- Prefer the smallest coherent change a reviewer can verify.
- If a change is difficult to review in one pass, split it by behavior or explain why
  splitting would make verification harder.
- Any numeric PR-size gate belongs in repository policy with its research or
  review-history receipt.

## Fixtures Build Reachable State

When record B only exists alongside record A in production, B's factory or fixture creates A, scoped the way production scopes it. Specs that need the broken state break it explicitly. Otherwise the first guard written against the invariant turns dozens of unrelated tests red, each one fabricating a state that can't occur.
