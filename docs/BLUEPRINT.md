# florque-memory: zero-command anti-reskin options, auto-GC live UI, mobile/SSH/Rex TUI, and Blood single-binary reference

> [!IMPORTANT]
> Open `docs/BLUEPRINT.html` (`make open-blueprint`) in any browser for the self-contained offline interactive app (mobile-ready four-column `Memory map`, inline `Pending review` drawer, and `hard`/`soft` rigidity locks), zero-command anti-reskin creative divergence and pivot walkthrough, 4-trigger self-garbage-collecting live `mem ui` architecture, and searchable 32-file Blood source browser (`25,618` LOC across 31 `.blood` modules plus `package.lock`, zero external links).

Every new AI chat starts with a blank slate, and once an assistant does read your project notes, asking for "8 different options" usually produces eight visual reskins of the exact same design. `florque-memory` gives AI assistants and humans a shared, rule-checked project graph stored in your repository as sharded Git JSONL files and shipped as one `1.54 MB` native executable (`mem`). It remembers hard constraints, masks soft conventions automatically when you want genuinely different ideas, and runs locally, from your phone in Rex, and over SSH on macOS and Linux without Python, Node, Docker, or background daemons.

## Get started in 30 seconds (local or remote SSH)

### 1. Install and onboard in one command

Open a terminal or a Rex pane on any remote SSH Linux server (`x86_64` or `arm64`) or macOS machine, `cd` into your project, and run:

```sh
curl -fsSL https://raw.githubusercontent.com/andrew-vos/florque-memory/develop/packaging/install.sh | sh -s -- -y --migrate --mcp
```

That single command downloads and SHA-256-verifies the static `mem` binary (`mem-macos-arm64`, `mem-linux-x86_64`, or `mem-linux-arm64` from GitHub Releases), installs `~/.local/bin/mem` and the global `~/.agents/skills/florque/` bootstrapper skill (`mem install-global`), infers a tailored domain schema from your codebase and `GLOSSARY.md`, imports existing modules, ADRs, and Markdown notes into `.agents/memory/shards/` with automatic `rigidity` (`hard`, `soft`, `bet`) and `aspect` (`voice`, `ui`, `gameplay`, `arch`, `ops`) tags, generates `.agents/memory/OVERVIEW.md` with a GitHub-mobile Mermaid map, and wires `.agents/skills/`, `.claude/skills/`, and a portable relative `.mcp.json`.

If you prefer pushing from your local laptop onto an SSH server, run:

```sh
mem push-ssh user@host --dir /path/to/repo --migrate
```

For brand-new empty folders, `mem install -y` initializes `.agents/memory/shards/` without scanning brownfield code. Desktop users without a terminal can double-click `Florque-Memory.mcpb` in [`packaging/mcpb/`](packaging/mcpb/) or load [`packaging/antigravity-plugin/`](packaging/antigravity-plugin/).

### 2. Talk naturally: zero reskins and conversational pivots without manual commands

You never need to run CLI commands by hand during ideation or daily coding. Every major harness (Claude Code, Codex, Antigravity, Cursor, Pi, OpenCode, and ChatGPT Custom GPTs) loads Rule 0 from the generated skill and MCP schema automatically:

1. Ask in plain English or Russian for options (for example, *"Give me 8 genuinely different options for our settings UI"* or *"Все хуйня, давай по новой 6 вариантов интерфейса"*). Your agent calls `diverge_options` automatically: it keeps your `voice` copywriting rules and `hard` technical invariants (like save-file backward compatibility), masks the prose of existing `soft` UI or gameplay ADRs into short `anti_anchors` so they cannot bias the prompt, and assigns each option a mandatory non-overlapping structural mechanism (plus a clean-room `blind_subagent_prompt` for subagent harnesses).
2. Pick any direction naturally (for example, *"Scrap the old UI, let's build option 7"*). Your agent calls `pivot_direction` automatically: it parks conflicting `soft` ADRs as `superseded` so they never haunt future chats, opens a new `bet` decision card, and prints a one-line receipt. Saying *"Undo pivot"* restores the previous decisions in one step.
3. During normal implementation, your agent runs `mem brief "<topic>"` (`<350` tokens) before editing unfamiliar modules, saves uncertain ideas as `proposed` drafts, and runs `mem done <id> --head` when commits land.

### 3. When to stay invisible vs. open `mem tui` vs. open the HTML map

1. Ninety percent of your time stays invisible inside your normal AI chat (`brief`, `diverge_options`, `pivot_direction`, and `done`), while `.agents/memory/OVERVIEW.md` keeps an always-current Mermaid diagram and review table readable right on GitHub mobile.
2. Nine percent of your time uses the direct-disk terminal board (`mem tui`, `mem rex tui`, or `mem tui --mobile` for `<= 46`-column phone screens) over SSH or locally. Every action writes directly to `.agents/memory/shards/` with zero servers (`a` / `A` approve, `x` reject, `g` toggle `soft` and `hard` rigidity, `d` complete with Git `HEAD` proof, `b` trace impact, `/` filter).
3. One percent of your time uses the live-saving browser map (`mem ui`, `mem rex ui`, or `mem remote-ui user@host --dir /path/to/repo`). Running `mem ui` transparently starts or reuses a single per-workspace ephemeral loopback server on a free dynamic port (`$XDG_CACHE_HOME/florque-memory/<hash>.ui.json`), forwards it automatically to your phone or desktop browser via `rex open` inside Rex, saves every tap directly to `.agents/memory/shards/` (`Saved to disk`), and shuts itself down automatically 6 seconds after you close the tab (`Done and close` stops it immediately, and `mem export-ui` + `mem apply` cover air-gapped `.html` attachments).

