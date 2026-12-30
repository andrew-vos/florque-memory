# Developer guide

Florque Memory (`mem`) is a schema-validated graph memory engine for AI coding agents. It compiles from Blood (`anomalyco/blood` `v0.0.26`) into a single `<1.5 MB` native executable that links only `/usr/lib/libSystem.B.dylib` on macOS (or static `musl` on Linux) and runs without Python, embedded database engines, Node native compilation, or Docker.

The binary packs five subsystems into one file:
1. Pre-write schema and lifecycle validation (`proposed` to `active` to `done` requiring a linked `Deliverable` URI, plus load-time fixpoint checks for circular required links, with zero internal LLM calls).
2. Sharded Git JSONL storage (`.agents/memory/shards/*.jsonl`, with single-file `graph.jsonl` compatibility) paired with a 3-way semantic Git merge driver (`mem merge-driver`) and an out-of-repo XDG binary offset cache (`*.fidx`).
3. Sub-3ms hybrid search and compact context lookup (`mem brief`) combining BM25 with a Porter stemmer, 256-dim subword cosine similarity, Reciprocal Rank Fusion ($k=60$), a degree-damped ($1/\sqrt{\deg(v)}$) 1-hop graph boost, and SHA-256 `stale_docs` drift checks against imported Markdown files.
4. Brownfield repository migration (`mem migrate`, `mem infer-domain`, and `mem import`) that infers domain schemas from source markers and imports `GLOSSARY.md`, ADR files, and architecture specs into typed cards and edges.
5. A universal human and agent terminal board (`mem tui`), a stdio MCP server (`mem mcp`), an OpenAPI 3.1 Actions server (`/openapi.json`), and an immediate-open HTTP/SSE visual app (`mem ui`, plus `ui/desktop_studio/` on native `pkg/ui`).

## 1. Install or migrate an existing repository in 60 seconds

### Option A: `npx` (macOS, Linux, Windows prebuilt binaries)
```sh
npx @florque/memory@latest install -y
```

### Option B: POSIX `curl | sh` installer (local and remote SSH)
```sh
curl -fsSL https://raw.githubusercontent.com/andrew-vos/florque-memory/develop/packaging/install.sh | sh
# Or install + migrate an existing repository + write portable .mcp.json in one shot:
curl -fsSL https://raw.githubusercontent.com/andrew-vos/florque-memory/develop/packaging/install.sh | sh -s -- -y --migrate --mcp
```

See [Remote SSH and Rex workflow guide](./SSH_AND_REX_GUIDE.md) for `mem push-ssh`, `mem rex tui`, `mem remote-ui`, `rex open`, and cross-OS Linux/macOS binary self-healing.

### Option C: One-command brownfield onboarding (`mem migrate`)
If your repository already has `GLOSSARY.md`, `docs/adr/*.md`, `DESIGN.md`, `ARCHITECTURE.md`, `PLAN.md`, `CLAUDE.md`, or `AGENTS.md`, run one command from the repository root:

```sh
mem migrate
```

Running `mem migrate` performs three deterministic steps:
1. Runs `mem install -y` if `.agents/memory/project.yaml` does not exist yet (placing the SHA-256-verified binary at `~/.local/share/memory-engine/bin/<version>/mem`, writing `.agents/skills/<slug>-memory/`, and linking `.claude/skills/<slug>-memory`).
2. Runs `mem infer-domain --apply`, scanning repository extensions and `GLOSSARY.md` headings (recognizing game engines such as Defold `game.project`/`.collection`/`.script`, Godot `project.godot`, Unity, Phaser, and Three.js, as well as backend, frontend, and research projects) to write tailored 30-line `domain.yaml` and `bridges.yaml` schemas.
3. Runs `mem import`, parsing YAML frontmatter, Markdown headings, and ADR `Status:` lines into domain components, `Decision` cards, and `Document` cards, seeding `Component` cards from code manifests and module folders (`Cargo.toml`, `package.json`, `pyproject.toml`, `go.mod`, `package.blood`, `game.project`, `src/*/`, `crates/*/`, `cmd/*/`) even when a repo has few or zero `.md` files, resolving `[label](./path.md)` and `[[wikilink]]` references into typed edges, and stamping each doc card with its relative `uri` and SHA-256 hash for `stale_docs` drift detection.
4. Writes canonical `.agents/skills/<slug>-memory/` (with an OS/arch self-healing `scripts/mem` wrapper), relative `.claude/skills/<slug>-memory` symlink, and portable relative `.mcp.json` so Claude Code, Codex, Antigravity, Pi, OpenCode, and Cursor pick up Florque automatically in both SSH TUI and Desktop Remote-SSH sessions.

