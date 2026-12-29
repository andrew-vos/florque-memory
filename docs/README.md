# Florque Memory Documentation (All-In Blood Edition)

Florque Memory (`mem`) gives AI agents and non-technical users a deterministic, rule-checked knowledge graph compiled from **Blood (`anomalyco/blood` `v0.0.26`)** into a **single `<1.5 MB` zero-dependency native binary** with bundled schemas, Git-mergeable `graph.jsonl` storage, native Stdio MCP (`mem mcp`), ChatGPT Custom GPT OpenAPI 3.1 Actions (`/openapi.json`), and a 4-Lens Interactive Studio (`mem ui` + `ui/desktop_studio/`).

## Start Here

| Guide | Audience | What You'll Do |
|---|---|---|
| [**15-Second Non-Technical Quickstart**](./QUICKSTART_NON_TECHNICAL.md) | Creators, writers, marketers, researchers, PMs | Drag-and-drop `Florque-Memory.mcpb` into Claude Desktop, toggle the Antigravity Plugin, or connect a ChatGPT Custom GPT — zero terminal, zero Python, zero YAML |
| [**Developer Guide**](./DEVELOPER_GUIDE.md) | Engineers & multi-agent builders | 60-second `npx` / `curl` install, `mise` + `Makefile` pinned Blood `v0.0.26` build, Git-native `graph.jsonl` + 3-way merge driver, progressive validation, hybrid RRF search, and `mem ui` / `mem serve` reference |
| [**Domain Schema Cookbook**](./SCHEMA_COOKBOOK.md) | Anyone modeling custom domains | Define custom **Types**, **Fields**, **Links**, **Rules**, and **Work ↔ Domain Bridges** with 5 copy-pasteable recipes (zero LinkML jargon) |

## Packaging & 1-Click Bundles (`../packaging/`)

- **`packaging/install.sh`** — Zero-Python, SHA-256-verified POSIX binary installer (`curl -fsSL ... | sh -s -- -y`).
- **`packaging/npm/`** — `@florque/memory` `npx` wrapper using prebuilt OS/CPU `optionalDependencies` (`darwin-arm64`, `darwin-x64`, `linux-x64`, `linux-arm64`, `windows-x64`).
- **`packaging/mcpb/manifest.json`** — Claude Desktop `manifest_version: "0.3"` one-click `.mcpb` binary bundle (`bin/mem` + 5-preset `user_config`).
- **`packaging/antigravity-plugin/`** — Native Google Antigravity plugin (`plugin.json`, `mcp_config.json`, `rules/AGENTS.md`, `skills/florque-memory/SKILL.md`).
- **`packaging/chatgpt-custom-gpt/`** — 4-line `FROM scratch` `Dockerfile` (~1 MB single-binary container), `fly.toml`, and ready-to-paste Custom GPT Instructions connecting directly to `GET /openapi.json`.

## Interactive UI Stack (`../ui/`)

- **`ui/studio.html`** — Zero-dependency 4-Lens Web Studio (embedded directly into `dist/mem` for `mem ui` / `mem export-ui` and usable standalone offline):
  1. **Constellation & Bridged Architecture DAG** (Layered Sugiyama + Force toggle, glowing `Work ↔ Domain` bridge arcs, 1-click **Blast-Radius Shockwave**, spatial pins, Dark Obsidian `#0b0d12` / Light Editorial toggle)
  2. **Epistemic Quarantine & Proof-of-Work Desk** (`proposed → active` review inbox + `active → done` `Deliverable` proof-of-work gate)
  3. **Visual Zero-YAML Schema Designer** (5 starter templates + live static grounding prover + friendly YAML / MCP JSON / OpenAPI cURL generator)
  4. **Agent Activity Scrubber & `bloodshot` Film Exporter** (chronological actor replay + deterministic `anomalyco/bloodshot` `.blood` scene generator)
- **`ui/desktop_studio/`** — Native macOS/Desktop GPU Studio written in Blood `pkg/ui` (`ui.app.run`), verified with `blood check --all-errors`, `blood lint`, and `blood test --engine native`.
