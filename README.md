# florque-memory (Blood Native Single-Binary Edition)

**Shared, rule-checked graph memory for AI agents and the humans steering them — compiled into one `1.13 MB` zero-dependency native binary (`mem`).**

AI assistants (Claude Desktop, Claude Code, ChatGPT Custom GPTs, Google Antigravity, OpenCode, Cursor, Codex) forget context between sessions—or drown in contradictory Markdown notes. **florque-memory** gives your agents a **typed, rule-governed knowledge graph** stored right in your repository as Git-diffable `graph.jsonl`, plus a built-in **4-Lens Visual Studio**, **Stdio MCP server**, and **OpenAPI 3.1 Actions server**—all inside a single executable with **zero Python, zero Docker, and zero sidecar files**.

- **Non-technical users (Claude Desktop, ChatGPT, Antigravity):** jump straight to the [15-Second Non-Technical Quickstart](docs/QUICKSTART_NON_TECHNICAL.md).
- **Software engineers & agent builders:** read on or dive into the [Developer Guide](docs/DEVELOPER_GUIDE.md), [Zero-LinkML Schema Cookbook](docs/SCHEMA_COOKBOOK.md), and [Blood Engineering & Benchmark Report](BLOOD_COMPARISON.md).

---

## Why a Rule-Checked Graph Instead of Markdown Notes?

Plain Markdown files bury relationships inside prose and never stop an agent from marking work "done" without proof or inventing inconsistent field names.

![Six Markdown files on the left, the same items connected as a graph on the right](docs/img/plain-vs-graph.svg)

In **florque-memory**, your workspace has a lightweight **schema** (5 ready-made starter templates built into the binary, or custom **Types, Fields, Links, and Rules** designed visually in the Studio):

1. **Epistemic Quarantine (`proposed` vs. `active`):** Agents can sketch multi-step plans rapidly with `--draft` (`status: proposed`, returning non-blocking warnings) without polluting settled project truth until approved.
2. **Proof-of-Work Completion Gates (`status: done`):** Marking a `WorkItem` as `done` is refused by the engine unless it links (`produces`) a verifiable `Deliverable` (commit SHA, PR URL, document, or artifact URI).
3. **Two Trees + Cross-Domain Bridges:** Connect *what you are doing* (`Project -> Goal -> Initiative -> Task -> Deliverable`) directly to *what you know* (`System -> Component -> DataEntity -> Decision -> Finding`, or Story Worlds, Marketing Claims, Genealogy, Compliance Controls) so you can see the blast radius of every change in 1 click.

---

## 60-Second Install (Zero Python, Zero Docker)

### Option A: One-Line Native Binary Install (macOS & Linux)

```sh
curl -fsSL https://raw.githubusercontent.com/Florque/florque-memory/exp/blood-rewrite/packaging/install.sh | sh -s -- -y
```

 Or via `npx` (platform binary package, zero Python):

```sh
npx @florque/memory install -y
```

### Option B: 1-Click Non-Technical Bundles (No Terminal Needed)

| Client | Package | Setup |
|---|---|---|
| **Claude Desktop** | [`packaging/mcpb/manifest.json`](packaging/mcpb/manifest.json) (`.mcpb` v0.3) | Double-click `Florque-Memory.mcpb`, pick one of the 5 domain templates, and chat. |
| **Google Antigravity** | [`packaging/antigravity-plugin/`](packaging/antigravity-plugin/) | Install plugin (`mcp_config.json` + `AGENTS.md` rule + `SKILL.md`). |
| **ChatGPT (Custom GPT)** | [`packaging/chatgpt-custom-gpt/`](packaging/chatgpt-custom-gpt/) | Run `mem serve --port 8420 --token $TOKEN` (or deploy the `~1.1 MB` `FROM scratch` container) and import `https://<host>/openapi.json` into Custom GPT Actions. |

---

## Everything Inside the Single `1.13 MB` `mem` Binary

Compiled Ahead-of-Time with **Blood `v0.0.26`** (`--opt z --lto full`), `dist/mem` links **only** `/usr/lib/libSystem.B.dylib` on macOS (or static `musl` on Linux) and embeds **all 7 schemas, bridge sets, and the 4-Lens Web Studio** directly in the binary:

