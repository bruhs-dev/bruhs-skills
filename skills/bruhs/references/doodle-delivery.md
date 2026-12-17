# Diagram delivery

Check authorization for the destination before writing. Use the actual
rendered file and format. Review for sensitive names before uploading.
Keep a recoverable local file if a step fails.

- For an approved gist, use `gh gist create <file>` with a descriptive name.
  Resolve and verify the raw URL from the returned gist metadata. Don't guess
  it from the local username. If the host rejects the format, report the
  failure and ask before switching hosting or format.
- For PR delivery use `gh pr comment <number> --body-file <file>` with the
  rendered image embedded as Markdown, a mode-specific legend in
  `<details>` and the rerun command. Report the actual comment URL.
- For `--commit`, copy to the configured diagram directory, stage only
  the target path and use a conventional commit. Only push if requested.
  Distinguish a local commit from a successful push.

## Config

Optional in the `bruhs:state` block (in `CLAUDE.md` / `AGENTS.md`):

```jsonc
{
  "doodle": {
    "tldrawMcp": "tldraw",                  // MCP server name
    "defaultUpload": "gist",                // gist | commit | none
    "diagramDir": ".bruhs/diagrams",        // when commit
    "modeDefaults": {
      "pr":      { "upload": "pr-comment" },
      "compare": { "upload": "gist" },
      "map":     { "upload": "commit" }
    }
  }
}
```