Full SSH and Rex recipes live in the [remote SSH and Rex workflow guide](docs/SSH_AND_REX_GUIDE.md), the [non-technical quickstart](docs/QUICKSTART_NON_TECHNICAL.md), the [template cookbook](docs/SCHEMA_COOKBOOK.md), the [build and verification guide](docs/BUILD_AND_RUN_GUIDE.md), and the offline [engineering blueprint](docs/BLUEPRINT.html).

## Terminal UI (`mem tui` and `mem rex tui`) and immediate browser map (`mem ui`)

Running `mem tui` in any modern terminal (Rex on iPhone or desktop, Ghostty, Kitty, WezTerm, or iTerm2, locally or over SSH) opens a 24-bit Truecolor `#0b0d12` obsidian board with DEC Mode 2026 zero-flicker synchronized draws, SGR mouse and touch hitboxes, 200 ms live file-watch auto-sync, four swimlane columns on wide terminals (`>= 108` cols), focused column tabs in narrow Rex split panes (`< 108` cols), and a phone-width layout (`mem tui --mobile`, `<= 46` cols). Every review action (`a`/`A` approve, `x` reject, `g` toggle `soft`/`hard`, `d` done) persists straight to `.agents/memory/shards/` with zero background processes. When invoked by any coding agent (`!isatty` or `--render` / `--act <op>`), `mem tui` switches automatically to token-clean monochrome snapshots and exits in roughly `2 ms` so agent tool calls never hang.

Running `mem ui` transparently launches or reuses an implicit ephemeral loopback server on a free dynamic `127.0.0.1:<port>`, opens directly onto the stationary four-column memory map at millisecond zero (auto-tunneling via `rex open` on phone or SSH inside Rex), saves every click straight to `.agents/memory/shards/`, and garbage-collects itself automatically 6 seconds after the browser tab closes:

| Tab | What you can do there |
|---|---|
| `1. Memory map` | Browse the stationary four-column card map (Goals, Tasks and work, Proof shipped, System and decisions), toggle `soft` vs. `hard` rigidity locks, trace what breaks if a card changes, and approve drafts inline. |
| `2. Review inbox` | Filter all AI-suggested drafts, approve or discard items in one click, and attach Git `HEAD` proof to complete active tasks. |
| `3. What to track` | Switch between five starter templates or customize card types, fields, links, and rules visually. |
| `4. Start and install` | Copy local, remote SSH, Rex, and zero-command anti-reskin starter prompts for Claude, Cursor, Antigravity, Codex, Pi, OpenCode, or ChatGPT. |

## Why use a checked graph instead of Markdown notes

A folder of `.md` files grows contradictory over time, relationships stay buried inside paragraphs, and old architecture notes over-constrain creative exploration because every file looks equally binding.

![Six Markdown files on the left, the same items connected as a graph on the right](docs/img/plain-vs-graph.svg)

In `florque-memory`, each card has a defined type (such as `Goal`, `WorkItem`, `Deliverable`, `Document`, `Component`, `Decision`, `Character`, or `Claim`), named links (`serves`, `targets`, `addresses`, `supersedes`), and governance rigidity (`hard`, `soft`, `bet`). Four built-in checks keep agents in sync without trapping you in yesterday's design:

1. `hard` invariants and `voice` rules stay active across every brainstorm and pivot, while `soft` conventions yield whenever you ask to explore fresh options or change direction.
2. New AI suggestions can be saved with `--draft` in `proposed` status, waiting in your review inbox or `mem pending` queue instead of polluting active project truth.
3. Marking a task `done` requires a linked `Deliverable` card carrying a commit SHA, pull request URL, or artifact path (`mem done <id> --head` attaches the current Git commit in one call).
4. Cards imported with `mem import` or `mem migrate` stamp the source file's SHA-256 digest and surface `stale_docs` warnings in `brief`, `context`, and `doctor` whenever the file changes on disk.

## Developer reference

`mem` (`v0.4.0-blood`) is compiled ahead of time in Blood `v0.0.26` (`--opt z --lto full`) into a `1,617,104-byte` (`1.54 MB`) native Mach-O binary on macOS arm64 (linking only `/usr/lib/libSystem.B.dylib`) and standalone static `musl` ELF binaries on Linux (`1.67 MB` on `arm64`, `1.87 MB` on `x86_64`). Cold CLI validation completes in `3.18 ms`, which is 46x faster than the Python `.venv` baseline. Full details live in the [developer guide](docs/DEVELOPER_GUIDE.md) and the [Blood architecture and benchmark report](BLOOD_COMPARISON.md).

