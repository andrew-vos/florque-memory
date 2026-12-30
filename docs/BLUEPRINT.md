# florque-memory: Remote SSH, Rex Truecolor TUI, immediate memory map, and Blood single-binary reference

> [!IMPORTANT]
> Open `docs/BLUEPRINT.html` (`make open-blueprint`) in any browser for the self-contained offline interactive app (opening directly onto the four-column `Memory map` and inline `Pending review` drawer), Remote SSH and Rex split-pane workflow guide, 24-bit Truecolor `mem tui` preview, and searchable 31-file Blood source browser (`21,956` LOC across 30 `.blood` modules plus `package.lock`, zero external links).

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

In `florque-memory`, each card has a defined type (such as `Goal`, `WorkItem`, `Deliverable`, `Document`, `Component`, `Decision`, `Character`, or `Claim`) and named links (such as `serves`, `targets`, `addresses`, or `backed_by`). Three built-in checks keep agents and docs in sync:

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

## Release v0.3.0 binaries, desktop app, TUI, video, and verification summary

The native Blood implementation (`v0.3.0-blood`) ships on branches `develop` and `exp/blood-rewrite` (with the original Python upstream preserved on `legacy/python-upstream` at `c915b90`), and prebuilt static binaries are published on GitHub Release `v0.3.0` (`andrew-vos/florque-memory`).

| Artifact | Path | Size and verification |
|---|---|---|
| macOS arm64 single binary | `dist/mem` / `dist/mem-macos-arm64` (`make build`) | `1,451,056 bytes` (`1.38 MB`), Mach-O arm64 linking only `/usr/lib/libSystem.B.dylib`, embeds 7 schemas, importer, Truecolor `mem tui`, Rex/SSH helpers, and `148,028-byte` visual app |
| Static Linux `musl` binaries | `dist/mem-linux-arm64` and `dist/mem-linux-x86_64` (`make release-assets`) | `1,502,352 bytes` (`1.43 MB` `aarch64`) and `1,739,856 bytes` (`1.66 MB` `x86-64`), statically linked stripped ELF executables (`0` shared libraries) |
| Native macOS Metal desktop app | `dist/Florque Studio.app` and `dist/florque-desktop-studio` (`make open-desktop`) | `1,756,211 bytes` (`1.67 MB`), compiled via Blood `pkg/ui` (`ui/desktop_studio/studio_app.blood`, `1,235` LOC) |
| Immediate-open browser visual app | `ui/studio.html` (`make serve`, `mem rex ui`, `mem remote-ui`, `export-ui --stdout`) | `148,028 bytes` (`3,693 lines`), opens directly onto `1. Memory map` + inline `Pending review` drawer, `0` external URLs, `[]` on `impeccable detect` |
| 1080p60 Bloodshot product film | `video/florque-memory-demo.mp4` (`make video`) | `18,546,134 bytes` (`17.7 MiB`), `68.0s` `1920x1080` @ 60fps + 48 kHz stereo AAC (`-16.21 LUFS`), `12.5 pt` minimum font floor, `4,080/4,080` frames `CLEAN` on `bloodshot verify` |
| Blood compiler and test gates | `blood/`, `ui/desktop_studio/`, and `video/florque_memory_demo/` (`make check-all`) | `21,956` Blood LOC across 30 `.blood` files, `0` errors, `0` lints, `0` dead definitions, `16/16` native test suites passed |

## Remote SSH and Rex workflow guide

Florque Memory (`mem`) is a single static native binary compiled from Blood (`v0.0.26`) with zero runtime dependencies. That makes remote Linux (`x86_64` and `arm64`) and macOS SSH hosts work identically to your local laptop, whether you drive your work inside Rex (`rex`), a plain SSH terminal, or a Desktop Remote-SSH editor.

### When to stay in chat vs open `mem tui` vs open the HTML map

You do not need a visual window open all day to get full value from Florque:

1. **90% of daily work stays invisible in chat**: Your coding agent runs one `mem brief "<topic>"` lookup (`<350` tokens) before planning changes, saves uncertain ideas as `proposed` drafts, and runs `mem done <id> --head` when commits land.
2. **9% happens in a live `mem tui` split pane inside Rex over SSH**: Open `mem rex tui` (or `mem tui`) beside Claude Code, Codex, Antigravity, Pi, or OpenCode to watch cards update live every 250 ms and approve pending items with one keypress (`a`) or mouse click without leaving your terminal.
3. **1% uses the HTML map (`mem remote-ui`, `mem rex ui`, or `mem export-ui --stdout`)**: Open the browser canvas when panning across 50+ cards during system design, editing custom domain schemas visually, or attaching a standalone `.html` snapshot to a pull request.

### Step 1: Install on a remote SSH host in one command

Open a terminal or Rex pane on the remote machine (`Linux x86_64`, `Linux arm64`, or `macOS arm64`) and run:

```sh
curl -fsSL https://raw.githubusercontent.com/andrew-vos/florque-memory/develop/packaging/install.sh | sh
```

To install the binary, run brownfield migration on the current repository, and generate `.mcp.json` in one step:

```sh
curl -fsSL https://raw.githubusercontent.com/andrew-vos/florque-memory/develop/packaging/install.sh | sh -s -- -y --migrate --mcp
```

Or push Florque to a remote SSH host directly from your local Mac without logging in first:

```sh
mem push-ssh user@host --dir /srv/my-project --migrate
```

What the installer puts on disk:
1. Downloads the matching static release binary (`mem-linux-x86_64`, `mem-linux-arm64`, or `mem-macos-arm64`) from `https://github.com/andrew-vos/florque-memory/releases/latest/download/`, verifies its SHA-256 checksum against `checksums.txt`, and smoke-tests `mem --version` before promoting symlinks.
2. Stores versioned binaries under `~/.local/share/memory-engine/bin/<version>/mem` and links `~/.local/bin/mem`.
3. Checks whether `~/.local/bin` is on `$PATH`. On bare Ubuntu or Debian SSH boxes where `~/.local/bin` is missing from non-interactive shells, add it once:

```sh
export PATH="$HOME/.local/bin:$PATH"
printf '\nexport PATH="$HOME/.local/bin:$PATH"\n' >> ~/.profile
```

### Step 2: Automatic pickup by every AI harness (TUI and Desktop Remote-SSH)

Running `mem install -y` or `mem migrate .` inside a repository writes three relative, Git-portable integration points so every coding agent on that machine picks up Florque immediately:

| Harness | Mode over SSH | How it discovers Florque |
|---|---|---|
| Claude Code | Terminal TUI over SSH & IDE extension | Reads `.claude/skills/<slug>-memory` (relative symlink to `../../.agents/skills/<slug>-memory`) and `.mcp.json` (`florque-memory` stdio MCP) |
| Codex, Pi, OpenCode | Terminal TUI over SSH | Reads canonical `.agents/skills/<slug>-memory/SKILL.md` and executes `./.agents/skills/<slug>-memory/scripts/mem` |
| Google Antigravity | CLI / TUI over SSH & Desktop workspace | Reads `.agents/skills/<slug>-memory/SKILL.md` and `.mcp.json` (or `.agents/plugins/florque-memory/`) |
| Cursor | Desktop Remote-SSH & local workspace | Reads `.agents/skills/<slug>-memory/SKILL.md` and project `.mcp.json` on the remote host |

