# Bind Linear

Use detected MCP server names and available methods. Resolve the user’s
named workspace, team and project against live results. With several servers
ask which one unless already specified. Never copy keys or print credentials.

Call the selected server’s `linear_get_teams` including labels, then list
projects for the selected team. Match names to IDs. For claim offer an
existing project, a new authorized project or skipping Linear. For a new
spawn project create its project when requested. Reuse the configured
workspace and project for additions. Confirm ambiguous matches before writes.

Store `integrations.linear` with mcpServer, team, teamName, project,
projectName and labels keyed by feat, fix, chore and refactor. See
[config](config.md) for the format. If skipped, omit the integration on
new projects. Preserve existing bindings unless the user chose to replace
them. A tool failure is not an empty result. Report partial work and reuse
confirmed resources on retries.
