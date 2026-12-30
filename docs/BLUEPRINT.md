# florque-memory: 30-second setup, visual memory map, and Blood single-binary reference

> [!IMPORTANT]
> Open `docs/BLUEPRINT.html` (`make open-blueprint`) in any browser for the self-contained offline interactive app, 30-second guided tour, stationary four-column memory map, and searchable 28-file Blood source browser (`16,627` LOC across 27 `.blood` modules plus `package.lock`, zero external links).

Every new AI chat starts with a blank slate. Your assistant forgets project goals, earlier architecture decisions, and which tasks depend on which components. `florque-memory` gives AI assistants and humans a shared, rule-checked project graph stored in your repository and shipped as one `1.11 MB` executable (`mem`). It runs on macOS and Linux without Python, Docker, or a cloud account.

## Get started in 30 seconds

### 1. Install the mem binary

If you use Claude Desktop without a terminal, double-click `Florque-Memory.mcpb` in [`packaging/mcpb/`](packaging/mcpb/). If you use Google Antigravity, install the plugin in [`packaging/antigravity-plugin/`](packaging/antigravity-plugin/).

On macOS or Linux, you can install the standalone `mem` binary from a terminal with one command:

```sh
curl -fsSL https://raw.githubusercontent.com/Florque/florque-memory/exp/blood-rewrite/packaging/install.sh | sh -s -- -y
```

If you already have Node.js installed, `npx @florque/memory install -y` downloads the matching platform binary and sets up your folder in one step.

### 2. Initialize your project folder

Open any project folder (a codebase, novel draft, marketing launch, family history, or compliance audit) and run:

```sh
mem install -y
```

This command creates `.agents/memory/graph.jsonl` and links a generated skill so Claude Code, Codex, Antigravity, Cursor, and OpenCode can read and update project memory automatically. To connect ChatGPT Custom GPTs, run `mem serve --port 8420` and import `http://127.0.0.1:8420/openapi.json` into Custom GPT Actions.

### 3. Chat with your AI and review changes visually

Most of your day-to-day work stays inside your normal AI chat. You can ask questions and assign tasks in plain English:

- "Before editing checkout, check project memory to see what depends on Payment Gateway."
- "Break our Q2 launch into tasks and save them as drafts so I can review them."
- "Mark the Stripe retry task done and attach commit `abc1234` as proof."

Whenever you want to inspect connections or approve AI drafts, open the built-in visual app:

```sh
mem ui
```

Running `mem ui` starts a local server at `http://127.0.0.1:8420` with a 30-second interactive tour and four views:

| Tab | What you can do there |
|---|---|
| `1. Start and install` | Copy setup commands and starter prompts for Claude, Cursor, Antigravity, Codex, or ChatGPT. |
| `2. Memory map` | Browse a stationary four-column card map (Goals, Tasks and work, Proof shipped, System and decisions) and trace what breaks if a card changes. |
| `3. Review inbox` | Approve or discard AI-suggested drafts in one click, and attach proof to complete active tasks. |
| `4. What to track` | Switch between five starter templates or customize card types, fields, links, and rules visually. |

For step-by-step setup screenshots and non-coding examples, read the [non-technical quickstart](docs/QUICKSTART_NON_TECHNICAL.md) and the [template cookbook](docs/SCHEMA_COOKBOOK.md). To compile from source, open the native macOS Metal desktop app (`Florque Studio.app`), run the HTML server, or render the `bloodshot` demo video (`video/florque-memory-demo.mp4`), follow the [build, run, and verification guide](docs/BUILD_AND_RUN_GUIDE.md) or open the offline [engineering blueprint](docs/BLUEPRINT.html).

## Why use a checked graph instead of Markdown notes

A folder of `.md` files grows contradictory over time, and relationships between tasks, decisions, and systems stay buried inside paragraphs.

![Six Markdown files on the left, the same items connected as a graph on the right](docs/img/plain-vs-graph.svg)

In `florque-memory`, each card has a defined type (such as `Goal`, `WorkItem`, `Deliverable`, `Component`, `Decision`, `Character`, or `Claim`) and named links (such as `serves`, `targets`, `addresses`, or `backed_by`). Two built-in checks keep agents honest before anything is written to disk.