You can also run `mem infer-domain [dir]` on its own to preview the inferred YAML before applying `--apply`, or re-run `mem import [dir]` whenever new Markdown ADRs land.

## 2. Build from source (pinned Blood `v0.0.26`)

End users only run the compiled `mem` executable. Contributors building from source use `Makefile` or `mise` to fetch the SHA-256-pinned Blood `v0.0.26` compiler into `.toolchain/` (gitignored):

```sh
# 1. Download and verify pinned Blood v0.0.26 into .toolchain/
make setup          # or: mise run setup

# 2. Run incremental type/ownership checks and dead-code lints
make check
make lint

# 3. Run hermetic MemFs and property-based shrinking tests (native codegen)
make test

# 4. Compile size-optimized LTO single binary -> dist/mem (<1.5 MB)
make build

# 5. Build the native macOS Metal desktop viewer -> dist/Florque Studio.app
make build-desktop
```

## 3. Storage architecture: sharded Git JSONL and out-of-repo XDG cache

Florque keeps zero binary database or cache files inside your repository. `.agents/memory/` contains only human-readable, Git-tracked text files, while the binary token, 256-dim vector, and adjacency index lives outside the repository in the operating system user cache (`$XDG_CACHE_HOME/florque-memory/<xxh64>.fidx`, or `~/Library/Caches/florque-memory/<xxh64>.fidx` on macOS).

```mermaid
flowchart LR
  Agent["Coding Agent (Claude / Codex / Antigravity / Cursor / Pi / OpenCode)"]
  Surface["mem brief / mem tui --act / mem mcp"]
  Engine["Blood OntologyEngine (<1.5 MB native binary)"]
  Shards[".agents/memory/shards/*.jsonl (Git-Tracked Per-Class Shards)"]
  XdgCache["$XDG_CACHE_HOME/florque-memory/*.fidx (Out-of-Repo Offset & Vector Cache)"]
  Studio["mem ui (127.0.0.1:8420 Immediate Map + SSE)"]

  Agent --> Surface --> Engine
  Engine <-->|"Atomic sorted write & 3-way merge"| Shards
  Engine <-->|"Per-shard mtime_ns + size check"| XdgCache
  Shards -.->|"mtime_ns watch -> SSE push"| Studio
```

An initialized repository uses relative paths so Git worktrees and moved folders keep working:

