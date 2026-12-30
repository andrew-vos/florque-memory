# Build, run, and verification guide

This guide walks through every command to compile `florque-memory` from source, open the immediate-map web app and native macOS Metal desktop app, drive the universal human and agent terminal UI (`mem tui`), migrate existing Markdown repositories (`mem migrate`), watch or rebuild the demo video, and verify the repository.

Run `make help` (or `mise run help`) from the repository root at any time to print a compact command summary.

## 1. Build the binaries from source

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

## 2. Open the native macOS Metal GPU desktop app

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

## 3. Launch the HTML visual app and OpenAPI server

The complete zero-CDN web application (`ui/studio.html`) is compiled inside `dist/mem` (`blood/embedded_studio.blood`) and also available as a standalone file on disk. Opening the app lands immediately on the interactive four-column `Memory map` with the inline `Pending review (N)` quick-approval drawer open alongside the selected card inspector (no startup popup modal). `Review inbox`, `Templates`, `Setup`, `TUI preview`, and `? Tour` stay one click away in the top bar.

### Option A: Implicit ephemeral live-saving UI (`mem ui`) and persistent OpenAPI server (`mem serve`)

For daily interactive review (locally, on iPhone via Rex, or over SSH), run `mem ui`:

```sh
./dist/mem ui
```

`mem ui` starts a self-garbage-collecting loopback worker on a free port (`$XDG_CACHE_HOME/florque-memory/<hash>.ui.json`), opens the browser (`rex open http://127.0.0.1:<port>/` inside Rex, or `open`/`xdg-open` locally), saves every tap directly to `.agents/memory/shards/`, and exits `0` automatically 6 seconds after you close the browser tab (or immediately when you click **Done and close** or run `./dist/mem ui --stop`). Over plain SSH without Rex, `./dist/mem remote-ui user@host --dir /path/to/repo` couples the SSH tunnel to remote `_serve-ephemeral` and exits cleanly on both machines when closed.

When you explicitly want a foreground server on a fixed port (for example `make serve` during UI development or hosting `/openapi.json` for ChatGPT Custom GPT Actions):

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

### Option B: Zero-server static HTML (`make open-html`)

To explore the stationary four-column memory map, inline `Pending review` drawer, `TUI preview`, five-template visual schema builder, and 30-second `? Tour` without running any background server, open `ui/studio.html` directly as a `file://` page:

```sh
make open-html
```

### Option C: Export or stream a standalone HTML snapshot (`export-ui` / `remote-ui` / `rex open`)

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

## 4. Run the universal terminal UI (`mem tui`) and brownfield CLI commands

### Terminal UI for humans, Rex split panes, and coding agents (`mem tui` and `mem rex tui`)

In a real terminal or SSH session, `mem tui` launches a zero-C 24-bit Truecolor, SGR mouse-enabled, 250 ms live-watching board (`h/j/k/l` or arrows or mouse click to select, `b` toggles blast radius, `a` approves selected, `A` approves all pending, `d` marks a task done from Git `HEAD`, `/` filters, `1-3` switches views, `q` quits) that adapts automatically to `<108`-column narrow Rex split panes. Inside Rex, `mem rex tui` splits a live side-by-side HUD pane next to your coding agent. When invoked by a coding agent (or with `--render` / `--act`), `mem tui` defaults to token-clean `--plain` output, stores session state in the out-of-repo XDG cache, and exits `0` in ~3 ms without blocking:

```sh
./dist/mem rex tui                             # Open a live 42% right-hand split pane in Rex (`rex split -b "$REX_BLOCK" ...`)
./dist/mem tui                                 # Interactive Truecolor + mouse + 250ms live-sync TTY mode
./dist/mem tui --render --width 110            # Non-blocking plain render for Claude Code, Codex, Antigravity, Cursor, Pi, OpenCode
./dist/mem tui --act approve:all               # Approve pending items and print updated board
./dist/mem tui --act blast --json              # Toggle impact highlight and emit JSON state
```

### Brownfield migration, compact context lookup, and 1-call completion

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

## 5. Open the engineering blueprint and the Bloodshot demo video

### Self-contained engineering blueprint (`docs/BLUEPRINT.html`)

`docs/BLUEPRINT.html` (and its Markdown companion `docs/BLUEPRINT.md`) contains the complete offline architecture walkthrough, benchmark charts, embedded live visual app preview, and searchable source browser covering every `.blood` module and packaging manifest (`0` external URLs):

```sh
make open-blueprint
```

### 1080p60 marketing demo film (`video/florque-memory-demo.mp4`)

`video/florque-memory-demo.mp4` is a 68-second `1920x1080` 60fps H.264 + 48 kHz stereo AAC product film compiled and rendered natively in Blood with `anomalyco/bloodshot` (`video/florque_memory_demo/*.blood`).

To watch the committed MP4 right away:

```sh
open video/florque-memory-demo.mp4
```

To recompile the Blood scene, run `bloodshot verify` across all 4,080 frames, synthesize the 48 kHz BS.1770-4 stereo soundtrack, and re-render the MP4 (`ffmpeg` required):

```sh
make video
```

## 6. Install into your own projects and AI apps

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

## 7. Run every verification check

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