#### Cross-OS binary self-healing across macOS and Linux

`.mcp.json` and `SKILL.md` both invoke the relative POSIX launcher `./.agents/skills/<slug>-memory/scripts/mem` instead of hardcoding `/Users/...` or `/home/...`. Whenever a repository initialized on macOS (`arm64`) is cloned or synced onto a Linux (`x86_64` or `arm64`) SSH machine, `scripts/mem` checks `uname -sm` on first call and automatically downloads and SHA-256-verifies the matching `mem-<os>-<arch>` binary into `~/.local/share/memory-engine/bin/`.

### Step 3: One-command brownfield onboarding (`mem migrate .`)

Inside any existing project folder over SSH, run:

```sh
cd /srv/my-project
mem migrate .
```

`mem migrate .` handles both documentation-heavy repositories and code-only repositories:
1. Infers a tailored `domain.yaml` and `bridges.yaml` (`mem infer-domain --apply`) from repository markers such as `Cargo.toml`, `package.json`, `pyproject.toml`, `go.mod`, `package.blood`, `game.project`, or `project.godot`.
2. Imports existing Markdown architecture docs (`GLOSSARY.md`, `docs/adr/*.md`, `DESIGN.md`, `ARCHITECTURE.md`, `PLAN.md`, `CLAUDE.md`, `AGENTS.md`), turning `[label](./path.md)` and `[[WikiLink]]` references into typed graph edges and recording `doc_sha256` hashes so `mem brief` and `mem doctor` flag `stale_docs` whenever a Markdown file drifts on disk.
3. Discovers code packages and modules (`src/*/`, `crates/*/`, `cmd/*/`, workspace manifests) and seeds clean `Component` cards even when a repository has zero `.md` documentation files, giving you an actionable map on minute one.

All graph records live as plain text in `.agents/memory/shards/*.jsonl`, while the derived binary search and TUI session caches live outside the repository in `$XDG_CACHE_HOME/florque-memory/` (or `~/Library/Caches/florque-memory/`).

### Step 4: Live Truecolor TUI inside Rex (`mem rex tui` and `mem tui`)

#### Open a live side-by-side HUD split pane in Rex

While working in a Rex terminal pane (`$REX_BLOCK`) next to Claude Code, Codex, Antigravity, Pi, or OpenCode, pop open the live Florque TUI right beside your agent without losing focus:

```sh
mem rex tui
```

Under the hood, `mem rex tui` runs the verified `rex` split command in your active session:

```sh
rex split -b "$REX_BLOCK" --split=right --ratio 42 --label "Florque TUI" --focus=false -c "$PWD" -- mem tui
```

If you prefer a full-width Rex tab (`window`) instead of a side split:

```sh
rex window new "Florque TUI" -c "$PWD" -- mem tui
```

From your local Mac, you can also open `mem tui` on a named remote Rex host (`rex hosts`):

```sh
rex -S devbox window new "Florque TUI" -- sh -c 'cd -- "$HOME/code/my-project" && exec ~/.local/bin/mem tui'
```

#### What `mem tui` gives you over SSH

1. **24-bit Truecolor obsidian theme with clean fallback**: Renders `#0b0d12` slate cards, active `┏━━━┓` selection borders, status glyphs (`●` active, `◐` pending, `◆` system, `❖` decision, `▲` risk), relationship tags (`─targets─▶`), and a bottom split inspector and impact tree in Rex, Ghostty, Kitty, WezTerm, and iTerm2, with DEC Mode 2026 (`\x1b[?2026h`) zero-flicker synchronized frame updates and automatic monochrome fallback when `NO_COLOR` or `--plain` is set.
2. **Responsive narrow-split layout**: At `>= 108` terminal columns, `mem tui` renders all four rounded `╭───╮` swimlanes (`1 Goals`, `2 Tasks`, `3 Proof`, `4 System & ADRs`) side by side. Below `108` columns (such as a 40% Rex side split), it switches automatically to Focused Column Tabs + Card List + Detail Pane so box borders never wrap.
3. **SGR mouse + vim keyboard controls over SSH**: Click any card to inspect it, scroll with your trackpad or mouse wheel, click top filter or impact pills, and click `[Approve]` or `[Done HEAD]` directly in the terminal, or use keys: `h/j/k/l` or arrows to move, `b` to toggle downstream impact, `a` to approve selected, `A` to approve all pending, `d` to mark a task done from Git `HEAD`, `/` to filter, `1-3` to switch views, `r` to reload, and `q` to quit.
4. **Live 250 ms file-watch sync**: `mem tui` polls shard `(mtime_ns, size)` fingerprints every ~250 ms using non-blocking TTY reads, so the split pane updates automatically the instant your coding agent writes a draft or completes a task.
5. **Non-blocking agent mode**: When invoked from an AI agent tool call (`!isatty`, `--render`, `--act`, or MCP `rex_open_tui` / `tui_render` / `tui_act`), `mem tui` defaults to token-clean `--plain` output (pass `--ansi` for color), updates session state in `$XDG_CACHE_HOME/florque-memory/*.tui.json`, prints the board, and exits `0` in ~3 ms.

### Step 5: Open the HTML visual map from a remote SSH machine

When you want the full browser canvas (`Memory map`, inline `Pending review` drawer, visual `Templates` schema editor, or `Setup`) for a repository living on a remote SSH box, pick whichever path fits your setup:

#### Path A: Inside a Rex SSH session (`mem rex ui` and `rex open`)

`rex open` opens URLs and remote files directly on your local Rex desktop client, automatically forwarding `localhost` ports across the Rex connection:

```sh
# Option 1: Live HTTP + SSE map forwarded automatically to your local browser
mem rex ui
# (or start `mem serve --port 8420` in a background tab and run: rex open http://127.0.0.1:8420/)

# Option 2: Zero-server static snapshot downloaded to your Mac and opened locally
mem export-ui --out /tmp/florque-map.html && rex open /tmp/florque-map.html
```

#### Path B: From your local Mac over plain SSH (`mem remote-ui`)

If you are not running a Rex server on the remote machine, run one command on your local Mac:

```sh
mem remote-ui user@host --dir /srv/my-project --port 8420
```

`mem remote-ui` opens an SSH `-L 8420:127.0.0.1:<remote_port>` tunnel running remote `mem serve`, waits for `/api/graph` readiness, and opens `http://127.0.0.1:8420/` in your local browser.

#### Path C: Rex port forwarding from outside (`rex forward open`)

If `mem serve --port 8420` is already running inside a pane on a Rex host labeled `devbox`:

```sh
rex -S devbox forward open 8420
```

