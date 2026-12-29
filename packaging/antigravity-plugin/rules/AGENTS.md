# Florque Structured Graph Memory

When the `florque-memory` MCP server (or `<project>/.agents/skills/*-memory/scripts/mem`) is active:

1. **Recall Before Guessing**: Before planning architectural changes, answering continuity questions, or creating new work items, run `search_memory` or `get_context` to inspect existing goals, components, findings, decisions, and pending proposals.
2. **Quarantine Unconfirmed Proposals**: Record agent-suggested plans, hypotheses, or unverified claims with `status: "proposed"` so humans can review and approve them cleanly.
3. **Proof-of-Work on Completion**: Never mark a `WorkItem` `status: "done"` without first recording and linking its `Deliverable` (commit SHA, pull request URL, or artifact path) via `produces`.
4. **Zero-YAML Schema Setup**: When a user asks in plain English to track a new domain (such as stories, marketing claims, genealogy, or compliance controls), call `configure_memory_space` instead of asking the user to edit YAML files.
