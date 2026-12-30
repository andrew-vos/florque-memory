# Florque Memory documentation

Florque Memory (`mem`) stores project plans, system architecture, and custom domain facts in a rule-checked graph. The engine compiles from Blood (`anomalyco/blood` `v0.0.26`) into one `<1.5 MB` native binary that embeds the bundled schemas, Git-friendly `graph.jsonl` storage, an MCP server (`mem mcp`), OpenAPI 3.1 Actions (`/openapi.json`), and a visual app (`mem ui` and `ui/desktop_studio/`).

## Guides

| Guide | Who it is for | What it covers |
|---|---|---|
| [Build, run, and verification guide](./BUILD_AND_RUN_GUIDE.md) | Anyone running or testing this repo locally | Building `dist/mem` and `dist/Florque Studio.app`, launching the native Metal desktop app, running `make serve` or zero-server `ui/studio.html`, watching `video/florque-memory-demo.mp4`, and running `make check-all` |
| [Quickstart for non-technical users](./QUICKSTART_NON_TECHNICAL.md) | Writers, marketers, researchers, product managers | Drag `Florque-Memory.mcpb` into Claude Desktop, enable the Antigravity plugin, or connect a ChatGPT Custom GPT with plain-English prompts and the visual app |
| [Developer guide](./DEVELOPER_GUIDE.md) | Software engineers and multi-agent teams | `npx` and `curl` installation, pinned Blood `v0.0.26` builds with `mise` and `Makefile`, `graph.jsonl` 3-way Git merges, progressive drafts, hybrid search, and HTTP/SSE endpoints |
| [Schema cookbook](./SCHEMA_COOKBOOK.md) | Anyone modeling custom subjects | Custom types, fields, links, rules, and task bridges across five complete YAML recipes |
| [Engineering blueprint (HTML)](./BLUEPRINT.html) and [Markdown](./BLUEPRINT.md) | Architects and reviewers | Self-contained offline architecture walkthrough, benchmark charts, embedded live visual app, and searchable `.blood` source browser |

## Packaging and bundles (`../packaging/`)

`packaging/install.sh` is a POSIX installer (`curl -fsSL ... | sh -s -- -y`) that verifies the SHA-256 checksum, runs a self-probe check, and installs `mem` into `~/.local/share/memory-engine/bin/<ver>/mem`.

`packaging/npm/` provides the `@florque/memory` `npx` wrapper using prebuilt OS and CPU `optionalDependencies` (`darwin-arm64`, `darwin-x64`, `linux-x64`, `linux-arm64`, `windows-x64`).

`packaging/mcpb/manifest.json` defines the Claude Desktop `manifest_version: "0.3"` binary bundle (`bin/mem` plus a five-template `user_config` form).

`packaging/antigravity-plugin/` holds the Google Antigravity plugin (`plugin.json`, `mcp_config.json`, `rules/AGENTS.md`, and `skills/florque-memory/SKILL.md`).

`packaging/chatgpt-custom-gpt/` contains a four-line `FROM scratch` `Dockerfile` (~1 MB container image), `fly.toml`, and Custom GPT instructions wired to `GET /openapi.json`.

## Visual apps (`../ui/`)

`ui/studio.html` is a standalone visual app compiled directly into `dist/mem` for `mem ui`, `mem serve`, and `mem export-ui`. You can also open it offline in any browser. It organizes work into four views: `1. Start and install` (setup cards, sample prompts, and a 30-second interactive tour), `2. Memory map` (a stationary four-column card map from Goals to Tasks, Proof, and System with an impact view), `3. Review inbox` (human approval for `Needs review` suggestions and proof-backed task completion), and `4. What to track` (five starter templates, a visual type and rule editor, and an optional developer export drawer for YAML, MCP JSON, history playback, and `anomalyco/bloodshot` `.blood` scenes).

`ui/desktop_studio/` is a native macOS and desktop GPU viewer written in Blood `pkg/ui` (`ui.app.run`) that reads and writes `graph.jsonl` directly.
