# florque-memory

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

In `florque-memory`, each card has a defined type (such as `Goal`, `WorkItem`, `Deliverable`, `Document`, `Component`, `Decision`, `Character`, or `Claim`), named links (`serves`, `targets`, `addresses`, `supersedes`), and governance rigidity (`hard`, `soft`, `bet`). Four built-in checks keep agents aligned without trapping you in yesterday's design:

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
