# Shared roles and per-tool role records

Each tool (VS Code, kitty, Ghostty, Zed) has its own role record that lists every role the tool has. Each role takes a palette color or a shared role. A shared role holds a purpose that more than one tool has, so one change applies to every tool that refers to it. A role groups all of a tool's keys that serve the same purpose, so there is not one role per key.

## Considered options

- **One role record for all tools** (the layout before this ADR): with Zed's few hundred UI keys, the record would mix many Zed-only purposes with shared ones, and it would not be clear which tool uses which role.
- **Per-tool records only, no shared roles**: a change to a shared purpose, such as the active tab background, would need an edit in each tool's record.
