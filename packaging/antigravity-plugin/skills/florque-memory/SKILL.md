---
name: florque-memory
description: Query and update schema-validated project and domain graph memory via the Florque Memory (mem) MCP server or CLI. Run compact brief lookups, migrate brownfield Markdown docs, complete tasks from Git HEAD, drive the non-blocking terminal UI (mem tui), and configure custom memory spaces.
---

# Florque memory workflow

Florque Memory stores project plans (`WorkItem`, `Goal`, `Deliverable`, `Signal`, `Document`) and domain records (`Component`, `Finding`, `Decision`, or custom types) in sharded Git JSONL files (`.agents/memory/shards/*.jsonl` or `graph.jsonl`) indexed by an out-of-repo XDG `.fidx` cache with zero binary cache files inside the repository.

## 1. Invisible research lookup (`mem brief`)

During open-ended exploration, debugging, or Q&A, run at most one compact lookup and write zero nodes until a decision is agreed or code ships:

1. Call `brief_context(topic="<topic>", limit=5)` (or `mem brief "<topic>"`) to retrieve top hybrid search hits, their 1-hop governing decisions and risks, and any `stale_docs` warnings in under 350 tokens.
2. When inspecting a specific card in detail, call `get_context(id="<node-id>")` (or `mem context <node-id>`). If `stale_docs` reports that an imported `.md` file drifted on disk, re-read that Markdown file and run `mem import` to refresh its SHA-256 hash.

## 2. Low-ceremony drafts, approvals, and 1-call Git completion

1. Save agent-suggested tasks, hypotheses, or unverified risks with `status: "proposed"` (`remember_entity`, `remember_batch`, or `mem remember ... --draft`) so a human can review them via `mem pending` and `mem approve [<id> | --all]` (or `approve_pending`).
2. When code ships on a Git commit, complete the active task in one call with `complete_work_item(id="<task-id>", head=true)` (or `mem done <task-id> --head`), which links a `Deliverable` for the current `.git/HEAD` commit SHA and sets `status: "done"`.
3. For brownfield repositories with existing `GLOSSARY.md`, `docs/adr/*.md`, `DESIGN.md`, or `ARCHITECTURE.md` files, run `mem migrate` (or `mem infer-domain --apply` followed by `mem import`) to infer domain types and import Markdown links into graph cards and edges.

## 3. Universal non-blocking TUI (`mem tui`) and visual map (`mem ui`)

You can display and operate the four-column terminal board directly in chat without hanging on TTY input:

1. Run `mem tui --render --width 110` (or call `tui_render`) to print the four-column Unicode board (`Goals | Tasks | Proof | System & Decisions`) with pending counts and selected-card context, exiting `0` in ~3 ms.
2. Drive interactions non-blockingly with `mem tui --act <op>` (or `tui_act`), supporting `select:<id>`, `move:up|down|left|right`, `blast`, `filter:<query>`, `clear`, `approve:<id>|all`, and `done:<id>`.
3. Users who prefer a browser or native GPU window can run `mem ui` (`http://127.0.0.1:8420/`) or open `Florque Studio.app`, both of which open immediately onto the four-column `Memory map` and inline `Pending review` drawer.
