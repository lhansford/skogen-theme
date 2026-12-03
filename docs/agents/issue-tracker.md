# Issue tracker: Linear

Issues and specs for this repo live as Linear issues in the **Skogen** team (key `SKO`). Use the tools of the `linear` MCP server for all operations.

If the Linear MCP tools aren't available in the session, stop and tell the user to connect the `linear` MCP server. Don't fall back to another tracker.

## Conventions

- **Identify an issue** by its identifier (e.g. `SKO-123`). Always show it wrapped in the issue's Linear URL.
- **Create an issue**: the MCP's create-issue tool, with the team set to `SKO`, a title, and a markdown description.
- **Read an issue**: the MCP's get-issue tool for title, description, state, labels, assignee and parent, then its list-comments tool for the conversation.
- **List issues**: the MCP's list-issues tool, filtered by team `SKO` and by label, state or assignee as needed.
- **Make an issue a sub-issue of a parent**: set the parent issue when creating it, or update the child afterwards to set its parent.
- **Comment on an issue**: the MCP's create-comment tool.
- **Apply / remove labels**: update the issue's labels. Create a missing label with the MCP's create-label tool, scoped to the team.
- **Close**: move the issue to the team's completed state (usually `Done`), after commenting with the reason. Use the canceled state (usually `Canceled`) for work that won't be done.

## When a skill says "publish to the issue tracker"

Create a Linear issue in the `SKO` team.

## When a skill says "fetch the relevant ticket"

Read it as in **Read an issue** above.

## Blocking

Use Linear's native **blocked by** relation where the MCP can set it; it shows in Linear's UI. Where it can't, put a `Blocked by: SKO-12, SKO-14` line at the top of the blocked issue's description. An issue is unblocked when every blocker is in a completed or canceled state.

## Wayfinding operations

Used by `/wayfinder`. The **map** is a single issue with **sub-issues** as tickets.

- **Map**: a single issue labelled `wayfinder:map`, holding the Notes / Decisions-so-far / Fog body in its description.
- **Child ticket**: a sub-issue of the map. Labels: `wayfinder:<type>` (`research`/`prototype`/`grilling`/`task`). Once claimed, the ticket is assigned to the driving dev.
- **Blocking**: as in **Blocking** above.
- **Frontier query**: list the map's sub-issues, keep those not in a completed or canceled state, and drop any with an open blocker or an assignee. First in map order wins.
- **Claim**: assign the ticket to the current user. This is the session's first write.
- **Resolve**: comment the answer, move the ticket to the completed state, then append a context pointer (gist + link) to the map's Decisions-so-far.