#### Path D: Zero-port, zero-tunnel static HTML pipe over SSH (`export-ui --stdout`)

On locked-down jump hosts or firewalled containers where TCP port forwarding is disabled, stream a self-contained `142 KB` HTML snapshot straight over `ssh` standard output:

```sh
ssh user@host "cd /srv/my-project && ~/.local/bin/mem export-ui --stdout" > map.html && open map.html
```

## Build, run, and verification guide

This guide walks through every command to compile `florque-memory` from source, open the immediate-map web app and native macOS Metal desktop app, drive the universal human and agent terminal UI (`mem tui`), migrate existing Markdown repositories (`mem migrate`), watch or rebuild the demo video, and verify the repository.

Run `make help` (or `mise run help`) from the repository root at any time to print a compact command summary.

### 1. Build the binaries from source

You only need `make`, `curl`, `git`, and a C toolchain (`clang` 16+ / Xcode Command Line Tools on macOS). You do not need Python, `uv`, external database libraries, Node.js, or Docker.

1. Download and verify the pinned Blood `0.0.26` compiler archive into `.toolchain/blood-0.0.26/` (checked against its SHA-256 hash):

   ```sh
   make setup
   ```

2. Compile the standalone `<1.5 MB` CLI, TUI, MCP, and HTTP server binary to `dist/mem` (`--opt z --lto full`):

   ```sh
   make build
   ```

3. Compile the native GPU desktop viewer to `dist/florque-desktop-studio` and package the double-clickable macOS application bundle at `dist/Florque Studio.app`:

   ```sh
   make build-desktop
   ```

4. (Optional) Cross-compile static zero-dependency Linux binaries (`x86_64-unknown-linux-musl` and `aarch64-unknown-linux-musl`, used by the `FROM scratch` container in `packaging/chatgpt-custom-gpt/Dockerfile`):

   ```sh
   make build-linux-musl
   ```

### 2. Open the native macOS Metal GPU desktop app

`ui/desktop_studio/studio_app.blood` is a native desktop window built on Blood's `pkg/ui` Metal and WGPU renderer (`1360x860` HiDPI window). It reads and writes `.agents/memory/shards/*.jsonl` or `graph.jsonl` directly with zero browser, zero binary database files, and zero local server process.

To build the app bundle, seed a sample project in `.demo/` (gitignored), and open the native window immediately onto the four-column `Memory map`:

```sh
make open-desktop
```

Once built, you can launch the desktop app in three ways:

1. Double-click `dist/Florque Studio.app` in Finder, or run `open "dist/Florque Studio.app"` from a terminal.
2. Open a specific project store through macOS Launch Services:

   ```sh
   open -a "dist/Florque Studio.app" --args --store /path/to/your-repo/.agents/memory/graph.jsonl
   ```

3. Run the raw binary directly from any terminal:

   ```sh
   ./dist/florque-desktop-studio --store /path/to/your-repo/.agents/memory/graph.jsonl
   ```

The desktop window opens directly on `Memory map` (`Goals`, `Tasks and work`, `Proof shipped`, `System and decisions`) with an inline collapsible `Pending review` panel at the top of the right rail so you can approve `proposed` suggestions or attach proof in one click without switching tabs. Use the top bar buttons to switch to `Review inbox`, open the `TUI & CLI` preview, or read `? Guide`.

### 3. Launch the HTML visual app and OpenAPI server

The complete zero-CDN web application (`ui/studio.html`) is compiled inside `dist/mem` (`blood/embedded_studio.blood`) and also available as a standalone file on disk. Opening the app lands immediately on the interactive four-column `Memory map` with the inline `Pending review (N)` quick-approval drawer open alongside the selected card inspector (no startup popup modal). `Review inbox`, `Templates`, `Setup`, `TUI preview`, and `? Tour` stay one click away in the top bar.

#### Option A: Live HTTP + Server-Sent Events server (`make serve`)

To start the live server on `http://127.0.0.1:8420` (automatically seeding `.demo/` if the current directory does not have `.agents/memory/project.yaml` yet):

```sh
make serve
```

Open `http://127.0.0.1:8420/` in your browser. Press `Ctrl+C` in the terminal whenever you want to stop the server.

To run the live server against your own repository or on a custom port with Bearer authentication (for example when exposing `/openapi.json` to ChatGPT Custom GPT Actions):

```sh
./dist/mem --project /path/to/repo/.agents/memory/project.yaml serve --host 127.0.0.1 --port 8420 --token "$MEMORY_API_TOKEN"
```

When running live, `dist/mem` serves these endpoints from the single binary:

| Endpoint | Purpose |
|---|---|
| `GET /` | Serves the embedded visual app opening directly on `Memory map` + inline `Pending review` drawer (`Review inbox`, `Templates`, `Setup`, `TUI preview`, and `? Tour` in the header). |
| `GET /api/ontology` | Returns active card types, fields, links, rules, and cross-domain bridges as JSON. |
| `GET /api/graph` | Returns all stored cards, links, BLAKE3 revision hash, `stale_docs` flags, and rule validation results. |
| `GET /api/events` | Server-Sent Events (`text/event-stream`) stream so browser tabs refresh when an AI mutates `.agents/memory/shards/*.jsonl` or `graph.jsonl`. |
| `POST /api/remember` and `POST /api/approve` | Saves draft proposals, approves `proposed` cards, and attaches proof deliverables from the browser UI. |
| `GET /openapi.json` and `POST /v1/tools/<tool>` | Dynamic OpenAPI 3.1.0 specification and REST tool endpoints for ChatGPT Custom GPT Actions. |

#### Option B: Zero-server static HTML (`make open-html`)

To explore the stationary four-column memory map, inline `Pending review` drawer, `TUI preview`, five-template visual schema builder, and 30-second `? Tour` without running any background server, open `ui/studio.html` directly as a `file://` page:

```sh
make open-html
```

#### Option C: Export or stream a standalone HTML snapshot (`export-ui` / `remote-ui` / `rex open`)

You can bake any project's schema and sharded or single-file graph data into one portable `.html` file, open it from a remote SSH machine onto your local Mac via `rex open` or `mem remote-ui`, or stream it straight over `ssh` standard output (`--stdout`):

```sh
./dist/mem --project /path/to/repo/.agents/memory/project.yaml export-ui --out /tmp/project-memory-map.html
open /tmp/project-memory-map.html

# Inside a Rex SSH session (forwards or downloads to your local Mac client):
./dist/mem rex ui
./dist/mem export-ui --out /tmp/project-memory-map.html && rex open /tmp/project-memory-map.html

# From your local Mac to any SSH host (live tunnel or zero-port stdout pipe):
./dist/mem remote-ui user@host --dir /srv/my-repo
ssh user@host "cd /srv/my-repo && ~/.local/bin/mem export-ui --stdout" > /tmp/remote-map.html
```

See [Remote SSH and Rex workflow guide](./SSH_AND_REX_GUIDE.md) for the full SSH and Rex walkthrough.