```text
<repo>/
├── .agents/
│   ├── memory/
│   │   ├── project.yaml                   # Relative manifest (`store: ./shards` or `./graph.jsonl`)
│   │   ├── .gitattributes                 # `shards/*.jsonl merge=florque-memory` and `graph.jsonl merge=florque-memory`
│   │   └── shards/                        # Committed deterministic per-class JSONL shards (zero binary files)
│   │       ├── _meta.json                 # Schema version, schema_hash, and project identity
│   │       ├── WorkItem.jsonl             # Sorted by `id` (task edits stay isolated from architecture edits)
│   │       ├── Decision.jsonl             # Sorted by `id`
│   │       ├── Component.jsonl            # Sorted by `id`
│   │       └── _edges.jsonl               # Sorted by `(src, rel, dst)`
│   └── skills/
│       └── <slug>-memory/                 # Canonical Agent Skill
│           ├── SKILL.md
│           ├── references/
│           └── scripts/mem                # Self-healing POSIX wrapper
└── .claude/
    └── skills/
        └── <slug>-memory -> ../../.agents/skills/<slug>-memory
```

Existing single-file `graph.jsonl` stores remain readable and writable directly, and running `mem shard` converts a single `graph.jsonl` file into `.agents/memory/shards/` in place. Because the out-of-repo `.fidx` cache records `(mtime_ns, size)` per shard file, unchanged shards skip re-tokenizing and re-embedding on startup, keeping `mem brief`, `mem context`, and `mem search` under 3 ms even on multi-thousand-node repositories.

## 4. Semantic 3-way Git merges

Sharding isolates edits across classes (`WorkItem.jsonl` vs `Decision.jsonl` vs `Component.jsonl`), and `mem merge-driver` handles concurrent edits within the same shard or single-file `graph.jsonl`. Register the driver once per clone:

```sh
mem git-init
```

When Git merges two branches, `mem merge-driver %O %A %B` merges multivalued lists by 3-way set union `(ours U theirs) \ removed_from_base`, resolves scalar properties per slot by RFC 3339 `updated_at` timestamp, merges `_edges.jsonl` with Observed-Remove Set (OR-Set) rules plus a `part_of` cycle check, and downgrades any node whose combined edits violate a schema rule to `status: "proposed"` with structured warnings so `git merge` finishes cleanly.

## 5. Invisible developer lifecycle (`mem brief`, `mem done`, `mem pending`, `mem approve`)

Day-to-day agent and terminal usage stays compact so exploration never pollutes the graph and shipping code takes one call:

```sh
# 1. Single-call <350-token research lookup (top RRF hits + 1-hop rules/risks + stale_docs drift warnings)
mem brief "payment retry idempotency" --limit 5

# 2. Record a proposed draft (`status=proposed` or `--draft` accepts incomplete leads with non-blocking hints)
mem remember WorkItem -j '{"id":"wi-retry","kind":"task","title":"Harden webhook retries","summary":"Add jittered backoff","status":"proposed"}' --draft

# 3. Inspect and approve pending proposals from the terminal (or pass `--all`)
mem pending
mem approve wi-retry
mem approve --all
mem reject wi-obsolete-idea

# 4. Complete an active task in one call using the current Git HEAD commit as proof
mem done wi-retry --head
# (Auto-creates Deliverable `commit-<sha>` with `uri="commit:<sha>"`, links `produces`, and sets `status="done"`; or pass `--uri https://github.com/org/repo/pull/88`)

# 5. Check for drifted imported Markdown files (`stale_docs`) and verify workspace health
mem doctor --fix
```

During open-ended questions or code exploration, the generated `SKILL.md` instructs agents to run at most one `mem brief "<topic>"` lookup and write zero nodes until a decision is agreed or code ships.

## 6. Zero-command anti-reskin divergence and conversational pivots (`rigidity`, `aspect`, `mem diverge`, `mem pivot`)

Persistent project memory has a classic failure mode during brainstorming: when you ask an agent for 8 options, existing ADRs anchor the model onto your current design and produce 8 shallow CSS or parameter reskins. Florque solves this directly from natural conversation without requiring you to run manual CLI commands:

1. **Decision `rigidity` (`hard | soft | bet`) and `aspect` (`voice | ui | gameplay | arch | ops`)**. During `mem import` and `mem remember`, Florque classifies decisions and guidelines by aspect and rigidity. Writing and tone rules (`aspect: "voice"`) and compatibility or safety invariants (`save_version`, migrations, security) default to `rigidity: "hard"`, while UI layouts, gameplay mechanics, and routine architectural choices default to `rigidity: "soft"` (and newly pivoted experiments start as `rigidity: "bet"`). You can also toggle `soft` and `hard` in one click inside the `Memory map` inspector.
2. **Automatic context masking and orthogonal axes (`diverge_options` / `mem diverge`)**. Generated `SKILL.md`, `AGENTS.md`, and Custom GPT instructions direct every agent to invoke `diverge_options` whenever you ask in normal English or Russian for multiple options, variants, or a fresh start ("give me 8 genuinely different options for our settings UI", "все хуйня, давай по новой"). `mem diverge` keeps `hard` invariants and `voice` rules intact, strips the full rationale of `soft` and `bet` cards in the target aspect down to brief `anti_anchors`, assigns `N` non-overlapping structural mechanism slots across three tiers (Canon Refinement, Orthogonal Mechanism Swaps, and Out-of-Frame Wildcards), and emits a zero-history `blind_subagent_prompt` so subagents brainstorm without codebase anchoring.
3. **One-sentence pivots and undo (`pivot_direction` / `mem pivot`)**. When you reply "scrap the old UI, let's build option #7", the agent calls `pivot_direction` (`mem pivot`). Florque flips conflicting `soft` and `bet` decisions in that aspect to `status: "superseded"` (hiding them from default `mem brief`, `mem search`, `mem context`, and `Memory map` views so retired ADRs never haunt later sessions), creates a new `bet` Decision linked via `supersedes`, and returns a one-line change receipt. Saying "undo pivot" (or running `mem pivot --undo`) restores the parked decisions immediately.

```sh
# Triggered automatically by your agent from plain chat, or callable directly from a terminal:
mem diverge "Give me 8 genuinely different options for our settings UI" -n 8
mem diverge "все хуйня, давай по новой: механика боя" -n 6 --fresh
mem brief "settings layout" --wild --drop ui
mem pivot "Chorded command palette replacing the settings drawer" --aspect ui
mem pivot --undo
```

## 7. Universal human and agent TUI (`mem tui` and `mem rex tui`)

In daily work, ~90% of interactions stay invisible in chat (`mem brief` and `mem done --head`), ~9% use a live `mem tui` split pane inside Rex over SSH to watch progress and approve pending items without leaving the terminal, and ~1% open the HTML map (`mem ui`, `mem remote-ui`, or `mem export-ui --stdout`) for 50+ card architecture zooming or static pull-request snapshots.

`mem tui` renders a zero-C 24-bit Truecolor terminal board (`1 Goals`, `2 Tasks`, `3 Proof`, `4 System & ADRs`) with DEC Mode 2026 synchronized zero-flicker draws, SGR mouse click and scrollwheel support over SSH, 250 ms live shard file-watch auto-sync, and responsive `<108`-column narrow split adaptation:

1. Interactive human TTY mode (engaged automatically when `stdin` and `stdout` are a real terminal and no `--render` or `--act` flag is passed): click cards, filter pills, or `[Approve]` / `[Done HEAD]` buttons with your mouse, or navigate with `h/j/k/l` and arrow keys, `b` to trace downstream blast radius, `a` to approve the selected `proposed` card, `A` to approve all pending cards, `x` to reject a proposal, `d` to mark the selected task `done` from Git `HEAD`, `g` to toggle `soft` and `hard` decision rigidity, `/` to filter, `1-3` to switch views, `r` to reload, and `q` to quit (with `--mobile` rendering a `<= 48`-column stack for phone terminals and chat bubbles). Every TUI action writes directly to `.agents/memory/shards/*.jsonl` with zero servers.
2. Agent-safe non-blocking mode (engaged automatically when `!isatty` or when `--render`, `--act`, or `--keys` is passed): defaults to token-clean `--plain` output on pipes (pass `--ansi` for Truecolor), persists session state in `$XDG_CACHE_HOME/florque-memory/<repo-hash>.tui.json`, prints the board (or `--json`), and exits `0` in ~3 ms so Claude Code, Codex, Antigravity, Cursor, Pi, and OpenCode never hang.

```sh
# Open a live side-by-side TUI split pane in your active Rex session (keeps focus on your agent pane)
mem rex tui
# (Equivalent verified Rex CLI command: rex split -b "$REX_BLOCK" --split=right --ratio 42 --label "Florque TUI" --focus=false -c "$PWD" -- mem tui)

# Interactive terminal session in any local or SSH shell
mem tui

# Non-blocking snapshot and actions for any AI coding agent (also exposed via MCP `rex_open_tui`, `tui_render`, and `tui_act`)
mem tui --render --width 110
mem tui --act select:comp-payment-svc
mem tui --act blast
mem tui --act approve:all
mem tui --act done:wi-retry --json
```

## 8. Implicit ephemeral `mem ui` auto-GC lifecycle, remote SSH HTML access, and OpenAPI endpoints

Running `mem ui` reuses or spawns a single per-workspace ephemeral loopback server (`$XDG_CACHE_HOME/florque-memory/<xxh64>.ui.json` on a dynamic `127.0.0.1:<port>`), opens the immediate four-column `Memory map` (`rex open http://127.0.0.1:<port>/` inside Rex or `open`/`xdg-open` locally), saves every browser edit straight to `.agents/memory/shards/*.jsonl` in real time, and garbage-collects itself automatically (6 seconds after `navigator.sendBeacon('/api/bye')` on tab close, immediately on `POST /api/shutdown` / `Done and close` / `mem ui --stop`, after 90 seconds if no browser connects, or after 10 minutes of missed `/api/heartbeat` mobile idle). Over plain SSH, `mem remote-ui user@host --dir /srv/my-repo` couples the SSH tunnel to remote `_serve-ephemeral` so both local and remote processes exit `0` when you close the tab. Use `mem serve` only when you explicitly want a persistent daemon (such as a hosted ChatGPT Custom GPT container):

```sh
# Ephemeral live-saving UI (auto-tunnels via `rex open` inside Rex; auto-exits 6s after tab close)
mem ui
mem remote-ui user@host --dir /srv/my-repo
mem ui --stop

# Persistent HTTP + OpenAPI server (for hosted ChatGPT Custom GPT containers)
mem serve --port 8420 --token "$MEMORY_API_TOKEN"

# Air-gapped static HTML snapshot + 1-line batch apply
ssh user@host "cd /srv/my-repo && mem export-ui --stdout" > studio-snapshot.html
mem apply "florque apply: approve wi-prop-retry; rigidity dec-ui-sheet=hard; done wi-webhook-dedup=commit:HEAD"
```

| Endpoint | Method | Purpose |
|---|---|---|
| `/` | `GET` | Serves embedded `ui/studio.html` opening directly on `Memory map` + inline `Pending review` drawer (`0` external requests) |
| `/api/ping`, `/api/heartbeat`, `/api/bye`, `/api/shutdown` | `GET` / `POST` | Ephemeral server readiness check, 15s client lease heartbeat, 6s grace tab-close beacon, and immediate clean shutdown |
| `/api/ontology` | `GET` | Active types, fields, links, conditional rules, enums, and bridges |
| `/api/graph` | `GET` | Current nodes, edges, revision hash, `stale_docs` drift flags, and per-node rule checks |
| `/api/context?id=<id>` | `GET` | Containment chain to root, children, inherited `serves` goals, and connected edges |
| `/api/remember` | `POST` | Validated node and link upsert (`proposed` drafts, `active` approvals, `Deliverable` completions) |
| `/api/approve` | `POST` | Status transition helper accepting `{ id, status, deliverable? }` |
| `/api/events` | `GET` | `text/event-stream` emitting `graph_updated` whenever `.agents/memory/shards/*.jsonl` or `graph.jsonl` changes |
| `/openapi.json` | `GET` | Dynamic OpenAPI 3.1.0 specification for ChatGPT Custom GPT Actions |
| `/v1/tools/<tool>` | `POST` | Bearer-authenticated (`Authorization: Bearer <token>`) JSON execution for all graph, `brief_context`, `diverge_options`, `pivot_direction`, `tui_render`, `tui_act`, and `configure_memory_space` tools |

All bundled schemas (`workgraph`, `workgraph_lite`, `architecture`, `family_tree`, `workgraph-architecture`, and the five starter templates) and `ui/studio.html` are compiled directly into `dist/mem`.
