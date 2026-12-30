# Florque structured graph memory

When the `florque-memory` MCP server or `<project>/.agents/skills/*-memory/scripts/mem` CLI is available:

1. During open-ended research or Q&A, run one `brief_context` (`mem brief "<topic>"`) call to check existing decisions, risks, and `stale_docs` drift warnings in under 350 tokens, and write zero nodes until a decision is agreed or code ships.
2. Save agent-suggested tasks and hypotheses with `status: "proposed"`, and complete shipped tasks in one call with `complete_work_item` (`mem done <id> --head`) or an explicit pull request or document `Deliverable` URI.
3. For existing repositories with Markdown ADRs, specs, or `GLOSSARY.md`, use `mem migrate` (`mem infer-domain --apply` and `mem import`) instead of hand-copying notes; keep `.agents/memory/` strictly plain text JSONL and YAML without binary cache files.
4. Render or operate the terminal board non-blockingly with `tui_render` / `tui_act` (`mem tui --render` and `mem tui --act <op>`), or call `configure_memory_space` when the user asks in plain English to track custom types and rules.