### 4. Run the universal terminal UI (`mem tui`) and brownfield CLI commands

#### Terminal UI for humans, Rex split panes, and coding agents (`mem tui` and `mem rex tui`)

In a real terminal or SSH session, `mem tui` launches a zero-C 24-bit Truecolor, SGR mouse-enabled, 250 ms live-watching board (`h/j/k/l` or arrows or mouse click to select, `b` toggles blast radius, `a` approves selected, `A` approves all pending, `d` marks a task done from Git `HEAD`, `/` filters, `1-3` switches views, `q` quits) that adapts automatically to `<108`-column narrow Rex split panes. Inside Rex, `mem rex tui` splits a live side-by-side HUD pane next to your coding agent. When invoked by a coding agent (or with `--render` / `--act`), `mem tui` defaults to token-clean `--plain` output, stores session state in the out-of-repo XDG cache, and exits `0` in ~3 ms without blocking:

```sh
./dist/mem rex tui                             # Open a live 42% right-hand split pane in Rex (`rex split -b "$REX_BLOCK" ...`)
./dist/mem tui                                 # Interactive Truecolor + mouse + 250ms live-sync TTY mode
./dist/mem tui --render --width 110            # Non-blocking plain render for Claude Code, Codex, Antigravity, Cursor, Pi, OpenCode
./dist/mem tui --act approve:all               # Approve pending items and print updated board
./dist/mem tui --act blast --json              # Toggle impact highlight and emit JSON state
```

#### Brownfield migration, compact context lookup, and 1-call completion

All repository data lives in sharded Git JSONL (`.agents/memory/shards/*.jsonl`) or `graph.jsonl`, while the binary offset and vector index lives outside the repo in `$XDG_CACHE_HOME/florque-memory/*.fidx` (or `~/Library/Caches/florque-memory/*.fidx`):

```sh
./dist/mem migrate /path/to/existing-repo      # 1-command brownfield setup: install -y + infer-domain --apply + import
./dist/mem infer-domain /path/to/repo --apply  # Infer domain.yaml + bridges.yaml from source extensions & GLOSSARY.md
./dist/mem import /path/to/repo                # Import GLOSSARY.md, ADRs, DESIGN.md, ARCHITECTURE.md + SHA-256 stale_doc tracking
./dist/mem brief "checkout retry"              # Single <350-token lookup (top hits + 1-hop rules/risks + stale_docs warnings)
./dist/mem pending                             # List Needs review proposals in the terminal
./dist/mem approve --all                       # Approve one ID or all pending proposals
./dist/mem done wi-retry --head                # Auto-link current Git HEAD commit Deliverable and mark task done
./dist/mem shard                               # Convert single-file graph.jsonl to .agents/memory/shards/*.jsonl
```

### 5. Open the engineering blueprint and the Bloodshot demo video

#### Self-contained engineering blueprint (`docs/BLUEPRINT.html`)

`docs/BLUEPRINT.html` (and its Markdown companion `docs/BLUEPRINT.md`) contains the complete offline architecture walkthrough, benchmark charts, embedded live visual app preview, and searchable source browser covering every `.blood` module and packaging manifest (`0` external URLs):

```sh
make open-blueprint
```

#### 1080p60 marketing demo film (`video/florque-memory-demo.mp4`)

`video/florque-memory-demo.mp4` is a 68-second `1920x1080` 60fps H.264 + 48 kHz stereo AAC product film compiled and rendered natively in Blood with `anomalyco/bloodshot` (`video/florque_memory_demo/*.blood`).

To watch the committed MP4 right away:

```sh
open video/florque-memory-demo.mp4
```

To recompile the Blood scene, run `bloodshot verify` across all 4,080 frames, synthesize the 48 kHz BS.1770-4 stereo soundtrack, and re-render the MP4 (`ffmpeg` required):

```sh
make video
```

### 6. Install into your own projects and AI apps

1. Install `mem` onto your `PATH` (`~/.local/bin/mem`) and initialize the current repository:

   ```sh
   make install-local
   ```

2. Initialize or migrate any local or remote SSH repository:

   ```sh
   # One-line zero-dep install (works on bare SSH Linux x86_64/arm64 and macOS arm64):
   curl -fsSL https://raw.githubusercontent.com/andrew-vos/florque-memory/develop/packaging/install.sh | sh -s -- -y --migrate --mcp

   # Or push to a remote SSH host from your local Mac:
   ./dist/mem push-ssh user@host --dir /path/to/remote-project --migrate

   # Or initialize a brand-new local directory with an explicit preset:
   ./dist/mem install -y --dir /path/to/your-project --preset software_architecture --mcp
   ```

   Available built-in presets are `software_architecture`, `projects_tasks`, `story_worldbuilding`, `marketing_claims`, `genealogy_research`, and `compliance_audit`.

3. Connect GUI and cloud AI assistants:
   - Claude Desktop: see [`../packaging/mcpb/manifest.json`](../packaging/mcpb/manifest.json) and [`QUICKSTART_NON_TECHNICAL.md`](./QUICKSTART_NON_TECHNICAL.md).
   - Google Antigravity: point Antigravity at [`../packaging/antigravity-plugin/`](../packaging/antigravity-plugin/).
   - ChatGPT Custom GPTs: follow [`../packaging/chatgpt-custom-gpt/README.md`](../packaging/chatgpt-custom-gpt/README.md).

### 7. Run every verification check

To verify the entire repository in one command (type and ownership checks across `blood/`, `ui/desktop_studio/`, and `video/florque_memory_demo/`, `bloodshot verify` across all 4,080 video frames, zero-warning `blood lint --dead`, all native test suites including shrinking `std.Tape` property tests, `dist/mem` + `Florque Studio.app` builds, and an isolated empty-`/tmp` single-binary `install` + `doctor` check):

```sh
make check-all
```

You can also run individual gates while iterating:

```sh
make check                           # Fast incremental Blood typecheck + bloodshot frame check
make lint                            # Soundness, style, and dead-code lints (0 warnings)
make test                            # Native test suites (blood/ + ui/desktop_studio/)
./dist/mem doctor --fix              # Workspace, stale_docs drift, and skill-symlink health check
./dist/mem validate                  # Audit all cards, links, rules, and _unmigrated fields
./video/build_video.sh qa video/florque-memory-demo.mp4   # ITU-R BS.1770-4 loudness and WCAG flash QA
```

## Product demo film (`anomalyco/bloodshot`)

