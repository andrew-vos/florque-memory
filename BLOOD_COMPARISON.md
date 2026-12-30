# Blood architecture, single-binary verification, and language comparison

This report documents primary research on `anomalyco/blood` (`v0.0.26`) and `anomalyco/bloodshot` (`v0.1.0`), the architecture of the native `florque-memory` binary on branch `exp/blood-rewrite`, measured benchmarks against the Python baseline, and an engineering comparison across five languages.

## Primary research on Blood and Bloodshot

### Blood (`anomalyco/blood` v0.0.26)

Blood ([github.com/anomalyco/blood](https://github.com/anomalyco/blood)) is a self-hosting systems language built by Anomaly that compiles to native Mach-O and ELF binaries through LLVM and Clang 16+. Supported targets include `macos-arm64`, `linux-x86_64`, `linux-arm64`, `x86_64-unknown-linux-musl`, `aarch64-unknown-linux-musl`, and freestanding `wasm32-unknown-unknown`. An incremental content-addressed query store allows warm type and ownership checks (`blood check`) to finish in roughly `5 ms`.

Memory management relies on compile-time value ownership (`view T` borrows by default, `mut` exclusive references, `move` transfers, `@derive(Copy)` value structs, and `linear struct` handles that must be consumed once) without garbage collection or hidden reference counting. Side effects are tracked through statically resolved capabilities (`needs { std.sys.Fs, std.sys.Clock, std.sys.Net, std.sys.Env }`), letting tests swap in hermetic in-memory filesystems, empty environments, and fixed clocks (`provide { std.sys.MemFs(), std.sys.Clock.Fixed, std.sys.Env.Empty }`) with zero runtime vtable cost. Package manifests enforce capability sandboxing at dependency boundaries: `pkg/yaml` runs with `caps: []` and zero FFI, so the compiler guarantees the YAML parser cannot touch disk, network, or environment variables.

Because Blood `0.x` is pre-1.0 and ships breaking language updates alongside `blood rewrite` codemods, `Makefile` and `mise.toml` pin the exact `v0.0.26` compiler archive by SHA-256 (`d057a989731a975d68da322a5cee546b72dff5a0553ae9a7df0bf3cdbe2bf028` on macOS arm64) inside `.toolchain/blood-0.0.26/`. End users download and run the compiled `1.29 MB` `mem` binary directly and never install the Blood compiler.

### Bloodshot (`anomalyco/bloodshot` v0.1.0), `pkg/ui`, and `mem tui`

`anomalyco/bloodshot` is a deterministic code-first film studio written in Blood where each `Scene<Rig>` is a pure function from a `u64` nanosecond timestamp to a rendered 16-bit linear frame, backed by Apple Silicon MetalRT / WGSL path tracing and 48kHz BS.1770-4 audio mastering. Its native desktop viewer (`bloodshot.viewer`) is built on Blood's first-party `pkg/ui` GPU windowing toolkit (`ui.app.run`) and uses a `#0b0d12` dark obsidian stage.

We integrated four visual and terminal surfaces into `florque-memory`:

1. `ui/studio.html` (compiled directly into `dist/mem` via `blood/embedded_studio.blood`, `142,128 bytes`) provides a zero-CDN browser app served by `mem ui` with both `#0b0d12` dark obsidian and light editorial themes. It opens immediately at millisecond zero onto `1. Memory map` (a stationary four-column card map covering Goals, Tasks and work, Proof shipped, and System and decisions, paired with an inline collapsible `Pending review` approval drawer and one-click impact tracing), alongside `2. Review inbox`, `3. What to track`, `4. Start and install`, and on-demand `? Tour` and `TUI preview` modals.
2. `blood/tui.blood` provides a zero-C universal terminal UI (`mem tui`) that runs as an interactive raw-TTY four-column board for humans (`h/j/k/l`, `b` impact, `a`/`A` approve, `d` Git `HEAD` done, `/` filter) and switches automatically to non-blocking snapshots (`!isatty`, `--render`, `--act <op>`, plus `tui_render` and `tui_act` MCP tools) so coding agents never block on stdin.
3. `ui/desktop_studio/studio_app.blood` compiles via `pkg/ui` into a `1.67 MB` (`1,756,211-byte`) native macOS Metal desktop app (`dist/florque-desktop-studio` / `dist/Florque Studio.app`) that reads and writes both sharded `.agents/memory/shards/` directories and single-file `graph.jsonl` stores directly and passes headless native UI tests (`blood test --engine native`).
4. `mem export-bloodshot` compiles any project's JSONL actor timeline into a standalone `anomalyco/bloodshot` `Scene<MemoryReplayRig>` `.blood` program (`1080p60` or `4K60`, 8x shutter motion blur, and 48kHz proof-lock harmonic ticks).

## Architecture comparison: Python baseline vs. native Blood binary

| Area | Python `florque-memory` (`legacy/python-upstream`) | Native Blood `dist/mem` (`develop` / `exp/blood-rewrite`) |
|---|---|---|
| Runtime and installation | Requires Python 3.11 to 3.13, `uv`, and a `38 MB` `.venv`; `ladybug` C++ wheel fails to compile on Python 3.15 | Single `1,351,488-byte` (`1.29 MB`) Mach-O/ELF executable linking only `/usr/lib/libSystem.B.dylib` (`otool -L` verified) |
| Primary storage and cache boundary | Binary `.lbdb` + `.wal` files ignored by Git with single-writer C++ file locks | Sharded Git JSONL (`.agents/memory/shards/_meta.json`, `<ClassName>.jsonl`, `_edges.jsonl`), per-shard `mem merge-driver`, zero in-repo binary caches, and out-of-repo XDG `.fidx` search index |
| Brownfield onboarding and doc drift | Manual greenfield ontology setup only | `mem migrate`, `mem infer-domain [--apply]` (game, service, or knowledge profiles), and `mem import` parsing `GLOSSARY.md`, ADRs, and Markdown links with SHA-256 `stale_docs` drift detection |
| Schema authoring and migrations | Raw LinkML YAML only; adding domains or changing field types refuses to open existing databases | Accepts both LinkML and friendly `types`/`fields`/`links`/`rules` YAML plus JSON `configure_memory_space`, auto-upgrades work stores, and quarantines narrowed fields in `_unmigrated` |
| Agent loop and lifecycle | Multi-step manual `Deliverable` creation and full-payload `context` calls | Compact `<350`-token `mem brief "<topic>"`, default `WorkItem.kind = "task"`, `--draft` progressive mode, `mem pending`/`approve`/`reject`, and 1-call pure-Blood `mem done <id> --head` |
| Search | Substring `CONTAINS` scan | Four-field Porter-stemmed BM25 + 256-dim subword trigram and domain-concept cosine + Reciprocal Rank Fusion ($k=60$) + $1/\sqrt{\deg(v)}$ 1-hop graph boost backed by out-of-repo XDG `.fidx` |
| Visual and terminal exploration | Docker-based `scripts/explore.sh` cloning and building Ladybug Explorer | Immediate-open `mem ui` HTTP/SSE web app, universal human and agent `mem tui`, `mem export-ui` static HTML snapshot, `pkg/ui` Metal desktop app, and `mem export-bloodshot` |
| Non-technical client bundles | Manual CLI setup | Claude Desktop `.mcpb` (`packaging/mcpb/`), Antigravity plugin (`packaging/antigravity-plugin/`), and ChatGPT Custom GPT `/openapi.json` + `FROM scratch` ~1.3 MB container (`packaging/chatgpt-custom-gpt/`) |

## Benchmarks and empty-directory binary verification

All timings were measured on Apple Silicon macOS arm64 (Apple Clang 21.0.0, Blood `v0.0.26` with `--opt z --lto full`, compared against the Python `.venv` running `ladybug 0.22.3` over 10 consecutive runs after warmup):

| Metric | Python `florque-memory` (`legacy/python-upstream`) | Native Blood `dist/mem` | Measured difference |
|---|---|---|---|
| Distributable size | `38 MB` `.venv` + Python runtime + external YAML/UI files | `1.29 MB` (`1,351,488 bytes`) single file with 7 schemas, bridges, brownfield importer, universal TUI, and `142.1 KB` visual app compiled inside | ~29x smaller, 0 sidecar files |
| Shared libraries (`otool -L`) | `libpython`, `_ladybug.so`, `libc++`, OpenSSL | `/usr/lib/libSystem.B.dylib` only | 0 third-party dylibs, 0 external databases |
| Cold `describe --format json` | `55.24 ms/call` | `3.26 ms/call` | 16.9x faster |
| Cold `validate` | `147.70 ms/call` (`.venv`) / `161.13 ms` (`uv run`) | `3.18 ms/call` | 46.4x to 50.7x faster |
| Cold hybrid `search --explain` / `brief` | Substring scan only (~150 ms) | `3.16 ms/call` | ~47x faster with XDG `.fidx` index and `stale_docs` check |
| Verification gate (`make check && make lint && make test`) | `pytest` (~2.8 s in `.venv`) | `0` errors, `0` lints, `0` dead definitions, `14/14` native test suites passed | Compile-time ownership and capability checks |

### Standalone binary test in an empty directory

We copied `dist/mem` alone into a clean `/tmp` directory and ran every subsystem under `env -i HOME=... PATH=/usr/bin:/bin` with no Python binary, no external database library, no `ontologies/` directory, and no `ui/` directory present:

1. `./mem install -y --preset software_architecture` wrote `.agents/memory/project.yaml`, sharded `.agents/memory/shards/_meta.json` and `_edges.jsonl`, `.agents/skills/...` (`SKILL.md`, `references/ontology.md`, `scripts/mem`), the relative `.claude/skills/...` symlink, and `.gitattributes`.
2. `./mem migrate` in a scratch brownfield Markdown repository inferred a tailored domain schema, imported `GLOSSARY.md` terms and ADRs into per-class `.jsonl` shards, resolved Markdown links into graph edges, and flagged `stale_docs` immediately after an ADR was edited on disk.
3. `./mem doctor` reported `"healthy": true` across all six checks while keeping `.fidx` and `.tui.json` caches strictly inside the OS user cache directory outside the repository.
4. `./mem brief`, `./mem pending`, `./mem approve`, `./mem done <id> --head`, and `./mem tui --render` / `--act` completed end-to-end lifecycle and four-column terminal rendering in roughly `3 ms`.
5. `./mem mcp` completed JSON-RPC 2.0 `initialize` and `tools/call` (`validate_memory`, `brief_context`, `complete_work_item`, `tui_render`, and `tui_act`) over `stdio`.
6. `./mem serve --port 18429 --token supersecret` served the embedded `142,128-byte` immediate-map visual app on `GET /`, served OpenAPI `3.1.0` on `GET /openapi.json`, returned `401 Unauthorized` without a token, and returned `200 OK` (`"valid": true`) with `Authorization: Bearer supersecret`.

## Five-language comparison

| Criterion | Blood (`v0.0.26`, pinned) | Python | Rust (`1.85+`) | Go (`1.24+`) | Zig (`0.14+`) |
|---|---|---|---|---|---|
| Single-binary size (including embedded UI, TUI, and schemas) | `1.29 MB` (`--opt z --lto full`) | `38 MB` `.venv` (or `35 to 60 MB` PyInstaller bundle) | `2.2 to 4.5 MB` stripped LTO | `7 to 12 MB` static binary | `0.9 to 1.9 MB` |
| Incremental typecheck and test loop | `~5 ms` warm `blood check` + built-in `MemFs` and `std.Tape` shrinking | Runtime checks only | `1 to 4 s` incremental cargo check/link | `<1 s` incremental `go test` | `0.5 to 2 s` `zig test` |
| Capability sandboxing | Language-level (`needs`/`provide`, `caps: []` on `pkg/yaml`) | Not enforced by language | Library convention | Library convention | Library convention |
| Native GPU, terminal, and web UI stack | First-party `pkg/ui`, zero-C `mem tui`, `bloodshot` cinema, and embedded HTML5 | External web or Docker stack | `iced`, `ratatui`, or `tauri` | `wails`, `bubbletea`, or embedded web | C FFI |
| Toolchain stability strategy | Pin Blood `0.0.26` by SHA-256 in `Makefile` and ship compiled binary to users | Wheel build breakage on new Python minors (e.g. 3.15) | Stable semver since 2015 | Stable Go 1 compatibility | Pre-1.0 stdlib changes |