### Common CLI commands

```sh
# Anti-reskin creative divergence and conversational pivots (called automatically by AI agents)
mem diverge "give me 8 options for settings UI" # Mask soft UI ADRs and emit 8 orthogonal structural axes
mem diverge "давай по новой 6 вариантов боя"    # Auto-detect Russian + gameplay + fresh reset (0 canon reskins)
mem brief "settings layout" --wild              # Compact <350-token briefing with soft ADRs masked out
mem pivot "Diegetic cockpit switches UI"        # Park old soft UI ADRs as superseded and open a new bet
mem pivot --undo                                # Restore superseded decisions and archive the abandoned bet

# Onboarding, global skill, brownfield migration, and remote SSH bootstrap
mem install-global                              # Install ~/.agents/skills/florque global bootstrapper skill
mem migrate .                                   # Infer domain schema and import code modules, GLOSSARY.md, and ADRs
mem install -y --preset software_architecture   # Create .agents/memory/shards/, skills, and portable .mcp.json
mem push-ssh user@host --dir /srv/app --migrate # Push or fetch matching static mem binary on SSH host and migrate
mem doctor --fix                                # Check and repair workspace files, .mcp.json, locks, and stale_docs

# Rex split-pane HUD, direct-disk TUI (desktop + mobile), auto-GC live web UI, and MCP
mem ui                                          # Live-saving ephemeral web map (auto-shuts down 6s after tab close)
mem rex ui                                      # Tunnel live-saving auto-GC web map to phone/laptop browser in Rex
mem remote-ui user@host --dir /srv/app          # Coupled SSH tunnel + remote ephemeral UI (exits when tab closes)
mem rex tui                                     # Open live-syncing Truecolor TUI in a Rex side split pane
mem tui                                         # Direct-disk Truecolor mouse + 200 ms live-watch terminal board
mem tui --mobile --plain                        # 46-column compact phone layout for mobile terminals and chat
mem export-ui --stdout > florque-map.html       # Emit an air-gapped static HTML map snapshot (pair with mem apply)

# Everyday queries (~3.2 ms cold) and 1-call lifecycle
mem brief "payment retries"                     # Compact <350-token briefing with rigidity/aspect tags and stale_docs
mem search "payment retries" --explain          # Hybrid BM25, subword/concept cosine, and 1-hop graph boost
mem pending && mem approve --all                # Inspect and promote proposed drafts to active
mem done task-1 --head                          # Create a Deliverable from Git HEAD and mark task-1 done in one call
mem validate                                    # Audit every stored card, link, rule, and quarantined field
```

### Build from source

`Makefile` and `mise.toml` download and verify the pinned Blood `0.0.26` compiler archive by SHA-256 into `.toolchain/blood-0.0.26/`. You do not need Python or `uv` to build or test the repository. See [`docs/BUILD_AND_RUN_GUIDE.md`](docs/BUILD_AND_RUN_GUIDE.md) for every target (`make help`).

```sh
make setup          # Download and SHA-256-verify Blood 0.0.26 into .toolchain/
make build          # Build the 1.54 MB LTO single binary at dist/mem
make release-assets # Build macOS arm64 + static Linux x86_64/arm64 binaries + dist/checksums.txt
make build-desktop  # Build dist/florque-desktop-studio and dist/Florque Studio.app
make open-desktop   # Launch the native macOS Metal desktop app with a sharded sample graph
make ui             # Launch the live-saving auto-GC ephemeral HTML visual app
make tui            # Render or interact with the terminal board via dist/mem tui
make check-all      # Run check, lint, 18/18 native tests, video verify, and empty-/tmp binary test
```

## Release v0.4.0 binaries, auto-GC UI, TUI, video, and verification summary

The native Blood implementation (`v0.4.0-blood`) ships on branches `develop` and `exp/blood-rewrite` (with the original Python upstream preserved on `legacy/python-upstream` at `c915b90`), and prebuilt static binaries are published on GitHub Release `v0.4.0` (`andrew-vos/florque-memory`).

