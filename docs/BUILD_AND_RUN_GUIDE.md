# Build, run, and verification guide

This guide walks through every command to compile `florque-memory` from source, open the native macOS Metal desktop app, run the live HTML visual app and OpenAPI server, open the zero-server HTML views and demo video, connect AI clients, and verify the repository.

Run `make help` (or `mise run help`) from the repository root at any time to print a compact command summary.

## 1. Build the binaries from source

You only need `make`, `curl`, `git`, and a C toolchain (`clang` 16+ / Xcode Command Line Tools on macOS). You do not need Python, `uv`, Node.js, or Docker.

1. Download and verify the pinned Blood `0.0.26` compiler archive into `.toolchain/blood-0.0.26/` (checked against its SHA-256 hash):

   ```sh
   make setup
   ```

2. Compile the standalone `1.11 MB` CLI, MCP, and HTTP server binary to `dist/mem` (`--opt z --lto full`):

   ```sh
   make build
   ```

3. Compile the native GPU desktop viewer to `dist/florque-desktop-studio` (`1.61 MB`) and package the double-clickable macOS application bundle at `dist/Florque Studio.app`:

   ```sh
   make build-desktop
   ```

4. (Optional) Cross-compile static zero-dependency Linux binaries (`x86_64-unknown-linux-musl` and `aarch64-unknown-linux-musl`, used by the `FROM scratch` container in `packaging/chatgpt-custom-gpt/Dockerfile`):

   ```sh
   make build-linux-musl
   ```

## 2. Open the native macOS Metal GPU desktop app

`ui/desktop_studio/studio_app.blood` is a native desktop window built on Blood's `pkg/ui` Metal and WGPU renderer (`1360x860` HiDPI window). It reads and writes canonical `graph.jsonl` files directly with zero browser or local server process.

To build the app bundle, seed a sample project in `.demo/` (gitignored), and open the native window immediately:

```sh
make open-desktop
```

Once built, you can launch the desktop app in three ways:

1. Double-click `dist/Florque Studio.app` in Finder, or run `open "dist/Florque Studio.app"` from a terminal.
2. Open a specific project's `graph.jsonl` file through macOS Launch Services:

   ```sh
   open -a "dist/Florque Studio.app" --args --store /path/to/your-repo/.agents/memory/graph.jsonl
   ```

3. Run the raw binary directly from any terminal:

   ```sh
   ./dist/florque-desktop-studio --store /path/to/your-repo/.agents/memory/graph.jsonl
   ```

Inside the desktop window, use the numbered header tabs to switch between the four-column memory map (`Goals`, `Tasks and work`, `Proof shipped`, `System and decisions`) and the review inbox. Click any card to inspect its incoming and outgoing links, click `Show what breaks` to mark dependent cards, approve `proposed` drafts, or attach a proof `Deliverable` to mark an active task `done`. Click `Save graph.jsonl` to write changes atomically back to disk, or `Reload disk` after your AI edits memory from the CLI.

## 3. Launch the HTML visual app and OpenAPI server

The complete zero-CDN web application (`ui/studio.html`, `130.0 KB`) is compiled inside `dist/mem` (`blood/embedded_studio.blood`) and also available as a standalone file on disk. You can run it live against a real `graph.jsonl` store or open it offline without starting any server.

### Option A: Live HTTP + Server-Sent Events server (`make serve`)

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
| `GET /` | Serves the embedded four-tab visual app (`1. Start and install`, `2. Memory map`, `3. Review inbox`, `4. What to track`). |
| `GET /api/ontology` | Returns active card types, fields, links, rules, and cross-domain bridges as JSON. |
| `GET /api/graph` | Returns all stored cards, links, BLAKE3 revision hash, and rule validation results. |
| `GET /api/events` | Server-Sent Events (`text/event-stream`) stream so browser tabs refresh when an AI mutates `graph.jsonl`. |
| `POST /api/remember` and `POST /api/approve` | Saves draft proposals, approves `proposed` cards, and attaches proof deliverables from the browser UI. |
| `GET /openapi.json` and `POST /v1/tools/<tool>` | Dynamic OpenAPI 3.1.0 specification and REST tool endpoints for ChatGPT Custom GPT Actions. |

### Option B: Zero-server static HTML (`make open-html`)

If you want to explore the interactive tour, four-column memory map, review inbox simulation, and five-template visual builder without running any background process, open `ui/studio.html` directly as a `file://` page:

```sh
make open-html
```

(On macOS this runs `open ui/studio.html`.)

### Option C: Export a standalone HTML snapshot of any project (`export-ui`)

You can bake any project's schema and `graph.jsonl` data into one portable `.html` file to attach to a pull request or share with teammates:

```sh
./dist/mem --project /path/to/repo/.agents/memory/project.yaml export-ui --out /tmp/project-memory-map.html
open /tmp/project-memory-map.html
```

## 4. Open the engineering blueprint and the Bloodshot demo video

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

## 5. Install into your own projects and AI apps

1. Install `mem` onto your `PATH` (`~/.local/bin/mem`) and initialize the current repository:

   ```sh
   make install-local
   ```

2. Initialize any other repository folder on your machine (auto-creates `.agents/memory/graph.jsonl`, `.gitattributes` 3-way merge driver rule, canonical `.agents/skills/<name>-memory/`, and relative `.claude/skills/<name>-memory` symlink for Claude Code, Codex, Antigravity, Cursor, and OpenCode):

   ```sh
   ./dist/mem install -y --dir /path/to/your-project --preset software_architecture
   ```

   Available built-in presets are `software_architecture`, `projects_tasks`, `story_worldbuilding`, `marketing_claims`, `genealogy_research`, and `compliance_audit`.

3. Connect GUI and cloud AI assistants:
   - Claude Desktop: see [`../packaging/mcpb/manifest.json`](../packaging/mcpb/manifest.json) and [`QUICKSTART_NON_TECHNICAL.md`](./QUICKSTART_NON_TECHNICAL.md).
   - Google Antigravity: point Antigravity at [`../packaging/antigravity-plugin/`](../packaging/antigravity-plugin/).
   - ChatGPT Custom GPTs: follow [`../packaging/chatgpt-custom-gpt/README.md`](../packaging/chatgpt-custom-gpt/README.md).

## 6. Run every verification check

To verify the entire repository in one command (type and ownership checks across `blood/`, `ui/desktop_studio/`, and `video/florque_memory_demo/`, `bloodshot verify` across all 4,080 video frames, zero-warning `blood lint --dead`, all `11/11` native test suites including shrinking `std.Tape` property tests, `dist/mem` + `Florque Studio.app` builds, and an isolated empty-`/tmp` single-binary `install` + `doctor` check):

```sh
make check-all
```

You can also run individual gates while iterating:

```sh
make check                           # Fast incremental Blood typecheck + bloodshot frame check
make lint                            # Soundness, style, and dead-code lints (0 warnings)
make test                            # 11/11 native test suites (blood/ + ui/desktop_studio/)
./dist/mem doctor --fix              # 6-point workspace, lockfile, and skill-symlink health check
./dist/mem validate                  # Audit all cards, links, rules, and _unmigrated fields in graph.jsonl
./video/build_video.sh qa video/florque-memory-demo.mp4   # ITU-R BS.1770-4 loudness and WCAG flash QA
```
