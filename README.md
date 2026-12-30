# florque-memory

Every new AI chat starts with a blank slate. Your assistant forgets project goals, earlier architecture decisions, and which tasks depend on which components. `florque-memory` gives AI assistants and humans a shared, rule-checked project graph stored in your repository as sharded Git JSONL files and shipped as one `1.29 MB` executable (`mem`). It runs on macOS and Linux without Python, Docker, or a cloud account.

## Get started in 30 seconds

### 1. Install the mem binary

If you use Claude Desktop without a terminal, double-click `Florque-Memory.mcpb` in [`packaging/mcpb/`](packaging/mcpb/). If you use Google Antigravity, install the plugin in [`packaging/antigravity-plugin/`](packaging/antigravity-plugin/).

On macOS or Linux, you can install the standalone `mem` binary from a terminal with one command:

```sh
curl -fsSL https://raw.githubusercontent.com/Florque/florque-memory/exp/blood-rewrite/packaging/install.sh | sh -s -- -y
```

If you already have Node.js installed, `npx @florque/memory install -y` downloads the matching platform binary and sets up your folder in one step.

### 2. Initialize a new or existing repository

In a brand-new project folder (a codebase, novel draft, marketing launch, family history, or compliance audit), run:

```sh
mem install -y
```

In an existing repository that already has `GLOSSARY.md`, ADRs, `DESIGN.md`, `ARCHITECTURE.md`, or `PLAN.md`, run one command to infer a tailored domain schema and import your Markdown notes:

```sh
mem migrate
```

Both commands create sharded Git JSONL files under `.agents/memory/shards/` (`_meta.json`, `<ClassName>.jsonl`, and `_edges.jsonl`) and link a generated skill so Claude Code, Codex, Antigravity, Cursor, Pi, and OpenCode read and update project memory automatically. Search indexes live outside your repository in your OS user cache (`$XDG_CACHE_HOME/florque-memory/` or `~/Library/Caches/florque-memory/`), keeping `git status` clean. To connect ChatGPT Custom GPTs, run `mem serve --port 8420` and import `http://127.0.0.1:8420/openapi.json` into Custom GPT Actions.

### 3. Chat with your AI and review changes visually or in the terminal

Most day-to-day work stays inside your normal AI chat or terminal. Coding agents run `mem brief "<topic>"` for compact `<350`-token briefings before editing unfamiliar modules, save new ideas as drafts, and close finished work with `mem done <id> --head`.

Whenever you want to inspect connections or approve AI drafts in a browser, open the built-in visual app:

```sh
mem ui
```

Running `mem ui` starts a local server at `http://127.0.0.1:8420` and opens directly onto the interactive four-column memory map at millisecond zero, with an inline collapsible `Pending review` drawer right beside the map and an optional `? Tour` button in the header:

| Tab | What you can do there |
|---|---|
| `1. Memory map` | Browse the stationary four-column card map (Goals, Tasks and work, Proof shipped, System and decisions), trace what breaks if a card changes, and approve drafts in the inline `Pending review` sidebar. |
| `2. Review inbox` | Filter all AI-suggested drafts, approve or discard items in one click, and attach Git `HEAD` proof to complete active tasks. |
| `3. What to track` | Switch between five starter templates or customize card types, fields, links, and rules visually. |
| `4. Start and install` | Copy setup commands and starter prompts for Claude, Cursor, Antigravity, Codex, Pi, OpenCode, or ChatGPT. |

If you prefer staying in the terminal, run `mem tui`. Humans get an interactive keyboard board (`h/j/k/l` to move, `b` to trace impact, `a` / `A` to approve drafts, `d` to mark done from Git `HEAD`, `/` to filter, `q` to quit). When invoked by any coding agent (`!isatty` or `--render` / `--act <op>`), `mem tui` switches automatically to non-blocking snapshots so agent tool calls never hang.

For step-by-step setup screenshots and non-coding examples, read the [non-technical quickstart](docs/QUICKSTART_NON_TECHNICAL.md) and the [template cookbook](docs/SCHEMA_COOKBOOK.md). To compile from source, open the native macOS Metal desktop app (`Florque Studio.app`), run the HTML server, or render the `bloodshot` demo video (`video/florque-memory-demo.mp4`), follow the [build, run, and verification guide](docs/BUILD_AND_RUN_GUIDE.md) or open the offline [engineering blueprint](docs/BLUEPRINT.html).

## Why use a checked graph instead of Markdown notes

A folder of `.md` files grows contradictory over time, and relationships between tasks, decisions, and systems stay buried inside paragraphs.

![Six Markdown files on the left, the same items connected as a graph on the right](docs/img/plain-vs-graph.svg)

In `florque-memory`, each card has a defined type (such as `Goal`, `WorkItem`, `Deliverable`, `Document`, `Component`, `Decision`, `Character`, or `Claim`) and named links (such as `serves`, `targets`, `addresses`, or `backed_by`). Three built-in checks keep agents and docs aligned:

1. New AI suggestions can be saved with `--draft` in `proposed` status. They wait in your review inbox or `mem pending` queue with clear warnings instead of mixing unverified ideas into active project truth.
2. The engine blocks any attempt to mark a task `done` until it links a `Deliverable` card carrying a commit SHA, pull request URL, document path, or artifact link (`mem done <id> --head` wires the current Git commit in one call).
3. Cards imported with `mem import` or `mem migrate` record the source Markdown file's SHA-256 digest and surface `stale_docs` warnings in `brief`, `context`, and `doctor` whenever the file changes on disk.

## Developer reference

`mem` is compiled ahead of time in Blood `v0.0.26` (`--opt z --lto full`) into a `1,351,488-byte` (`1.29 MB`) native Mach-O binary on macOS (linking only `/usr/lib/libSystem.B.dylib`) or a static `musl` ELF binary on Linux. Cold CLI validation completes in `3.18 ms`, which is 46x faster than the Python `.venv` baseline. Full details live in the [developer guide](docs/DEVELOPER_GUIDE.md) and the [Blood architecture and benchmark report](BLOOD_COMPARISON.md).

### Common CLI commands

```sh
# Onboarding and brownfield migration
mem install -y --preset software_architecture   # Create .agents/memory/shards/ and .agents/.claude skill links
mem migrate                                     # Infer domain schema from repo signals and import Markdown/ADRs
mem infer-domain --apply                        # Detect game, service, or knowledge domain and write domain.yaml
mem import                                      # Import GLOSSARY.md, ADRs, DESIGN.md, and [[WikiLinks]] with SHA-256 stamps
mem doctor --fix                                # Check and repair workspace files, locks, skills, and stale_docs

# Visual browser app, universal terminal board, and MCP server
mem ui --port 8420                              # Start the immediate-open visual web app, SSE stream, and OpenAPI 3.1 server
mem tui                                         # Interactive TTY board for humans (auto non-blocking when piped)
mem tui --render --width 110                    # Non-blocking 4-column terminal snapshot for coding agents
mem tui --act approve:all                       # Stateful non-blocking TUI action (select, blast, approve, done)
mem mcp                                         # Start the JSON-RPC 2.0 stdio MCP server

# Query memory (~3.2 ms cold)
mem brief "payment retries"                     # Compact <350-token briefing with neighbors, rules, and stale_docs
mem search "payment retries" --explain          # Hybrid BM25, subword/concept cosine, and 1-hop graph boost
mem context task-1                              # Ancestors to root, inherited goals, proof, and stale_docs
mem describe                                    # Markdown or JSON reference for active card types, fields, and rules

# Zero-GUI lifecycle, writes, and audits
mem pending                                     # List proposed drafts waiting for review
mem approve --all                               # Promote one id or all valid drafts to active
mem reject prop-1                               # Archive or delete a rejected draft
mem done task-1 --head                          # Create a Deliverable from Git HEAD and mark task-1 done in one call
mem remember WorkItem --draft -p title="Add webhook circuit breaker" -p part_of=init-1
mem remember-batch -j '[...]'                   # Save multiple mutually linked cards in one atomic write
mem shard                                       # Upgrade a legacy single-file graph.jsonl into .agents/memory/shards/
mem validate                                    # Audit every stored card, link, rule, and quarantined field
```

### Sharded Git JSONL, out-of-repo XDG cache, and 3-way merges

All repository memory lives in `.agents/memory/shards/` as deterministic, sorted UTF-8 text (`_meta.json` for schema identity, one `<ClassName>.jsonl` file per card type, and `_edges.jsonl` for relationships). Legacy single-file `.agents/memory/graph.jsonl` stores continue to open directly and can be split into shards anytime with `mem shard`.

Derived search and TUI session caches never touch your working tree. Instead, `mem` writes `<xxh64>.fidx` and `<xxh64>.tui.json` under `$FLORQUE_CACHE_DIR`, `$XDG_CACHE_HOME/florque-memory/`, or `~/Library/Caches/florque-memory/`, keyed by shard file lengths and modification timestamps.

Running `mem install` or `mem migrate` configures `.gitattributes` to invoke `mem merge-driver %O %A %B` on both sharded files and `graph.jsonl`. Editing a `WorkItem` on one branch and a `Decision` on another touches separate files without invoking a merge at all. When two branches edit the same shard file concurrently, the merge driver combines scalar fields by timestamp, unions multivalued lists and edges, breaks containment cycles, and moves any post-merge rule conflict back to `proposed` status for review.

### Build from source

`Makefile` and `mise.toml` download and verify the pinned Blood `0.0.26` compiler archive by SHA-256 into `.toolchain/blood-0.0.26/`. You do not need Python or `uv` to build or test the repository. See [`docs/BUILD_AND_RUN_GUIDE.md`](docs/BUILD_AND_RUN_GUIDE.md) for every target (`make help`).

```sh
make setup          # Download and SHA-256-verify Blood 0.0.26 into .toolchain/
make build          # Build the 1.29 MB LTO single binary at dist/mem
make build-desktop  # Build dist/florque-desktop-studio and dist/Florque Studio.app
make open-desktop   # Launch the native macOS Metal desktop app with a sharded sample graph
make serve          # Start the live HTML visual app and OpenAPI server on port 8420
make tui            # Render the 4-column terminal board with dist/mem tui
make open-html      # Open zero-server ui/studio.html directly in your browser
make check-all      # Run check, lint, 14/14 native tests, video verify, and empty-/tmp binary test
```