| Artifact | Path | Size and verification |
|---|---|---|
| macOS arm64 single binary | `dist/mem` / `dist/mem-macos-arm64` (`make build`) | `1,617,104 bytes` (`1.54 MB`), Mach-O arm64 linking only `/usr/lib/libSystem.B.dylib`, embeds 7 schemas, global `florque` skill, anti-reskin `diverge`/`pivot`, direct-disk Truecolor + `--mobile` `mem tui`, 4-trigger auto-GC `mem ui`, and `172,716-byte` visual app |
| Static Linux `musl` binaries | `dist/mem-linux-arm64` and `dist/mem-linux-x86_64` (`make release-assets`) | `1,748,816 bytes` (`1.67 MB` `aarch64`) and `1,960,624 bytes` (`1.87 MB` `x86-64`), statically linked stripped ELF executables (`0` shared libraries) |
| Native macOS Metal desktop app | `dist/Florque Studio.app` and `dist/florque-desktop-studio` (`make open-desktop`) | `1,756,211 bytes` (`1.67 MB`), compiled via Blood `pkg/ui` (`ui/desktop_studio/studio_app.blood`, `1,236` LOC) |
| Live-saving auto-GC browser app | `ui/studio.html` (`mem ui`, `mem rex ui`, `mem remote-ui`, `export-ui`) | `172,716 bytes` (`4,270 lines`), 390px iPhone touch UI + real-time shard saving + 6s tab-close auto-GC, `0` external URLs, `[]` on `impeccable detect` |
| 1080p60 Bloodshot product film | `video/florque-memory-demo.mp4` (`make video`) | `18,546,134 bytes` (`17.7 MiB`), `68.0s` `1920x1080` @ 60fps + 48 kHz stereo AAC (`-16.21 LUFS`), `12.5 pt` minimum font floor, `4,080/4,080` frames `CLEAN` on `bloodshot verify` |
| Blood compiler and test gates | `blood/`, `ui/desktop_studio/`, and `video/florque_memory_demo/` (`make check-all`) | `25,618` Blood LOC across 31 `.blood` files, `0` errors, `0` lints, `0` dead definitions, `18/18` native test suites passed |

## Remote SSH, mobile, and Rex workflow guide

Florque Memory (`mem`) is a single static native binary compiled from Blood (`v0.0.26`) with zero runtime dependencies. Every action works symmetrically across `mem tui` and the HTML visual map, across every AI harness (Claude Code, Claude mobile, Codex, Antigravity, Pi, OpenCode, and Cursor), and across local machines, remote Linux (`x86_64` and `arm64`) SSH hosts, Rex sessions, and GitHub repositories.

### Transparent live persistence and automatic server garbage collection

When you open the HTML UI (`mem ui` or `mem remote-ui`), you never manage ports, run `mem serve` by hand, copy-paste changes, or hunt down background processes:

1. **Direct real-time saving to `.agents/memory/shards/`**. Running `mem ui` checks a single-instance per-workspace lease (`$XDG_CACHE_HOME/florque-memory/<workspace-xxh64>.ui.json`), picks a free loopback port (`127.0.0.1:<port>`), starts a detached `_serve-ephemeral` worker in milliseconds, opens the browser (`rex open http://127.0.0.1:<port>/` inside Rex so remote SSH ports tunnel straight to your phone or laptop browser, or `open` / `xdg-open` locally), and returns control to your terminal or agent immediately. Every tap on `Approve`, `Discard`, `Done`, or `Lock as hard` writes straight to `.agents/memory/shards/*.jsonl` (`Saved to disk` indicator in the top bar).
2. **Four automatic shutdown triggers (zero zombie servers)**.
   - Closing the browser tab fires `navigator.sendBeacon('/api/bye')`. After a 6-second grace window (allowing `Cmd+R` page reloads to reconnect cleanly), `_serve-ephemeral` flushes disk state, unlinks `.ui.json`, and exits `0`.
   - Tapping **Done and close** in the top bar (or running `mem ui --stop`) sends `POST /api/shutdown`, unlinks `.ui.json`, and exits `0` immediately.
   - If spawned and no browser connects within 90 seconds, `_serve-ephemeral` unlinks `.ui.json` and exits `0`.
   - Every open tab sends a 15-second `/api/heartbeat` (and refreshes on `visibilitychange`). If a phone screen locks and iOS freezes Safari without sending `pagehide`, missed heartbeats and the 10-minute idle timer unlink `.ui.json` and exit `0` automatically.
3. **Coupled local and remote cleanup over plain SSH (`mem remote-ui`)**. When you run `mem remote-ui user@host --dir /srv/my-project` from a laptop without Rex, the SSH `-L` tunnel couples directly to remote `_serve-ephemeral`. Closing your local browser tab stops remote `_serve-ephemeral` after 6 seconds and exits the local `ssh` tunnel process automatically, leaving zero leftover processes on either machine.
4. **Zero-server direct-disk `mem tui` and air-gapped fallback**. In `mem tui` (interactive TTY, `mem rex tui`, `mem tui --mobile`, or agent `mem tui --act`), every mutation writes straight to `.agents/memory/shards/*.jsonl` with zero servers at all. And if you ever open a static `file://` snapshot exported via `mem export-ui` in an air-gapped sandbox where `/api/ping` is unreachable, `ui/studio.html` automatically stages a 1-line `florque apply:` token that `mem apply` commits in one step.

### Mobile workflow (Rex on iPhone, Claude mobile, and GitHub mobile)

1. **Ask in plain chat from anywhere**. Installing `mem` once (`install.sh` or `mem install-global`) places the global bootstrapper skill at `~/.agents/skills/florque/SKILL.md` and `~/.claude/skills/florque`. From any folder on your phone or laptop, say:
   > "Install and set up Florque for my `seamwood` game project (either in GitHub or on any machine reachable by Rex), and open the UI so I can review it."
   Your agent locates `seamwood` locally, across connected `rex` hosts (`rex hosts check --json`), or on GitHub (`gh repo list`), runs `install.sh -y --migrate --mcp --dir <repo>`, and opens the UI.