```sh
mem install -y --preset software_architecture   # Initialize .agents/memory/graph.jsonl + deduplicated .agents/.claude skill
mem doctor --fix                                # 6-check self-healing workspace & symlink diagnostic
mem ui --port 8420                              # Launch zero-Docker 4-Lens Web Studio + live SSE + OpenAPI 3.1 server
mem mcp                                         # Run native JSON-RPC 2.0 stdio MCP server (10 tools incl. configure_memory_space)
```

### Core CLI Commands (`~3.2 ms` Cold Latency)

```sh
# 1. Inspect your active memory space (Markdown guide or JSON schema)
mem describe
mem describe --class WorkItem --format json

# 2. Sketch a draft plan progressively (returns warnings instead of blocking brainstorming)
mem remember WorkItem --draft -p id=init-auth -p title="Passkey Login" -p summary="WebAuthn rollout" -p kind=initiative -p part_of=proj-1

# 3. Atomically create/update mutually-linked items & proof-of-work Deliverables in 1 transaction
mem remember-batch -j '[
  {"class":"WorkItem","id":"task-1","title":"Add WebAuthn challenge","summary":"FIDO2 verify","kind":"task","part_of":"init-auth","produces":["deliv-1"],"status":"done"},
  {"class":"Deliverable","id":"deliv-1","title":"PR #108","summary":"WebAuthn implementation","kind":"commit","uri":"https://github.com/org/repo/pull/108","part_of":"proj-1"}
]'

# 4. Hybrid BM25 + subword/concept cosine + 1-hop graph-boosted search
mem search "authentication challenge" --mode hybrid --explain

# 5. Full working context before starting a task (ancestors to root, inherited goals, domain bridges)
mem context task-1

# 6. Export standalone zero-CDN HTML Studio snapshot or deterministic anomalyco/bloodshot .blood film scene
mem export-ui --out studio-snapshot.html
mem export-bloodshot --out sprint_replay.blood
```

---

## 4-Lens Visual Studio (`mem ui` & `ui/desktop_studio/`)

Replaces the legacy Docker-based `scripts/explore.sh` Ladybug Explorer with two zero-Docker interfaces inspired by `anomalyco/bloodshot`'s `#0b0d12` obsidian stage:

1. **Embedded 4-Lens Web Studio ([`ui/studio.html`](ui/studio.html), compiled directly into `dist/mem`):**
   - **Lens 1 — Bridged Constellation & Blast-Radius Canvas:** Layered Sugiyama DAG & Force modes separating Work (`Project -> Goal -> WorkItem -> Deliverable`) from Domain (`System -> Component -> Finding`) with dashed gold bridge arcs and 1-click N-hop blast-radius shockwaves.
   - **Lens 2 — Epistemic Quarantine & Proof-of-Work Desk:** Approve or archive `proposed` agent drafts in 1 click, and test/satisfy the `Deliverable` proof-of-work completion gate.
   - **Lens 3 — Visual Zero-YAML Schema Designer:** Pick from **5 starter templates** (*Software Architecture*, *Story & Worldbuilding*, *Marketing Claims & Proof*, *Genealogy & Research*, *Compliance & Audit*), edit Types/Fields/Links/Rules visually with a live static grounding prover, and copy Friendly YAML, MCP JSON, or OpenAPI cURL commands.
   - **Lens 4 — Agent Activity Scrubber & Bloodshot Film Exporter:** Scrub chronologically across agent actors and export a deterministic `anomalyco/bloodshot` `Scene<MemoryReplayRig>` `.blood` program (`1080p60` / `4K60` + 48kHz BS.1770-4 audio harmonics).
2. **Native Blood GPU Desktop App ([`ui/desktop_studio/studio_app.blood`](ui/desktop_studio/studio_app.blood)):**
   - Built on Blood's first-party `pkg/ui` Metal/WGPU windowing toolkit (`ui.app.run`) with headless frame testing.

---

## Git-Native Storage (`graph.jsonl`) & Semantic 3-Way Merge Driver

Instead of an opaque, gitignored `.lbdb` binary database with single-writer C++ file-lock collisions:

- **Canonical Deterministic `graph.jsonl`:** Line 1 stores the `meta` identity & BLAKE3 `schema_hash` stamp (`format: 2`); subsequent lines store `node` records sorted by `(class, id)` and `edge` records sorted by `(src, rel, dst)`.
- **Non-Bricking Schema Evolution:** Adding domains to an existing work-only project, renaming `domain_prefix`, or adding optional slots upgrades in place automatically. Narrowing a field's type quarantines uncastable legacy values into `_unmigrated` (`quarantined_fields` in `mem validate`) with **zero data loss**.
- **Built-In Git 3-Way Merge Driver (`mem git-init` / `mem merge-driver %O %A %B`):** Merges concurrent branch edits via slot-level LWW, multivalued set union, OR-Set edges, automatic containment-cycle breaking, and post-merge `status -> proposed` conflict downgrade.

---

## Building From Source (Pinned Blood `v0.0.26`, Zero Python)

Developers never need Python or `uv`. The pinned Blood `0.0.26` compiler is fetched and SHA-256-verified into `.toolchain/blood-0.0.26/` automatically:

```sh
make setup          # Download & SHA-256-verify Blood 0.0.26 into .toolchain/ (or use mise run setup)
make check          # Type & compile-time ownership check across blood/ and ui/desktop_studio/
make lint           # Zero-warning soundness, style, and dead-code gate
make test           # Run all 11 native Blood unit, MemFs integration, and shrinking property test suites
make build          # Build 1.13 MB size- & LTO-optimized single binary -> dist/mem
make install-local  # Install ~/.local/bin/mem and initialize workspace skills
```

---

## Repository Layout

```text
Makefile                   Pinned Blood 0.0.26 SHA-256 bootstrap, check, lint, test, LTO build, musl cross-build
mise.toml                  Zero-Python task runner configuration
blood/                     100% Blood core engine, CLI, MCP server, HTTP/SSE/OpenAPI server, and tests
  package.blood            Capability-sandboxed manifest (`pkg/yaml` with `caps: []`)
  ontology.blood           LinkML + Friendly zero-LinkML parser, static grounding prover, bridges, schema-diff
  casting.blood            Loose CLI/LLM input coercion (string, int, float, bool, date, RFC3339, enums)
  store.blood              Canonical sorted `graph.jsonl`, advisory `.lock`, `.bak` recovery, `_unmigrated` quarantine
  merge.blood              3-way semantic Git merge driver (`mem merge-driver %O %A %B`)
  search.blood             4-field BM25 + Porter stemmer + 256-dim subword/concept cosine + RRF + 1-hop graph boost
  engine.blood             Progressive (`--draft`) & strict ontology rule engine + atomic `remember-batch`
  bundled.blood            All 7 starter ontologies & bridge sets embedded inside the binary
  embedded_studio.blood    Complete zero-CDN 4-Lens `ui/studio.html` embedded inside `dist/mem`
  installer.blood          `mem install`, `.agents`/`.claude` symlink deduplicator, `mem doctor --fix`
  mcp.blood                Native JSON-RPC 2.0 stdio MCP server + zero-YAML `configure_memory_space` tool
  ui_server.blood          Native `std.sys.Net` HTTP/1.1 + SSE Studio & ChatGPT OpenAPI 3.1 Actions server
  ui_export.blood          Static `mem export-ui` HTML bundler
  main.blood               Unified `mem` CLI entry point
  engine_tests.blood       10 native hermetic `MemFs` & `std.Tape` property-based test suites
ui/
  studio.html              Zero-CDN 4-Lens Interactive Web Studio (0 external URLs, 0 Impeccable antipatterns)
  desktop_studio/          Native Blood `pkg/ui` GPU desktop Studio (`studio_app.blood`)
packaging/
  install.sh               POSIX SHA-256 verified single-binary installer
  npm/                     `@florque/memory` npx platform-binary wrapper
  mcpb/                    Claude Desktop 1-click `.mcpb` v0.3 manifest
  antigravity-plugin/      Google Antigravity 1-click plugin (`plugin.json`, `mcp_config.json`, rules, skill)
  chatgpt-custom-gpt/      4-line `FROM scratch` ~1.1 MB Docker deploy + `fly.toml` + Custom GPT instructions
ontologies/                Reference LinkML (`*_linkml.yaml`) and friendly (`workgraph_lite.yaml`) schemas
docs/                      Non-technical quickstart, developer guide, and zero-LinkML schema cookbook
```
