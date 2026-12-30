# Florque structured graph memory

When the `florque-memory` MCP server or `<project>/.agents/skills/*-memory/scripts/mem` CLI is available:

1. Look up existing context before planning architectural changes, answering continuity questions, or creating new items by calling `search_memory` or `get_context`.
2. Save agent-suggested plans, hypotheses, and unverified claims with `status: "proposed"` so a human can review and approve them.
3. Link a `Deliverable` carrying a commit SHA, pull request URL, or document URI via `produces` before setting any `WorkItem` to `status: "done"`.
4. Call `configure_memory_space` directly whenever a user asks in plain English to track a new subject (such as stories, marketing claims, genealogy, or compliance controls) instead of asking the user to write YAML.