2. **Thumb-friendly iPhone ergonomics (`360px` to `430px`)**.
   - On phone screens, `ui/studio.html` provides 44px touch targets, two-finger pinch zoom, one-finger pan, and an `All | Goals | Tasks | Proof | System` column pill bar that frames each column at full readable card width without squinting.
   - Inside Rex on iPhone, `mem ui` tunnels the ephemeral live-saving server via `rex open http://127.0.0.1:<port>/` so every tap saves straight to disk and the server shuts down 6 seconds after you close the tab.
   - On GitHub mobile, every write updates `.agents/memory/OVERVIEW.md` with a rendered Mermaid `flowchart LR` and Pending Review table; in mobile terminals or chat bubbles, `mem tui --mobile` renders a crisp `<= 48`-column stack.

### When to stay in chat vs open `mem tui` vs open `mem ui`

1. **90% of daily work stays invisible in chat**. Your agent runs one `mem brief "<topic>"` lookup (`<350` tokens), calls `diverge_options` automatically when you ask for multiple options so you never get 10 reskins, calls `pivot_direction` when you switch directions, and runs `mem done <id> --head` when commits land.
2. **9% happens in `mem tui` (`mem rex tui` or `mem tui --mobile`)**. Watch cards update live every 250 ms alongside your coding agent over SSH and approve, reject, complete, or toggle `soft` and `hard` rigidity directly on disk with zero servers.
3. **1% uses `mem ui` (or `mem remote-ui`)**. Open the browser map for 50+ card visual exploration, mobile touch review, or visual template editing, with automatic real-time saving and 6-second auto-shutdown on tab close.

### Step 1: Install on a remote SSH host in one command

Open a terminal or Rex pane on the remote machine (`Linux x86_64`, `Linux arm64`, or `macOS arm64`) and run:

```sh
curl -fsSL https://raw.githubusercontent.com/andrew-vos/florque-memory/develop/packaging/install.sh | sh -s -- -y --migrate --mcp
```

Or push Florque to a remote SSH host directly from your local Mac:

```sh
mem push-ssh user@host --dir /srv/my-project --migrate
```

The installer verifies `mem-linux-x86_64`, `mem-linux-arm64`, or `mem-macos-arm64` against `checksums.txt`, links `~/.local/bin/mem`, installs the global `~/.agents/skills/florque` and `~/.claude/skills/florque` skill, migrates the target repository, and prints `export PATH="$HOME/.local/bin:$PATH"` guidance if `~/.local/bin` is missing on bare Linux SSH shells.

### Step 2: Universal harness pickup and cross-OS self-healing

| Harness | Mobile / SSH / Desktop surface | How it discovers Florque |
|---|---|---|
| Claude Code & Claude mobile | Terminal TUI over SSH, Remote Control, GitHub cloud | Global `~/.claude/skills/florque`, repo `.claude/skills/<slug>-memory`, `.mcp.json`, and `.agents/memory/OVERVIEW.md` |
| Google Antigravity (AGY) | Rex mobile / CLI over SSH & Desktop workspace | Global `~/.agents/skills/florque`, repo `.agents/skills/<slug>-memory/SKILL.md`, and `.mcp.json` |
| Codex, Pi, OpenCode | Mobile / SSH TUI & cloud sandboxes | Global `~/.agents/skills/florque` and repo `.agents/skills/<slug>-memory/SKILL.md` + `./.agents/skills/<slug>-memory/scripts/mem` |
| Cursor | Desktop Remote-SSH & local workspace | Global `~/.agents/skills/florque`, repo `.agents/skills/<slug>-memory/SKILL.md`, and `.mcp.json` |

Whenever a repository moves between macOS (`arm64`) and Linux (`x86_64` or `arm64`), `./.agents/skills/<slug>-memory/scripts/mem` checks `uname -sm` and auto-downloads and SHA-256-verifies the matching static binary on first call.

### Step 3: Full action parity across `mem tui` and `mem ui`