First, new AI suggestions can be saved with `--draft` in `proposed` status. They wait in your review inbox with clear warnings instead of mixing unverified ideas into active project truth. Second, the engine blocks any attempt to mark a task `done` until it links a `Deliverable` card carrying a commit SHA, pull request URL, document path, or artifact link.

## Developer reference

`mem` is compiled ahead of time in Blood `v0.0.26` (`--opt z --lto full`) into a `1,167,536-byte` (`1.11 MB`) native Mach-O binary on macOS (linking only `/usr/lib/libSystem.B.dylib`) or a static `musl` ELF binary on Linux. Cold CLI validation completes in `3.18 ms`, which is 46x faster than the Python `.venv` baseline. Full details live in the [developer guide](docs/DEVELOPER_GUIDE.md) and the [Blood architecture and benchmark report](BLOOD_COMPARISON.md).

### Common CLI commands

```sh
mem install -y --preset software_architecture   # Create .agents/memory/graph.jsonl and .agents/.claude skill links
mem doctor --fix                                # Check and repair workspace files, locks, and skill symlinks
mem ui --port 8420                              # Start the visual web app, SSE live updates, and OpenAPI 3.1 server
mem mcp                                         # Start the JSON-RPC 2.0 stdio MCP server

# Query memory (~3.2 ms cold)
mem search "payment retries" --explain          # Hybrid BM25, subword/concept cosine, and 1-hop graph boost
mem context task-1                              # Ancestors to root, inherited goals, proof, and linked components
mem describe                                    # Markdown or JSON reference for active card types, fields, and rules

# Write and audit
mem remember WorkItem --draft -p title="Add webhook circuit breaker" -p kind=task -p part_of=init-1
mem remember-batch -j '[...]'                   # Save multiple mutually linked cards in one atomic write
mem validate                                    # Audit every stored card, link, rule, and quarantined field
```

### Git storage and 3-way semantic merges

All memory lives in `.agents/memory/graph.jsonl` as deterministic, sorted UTF-8 lines (`meta` header on line 1, followed by sorted `node` and `edge` records). Writes use an advisory `.lock` file, a `.bak` recovery snapshot, and atomic file replacement.

When you evolve a schema, `mem` upgrades work-only stores to bridged work-and-domain stores automatically and renames `domain_prefix` labels in place. If you narrow a field's type (for example from `string` to `integer`), existing values that cannot convert are preserved under `_unmigrated` so nothing is lost and the store continues to open cleanly.

Running `mem install` also configures `.gitattributes` to use `mem merge-driver %O %A %B`. When two Git branches edit `graph.jsonl` concurrently, the merge driver combines scalar fields by timestamp, unions multivalued lists and edges, breaks containment cycles, and moves any post-merge rule conflict back to `proposed` status for human review.

### Build from source

`Makefile` and `mise.toml` download and verify the pinned Blood `0.0.26` compiler archive by SHA-256 into `.toolchain/blood-0.0.26/`. You do not need Python or `uv` to build or test the repository. See [`docs/BUILD_AND_RUN_GUIDE.md`](docs/BUILD_AND_RUN_GUIDE.md) for every target (`make help`).

```sh
make setup          # Download and SHA-256-verify Blood 0.0.26 into .toolchain/
make build          # Build the 1.11 MB LTO single binary at dist/mem
make build-desktop  # Build dist/florque-desktop-studio and dist/Florque Studio.app
make open-desktop   # Launch the native macOS Metal desktop app with a sample graph
make serve          # Start the live HTML visual app and OpenAPI server on port 8420
make open-html      # Open zero-server ui/studio.html directly in your browser
make check-all      # Run check, lint, 11/11 native tests, video verify, and empty-/tmp binary test
```

## Build, desktop app, video, and verification summary

The native Blood implementation ships on branches `develop` and `exp/blood-rewrite` (with the original Python upstream preserved on `legacy/python-upstream` at `c915b90`).

