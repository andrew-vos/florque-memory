# florque-memory

Every new AI chat starts with a blank slate. Your assistant forgets project goals, earlier architecture decisions, and which tasks depend on which components. `florque-memory` gives AI assistants and humans a shared, rule-checked project graph stored in your repository as sharded Git JSONL files and shipped as one `1.38 MB` native executable (`mem`). It runs locally, over SSH, and inside Rex on macOS and Linux without Python, Node, Docker, or a cloud account.

## Get started in 30 seconds (local or remote SSH)

### 1. Install and onboard in one command

Open a terminal or a Rex pane on any remote SSH Linux server (`x86_64` or `arm64`) or macOS machine, `cd` into your project, and run:

```sh
curl -fsSL https://raw.githubusercontent.com/andrew-vos/florque-memory/develop/packaging/install.sh | sh -s -- -y --migrate --mcp
```

That single command downloads and SHA-256-verifies the static `mem` binary (`mem-macos-arm64`, `mem-linux-x86_64`, or `mem-linux-arm64` from GitHub Releases), installs `~/.local/bin/mem`, infers a tailored domain schema from your codebase and `GLOSSARY.md`, imports existing modules, ADRs, and Markdown notes into `.agents/memory/shards/`, and wires `.agents/skills/`, `.claude/skills/`, and a portable relative `.mcp.json`.

If you prefer pushing from your local laptop onto an SSH server, run:

```sh
mem push-ssh user@host --dir /path/to/repo --migrate
```

For brand-new empty folders, `mem install -y` initializes `.agents/memory/shards/` without scanning brownfield code. Desktop users without a terminal can double-click `Florque-Memory.mcpb` in [`packaging/mcpb/`](packaging/mcpb/) or load [`packaging/antigravity-plugin/`](packaging/antigravity-plugin/).

### 2. Automatic pickup across every coding harness

Every major coding harness (whether running as a TUI over SSH or through Desktop Remote-SSH) picks up the workspace automatically:

- Claude Code, Codex, Antigravity, Cursor, Pi, and OpenCode read the linked skill in `.agents/skills/` and `.claude/skills/` plus the stdio MCP server in `.mcp.json`.
- If you initialize a repository on macOS and later open it over SSH on Linux (or pull across `x86_64` and `arm64` hosts), the generated `.agents/skills/<project>-memory/scripts/mem` launcher detects the host OS and CPU architecture and downloads the matching SHA-256-verified static binary automatically.
- Search and TUI session caches live outside your repository in your OS user cache (`$XDG_CACHE_HOME/florque-memory/` or `~/Library/Caches/florque-memory/`), keeping `git status` clean.

### 3. When to stay invisible vs. open `mem tui` vs. open the HTML map

1. Ninety percent of your time stays invisible inside your normal AI chat. Agents run `mem brief "<topic>"` (`<350` tokens) before touching unfamiliar modules, save new suggestions as `proposed` drafts, and run `mem done <id> --head` when commits land.
2. Nine percent of your time uses the live terminal board (`mem tui` or `mem rex tui`) over SSH or locally. Keep `mem rex tui` open in a Rex side split pane to watch cards update in real time every 200 ms as your agent works, click or press `b` to trace impact, and press `a` or `d` to approve drafts and close tasks without leaving the terminal.
3. One percent of your time uses the browser visual map (`mem ui`, `mem rex ui`, `mem remote-ui user@host --dir /path/to/repo`, or `mem export-ui --stdout > map.html`) when inspecting large 50-plus card graphs or attaching a zero-server HTML snapshot to a pull request.

Full SSH and Rex recipes live in the [remote SSH and Rex workflow guide](docs/SSH_AND_REX_GUIDE.md), the [non-technical quickstart](docs/QUICKSTART_NON_TECHNICAL.md), the [template cookbook](docs/SCHEMA_COOKBOOK.md), the [build and verification guide](docs/BUILD_AND_RUN_GUIDE.md), and the offline [engineering blueprint](docs/BLUEPRINT.html).

## Terminal UI (`mem tui` and `mem rex tui`) and immediate browser map (`mem ui`)

Running `mem tui` in any modern terminal (Rex, Ghostty, Kitty, WezTerm, or iTerm2, locally or over SSH) opens a 24-bit Truecolor `#0b0d12` obsidian board with DEC Mode 2026 zero-flicker synchronized draws, SGR mouse click and scrollwheel support, 200 ms live file-watch auto-sync, four swimlane columns on wide terminals (`>= 108` cols), and automatic focused column tabs in narrow Rex split panes (`< 108` cols). When invoked by any coding agent (`!isatty` or `--render` / `--act <op>`), `mem tui` switches automatically to token-clean monochrome snapshots and exits in roughly `2 ms` so agent tool calls never hang.

Running `mem ui` starts a local server at `http://127.0.0.1:8420` and opens directly onto the stationary four-column memory map at millisecond zero, with an inline collapsible `Pending review` drawer right beside the map:

| Tab | What you can do there |
|---|---|
| `1. Memory map` | Browse the stationary four-column card map (Goals, Tasks and work, Proof shipped, System and decisions), trace what breaks if a card changes, and approve drafts in the inline `Pending review` sidebar. |
| `2. Review inbox` | Filter all AI-suggested drafts, approve or discard items in one click, and attach Git `HEAD` proof to complete active tasks. |
| `3. What to track` | Switch between five starter templates or customize card types, fields, links, and rules visually. |
| `4. Start and install` | Copy local, remote SSH, and Rex setup commands and starter prompts for Claude, Cursor, Antigravity, Codex, Pi, OpenCode, or ChatGPT. |