```sh
# 1. Live TUI split pane in Rex, full terminal over SSH, or 46-col phone view (0 servers, direct shard writes)
mem rex tui
mem tui
mem tui --mobile
# Interactive keys & mouse: h/j/k/l move | b impact | a/A approve | x reject | d done(HEAD) | g soft/hard | / filter | q quit

# 2. Non-blocking agent TUI actions (works identically across Claude Code, Codex, AGY, Pi, OpenCode, Cursor)
mem tui --render --width 110
mem tui --act approve:wi-prop-retry
mem tui --act reject:wi-obsolete
mem tui --act rigidity:dec-ui-sheet:hard
mem tui --act done:wi-webhook-dedup

# 3. Implicit ephemeral live-saving HTML map (auto-shuts down 6s after tab close, or via Done and close / --stop)
mem ui
mem remote-ui user@host --dir /srv/my-project
mem ui --stop

# 4. Air-gapped static HTML export & 1-line batch apply (only needed when no host machine is reachable)
ssh user@host "cd /srv/my-project && ~/.local/bin/mem export-ui --stdout" > map.html
mem apply "florque apply: approve wi-prop-retry; rigidity dec-ui-sheet=hard; done wi-webhook-dedup=commit:HEAD"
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

#### Option A: Implicit ephemeral live-saving UI (`mem ui`) and persistent OpenAPI server (`mem serve`)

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

You can talk to your assistant normally without memorizing commands or field names. Here are seven prompts you can adapt.

#### Get genuinely different options instead of reskins
> "Give me 8 genuinely different options for our settings UI."

Normally, project memory makes AI repeat slight visual variations of whatever you already built. When you ask for options or say "start from scratch", your assistant automatically runs `diverge_options`, which hides old `soft` layout habits while keeping your `hard` safety rules and writing voice so every option explores a distinct interaction model.

#### Pivot to a new direction in one sentence (with undo)
> "Scrap the old UI, let's build option #7."

Your assistant calls `pivot_direction`, marks the old `soft` UI decisions as `superseded` so they stop pulling future chats backward, and saves your chosen direction as an active `bet`. If you change your mind, say "Undo that pivot" to restore the previous decisions in one step.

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

### Step 3: Explore visually on your phone or computer (saves automatically, shuts down when closed)

You can review and edit your memory map from an iPhone, Android phone, tablet, or laptop with zero manual server setup:

1. **Open from mobile or desktop chat**. Just tell your assistant *"Open the Florque UI so I can review it."* `mem ui` opens your interactive map immediately (forwarding automatically to your phone or laptop browser inside Rex) and shows a green **Saved to disk** badge in the top bar. Every time you tap `Approve`, `Discard`, `Done`, or `Lock as hard`, your change saves directly to your project files in real time.
2. **Automatic cleanup when you close the tab**. You never have to stop a background process. Closing the browser tab (or tapping **Done and close** in the top bar) shuts the temporary helper server down automatically within 6 seconds. (If you ever open an offline exported `.html` file attached to an email or pull request, a bottom bar lets you copy one `florque apply:` line into chat instead.)
3. **Thumb-friendly phone layout**. On phone screens (`360px` to `430px`), tap `Goals`, `Tasks`, `Proof`, `System`, or `All` above the map to frame cards at full readable width, pinch with two fingers to zoom, and use 44px touch buttons throughout `Memory map`, `Review inbox`, `Templates`, and `Setup`. On GitHub mobile, `.agents/memory/OVERVIEW.md` also renders an always-updated Mermaid diagram of your project.

## Blood architecture, single-binary verification, and language comparison

This report documents primary research on `anomalyco/blood` (`v0.0.26`) and `anomalyco/bloodshot` (`v0.1.0`), the architecture of the native `florque-memory` binary (`v0.4.0-blood`), the zero-command anti-reskin creative divergence and conversational pivot engine, static Linux `musl` cross-compilation for remote SSH and Rex workflows, measured benchmarks against the Python baseline, and an engineering comparison across five languages.

### Primary research on Blood and Bloodshot

#### Blood (`anomalyco/blood` v0.0.26)

Blood ([github.com/anomalyco/blood](https://github.com/anomalyco/blood)) is a self-hosting systems language built by Anomaly that compiles to native Mach-O and static `musl` ELF binaries through LLVM and Clang 16+. Supported targets include `macos-arm64`, `linux-x86_64`, `linux-arm64`, `x86_64-unknown-linux-musl`, `aarch64-unknown-linux-musl`, and freestanding `wasm32-unknown-unknown`. An incremental content-addressed query store allows warm type and ownership checks (`blood check`) to finish in roughly `5 ms`.

Memory management relies on compile-time value ownership (`view T` borrows by default, `mut` exclusive references, `move` transfers, `@derive(Copy)` value structs, and `linear struct` handles that must be consumed once) without garbage collection or hidden reference counting. Side effects are tracked through statically resolved capabilities (`needs { std.sys.Fs, std.sys.Clock, std.sys.Net, std.sys.Env, std.sys.Process }`), letting tests swap in hermetic in-memory filesystems, deterministic process mocks, and fixed clocks (`provide { std.sys.MemFs(), std.sys.Clock.Fixed, std.sys.Env.Empty, std.sys.Process.Test, std.sys.Stdio.Null }`) with zero runtime vtable cost. Package manifests enforce capability sandboxing at dependency boundaries: `pkg/yaml` runs with `caps: []` and zero FFI, so the compiler guarantees the YAML parser cannot touch disk, network, or environment variables.

Because Blood `0.x` is pre-1.0 and ships breaking language updates alongside `blood rewrite` codemods, `Makefile` and `mise.toml` pin the exact `v0.0.26` compiler archive by SHA-256 (`d057a989731a975d68da322a5cee546b72dff5a0553ae9a7df0bf3cdbe2bf028` on macOS arm64) inside `.toolchain/blood-0.0.26/`. End users and remote SSH servers download and run the compiled `1.54 MB` to `1.87 MB` `mem` binary directly from GitHub Releases and never install the Blood compiler.

#### Bloodshot (`anomalyco/bloodshot` v0.1.0), `pkg/ui`, Truecolor `mem tui`, Ephemeral Auto-GC `mem ui`, and `diverge.blood`

`anomalyco/bloodshot` is a deterministic code-first film studio written in Blood where each `Scene<Rig>` is a pure function from a `u64` nanosecond timestamp to a rendered 16-bit linear frame, backed by Apple Silicon MetalRT / WGSL path tracing and 48kHz BS.1770-4 audio mastering. Its native desktop viewer (`bloodshot.viewer`) is built on Blood's first-party `pkg/ui` GPU windowing toolkit (`ui.app.run`) and uses a `#0b0d12` dark obsidian stage.