| Artifact | Path | Size and verification |
|---|---|---|
| Single CLI, MCP, UI, and OpenAPI binary | `dist/mem` (`make build`) | `1,167,536 bytes` (`1.11 MB`), links only `/usr/lib/libSystem.B.dylib`, embeds 7 schemas and `130,008-byte` visual app |
| Native macOS Metal desktop app | `dist/Florque Studio.app` and `dist/florque-desktop-studio` (`make open-desktop`) | `1,706,403 bytes` (`1.63 MB`), compiled via Blood `pkg/ui` (`ui/desktop_studio/studio_app.blood`, `1,034` LOC) |
| Embedded browser visual app | `ui/studio.html` (`make serve` or `make open-html`) | `130,008 bytes` (`3,373 lines`), `0` external URLs, `[]` on `impeccable detect` |
| 1080p60 Bloodshot product film | `video/florque-memory-demo.mp4` (`make video`) | `18,546,134 bytes` (`17.7 MiB`), `68.0s` `1920x1080` @ 60fps + 48 kHz stereo AAC (`-16.21 LUFS`), `12.5 pt` minimum font floor, `4,080/4,080` frames `CLEAN` on `bloodshot verify` |
| Blood compiler and test gates | `blood/`, `ui/desktop_studio/`, and `video/florque_memory_demo/` (`make check-all`) | `16,627` Blood LOC across 27 `.blood` files, `0` errors, `0` lints, `0` dead definitions, `11/11` native test suites passed |

## Build, run, and verification guide

This guide walks through every command to compile `florque-memory` from source, open the native macOS Metal desktop app, run the live HTML visual app and OpenAPI server, open the zero-server HTML views and demo video, connect AI clients, and verify the repository.

Run `make help` (or `mise run help`) from the repository root at any time to print a compact command summary.

### 1. Build the binaries from source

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

### 2. Open the native macOS Metal GPU desktop app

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

### 3. Launch the HTML visual app and OpenAPI server

The complete zero-CDN web application (`ui/studio.html`, `130.0 KB`) is compiled inside `dist/mem` (`blood/embedded_studio.blood`) and also available as a standalone file on disk. You can run it live against a real `graph.jsonl` store or open it offline without starting any server.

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
| `GET /` | Serves the embedded four-tab visual app (`1. Start and install`, `2. Memory map`, `3. Review inbox`, `4. What to track`). |
| `GET /api/ontology` | Returns active card types, fields, links, rules, and cross-domain bridges as JSON. |
| `GET /api/graph` | Returns all stored cards, links, BLAKE3 revision hash, and rule validation results. |
| `GET /api/events` | Server-Sent Events (`text/event-stream`) stream so browser tabs refresh when an AI mutates `graph.jsonl`. |
| `POST /api/remember` and `POST /api/approve` | Saves draft proposals, approves `proposed` cards, and attaches proof deliverables from the browser UI. |
| `GET /openapi.json` and `POST /v1/tools/<tool>` | Dynamic OpenAPI 3.1.0 specification and REST tool endpoints for ChatGPT Custom GPT Actions. |

#### Option B: Zero-server static HTML (`make open-html`)

If you want to explore the interactive tour, four-column memory map, review inbox simulation, and five-template visual builder without running any background process, open `ui/studio.html` directly as a `file://` page:

```sh
make open-html
```

(On macOS this runs `open ui/studio.html`.)

#### Option C: Export a standalone HTML snapshot of any project (`export-ui`)

You can bake any project's schema and `graph.jsonl` data into one portable `.html` file to attach to a pull request or share with teammates:

```sh
./dist/mem --project /path/to/repo/.agents/memory/project.yaml export-ui --out /tmp/project-memory-map.html
open /tmp/project-memory-map.html
```

### 4. Open the engineering blueprint and the Bloodshot demo video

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

### 5. Install into your own projects and AI apps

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

### 6. Run every verification check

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

Florque Memory gives your AI assistant a structured, fact-checked memory for stories, projects, marketing campaigns, research, or family history. It ships as a single self-contained native app inside a plugin, so you never have to install Python, open a terminal, or edit configuration files.

Everything your AI records stays on your computer by default. New AI ideas start in a `Needs review` inbox until you approve them, so guessed details do not overwrite confirmed facts.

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

