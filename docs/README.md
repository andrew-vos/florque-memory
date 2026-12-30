# Florque Memory documentation

Florque Memory (`mem`) stores project plans, system architecture, and custom domain facts in a rule-checked graph. The engine compiles from Blood (`anomalyco/blood` `v0.0.26`) into one `<1.5 MB` static native binary that embeds the bundled schemas, sharded Git JSONL storage (`.agents/memory/shards/*.jsonl` with an out-of-repo XDG `.fidx` index), brownfield code and Markdown migration (`mem migrate`), a live Truecolor mouse-enabled terminal board (`mem tui` and `mem rex tui`), an MCP server (`mem mcp`), OpenAPI 3.1 Actions (`/openapi.json`), and an immediate-open visual app (`mem ui`, `mem remote-ui`, `mem rex ui`, and `ui/desktop_studio/`).

## Guides

| Guide | Who it is for | What it covers |
|---|---|---|
| [Remote SSH and Rex workflow guide](./SSH_AND_REX_GUIDE.md) | Developers working over SSH and inside Rex (`rex`) | 1-line zero-dep remote install, automatic pickup across Claude Code / Codex / Antigravity / Pi / OpenCode / Cursor, `mem migrate .`, live `mem rex tui` split panes, `mem remote-ui` / `rex open` / `export-ui --stdout`, and when to use chat vs TUI vs HTML |
| [Build, run, and verification guide](./BUILD_AND_RUN_GUIDE.md) | Anyone building or testing this repo locally | Building `dist/mem`, `dist/Florque Studio.app`, and static Linux `musl` binaries, launching the immediate-map web app, Metal desktop app, and `mem tui`, watching `video/florque-memory-demo.mp4`, and running `make check-all` |
| [Quickstart for non-technical users](./QUICKSTART_NON_TECHNICAL.md) | Writers, marketers, researchers, product managers | Drag `Florque-Memory.mcpb` into Claude Desktop, enable the Antigravity plugin, or connect a ChatGPT Custom GPT with plain-English prompts and the immediate-open visual map |
| [Developer guide](./DEVELOPER_GUIDE.md) | Software engineers and multi-agent teams | `curl`, `npx`, and `mem migrate` onboarding, sharded Git JSONL + out-of-repo XDG `.fidx` cache, 3-way Git merges, `<350`-token `mem brief`, `mem done --head`, live Truecolor `mem tui`, and HTTP/SSE endpoints |
| [Schema cookbook](./SCHEMA_COOKBOOK.md) | Anyone modeling custom subjects | Custom types, fields, links, rules, and task bridges across five complete YAML recipes |
| [Engineering blueprint (HTML)](./BLUEPRINT.html) and [Markdown](./BLUEPRINT.md) | Architects and reviewers | Self-contained offline architecture walkthrough, benchmark charts, embedded live visual app, and searchable `.blood` source browser |

## Packaging and bundles (`../packaging/`)

`packaging/install.sh` is a zero-dependency POSIX installer (`curl -fsSL https://raw.githubusercontent.com/andrew-vos/florque-memory/develop/packaging/install.sh | sh`) supporting `-y`, `--migrate`, `--dir <path>`, and `--mcp`. It pulls `mem-macos-arm64`, `mem-linux-x86_64`, or `mem-linux-arm64` from GitHub Releases, verifies SHA-256 against `checksums.txt`, links `~/.local/bin/mem`, and wires `.agents/skills`, `.claude/skills`, and portable relative `.mcp.json`.

`packaging/npm/` provides the `@florque/memory` `npx` wrapper using prebuilt OS and CPU `optionalDependencies` (`darwin-arm64`, `darwin-x64`, `linux-x64`, `linux-arm64`, `windows-x64`).

`packaging/mcpb/manifest.json` defines the Claude Desktop `manifest_version: "0.3"` binary bundle (`bin/mem` plus a five-template `user_config` form).

`packaging/antigravity-plugin/` holds the Google Antigravity plugin (`plugin.json`, `mcp_config.json`, `rules/AGENTS.md`, and `skills/florque-memory/SKILL.md`).

`packaging/chatgpt-custom-gpt/` contains a four-line `FROM scratch` `Dockerfile` (~1 MB container image), `fly.toml`, and Custom GPT instructions wired to `GET /openapi.json`.

## Visual and terminal apps (`../ui/`, `mem tui`, and Rex)

`mem tui` (and `mem rex tui` for instant Rex split panes) renders a 24-bit Truecolor, SGR mouse-enabled, 250 ms live-syncing terminal board (`1 Goals`, `2 Tasks`, `3 Proof`, `4 System & ADRs`) that adapts automatically to narrow `<108`-column Rex side splits and switches to token-clean non-blocking output (`--render`, `--act <op>`, `tui_render`, `tui_act`) when called by coding agents.

`ui/studio.html` is a standalone visual app compiled directly into `dist/mem` for `mem ui`, `mem remote-ui`, `mem rex ui`, `mem serve`, and `mem export-ui [--stdout]`, and also playable offline as a local file. It opens directly at millisecond 0 onto `Memory map` with an inline collapsible `Pending review` drawer, while `Review inbox`, `Templates`, `Setup`, `TUI preview`, and `Tour` stay one click away in the top bar.

`ui/desktop_studio/` is a native macOS and desktop GPU viewer written in Blood `pkg/ui` (`ui.app.run`) that opens directly on the four-column `Memory map` with inline `Pending review` controls.
