### Step 7: Reconcile Tooling Conflicts

Framework scaffolders install their own default tooling. Reconcile conflicts by removing tools that were superseded by user selections.

**Tool Categories & Mutual Exclusivity:**

| Category | Tools | Notes |
|----------|-------|-------|
| **Linting (JS/TS)** | ESLint, Biome | Only one linter |
| **Formatting (JS/TS)** | Prettier, Biome, dprint | Only one formatter |
| **Linting (Python)** | Ruff, Flake8, Pylint | Only one linter |
| **Formatting (Python)** | Ruff, Black, autopep8 | Only one formatter |
| **Linting (Rust)** | Clippy | Standard, no conflicts |
| **Watch (Rust)** | bacon, cargo-watch | Only one; prefer bacon |
| **Package Manager (JS)** | npm, yarn, pnpm, bun | Only one |
| **Testing (JS/TS)** | Vitest, Jest | Only one unit test runner |
| **Testing (E2E)** | Playwright, Cypress | Can coexist, but usually pick one |
| **Type Checking (Python)** | ty, mypy, pyright, pytype | Can coexist, but usually pick one |

**Reconciliation Logic:**

```javascript
// Define what each tool replaces
const TOOL_SUPERSEDES = {
  // JS/TS
  'biome': ['eslint', 'prettier', 'eslint-config-*', '@eslint/*', 'prettier-*'],
  'dprint': ['prettier', 'prettier-*'],
  'vitest': ['jest', '@jest/*', 'ts-jest', 'babel-jest'],
  'pnpm': ['package-lock.json', 'yarn.lock'],  // Lock files to remove
  'yarn': ['package-lock.json', 'pnpm-lock.yaml'],
  'bun': ['package-lock.json', 'pnpm-lock.yaml', 'yarn.lock'],

  // Python
  'ruff': ['flake8', 'pylint', 'black', 'autopep8', 'isort', 'pyflakes', 'pycodestyle'],
  'ty': ['mypy', 'pyright', 'pytype'],
  'uv': ['pip', 'pipenv', 'poetry'],  // uv replaces these as package manager
}

// Files to remove when tool is superseded
const TOOL_FILES = {
  'eslint': ['.eslintrc', '.eslintrc.js', '.eslintrc.cjs', '.eslintrc.json', '.eslintrc.yml', 'eslint.config.js', 'eslint.config.mjs'],
  'prettier': ['.prettierrc', '.prettierrc.js', '.prettierrc.json', '.prettierrc.yml', 'prettier.config.js', 'prettier.config.mjs'],
  'jest': ['jest.config.js', 'jest.config.ts', 'jest.config.mjs', 'jest.setup.js', 'jest.setup.ts'],
  'flake8': ['.flake8', 'setup.cfg'],  // setup.cfg may have flake8 config
  'black': ['pyproject.toml'],  // Check for [tool.black] section
  'mypy': ['mypy.ini', '.mypy.ini'],  // pyproject.toml may have [tool.mypy]
  'pylint': ['.pylintrc', 'pylintrc'],
}
```

**Execution:**

```bash
# 1. Identify what user selected
selectedTools = userSelections.tooling  # e.g., ['biome', 'vitest']

# 2. For each selected tool, find what it supersedes
for tool in selectedTools:
  superseded = TOOL_SUPERSEDES[tool] || []

  for oldTool in superseded:
    # Remove from package.json dependencies
    # Handles glob patterns like 'eslint-config-*'
    pnpm remove $(pnpm list --json | jq -r '.dependencies | keys[] | select(test("^eslint"))')

    # Remove config files
    for file in TOOL_FILES[oldTool]:
      rm -f $file

# 3. Remove superseded lock files
if selectedPackageManager == 'pnpm':
  rm -f package-lock.json yarn.lock bun.lockb

# 4. Update package.json scripts to use selected tools
# e.g., replace "lint": "eslint ." with "lint": "biome check ."
```

**Script Updates:**

| If Selected | Replace Script | With |
|-------------|---------------|------|
| Biome | `"lint": "eslint ."` | `"lint": "biome check ."` |
| Biome | `"format": "prettier --write ."` | `"format": "biome format --write ."` |
| Biome | `"lint": "next lint"` | `"lint": "biome check ."` |
| Vitest | `"test": "jest"` | `"test": "vitest"` |
| Ruff | `"lint": "flake8"` | `"lint": "ruff check ."` |
| Ruff | `"format": "black ."` | `"format": "ruff format ."` |

**Framework-Specific Handling:**

| Framework | Default Tooling | If Biome Selected |
|-----------|-----------------|-------------------|
| Next.js | eslint, eslint-config-next | Remove both, add `biome.json` with Next.js rules |
| Create React App | eslint (built-in) | Eject or use CRACO to disable |
| Vite | None by default | No conflict |
| Astro | None by default | No conflict |
| TanStack Start | None by default | No conflict |

**Biome Config for Next.js:**

When Biome replaces ESLint in a Next.js project, create `biome.json`:

```json
{
  "$schema": "https://biomejs.dev/schemas/1.9.4/schema.json",
  "organizeImports": { "enabled": true },
  "linter": {
    "enabled": true,
    "rules": {
      "recommended": true,
      "correctness": {
        "useExhaustiveDependencies": "warn",
        "useHookAtTopLevel": "error"
      },
      "a11y": {
        "recommended": true
      }
    }
  },
  "formatter": {
    "enabled": true,
    "indentStyle": "space",
    "indentWidth": 2
  },
  "javascript": {
    "formatter": {
      "quoteStyle": "single",
      "semicolons": "asNeeded"
    }
  }
}
```

This mirrors the key rules from `eslint-config-next` (React hooks, a11y).