We integrated six subsystems into `florque-memory` (`25,618` lines across 31 `.blood` source files):

1. `blood/diverge.blood` (`1,137` lines) implements the Zero-Command Anti-Reskin Creative Divergence and Conversational Pivot Engine (`mem diverge` / `diverge_options`, `mem pivot` / `pivot_direction`, and `mem apply` / `apply_review_patch`). It auto-infers `aspect` (`voice`, `ui`, `gameplay`, `arch`, `ops`) and `rigidity` (`hard`, `soft`, `bet`) across English and Russian prompts, preserves `voice` copywriting rules and `hard` safety invariants, masks `soft` ADR bodies into short `anti_anchors` to eliminate Pink-Elephant anchoring, allocates `3..12` mandatory non-overlapping 3-tier structural mechanisms (`canon_refinement`, `orthogonal_mechanism_swap`, `out_of_frame_wildcard`) plus a clean-room `blind_subagent_prompt`, and parks retired `soft` ADRs as `superseded` with 1-step `mem pivot --undo`.
2. `ui/studio.html` (compiled directly into `dist/mem` via `blood/embedded_studio.blood`, `172,651 bytes`) and `blood/ui_server.blood` (`1,083` lines) provide a zero-CDN browser app served by an implicit, single-instance-per-workspace ephemeral loopback server (`$XDG_CACHE_HOME/florque-memory/<xxh64>.ui.json`). Every approval, task completion, discard, and `soft` vs. `hard` rigidity toggle saves directly to `.agents/memory/shards/` and `.agents/memory/OVERVIEW.md` in real time (`Saved to disk`), and four deterministic garbage-collection triggers (`pagehide` `sendBeacon('/api/bye')` + 6s reload grace window, `Done and close` `/api/shutdown`, 90s unconnected timeout, and 600s mobile-lock idle timeout) shut the server down automatically with zero leftover processes. In air-gapped `file://` snapshots (`mem export-ui`), an automatic `florque apply: ...` bar pairs with `mem apply`.
3. `blood/tui.blood` (`1,364` lines) provides a zero-C 24-bit Truecolor terminal UI (`mem tui`) with full direct-disk action parity (`a`/`A` approve, `x` reject, `g` toggle `soft` and `hard` rigidity, `d` done with Git `HEAD` proof, `b` impact), DEC Mode 2026 zero-flicker synchronized frames, SGR mouse and touch hitboxes, 200 ms `store_disk_fingerprint` live file-watch auto-sync, wide four-column swimlanes (`>= 108` cols), narrow Rex split-pane tabs (`< 108` cols), `<= 46`-column phone mode (`mem tui --mobile`), revoked-PTY / dropped-SSH EOF exit protection, and automatic non-blocking monochrome snapshots for coding agents.
4. `blood/remote.blood` (`705` lines) and `blood/installer.blood` (`626` lines) integrate directly with the `rex` CLI (`mem rex tui`, `mem rex ui` tunneling the ephemeral auto-GC server to phone or laptop via `rex open`, and MCP `rex_open_tui`), couple `mem remote-ui user@host` SSH tunnels to remote `_serve-ephemeral` so closing the local tab exits both processes cleanly, push static binaries over SSH (`mem push-ssh`), and install the global `~/.agents/skills/florque/SKILL.md` bootstrapper (`mem install-global`).
5. `ui/desktop_studio/studio_app.blood` (`1,236` lines) compiles via `pkg/ui` into a `1.67 MB` (`1,756,211-byte`) native macOS Metal desktop app (`dist/florque-desktop-studio` / `dist/Florque Studio.app`) reading and writing sharded `.agents/memory/shards/` directories and `graph.jsonl` directly.
6. `mem export-bloodshot` compiles any project's JSONL actor timeline into a standalone `anomalyco/bloodshot` `Scene<MemoryReplayRig>` `.blood` program (`1080p60` or `4K60`, 8x shutter motion blur, and 48kHz proof-lock harmonic ticks).

### Architecture comparison: Python baseline vs. native Blood binary