This folder contains the 1080p60 product demo video (`florque-memory-demo.mp4`) and its reproducible Blood source code, built with [`anomalyco/bloodshot`](https://github.com/anomalyco/bloodshot).

### Framing and typography

Every shot uses tight Screen Studio-style macro framing and 2x focal zooms so labels and code stay legible inside small embedded players (`12.5 pt` / `25 px` minimum badge floor, `21.5 pt` / `43 px` short captions, and `24 to 48 pt` titles and metrics).

- `florque_memory_demo/main.blood`: timeline clock, editorial cuts, caption overlay, and CLI entry point.
- `florque_memory_demo/palette.blood`: Studio dark palette (`#0b0d12` stage, `#131824` chrome, `#192030` cards) and macro header/pill widgets.
- `florque_memory_demo/soundtrack.blood`: 48 kHz stereo procedural score and frame-accurate UI foley mastered to BS.1770-4 loudness.
- `florque_memory_demo/act1_amnesia.blood`: Act 1 (0:00 to 0:11), drifting Markdown notes and a 2x punch-in on an unread rule breaking `Save store`.
- `florque_memory_demo/act2_memory_map.blood`: Act 2 (0:11 to 0:27), 2.4-second four-column orientation followed by a 2x zoom into `Save store` and `Show what breaks`.
- `florque_memory_demo/act3_review_inbox.blood`: Act 3 (0:27 to 0:42), one focused `Review inbox` card showing draft approval and the `Deliverable required` proof check (`commit:daeb6e0`).
- `florque_memory_demo/act4_git_blood.blood`: Act 4 (0:42 to 0:53), `36 pt` hero metrics (`1.11 MB`, `3.2 ms`, `0 Python`) over `git diff graph.jsonl` and `$ mem context`.
- `florque_memory_demo/act5_setup_lenses.blood`: Act 5 (0:53 to 1:03), `28 pt` `$ mem install -y` setup card and five domain starter templates.
- `florque_memory_demo/act6_endcard.blood`: Act 6 (1:03 to 1:08), `#0b0d12` obsidian end card with `48 pt` `florque-memory` and `$ mem install -y`.
- `build_video.sh`: pins `anomalyco/bloodshot` inside `.toolchain/`, runs `blood check`, `blood lint`, and CPU frame/audio verification, and renders the 1080p60 `.mp4`.

### Commands

From the repository root:

```sh
make video
```

Or invoke `video/build_video.sh` directly:

```sh
./video/build_video.sh check
./video/build_video.sh lint
./video/build_video.sh stills /tmp/frames f120,f420,f720,f900,f1320,f1860,f2160,f2340,f2760,f3360,f3600,f3900
./video/build_video.sh render video/florque-memory-demo.mp4
```

## Non-technical quickstart

Florque Memory gives your AI assistant a structured, fact-checked memory for stories, projects, marketing campaigns, research, or family history. It ships as a single self-contained native app inside a plugin, so you never have to install Python, set up a database, open a terminal, or edit configuration files.

Everything your AI records stays in plain text files on your computer by default. New AI ideas start in a `Needs review` queue until you approve them, so guessed details do not overwrite confirmed facts.

### Step 1: Install in 15 seconds

Pick the AI app you use every day.

#### Option A: Claude Desktop (Mac or Windows)

1. Download `Florque-Memory.mcpb` from Releases.
2. Double-click `Florque-Memory.mcpb`, or drag it into **Claude Desktop > Settings > Extensions**.
3. Fill in the short setup card:
   - Enter a short memory name such as `My sci-fi novel`, `Spring launch`, or `Sidorov family tree`.
   - Pick a starting template: `story_worldbuilding` (characters, factions, places, plot events), `marketing_claims` (audiences, claims, proof links, live pages), `genealogy_sources` (people, unions, dated life events, archive citations), `compliance_audit` (frameworks, controls, audit evidence), or `software_architecture` (projects, goals, tasks, components, risks, deliverables).
4. Click **Enable** and start chatting.

#### Option B: Google Antigravity app

1. Copy the `florque-memory` plugin folder into `.agents/plugins/florque-memory/` inside your workspace (or `~/.gemini/config/plugins/florque-memory/` for all workspaces).
2. Open **Plugins** in the left sidebar of Antigravity and switch `florque-memory` **On**.
3. Antigravity connects the local memory tools and checks existing context before answering.

#### Option C: ChatGPT Custom GPT (web and mobile)

1. Open **ChatGPT > Explore GPTs > Create > Configure**.
2. Paste the instructions from `packaging/chatgpt-custom-gpt/CUSTOM_GPT_INSTRUCTIONS.md`.
3. Click **Create new action > Import from URL** and enter your hosted Florque schema URL (`https://<your-endpoint>/openapi.json`, deployed with the container setup in `packaging/chatgpt-custom-gpt/`).
4. Paste your Bearer token under **Authentication** and click **Create**. ChatGPT on web and mobile will read and update the same memory graph.

### Step 2: Talk in plain English

You can talk to your assistant normally without memorizing commands or field names. Here are five prompts you can adapt.

#### Import existing notes automatically
> "Import our existing Markdown notes, glossary, and decision docs from this folder into memory, and warn me if any note drifts later."

Florque turns existing `.md` notes and cross-links into connected cards (`mem import` / `mem migrate`) and tracks whether those files change later.

#### Customize what you track
> "Set up a memory space for my bakery. Track Recipes, Ingredients, Suppliers, and Allergen Certifications. Do not let a Recipe reach Menu Ready unless every Ingredient has a verified Supplier."

Your assistant calls `configure_memory_space` and creates those card types and rules for you.

#### Save early ideas safely
> "Save a new character idea for my novel: Captain Mireille Vance, a former orbital cartographer who distrusts the Meridian Guild. Keep her as a proposal until I finish Chapter 4."

Saving her as a proposal keeps the draft separate from confirmed story canon until you approve it.

#### Check what breaks before making a change
> "If we pull our '40% faster checkout' claim because the Q4 benchmark changed, list every landing page, email, and open task connected to that claim."

Florque follows the recorded links across your cards and returns every affected item.

#### Finish work with proof
> "Mark the 'Verify Q4 checkout benchmark' task Done and attach the signed lab report at `https://docs.example.com/benchmarks/q4-checkout.pdf` as its deliverable."

Florque checks that a document link, archive citation, pull request, or commit is attached before allowing a task to move to `Done`.

### Step 3: Explore visually in the app

Open `ui/studio.html` in any browser (or run `mem ui` to open `http://127.0.0.1:8420`) whenever you want to inspect your memory map or approve pending suggestions. The app opens immediately onto your interactive map with zero popup dialogs in the way:

1. `Memory map` opens right away with your cards arranged in four stationary columns from left to right: `1. Goals`, `2. Tasks and work`, `3. Proof shipped`, and `4. System and decisions`. Click any card to read how it connects in plain sentences, toggle `Show what breaks` to trace connected items, or use the inline `Pending review` drawer right next to the map to approve AI suggestions and complete tasks in one click.
2. `Review inbox` gives you a dedicated full-page view of all `Needs review` drafts and active tasks waiting for proof links.
3. `Templates` lets you switch among five starter templates or add card types, fields, connections, and safety rules through simple form controls.
4. `Setup` (plus `TUI preview` and `? Tour` in the top bar) provides copyable setup steps, starter prompts, a terminal board preview, and an optional 30-second interactive tour whenever you want it.

## Blood architecture, single-binary verification, and language comparison

This report documents primary research on `anomalyco/blood` (`v0.0.26`) and `anomalyco/bloodshot` (`v0.1.0`), the architecture of the native `florque-memory` binary (`v0.3.0-blood`), static Linux `musl` cross-compilation for remote SSH and Rex workflows, measured benchmarks against the Python baseline, and an engineering comparison across five languages.

### Primary research on Blood and Bloodshot

#### Blood (`anomalyco/blood` v0.0.26)

Blood ([github.com/anomalyco/blood](https://github.com/anomalyco/blood)) is a self-hosting systems language built by Anomaly that compiles to native Mach-O and static `musl` ELF binaries through LLVM and Clang 16+. Supported targets include `macos-arm64`, `linux-x86_64`, `linux-arm64`, `x86_64-unknown-linux-musl`, `aarch64-unknown-linux-musl`, and freestanding `wasm32-unknown-unknown`. An incremental content-addressed query store allows warm type and ownership checks (`blood check`) to finish in roughly `5 ms`.

Memory management relies on compile-time value ownership (`view T` borrows by default, `mut` exclusive references, `move` transfers, `@derive(Copy)` value structs, and `linear struct` handles that must be consumed once) without garbage collection or hidden reference counting. Side effects are tracked through statically resolved capabilities (`needs { std.sys.Fs, std.sys.Clock, std.sys.Net, std.sys.Env, std.sys.Process }`), letting tests swap in hermetic in-memory filesystems, deterministic process mocks, and fixed clocks (`provide { std.sys.MemFs(), std.sys.Clock.Fixed, std.sys.Env.Empty, std.sys.Process.Test, std.sys.Stdio.Null }`) with zero runtime vtable cost. Package manifests enforce capability sandboxing at dependency boundaries: `pkg/yaml` runs with `caps: []` and zero FFI, so the compiler guarantees the YAML parser cannot touch disk, network, or environment variables.

Because Blood `0.x` is pre-1.0 and ships breaking language updates alongside `blood rewrite` codemods, `Makefile` and `mise.toml` pin the exact `v0.0.26` compiler archive by SHA-256 (`d057a989731a975d68da322a5cee546b72dff5a0553ae9a7df0bf3cdbe2bf028` on macOS arm64) inside `.toolchain/blood-0.0.26/`. End users and remote SSH servers download and run the compiled `1.38 MB` to `1.66 MB` `mem` binary directly from GitHub Releases and never install the Blood compiler.

#### Bloodshot (`anomalyco/bloodshot` v0.1.0), `pkg/ui`, Truecolor `mem tui`, and Rex integration

`anomalyco/bloodshot` is a deterministic code-first film studio written in Blood where each `Scene<Rig>` is a pure function from a `u64` nanosecond timestamp to a rendered 16-bit linear frame, backed by Apple Silicon MetalRT / WGSL path tracing and 48kHz BS.1770-4 audio mastering. Its native desktop viewer (`bloodshot.viewer`) is built on Blood's first-party `pkg/ui` GPU windowing toolkit (`ui.app.run`) and uses a `#0b0d12` dark obsidian stage.

We integrated five visual, terminal, and remote SSH surfaces into `florque-memory` (`21,956` lines across 30 `.blood` source files):

1. `ui/studio.html` (compiled directly into `dist/mem` via `blood/embedded_studio.blood`, `148,028 bytes`) provides a zero-CDN browser app served by `mem ui` with both `#0b0d12` dark obsidian and light editorial themes. It opens immediately at millisecond zero onto `1. Memory map` (a stationary four-column card map covering Goals, Tasks and work, Proof shipped, and System and decisions, paired with an inline collapsible `Pending review` approval drawer and one-click impact tracing), alongside `2. Review inbox`, `3. What to track`, `4. Start and install`, and on-demand `? Tour` and `TUI preview` modals.
2. `blood/tui.blood` (`1,241` lines) provides a zero-C 24-bit Truecolor terminal UI (`mem tui`) matching the `#0b0d12` obsidian palette, with DEC Mode 2026 zero-flicker synchronized frames, SGR mouse click and scrollwheel hitboxes (`\x1b[?1000h\x1b[?1006h`), 200 ms `store_disk_fingerprint` live file-watch auto-sync, wide four-column swimlanes (`>= 108` cols) and narrow Rex split-pane focused column tabs (`< 108` cols), plus automatic non-blocking monochrome snapshots (`!isatty`, `--render`, `--act <op>`, `tui_render`, `tui_act`) so coding agents never block on stdin.
3. `blood/remote.blood` (`422` lines) integrates directly with the `rex` CLI (`mem rex tui`, `mem rex ui`, and MCP `rex_open_tui` using `rex split`, `rex window new`, and `rex open` localhost forwarding) and adds `mem remote-ui user@host`, `mem push-ssh user@host --migrate`, SSH-aware `mem ui` OSC-8 guidance, and `mem export-ui --stdout`.
4. `ui/desktop_studio/studio_app.blood` (`1,235` lines) compiles via `pkg/ui` into a `1.67 MB` (`1,756,211-byte`) native macOS Metal desktop app (`dist/florque-desktop-studio` / `dist/Florque Studio.app`) that reads and writes both sharded `.agents/memory/shards/` directories and `graph.jsonl` stores directly.
5. `mem export-bloodshot` compiles any project's JSONL actor timeline into a standalone `anomalyco/bloodshot` `Scene<MemoryReplayRig>` `.blood` program (`1080p60` or `4K60`, 8x shutter motion blur, and 48kHz proof-lock harmonic ticks).

### Architecture comparison: Python baseline vs. native Blood binary

| Area | Python `florque-memory` (`legacy/python-upstream`) | Native Blood `dist/mem` (`develop` / `exp/blood-rewrite`) |
|---|---|---|
| Runtime and remote SSH install | Requires Python 3.11 to 3.13, `uv`, and a `38 MB` `.venv`; `ladybug` C++ wheel fails on Python 3.15 | Single `1.38 MB` macOS arm64 Mach-O or `1.43 MB` / `1.66 MB` static Linux `musl` ELF installed in 1 command via `install.sh` or `mem push-ssh` |
| Primary storage and cache boundary | Binary `.lbdb` + `.wal` files ignored by Git with single-writer C++ file locks | Sharded Git JSONL (`.agents/memory/shards/_meta.json`, `<ClassName>.jsonl`, `_edges.jsonl`), per-shard `mem merge-driver`, zero in-repo binary caches, and out-of-repo XDG `.fidx` search index |
| Brownfield onboarding and doc drift | Manual greenfield ontology setup only | `mem migrate`, `mem infer-domain [--apply]`, and `mem import` discovering code manifests and modules (`Cargo.toml`, `package.json`, `src/*`, `crates/*`, `.script`, `.collection`) alongside `GLOSSARY.md`, ADRs, and Markdown links with SHA-256 `stale_docs` drift detection |
| Universal harness pickup | Manual per-client setup | Writes `.agents/skills/`, `.claude/skills/` symlink, portable relative `.mcp.json` (preserving existing servers), and a cross-OS `scripts/mem` launcher that auto-fetches Linux or macOS binaries across SSH machines |
| Agent loop and lifecycle | Multi-step manual `Deliverable` creation and full-payload `context` calls | Compact `<350`-token `mem brief "<topic>"`, default `WorkItem.kind = "task"`, `--draft` progressive mode, `mem pending`/`approve`/`reject`, and 1-call pure-Blood `mem done <id> --head` |
| Search | Substring `CONTAINS` scan | Four-field Porter-stemmed BM25 + 256-dim subword trigram and domain-concept cosine + Reciprocal Rank Fusion ($k=60$) + $1/\sqrt{\deg(v)}$ 1-hop graph boost backed by out-of-repo XDG `.fidx` |
| Visual, TUI, Rex, and SSH surfaces | Docker-based `scripts/explore.sh` cloning and building Ladybug Explorer | Immediate-open `mem ui` HTTP/SSE web app, Truecolor mouse/watch `mem tui`, `mem rex tui`/`ui`, `mem remote-ui`, `mem export-ui --stdout`, `pkg/ui` Metal desktop app, and `mem export-bloodshot` |

### Benchmarks and multi-platform binary verification

All timings were measured on Apple Silicon macOS arm64 (Apple Clang 21.0.0, Blood `v0.0.26` with `--opt z --lto full`, compared against the Python `.venv` running `ladybug 0.22.3` over 10 consecutive runs after warmup):

| Metric | Python `florque-memory` (`legacy/python-upstream`) | Native Blood `dist/mem` (`v0.3.0-blood`) | Measured difference |
|---|---|---|---|
| macOS arm64 binary (`dist/mem-macos-arm64`) | `38 MB` `.venv` + Python runtime + external YAML/UI files | `1.38 MB` (`1,451,056 bytes`), Mach-O linking `/usr/lib/libSystem.B.dylib` only (`148.0 KB` HTML UI + Truecolor TUI + 7 schemas embedded) | ~27x smaller, 0 sidecar files |
| Static Linux binaries (`dist/mem-linux-arm64`, `dist/mem-linux-x86_64`) | Requires Python + compiler toolchain on remote SSH host | `1.43 MB` (`1,502,352 bytes` `aarch64`) and `1.66 MB` (`1,739,856 bytes` `x86_64`), statically linked stripped `musl` ELF executables | 0 shared library dependencies on bare Linux |
| Cold `describe --format json` | `55.24 ms/call` | `3.26 ms/call` | 16.9x faster |
| Cold `validate` | `147.70 ms/call` (`.venv`) / `161.13 ms` (`uv run`) | `3.18 ms/call` | 46.4x to 50.7x faster |
| Cold hybrid `search --explain` / `brief` | Substring scan only (~150 ms) | `3.16 ms/call` | ~47x faster with XDG `.fidx` index and `stale_docs` check |
| Verification gate (`make check && make lint && make test`) | `pytest` (~2.8 s in `.venv`) | `0` errors, `0` lints, `0` dead definitions, `16/16` native test suites passed | Compile-time ownership and capability checks |

#### Multi-platform and live GitHub Release (`v0.3.0`) verification

We verified all three platform binaries (`mem-macos-arm64`, `mem-linux-x86_64`, and `mem-linux-arm64`) in clean environments without Python, Node, external database libraries, `ontologies/`, or `ui/` folders present:

1. Executed `dist/mem-linux-x86_64` inside a bare `linux/amd64` `alpine:3.20` container and `dist/mem-linux-arm64` inside a bare `linux/arm64` `alpine:3.20` container, confirming `statically linked, stripped` ELF execution, code-only `mem migrate .`, and narrow `72`-column `mem tui --render`.
2. Published `mem-macos-arm64`, `mem-linux-x86_64`, `mem-linux-arm64`, and `checksums.txt` to GitHub Release `v0.3.0` on `andrew-vos/florque-memory` and ran `packaging/install.sh -y --migrate --mcp` in an isolated `/tmp` repository, confirming live download, SHA-256 verification, sharded JSONL migration, and portable `.mcp.json` generation.
3. Verified `./mem doctor` (`"healthy": true`), `./mem brief`, `./mem done <id> --head`, `./mem export-ui --stdout`, `./mem tui --render --ansi` (24-bit Truecolor + SGR mouse hitboxes), `./mem mcp` (`rex_open_tui`, `tui_render`, `tui_act`, `brief_context`, `complete_work_item`), and `./mem serve` (`148,028-byte` immediate-map visual app + OpenAPI `3.1.0`).

### Five-language comparison

| Criterion | Blood (`v0.0.26`, pinned) | Python | Rust (`1.85+`) | Go (`1.24+`) | Zig (`0.14+`) |
|---|---|---|---|---|---|
| Single-binary size (including embedded HTML UI, Truecolor TUI, and schemas) | `1.38 MB` macOS / `1.43 to 1.66 MB` static Linux `musl` (`--opt z --lto full`) | `38 MB` `.venv` (or `35 to 60 MB` PyInstaller bundle) | `2.4 to 4.8 MB` stripped LTO | `7 to 12 MB` static binary | `1.0 to 2.0 MB` |
| Incremental typecheck and test loop | `~5 ms` warm `blood check` + built-in `MemFs`, `Process.Test`, and `std.Tape` shrinking | Runtime checks only | `1 to 4 s` incremental cargo check/link | `<1 s` incremental `go test` | `0.5 to 2 s` `zig test` |
| Capability sandboxing | Language-level (`needs`/`provide`, `caps: []` on `pkg/yaml`) | Not enforced by language | Library convention | Library convention | Library convention |
| Native GPU, terminal, and web UI stack | First-party `pkg/ui`, zero-C Truecolor `mem tui`, `bloodshot` cinema, and embedded HTML5 | External web or Docker stack | `iced`, `ratatui`, or `tauri` | `wails`, `bubbletea`, or embedded web | C FFI |
| Toolchain stability strategy | Pin Blood `0.0.26` by SHA-256 in `Makefile` and ship static binaries via GitHub Releases | Wheel build breakage on new Python minors (e.g. 3.15) | Stable semver since 2015 | Stable Go 1 compatibility | Pre-1.0 stdlib changes |

## Developer guide

Florque Memory (`mem`) is a schema-validated graph memory engine for AI coding agents. It compiles from Blood (`anomalyco/blood` `v0.0.26`) into a single `<1.5 MB` native executable that links only `/usr/lib/libSystem.B.dylib` on macOS (or static `musl` on Linux) and runs without Python, embedded database engines, Node native compilation, or Docker.

The binary packs five subsystems into one file:
1. Pre-write schema and lifecycle validation (`proposed` to `active` to `done` requiring a linked `Deliverable` URI, plus load-time fixpoint checks for circular required links, with zero internal LLM calls).
2. Sharded Git JSONL storage (`.agents/memory/shards/*.jsonl`, with single-file `graph.jsonl` compatibility) paired with a 3-way semantic Git merge driver (`mem merge-driver`) and an out-of-repo XDG binary offset cache (`*.fidx`).
3. Sub-3ms hybrid search and compact context lookup (`mem brief`) combining BM25 with a Porter stemmer, 256-dim subword cosine similarity, Reciprocal Rank Fusion ($k=60$), a degree-damped ($1/\sqrt{\deg(v)}$) 1-hop graph boost, and SHA-256 `stale_docs` drift checks against imported Markdown files.
4. Brownfield repository migration (`mem migrate`, `mem infer-domain`, and `mem import`) that infers domain schemas from source markers and imports `GLOSSARY.md`, ADR files, and architecture specs into typed cards and edges.
5. A universal human and agent terminal board (`mem tui`), a stdio MCP server (`mem mcp`), an OpenAPI 3.1 Actions server (`/openapi.json`), and an immediate-open HTTP/SSE visual app (`mem ui`, plus `ui/desktop_studio/` on native `pkg/ui`).

### 1. Install or migrate an existing repository in 60 seconds

#### Option A: `npx` (macOS, Linux, Windows prebuilt binaries)
```sh
npx @florque/memory@latest install -y
```

#### Option B: POSIX `curl | sh` installer (local and remote SSH)
```sh
curl -fsSL https://raw.githubusercontent.com/andrew-vos/florque-memory/develop/packaging/install.sh | sh
# Or install + migrate an existing repository + write portable .mcp.json in one shot:
curl -fsSL https://raw.githubusercontent.com/andrew-vos/florque-memory/develop/packaging/install.sh | sh -s -- -y --migrate --mcp
```

See [Remote SSH and Rex workflow guide](./SSH_AND_REX_GUIDE.md) for `mem push-ssh`, `mem rex tui`, `mem remote-ui`, `rex open`, and cross-OS Linux/macOS binary self-healing.

#### Option C: One-command brownfield onboarding (`mem migrate`)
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

### 2. Build from source (pinned Blood `v0.0.26`)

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

### 3. Storage architecture: sharded Git JSONL and out-of-repo XDG cache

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

### 4. Semantic 3-way Git merges

Sharding isolates edits across classes (`WorkItem.jsonl` vs `Decision.jsonl` vs `Component.jsonl`), and `mem merge-driver` handles concurrent edits within the same shard or single-file `graph.jsonl`. Register the driver once per clone:

```sh
mem git-init
```

When Git merges two branches, `mem merge-driver %O %A %B` merges multivalued lists by 3-way set union `(ours U theirs) \ removed_from_base`, resolves scalar properties per slot by RFC 3339 `updated_at` timestamp, merges `_edges.jsonl` with Observed-Remove Set (OR-Set) rules plus a `part_of` cycle check, and downgrades any node whose combined edits violate a schema rule to `status: "proposed"` with structured warnings so `git merge` finishes cleanly.

### 5. Invisible developer lifecycle (`mem brief`, `mem done`, `mem pending`, `mem approve`)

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

### 6. Universal human and agent TUI (`mem tui` and `mem rex tui`)

In daily work, ~90% of interactions stay invisible in chat (`mem brief` and `mem done --head`), ~9% use a live `mem tui` split pane inside Rex over SSH to watch progress and approve pending items without leaving the terminal, and ~1% open the HTML map (`mem ui`, `mem remote-ui`, or `mem export-ui --stdout`) for 50+ card architecture zooming or static pull-request snapshots.

`mem tui` renders a zero-C 24-bit Truecolor terminal board (`1 Goals`, `2 Tasks`, `3 Proof`, `4 System & ADRs`) with DEC Mode 2026 synchronized zero-flicker draws, SGR mouse click and scrollwheel support over SSH, 250 ms live shard file-watch auto-sync, and responsive `<108`-column narrow split adaptation:

1. Interactive human TTY mode (engaged automatically when `stdin` and `stdout` are a real terminal and no `--render` or `--act` flag is passed): click cards, filter pills, or `[Approve]` / `[Done HEAD]` buttons with your mouse, or navigate with `h/j/k/l` and arrow keys, `b` to trace downstream blast radius, `a` to approve the selected `proposed` card, `A` to approve all pending cards, `d` to mark the selected task `done` from Git `HEAD`, `/` to filter, `1-3` to switch views, `r` to reload, and `q` to quit.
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

### 7. Immediate-open `mem ui`, remote SSH HTML access, and OpenAPI endpoints

Opening `mem ui` (or `ui/studio.html` offline) renders the interactive four-column `Memory map` alongside an inline collapsible `Pending review (N)` sidebar at millisecond 0 without a startup modal blocking the view. Over SSH, `mem ui` detects `$SSH_CONNECTION` and prints ready-to-run local tunnel and zero-port export commands:

```sh
# Local live HTTP + SSE server on http://127.0.0.1:8420
mem ui --port 8420

# Inside a Rex SSH session: open live UI or static snapshot on your local Mac client via `rex open`
mem rex ui
mem export-ui --out /tmp/florque-map.html && rex open /tmp/florque-map.html

# From your local Mac against a remote SSH repo (auto-tunnels and opens local browser)
mem remote-ui user@host --dir /srv/my-repo --port 8420

# Zero-tunnel static HTML snapshot streamed over plain SSH stdout
ssh user@host "cd /srv/my-repo && mem export-ui --stdout" > studio-snapshot.html
```

| Endpoint | Method | Purpose |
|---|---|---|
| `/` | `GET` | Serves embedded `ui/studio.html` opening directly on `Memory map` + inline `Pending review` drawer (`0` external requests) |
| `/api/ontology` | `GET` | Active types, fields, links, conditional rules, enums, and bridges |
| `/api/graph` | `GET` | Current nodes, edges, revision hash, `stale_docs` drift flags, and per-node rule checks |
| `/api/context?id=<id>` | `GET` | Containment chain to root, children, inherited `serves` goals, and connected edges |
| `/api/remember` | `POST` | Validated node and link upsert (`proposed` drafts, `active` approvals, `Deliverable` completions) |
| `/api/approve` | `POST` | Status transition helper accepting `{ id, status, deliverable? }` |
| `/api/events` | `GET` | `text/event-stream` emitting `graph_updated` whenever `.agents/memory/shards/*.jsonl` or `graph.jsonl` changes |
| `/openapi.json` | `GET` | Dynamic OpenAPI 3.1.0 specification for ChatGPT Custom GPT Actions |
| `/v1/tools/<tool>` | `POST` | Bearer-authenticated (`Authorization: Bearer <token>`) JSON execution for all graph, `brief_context`, `tui_render`, `tui_act`, and `configure_memory_space` tools |

All bundled schemas (`workgraph`, `workgraph_lite`, `architecture`, `family_tree`, `workgraph-architecture`, and the five starter templates) and `ui/studio.html` are compiled directly into `dist/mem`.
