# Florque Memory documentation

Florque Memory (`mem`) stores project plans, system architecture, and custom domain facts in a rule-checked graph. The engine compiles from Blood (`anomalyco/blood` `v0.0.26`) into one `<1.5 MB` native binary that embeds the bundled schemas, sharded Git JSONL storage (`.agents/memory/shards/*.jsonl` with an out-of-repo XDG `.fidx` index), brownfield Markdown migration (`mem migrate`), a universal human and agent terminal board (`mem tui`), an MCP server (`mem mcp`), OpenAPI 3.1 Actions (`/openapi.json`), and an immediate-open visual app (`mem ui` and `ui/desktop_studio/`).

## Guides

| Guide | Who it is for | What it covers |
|---|---|---|
| [Build, run, and verification guide](./BUILD_AND_RUN_GUIDE.md) | Anyone running or testing this repo locally | Building `dist/mem` and `dist/Florque Studio.app`, launching the immediate-map web app and Metal desktop app, driving `mem tui` and `mem migrate`, watching `video/florque-memory-demo.mp4`, and running `make check-all` |
| [Quickstart for non-technical users](./QUICKSTART_NON_TECHNICAL.md) | Writers, marketers, researchers, product managers | Drag `Florque-Memory.mcpb` into Claude Desktop, enable the Antigravity plugin, or connect a ChatGPT Custom GPT with plain-English prompts and the immediate-open visual map |
| [Developer guide](./DEVELOPER_GUIDE.md) | Software engineers and multi-agent teams | `npx`, `curl`, and `mem migrate` brownfield onboarding, sharded Git JSONL + out-of-repo XDG `.fidx` cache, 3-way Git merges, `<350`-token `mem brief`, `mem done --head`, `mem tui`, and HTTP/SSE endpoints |
| [Schema cookbook](./SCHEMA_COOKBOOK.md) | Anyone modeling custom subjects | Custom types, fields, links, rules, and task bridges across five complete YAML recipes |
| [Engineering blueprint (HTML)](./BLUEPRINT.html) and [Markdown](./BLUEPRINT.md) | Architects and reviewers | Self-contained offline architecture walkthrough, benchmark charts, embedded live visual app, and searchable `.blood` source browser |

## Packaging and bundles (`../packaging/`)

`packaging/install.sh` is a POSIX installer (`curl -fsSL ... | sh -s -- -y`) that verifies the SHA-256 checksum, runs a self-probe check, and installs `mem` into `~/.local/share/memory-engine/bin/<ver>/mem`.

`packaging/npm/` provides the `@florque/memory` `npx` wrapper using prebuilt OS and CPU `optionalDependencies` (`darwin-arm64`, `darwin-x64`, `linux-x64`, `linux-arm64`, `windows-x64`).

`packaging/mcpb/manifest.json` defines the Claude Desktop `manifest_version: "0.3"` binary bundle (`bin/mem` plus a five-template `user_config` form).

`packaging/antigravity-plugin/` holds the Google Antigravity plugin (`plugin.json`, `mcp_config.json`, `rules/AGENTS.md`, and `skills/florque-memory/SKILL.md`).

`packaging/chatgpt-custom-gpt/` contains a four-line `FROM scratch` `Dockerfile` (~1 MB container image), `fly.toml`, and Custom GPT instructions wired to `GET /openapi.json`.

## Visual and terminal apps (`../ui/` and `mem tui`)

`ui/studio.html` is a standalone visual app compiled directly into `dist/mem` for `mem ui`, `mem serve`, and `mem export-ui`, and also playable offline as a local file. It opens directly at millisecond 0 onto `Memory map` (a stationary four-column card map from Goals to Tasks, Proof, and System with impact tracing and an inline collapsible `Pending review` quick-approval drawer), while `Review inbox`, `Templates`, `Setup`, `TUI preview`, and `? Tour` stay one click away in the top bar.

`ui/desktop_studio/` is a native macOS and desktop GPU viewer written in Blood `pkg/ui` (`ui.app.run`) that opens directly on the four-column `Memory map` with inline `Pending review` controls and reads and writes sharded or single-file JSONL stores directly.

`mem tui` renders the same four-column memory map and `Pending (N)` queue directly in any terminal, running interactively in human TTY sessions and non-blockingly (`mem tui --render`, `mem tui --act <op>`, `tui_render`, `tui_act`) for any AI coding agent.
