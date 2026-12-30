---
name: florque-memory
description: Query and update schema-validated project and domain graph memory via the Florque Memory (mem) MCP server or CLI locally, over SSH, and inside Rex. Trigger zero-command anti-reskin option generation (diverge_options), conversational direction pivots (pivot_direction), compact brief lookups, brownfield migration, and live Truecolor TUI views.
---

# Florque memory workflow

Florque Memory stores project plans (`WorkItem`, `Goal`, `Deliverable`, `Signal`, `Document`) and domain records (`Component`, `Finding`, `Decision`, or custom types) in sharded Git JSONL files (`.agents/memory/shards/*.jsonl` or `graph.jsonl`) indexed by an out-of-repo XDG `.fidx` cache with zero binary cache files inside the repository. Decisions and guidelines carry `rigidity` (`hard`, `soft`, or `bet`) and `aspect` (`voice`, `ui`, `gameplay`, `arch`, or `ops`), and `status: "superseded"` decisions stay hidden from default queries so retired ideas never anchor future turns.

## 0. Human override, anti-reskin options, and conversational pivots

Users should never have to type a CLI command to break out of prior decisions or avoid repetitive reskins:

1. Live user requests always outrank `soft` and `bet` decisions. Never reject a user's request by quoting an old `soft` ADR; warn once only when a `hard` invariant (such as save-file compatibility, security, or data integrity) is at risk, and keep `aspect: "voice"` hard copywriting rules active across every brainstorm.
2. When the user asks in plain conversation for multiple options, variants, redesigns, or fresh ideas (for example "give me 8 options for our settings UI", "what else could combat feel like", "все хуйня, давай по новой", or "start from scratch"), call `diverge_options(prompt="<user words>", count=<N>)` (or `mem diverge "<user words>" -n <N>`) before generating ideas. `diverge_options` masks `soft` and `bet` rationales into short `anti_anchors` and assigns each slot a distinct structural mechanism axis across Canon Refinement, Orthogonal Mechanism Swaps, and Out-of-Frame Wildcards. If your harness supports subagents, pass the returned `blind_subagent_prompt` to a fresh subagent so codebase history cannot pull options back into CSS or theme reskins. Before replying, verify no two options share the same primary control loop or spatial structure.
3. When the user selects a new frame-breaking option ("scrap the old UI, let's build option #7"), call `pivot_direction(chosen="<option summary>")` (or `mem pivot "<option summary>"`) automatically. It marks conflicting `soft` and `bet` decisions in that aspect as `superseded`, records the new `bet` decision, and returns a short change receipt. If the user says "undo pivot", call `pivot_direction(undo=true)` (`mem pivot --undo`) to restore the parked decisions.

## 1. Invisible research lookup (`mem brief`, 90% of daily work)

During open-ended exploration, debugging, or Q&A, run at most one compact lookup and write zero nodes until a decision is agreed or code ships:

1. Call `brief_context(topic="<topic>", limit=5)` (or `mem brief "<topic>"`, adding `--wild` when exploring outside current `soft` conventions) to retrieve top hybrid search hits, their 1-hop governing decisions and risks, and any `stale_docs` warnings in under 350 tokens.
2. When inspecting a specific card in detail, call `get_context(id="<node-id>")` (or `mem context <node-id>`). If `stale_docs` reports that an imported `.md` file drifted on disk, re-read that Markdown file and run `mem import` to refresh its SHA-256 hash.

## 2. Low-ceremony drafts, approvals, and 1-call Git completion

1. Save agent-suggested tasks, hypotheses, or unverified risks with `status: "proposed"` (`remember_entity`, `remember_batch`, or `mem remember ... --draft`) so a human can review them via `mem pending` and `mem approve [<id> | --all]` (or `approve_pending`).
2. When code ships on a Git commit, complete the active task in one call with `complete_work_item(id="<task-id>", head=true)` (or `mem done <task-id> --head`), which links a `Deliverable` for the current `.git/HEAD` commit SHA and sets `status: "done"`.
3. For existing repositories (both documented repos with `GLOSSARY.md` / `docs/adr/*.md` and code-heavy repos with `Cargo.toml`, `package.json`, `pyproject.toml`, `go.mod`, `package.blood`, `game.project`, or `src/*/`), run `mem migrate .` to infer domain types, auto-classify `aspect` and `rigidity`, seed discovered modules and docs, and write `.mcp.json`.

## 3. Live Rex split-pane TUI (9%) and local or remote HTML map (1%)

Choose the visual surface that matches the moment:

1. Inside Rex (`$REX_BLOCK` set), run `mem rex tui` (or `rex_open_tui`, executing `rex split -b "$REX_BLOCK" --split=right --ratio 42 --label "Florque TUI" --focus=false -c "$PWD" -- mem tui`) to open the 24-bit Truecolor, mouse-enabled, 250 ms live-syncing TUI beside your terminal without stealing focus.
2. To display or operate the board inline in chat or a terminal with direct disk persistence and zero servers, run `mem tui --render --width 110` (or `mem tui --mobile --render` at `<= 48` columns for phone screens, `tui_render`) and `mem tui --act <op>` (`approve:<id>|all`, `reject:<id>`, `done:<id>`, `rigidity:<id>:hard|soft`, `blast`, `filter:<q>`, or `tui_act`).
3. For browser review on phone or desktop with automatic disk saving and zero leftover processes, run `mem ui` (or `mem remote-ui user@host --dir /path` over plain SSH). `mem ui` transparently reuses or spawns an ephemeral loopback server (`127.0.0.1:<free_port>`), tunnels to the phone or desktop browser via `rex open http://127.0.0.1:<port>/` inside Rex, saves every click directly to `.agents/memory/shards/`, and shuts itself down automatically 6 seconds after the browser tab closes (or on `Done and close`). For air-gapped static `mem export-ui` files, run `mem apply "<pasted line>"` (`apply_review_patch`) if the user pastes a `florque apply:` line; on GitHub mobile, `.agents/memory/OVERVIEW.md` renders the Mermaid map directly.