## Why use a checked graph instead of Markdown notes

A folder of `.md` files grows contradictory over time, and relationships between tasks, decisions, and systems stay buried inside paragraphs.

![Six Markdown files on the left, the same items connected as a graph on the right](docs/img/plain-vs-graph.svg)

In `florque-memory`, each card has a defined type (such as `Goal`, `WorkItem`, `Deliverable`, `Document`, `Component`, `Decision`, `Character`, or `Claim`) and named links (such as `serves`, `targets`, `addresses`, or `backed_by`). Three built-in checks keep agents and docs aligned:

1. New AI suggestions can be saved with `--draft` in `proposed` status. They wait in your review inbox or `mem pending` queue with clear warnings instead of mixing unverified ideas into active project truth.
2. The engine blocks any attempt to mark a task `done` until it links a `Deliverable` card carrying a commit SHA, pull request URL, document path, or artifact link (`mem done <id> --head` wires the current Git commit in one call).
3. Cards imported with `mem import` or `mem migrate` record the source file's SHA-256 digest and surface `stale_docs` warnings in `brief`, `context`, and `doctor` whenever the file changes on disk.

## Developer reference

`mem` (`v0.3.0-blood`) is compiled ahead of time in Blood `v0.0.26` (`--opt z --lto full`) into a `1,451,056-byte` (`1.38 MB`) native Mach-O binary on macOS arm64 (linking only `/usr/lib/libSystem.B.dylib`) and standalone static `musl` ELF binaries on Linux (`1.43 MB` on `arm64`, `1.66 MB` on `x86_64`). Cold CLI validation completes in `3.18 ms`, which is 46x faster than the Python `.venv` baseline. Full details live in the [developer guide](docs/DEVELOPER_GUIDE.md) and the [Blood architecture and benchmark report](BLOOD_COMPARISON.md).

### Common CLI commands

```sh
# Onboarding, brownfield migration, and remote SSH bootstrap
mem migrate .                                   # Infer domain schema and import code modules, GLOSSARY.md, and ADRs
mem install -y --preset software_architecture   # Create .agents/memory/shards/, skills, and portable .mcp.json
mem push-ssh user@host --dir /srv/app --migrate # Push or fetch matching static mem binary on SSH host and migrate
mem doctor --fix                                # Check and repair workspace files, .mcp.json, locks, and stale_docs

# Rex split-pane HUD, Truecolor TUI, SSH-ready web UI, and MCP
mem rex tui                                     # Open live-syncing Truecolor TUI in a Rex side split pane
mem rex ui                                      # Start server in Rex and forward localhost UI to your laptop browser
mem tui                                         # Interactive Truecolor mouse + 200 ms live-watch terminal board
mem tui --render --width 110                    # Non-blocking monochrome snapshot for coding agents
mem tui --act approve:all                       # Stateful non-blocking TUI action (select, col, blast, approve, done)
mem ui --port 8420                              # Start the immediate-open visual web app (prints SSH guide over SSH)
mem remote-ui user@host --dir /srv/app          # Tunnel remote SSH mem serve to local 127.0.0.1:8420 and open browser
mem export-ui --stdout > florque-map.html       # Emit a zero-server standalone HTML map snapshot to stdout
mem mcp                                         # Start the JSON-RPC 2.0 stdio MCP server

# Query memory (~3.2 ms cold) and 1-call lifecycle
mem brief "payment retries"                     # Compact <350-token briefing with neighbors, rules, and stale_docs
mem search "payment retries" --explain          # Hybrid BM25, subword/concept cosine, and 1-hop graph boost
mem context task-1                              # Ancestors to root, inherited goals, proof, and stale_docs
mem pending                                     # List proposed drafts waiting for review
mem approve --all                               # Promote one id or all valid drafts to active
mem done task-1 --head                          # Create a Deliverable from Git HEAD and mark task-1 done in one call
mem remember WorkItem --draft -p title="Add webhook circuit breaker" -p part_of=init-1
mem validate                                    # Audit every stored card, link, rule, and quarantined field
```

### Build from source

`Makefile` and `mise.toml` download and verify the pinned Blood `0.0.26` compiler archive by SHA-256 into `.toolchain/blood-0.0.26/`. You do not need Python or `uv` to build or test the repository. See [`docs/BUILD_AND_RUN_GUIDE.md`](docs/BUILD_AND_RUN_GUIDE.md) for every target (`make help`).

```sh
make setup          # Download and SHA-256-verify Blood 0.0.26 into .toolchain/
make build          # Build the 1.38 MB LTO single binary at dist/mem
make release-assets # Build macOS arm64 + static Linux x86_64/arm64 binaries + dist/checksums.txt
make build-desktop  # Build dist/florque-desktop-studio and dist/Florque Studio.app
make open-desktop   # Launch the native macOS Metal desktop app with a sharded sample graph
make serve          # Start the live HTML visual app and OpenAPI server on port 8420
make tui            # Render or interact with the terminal board via dist/mem tui
make check-all      # Run check, lint, 16/16 native tests, video verify, and empty-/tmp binary test
```