| Area | Python `florque-memory` (`legacy/python-upstream`) | Native Blood `dist/mem` (`v0.4.0-blood` on `develop` / `exp/blood-rewrite`) |
|---|---|---|
| Runtime and remote SSH install | Requires Python 3.11 to 3.13, `uv`, and a `38 MB` `.venv`; `ladybug` C++ wheel fails on Python 3.15 | Single `1.54 MB` macOS arm64 Mach-O or `1.67 MB` / `1.87 MB` static Linux `musl` ELF installed in 1 command via `install.sh` or `mem push-ssh` |
| Primary storage and cache boundary | Binary `.lbdb` + `.wal` files ignored by Git with single-writer C++ file locks | Sharded Git JSONL (`.agents/memory/shards/_meta.json`, `<ClassName>.jsonl`, `_edges.jsonl`), auto-generated GitHub-mobile `.agents/memory/OVERVIEW.md`, per-shard `mem merge-driver`, and out-of-repo XDG `.fidx` search index |
| Ideation and direction pivots | Static ADR text causes LLMs to output 10 reskins of existing designs | `rigidity` (`hard \| soft \| bet`) + `aspect` (`voice \| ui \| gameplay \| arch \| ops`), automatic `diverge_options` soft-ADR masking and 3-tier orthogonal axes, `brief --wild`, and 1-step reversible `pivot_direction` (`--undo`) |
| Brownfield onboarding and doc drift | Manual greenfield ontology setup only | `mem migrate`, `mem infer-domain [--apply]`, and `mem import` discovering code manifests and modules alongside `GLOSSARY.md`, ADRs, and Markdown links with SHA-256 `stale_docs` drift detection |
| Universal harness pickup | Manual per-client setup | Global `~/.agents/skills/florque` bootstrapper (`mem install-global`), repo `.agents/skills/` + `.claude/skills/` symlink, portable relative `.mcp.json`, and self-healing cross-OS `scripts/mem` |
| Search | Substring `CONTAINS` scan | Four-field Porter-stemmed BM25 + 256-dim subword trigram and domain-concept cosine + Reciprocal Rank Fusion ($k=60$) + $1/\sqrt{\deg(v)}$ 1-hop graph boost backed by out-of-repo XDG `.fidx` |
| Visual, TUI, Rex, and SSH surfaces | Docker-based `scripts/explore.sh` cloning and building Ladybug Explorer | Live-saving 4-trigger auto-GC `mem ui` / `mem rex ui`, coupled `mem remote-ui`, direct-disk Truecolor + `--mobile` `mem tui`, `pkg/ui` Metal desktop app, and `mem export-bloodshot` |

### Benchmarks and multi-platform binary verification

All timings were measured on Apple Silicon macOS arm64 (Apple Clang 21.0.0, Blood `v0.0.26` with `--opt z --lto full`, compared against the Python `.venv` running `ladybug 0.22.3` over 10 consecutive runs after warmup):

| Metric | Python `florque-memory` (`legacy/python-upstream`) | Native Blood `dist/mem` (`v0.4.0-blood`) | Measured difference |
|---|---|---|---|
| macOS arm64 binary (`dist/mem-macos-arm64`) | `38 MB` `.venv` + Python runtime + external YAML/UI files | `1.54 MB` (`1,617,104 bytes`), Mach-O linking `/usr/lib/libSystem.B.dylib` only (`172.7 KB` mobile+desktop HTML UI + Truecolor TUI + divergence engine + global skill + 7 schemas embedded) | ~25x smaller, 0 sidecar files |
| Static Linux binaries (`dist/mem-linux-arm64`, `dist/mem-linux-x86_64`) | Requires Python + compiler toolchain on remote SSH host | `1.67 MB` (`1,748,816 bytes` `aarch64`) and `1.87 MB` (`1,960,624 bytes` `x86_64`), statically linked stripped `musl` ELF executables | 0 shared library dependencies on bare Linux |
| Cold `describe --format json` | `55.24 ms/call` | `3.26 ms/call` | 16.9x faster |
| Cold `validate` | `147.70 ms/call` (`.venv`) / `161.13 ms` (`uv run`) | `3.18 ms/call` | 46.4x to 50.7x faster |
| Cold hybrid `search --explain` / `brief` / `diverge` | Substring scan only (~150 ms) | `3.16 ms/call` | ~47x faster with XDG `.fidx` index and soft-ADR context masking |
| Verification gate (`make check && make lint && make test`) | `pytest` (~2.8 s in `.venv`) | `0` errors, `0` lints, `0` dead definitions, `18/18` native test suites passed | Compile-time ownership and capability checks |

### Five-language comparison

| Criterion | Blood (`v0.0.26`, pinned) | Python | Rust (`1.85+`) | Go (`1.24+`) | Zig (`0.14+`) |
|---|---|---|---|---|---|
| Single-binary size (including embedded HTML UI, Truecolor TUI, divergence engine, and schemas) | `1.54 MB` macOS / `1.67 to 1.87 MB` static Linux `musl` (`--opt z --lto full`) | `38 MB` `.venv` (or `35 to 60 MB` PyInstaller bundle) | `2.5 to 5.0 MB` stripped LTO | `7 to 12 MB` static binary | `1.0 to 2.1 MB` |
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

### 6. Zero-command anti-reskin divergence and conversational pivots (`rigidity`, `aspect`, `mem diverge`, `mem pivot`)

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

### 7. Universal human and agent TUI (`mem tui` and `mem rex tui`)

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

### 8. Implicit ephemeral `mem ui` auto-GC lifecycle, remote SSH HTML access, and OpenAPI endpoints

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