You can talk to your assistant normally without memorizing commands or field names. Here are four prompts you can adapt.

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

Open `ui/studio.html` in any browser (or run `mem ui` to open `http://127.0.0.1:8420`) whenever you want to inspect your memory map or review pending items:

1. `1. Start and install` shows the three-step daily workflow, copyable starter prompts, setup steps for each AI app, and a 30-second interactive tour (`How it works`).
2. `2. Memory map` arranges your cards in four stationary columns from left to right: `1. Goals`, `2. Tasks and work`, `3. Proof shipped`, and `4. System and decisions`. Click any card to read how it connects in plain sentences, or toggle `Show what breaks if this changes` to see everything connected to it.
3. `3. Review inbox` lists AI suggestions waiting for your approval alongside active tasks waiting for a proof link.
4. `4. What to track` lets you switch among five templates or add card types, fields, connections, and safety rules through simple form controls.

## Blood architecture, single-binary verification, and language comparison

This report documents primary research on `anomalyco/blood` (`v0.0.26`) and `anomalyco/bloodshot` (`v0.1.0`), the architecture of the native `florque-memory` binary on branch `exp/blood-rewrite`, measured benchmarks against the Python baseline, and an engineering comparison across five languages.

### Primary research on Blood and Bloodshot

#### Blood (`anomalyco/blood` v0.0.26)

