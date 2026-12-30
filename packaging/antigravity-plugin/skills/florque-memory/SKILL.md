---
name: florque-memory
description: Query and update schema-validated project and domain graph memory via the Florque Memory (mem) MCP server or CLI locally, over SSH, and inside Rex. Run compact brief lookups, migrate brownfield code and Markdown repos, complete tasks from Git HEAD, open or drive the live Truecolor terminal UI (mem tui / mem rex tui), and open remote HTML maps.
---

# Florque memory workflow

Florque Memory stores project plans (`WorkItem`, `Goal`, `Deliverable`, `Signal`, `Document`) and domain records (`Component`, `Finding`, `Decision`, or custom types) in sharded Git JSONL files (`.agents/memory/shards/*.jsonl` or `graph.jsonl`) indexed by an out-of-repo XDG `.fidx` cache with zero binary cache files inside the repository. The relative POSIX wrapper `./.agents/skills/*-memory/scripts/mem` auto-heals across macOS and Linux (`x86_64` and `arm64`) over SSH, and `.mcp.json` wires stdio MCP automatically.

## 1. Invisible research lookup (`mem brief`, 90% of daily work)

During open-ended exploration, debugging, or Q&A, run at most one compact lookup and write zero nodes until a decision is agreed or code ships:

1. Call `brief_context(topic="<topic>", limit=5)` (or `mem brief "<topic>"`) to retrieve top hybrid search hits, their 1-hop governing decisions and risks, and any `stale_docs` warnings in under 350 tokens.
2. When inspecting a specific card in detail, call `get_context(id="<node-id>")` (or `mem context <node-id>`). If `stale_docs` reports that an imported `.md` file drifted on disk, re-read that Markdown file and run `mem import` to refresh its SHA-256 hash.

## 2. Low-ceremony drafts, approvals, and 1-call Git completion

1. Save agent-suggested tasks, hypotheses, or unverified risks with `status: "proposed"` (`remember_entity`, `remember_batch`, or `mem remember ... --draft`) so a human can review them via `mem pending` and `mem approve [<id> | --all]` (or `approve_pending`).
2. When code ships on a Git commit, complete the active task in one call with `complete_work_item(id="<task-id>", head=true)` (or `mem done <task-id> --head`), which links a `Deliverable` for the current `.git/HEAD` commit SHA and sets `status: "done"`.
3. For existing repositories (both documented repos with `GLOSSARY.md` / `docs/adr/*.md` and code-heavy repos with `Cargo.toml`, `package.json`, `pyproject.toml`, `go.mod`, `package.blood`, `game.project`, or `src/*/`), run `mem migrate .` to infer domain types, seed discovered modules and docs, and write `.mcp.json`.

## 3. Live Rex split-pane TUI (9%) and local/remote HTML map (1%)

Choose the visual surface that matches the moment:

1. **Live TUI split pane in Rex (`mem rex tui` / `rex_open_tui`)**: When `$REX_BLOCK` is set and the user wants a live dashboard beside your terminal over SSH or locally, run `mem rex tui` (which executes `rex split -b "$REX_BLOCK" --split=right --ratio 42 --label "Florque TUI" --focus=false -c "$PWD" -- mem tui`) to open the 24-bit Truecolor, mouse-enabled, 250 ms live-syncing TUI without stealing focus.
2. **Inline non-blocking agent TUI (`mem tui --render` / `--act`)**: To display or drive the board directly inside chat without hanging on TTY input, run `mem tui --render --width 110` (or `tui_render`) and `mem tui --act <op>` (`select:<id>`, `move:up|down|left|right`, `blast`, `filter:<query>`, `clear`, `approve:<id>|all`, `done:<id>`, or `tui_act`).
3. **HTML visual map locally or over SSH (`mem ui` / `mem remote-ui` / `mem rex ui`)**: For 50+ card architecture zooming, visual template editing, or static PR snapshots, run `mem ui` locally, `mem rex ui` (or `mem export-ui --out /tmp/map.html && rex open /tmp/map.html`) inside a Rex SSH session, `mem remote-ui user@host --dir /path` from a laptop, or `ssh user@host "cd /path && mem export-ui --stdout" > map.html`.