Blood ([github.com/anomalyco/blood](https://github.com/anomalyco/blood)) is a self-hosting systems language built by Anomaly that compiles to native Mach-O and ELF binaries through LLVM and Clang 16+. Supported targets include `macos-arm64`, `linux-x86_64`, `linux-arm64`, `x86_64-unknown-linux-musl`, `aarch64-unknown-linux-musl`, and freestanding `wasm32-unknown-unknown`. An incremental content-addressed query store allows warm type and ownership checks (`blood check`) to finish in roughly `5 ms`.

Memory management relies on compile-time value ownership (`view T` borrows by default, `mut` exclusive references, `move` transfers, `@derive(Copy)` value structs, and `linear struct` handles that must be consumed once) without garbage collection or hidden reference counting. Side effects are tracked through statically resolved capabilities (`needs { std.sys.Fs, std.sys.Clock, std.sys.Net }`), letting tests swap in hermetic in-memory filesystems and fixed clocks (`provide { std.sys.MemFs(), std.sys.Clock.Fixed }`) with zero runtime vtable cost. Package manifests enforce capability sandboxing at dependency boundaries: `pkg/yaml` runs with `caps: []` and zero FFI, so the compiler guarantees the YAML parser cannot touch disk, network, or environment variables.

Because Blood `0.x` is pre-1.0 and ships breaking language updates alongside `blood rewrite` codemods, `Makefile` and `mise.toml` pin the exact `v0.0.26` compiler archive by SHA-256 (`d057a989731a975d68da322a5cee546b72dff5a0553ae9a7df0bf3cdbe2bf028` on macOS arm64) inside `.toolchain/blood-0.0.26/`. End users download and run the compiled `1.11 MB` `mem` binary directly and never install the Blood compiler.

#### Bloodshot (`anomalyco/bloodshot` v0.1.0) and `pkg/ui`

`anomalyco/bloodshot` is a deterministic code-first film studio written in Blood where each `Scene<Rig>` is a pure function from a `u64` nanosecond timestamp to a rendered 16-bit linear frame, backed by Apple Silicon MetalRT / WGSL path tracing and 48kHz BS.1770-4 audio mastering. Its native desktop viewer (`bloodshot.viewer`) is built on Blood's first-party `pkg/ui` GPU windowing toolkit (`ui.app.run`) and uses a `#0b0d12` dark obsidian stage.

We integrated three pieces from this stack into `florque-memory`:

1. `ui/studio.html` (compiled directly into `dist/mem` via `blood/embedded_studio.blood`, `130,008 bytes`) provides a zero-CDN browser app served by `mem ui` with both `#0b0d12` dark obsidian and light editorial themes. It walks newcomers through four numbered tabs: `1. Start and install` (with a 30-second interactive tour), `2. Memory map` (a stationary four-column card map covering Goals, Tasks and work, Proof shipped, and System and decisions, with one-click impact tracing and zero idle animation loops), `3. Review inbox` (draft approval and deliverable proof gates), and `4. What to track` (five plain-English starter templates plus collapsible developer tools).
2. `ui/desktop_studio/studio_app.blood` compiles via `pkg/ui` into a `1.6 MB` native macOS Metal desktop app (`dist/florque-desktop-studio`) that reads and writes canonical `graph.jsonl` directly and passes headless native UI tests (`blood test --engine native`).
3. `mem export-bloodshot` (and the developer export drawer in Tab 4) compiles any project's `graph.jsonl` actor timeline into a standalone `anomalyco/bloodshot` `Scene<MemoryReplayRig>` `.blood` program (`1080p60` or `4K60`, 8x shutter motion blur, and 48kHz proof-lock harmonic ticks).

### Architecture comparison: Python baseline vs. native Blood binary

| Area | Python `florque-memory` (`develop`) | Native Blood `dist/mem` (`exp/blood-rewrite`) |
|---|---|---|
| Runtime and installation | Requires Python 3.11 to 3.13, `uv`, and a `38 MB` `.venv`; `ladybug` C++ wheel fails to compile on Python 3.15 | Single `1,167,536-byte` (`1.11 MB`) Mach-O/ELF executable linking only `/usr/lib/libSystem.B.dylib` (`otool -L` verified) |
| Primary storage and Git workflow | Binary `.lbdb` + `.wal` files ignored by Git with single-writer C++ file locks | Deterministic sorted `graph.jsonl` tracked in Git with advisory `.lock`, `.bak` recovery, atomic rename, and `mem merge-driver %O %A %B` |
| Schema authoring and migrations | Raw LinkML YAML only; adding domains or changing field types refuses to open existing databases | Accepts both LinkML and friendly `types`/`fields`/`links`/`rules` YAML plus JSON `configure_memory_space`, auto-upgrades work stores to domain stores, and quarantines narrowed fields in `_unmigrated` |
| Drafts and multi-item writes | Strict validation on every single-node write | `--draft` progressive mode saves incomplete `proposed` items with structured `"warnings"`, while `remember-batch` commits mutually linked nodes atomically |
| Search | Substring `CONTAINS` scan | Four-field Porter-stemmed BM25 + 256-dim subword trigram and domain-concept cosine + Reciprocal Rank Fusion ($k=60$) + $1/\sqrt{\deg(v)}$ 1-hop graph boost |
| Visual exploration | Docker-based `scripts/explore.sh` cloning and building Ladybug Explorer | Built-in `mem ui` HTTP/SSE web app, `mem export-ui` static HTML snapshot, `pkg/ui` Metal desktop app, and `mem export-bloodshot` |
| Non-technical client bundles | Manual CLI setup | Claude Desktop `.mcpb` (`packaging/mcpb/`), Antigravity plugin (`packaging/antigravity-plugin/`), and ChatGPT Custom GPT `/openapi.json` + `FROM scratch` ~1.1 MB container (`packaging/chatgpt-custom-gpt/`) |

### Benchmarks and empty-directory binary verification

All timings were measured on Apple Silicon macOS arm64 (Apple Clang 21.0.0, Blood `v0.0.26` with `--opt z --lto full`, compared against the Python `.venv` running `ladybug 0.22.3` over 10 consecutive runs after warmup):

| Metric | Python `florque-memory` (`develop`) | Native Blood `dist/mem` | Measured difference |
|---|---|---|---|
| Distributable size | `38 MB` `.venv` + Python runtime + external YAML/UI files | `1.11 MB` (`1,167,536 bytes`) single file with 7 schemas, bridges, and `130.0 KB` visual app compiled inside | ~34x smaller, 0 sidecar files |
| Shared libraries (`otool -L`) | `libpython`, `_ladybug.so`, `libc++`, OpenSSL | `/usr/lib/libSystem.B.dylib` only | 0 third-party dylibs |
| Cold `describe --format json` | `55.24 ms/call` | `3.26 ms/call` | 16.9x faster |
| Cold `validate` | `147.70 ms/call` (`.venv`) / `161.13 ms` (`uv run`) | `3.18 ms/call` | 46.4x to 50.7x faster |
| Cold hybrid `search --explain` | Substring scan only (~150 ms) | `3.16 ms/call` | ~47x faster with lexical, cosine, and 1-hop ranking |
| Verification gate (`make check && make lint && make test`) | `pytest` (~2.8 s in `.venv`) | `0` errors, `0` lints, `0` dead definitions, `11/11` native test suites passed | Compile-time ownership and capability checks |

#### Standalone binary test in an empty directory

We copied `dist/mem` alone into `/tmp/mem-single-bin-verify` and ran every subsystem under `env -i HOME=/tmp/mem-single-bin-verify PATH=/usr/bin:/bin` with no Python binary, no `ontologies/` directory, and no `ui/` directory present:

1. `./mem install -y --preset software_architecture` wrote `.agents/memory/project.yaml`, `.agents/memory/graph.jsonl`, `.agents/skills/...` (`SKILL.md`, `references/ontology.md`, `scripts/mem`), the relative `.claude/skills/...` symlink, and `.gitattributes`.
2. `./mem doctor` reported `"healthy": true` across all six checks (`embedded_catalog`, `schema_loaded`, `graph_store_and_locks`, `canonical_skill_symlinks`, `git_merge_driver`, `graph_validation`).
3. `./mem remember-batch -j '[...]'` committed seven bridged Work and Architecture nodes and ten edges atomically, enforcing the `Deliverable` proof rule on `status=done`.
4. `./mem search "database retries" --explain` ranked the bridged `WorkItem:task` first (`score: 0.0385`, `bm25: 1.035`, `cosine: 0.174`, `graph_boost: 0.0091`).
5. `./mem mcp` completed JSON-RPC 2.0 `initialize` and `tools/call` (`validate_memory`) over `stdio`.
6. `./mem serve --port 18429 --token supersecret` served the embedded `130,008-byte` visual app on `GET /`, served OpenAPI `3.1.0` on `GET /openapi.json`, returned `401 Unauthorized` without a token, and returned `200 OK` (`"valid": true`) with `Authorization: Bearer supersecret`.

### Five-language comparison

| Criterion | Blood (`v0.0.26`, pinned) | Python | Rust (`1.85+`) | Go (`1.24+`) | Zig (`0.14+`) |
|---|---|---|---|---|---|
| Single-binary size (including embedded UI and schemas) | `1.11 MB` (`--opt z --lto full`) | `38 MB` `.venv` (or `35 to 60 MB` PyInstaller bundle) | `2.0 to 4.0 MB` stripped LTO | `7 to 12 MB` static binary | `0.8 to 1.8 MB` |
| Incremental typecheck and test loop | `~5 ms` warm `blood check` + built-in `MemFs` and `std.Tape` shrinking | Runtime checks only | `1 to 4 s` incremental cargo check/link | `<1 s` incremental `go test` | `0.5 to 2 s` `zig test` |
| Capability sandboxing | Language-level (`needs`/`provide`, `caps: []` on `pkg/yaml`) | Not enforced by language | Library convention | Library convention | Library convention |
| Native GPU and web UI stack | First-party `pkg/ui`, `bloodshot` cinema, and embedded HTML5 | External web or Docker stack | `iced`, `egui`, or `tauri` | `wails` or embedded web | C FFI |
| Toolchain stability strategy | Pin Blood `0.0.26` by SHA-256 in `Makefile` and ship compiled binary to users | Wheel build breakage on new Python minors (e.g. 3.15) | Stable semver since 2015 | Stable Go 1 compatibility | Pre-1.0 stdlib changes |

## Developer guide

Florque Memory (`mem`) is a schema-validated graph memory engine for AI coding agents. It compiles from Blood (`anomalyco/blood` `v0.0.26`) into a single `<1.5 MB` native executable that links only `/usr/lib/libSystem.B.dylib` on macOS (or static `musl` on Linux) and runs without Python, Node native compilation, or Docker.

The binary packs four subsystems into one file:
1. Pre-write schema and lifecycle validation (`proposed` to `active` to `done` requiring a linked `Deliverable` URI, plus load-time fixpoint checks for circular required links, with zero internal LLM calls).
2. Git-tracked canonical `graph.jsonl` storage paired with a 3-way semantic Git merge driver (`mem merge-driver`).
3. Lock-free hybrid search combining BM25 with a Porter stemmer, subword cosine similarity, Reciprocal Rank Fusion ($k=60$), and a degree-damped ($1/\sqrt{\deg(v)}$) 1-hop graph boost.
4. A stdio MCP server (`mem mcp`), an OpenAPI 3.1 Actions server (`/openapi.json`), and a live HTTP/SSE visual app (`mem ui`, plus `ui/desktop_studio/` on native `pkg/ui`).

### 1. Install in 60 seconds

#### Option A: `npx` (macOS, Linux, Windows prebuilt binaries)
```sh
npx @florque/memory@latest install -y
```

#### Option B: POSIX `curl | sh` installer
```sh
curl -fsSL https://github.com/Florque/florque-memory/releases/latest/download/install.sh | sh -s -- -y
```

Running `mem install -y` performs four setup steps without interactive prompts:
1. Places the SHA-256-verified `mem` binary at `~/.local/share/memory-engine/bin/<version>/mem` and updates the `current` symlink atomically.
2. Walks up to the nearest `.git` root, derives the project slug, and checks project markers (`Cargo.toml`, `package.json`, `pyproject.toml`, `go.mod`, `package.blood`) to enable `workgraph`, `architecture`, and `workgraph-architecture` bridges automatically.
3. Writes one canonical skill folder at `.agents/skills/<slug>-memory/` (read directly by Codex, Antigravity, Cursor, Gemini CLI, Copilot, OpenCode, Pi, and Devin) and creates one relative symlink `.claude/skills/<slug>-memory -> ../../.agents/skills/<slug>-memory` for Claude Code.
4. Generates a self-healing POSIX `.agents/skills/<slug>-memory/scripts/mem` wrapper so teammates who pull the repository auto-download the pinned binary on first tool use.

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

# 5. Typecheck and test the native desktop GPU viewer (pkg/ui)
cd ui/desktop_studio && ../../.toolchain/blood pkg lock && ../../.toolchain/blood check --all-errors
```

### 3. Architecture and repository layout

```mermaid
flowchart LR
  Agent["Coding Agent (Claude / Codex / Antigravity / OpenCode)"]
  MCP["mem mcp (Stdio JSON-RPC) or scripts/mem CLI"]
  Engine["Blood OntologyEngine (<1.5 MB native binary)"]
  JSONL["graph.jsonl (Committed Sorted Git Store)"]
  Cache[".cache/index.sqlite (Gitignored Search Cache)"]
  Studio["mem ui (127.0.0.1:8420 HTTP + SSE Visual App)"]

  Agent --> MCP --> Engine
  Engine <-->|"Atomic sorted write / 3-way merge"| JSONL
  Engine <-->|"Lock-free read & RRF search"| Cache
  JSONL -.->|"mtime_ns watch -> SSE push"| Studio
```

An initialized repository uses relative paths so worktrees and moved folders keep working:

```text
<repo>/
├── .agents/
│   ├── .gitignore                         # Ignores memory/.cache/ (tracks project.yaml and graph.jsonl)
│   ├── memory/
│   │   ├── project.yaml                   # Relative manifest (`store: ./graph.jsonl`)
│   │   ├── graph.jsonl                    # Committed deterministic sorted graph state
│   │   ├── .gitattributes                 # `graph.jsonl merge=florque-memory`
│   │   └── .cache/                        # Gitignored local search/query cache
│   └── skills/
│       └── <slug>-memory/                 # Canonical Agent Skill
│           ├── SKILL.md
│           ├── references/
│           └── scripts/mem                # Self-healing POSIX wrapper
└── .claude/
    └── skills/
        └── <slug>-memory -> ../../.agents/skills/<slug>-memory
```

### 4. Git-native `graph.jsonl` and 3-way semantic merges

`graph.jsonl` writes one UTF-8 JSON object per line in deterministic order:
1. Line 1 (`_type: "meta"`) records `schema: 2`, `schema_hash`, and project identity. Work-only projects upgrade in place to `work + domain` without `ontology_mismatch` errors, and removed or retyped fields stay preserved under `_unmigrated`.
2. `_type: "node"` lines sort lexicographically by `(class, id)` with sorted property keys, so editing one task produces a single-line Git diff.
3. `_type: "edge"` lines sort lexicographically by `(src, rel, dst)`.

Register the semantic 3-way Git merge driver once per clone:

```sh
mem git-init
```

When Git merges two branches that both modified `graph.jsonl`, `mem merge-driver %O %A %B` merges multivalued lists by 3-way set union `(ours U theirs) \ removed_from_base`, resolves scalar properties per slot by RFC 3339 `updated_at` timestamp, merges edges with Observed-Remove Set (OR-Set) rules plus a `part_of` cycle check, and downgrades any node whose combined edits violate a schema rule to `status: "proposed"` with structured warnings so `git merge` stays clean.

### 5. Progressive validation and batch writes

Agents can record incomplete early leads immediately with `--draft` (`status=proposed`) while `active` and `done` transitions enforce every required link and proof rule:

```sh
# 1. Progressive draft (`status=proposed` or `--draft`): saves immediately and returns non-blocking warnings
mem remember WorkItem -j '{"id":"wi-retry","kind":"task","title":"Harden webhook retries","summary":"Add jittered backoff","status":"proposed"}' --draft

# 2. Atomic multi-node batch write (`remember-batch`): creates task, Deliverable proof, and links in one call
mem remember-batch -j '[
  {"type":"Deliverable","id":"deliv-pr-88","kind":"pull_request","title":"PR #88: Webhook backoff","summary":"Exponential backoff and retry tests","status":"done","uri":"https://github.com/org/repo/pull/88","part_of":"proj-core"},
  {"type":"WorkItem","id":"wi-retry","kind":"task","title":"Harden webhook retries","summary":"Add jittered backoff","status":"done","part_of":"proj-core","produces":["deliv-pr-88"],"targets":["comp-webhooks"]}
]'

# 3. Hybrid lexical + subword + 1-hop graph search
mem search "webhook retry backoff" --mode hybrid --explain

# 4. Health check and skill/symlink repair
mem doctor --fix
```

### 6. Live `mem ui` and `mem serve` HTTP, SSE, and OpenAPI endpoints

Start the embedded web app or export a static HTML snapshot for pull requests:

```sh
# Start live lock-free HTTP + SSE server on http://127.0.0.1:8420
mem ui --port 8420

# Export standalone offline HTML snapshot
mem export-ui --out studio-snapshot.html
```

| Endpoint | Method | Purpose |
|---|---|---|
| `/` | `GET` | Serves embedded `ui/studio.html` with zero external network requests |
| `/api/ontology` | `GET` | Active types, fields, links, conditional rules, enums, and bridges |
| `/api/graph` | `GET` | Current nodes, edges, revision hash, and per-node rule checks |
| `/api/context?id=<id>` | `GET` | Containment chain to root, children, inherited `serves` goals, and connected edges |
| `/api/remember` | `POST` | Validated node and link upsert (`proposed` drafts, `active` approvals, `Deliverable` completions) |
| `/api/approve` | `POST` | Status transition helper accepting `{ id, status, deliverable? }` |
| `/api/events` | `GET` | `text/event-stream` emitting `graph_updated` whenever `graph.jsonl` changes |
| `/openapi.json` | `GET` | Dynamic OpenAPI 3.1.0 specification for ChatGPT Custom GPT Actions |
| `/v1/tools/<tool>` | `POST` | Bearer-authenticated (`Authorization: Bearer <token>`) JSON execution for all graph and `configure_memory_space` tools |

All bundled schemas (`workgraph`, `workgraph_lite`, `architecture`, `family_tree`, `workgraph-architecture`, and the five starter templates) and `ui/studio.html` are compiled directly into `dist/mem`. Copying `dist/mem` alone into an empty directory or a four-line `FROM scratch` container (`packaging/chatgpt-custom-gpt/Dockerfile`) supports `mem init`, `mem install -y`, `mem mcp`, `mem ui`, and `mem serve` without sidecar files.
