# Blood architecture, single-binary verification, and language comparison

This report documents primary research on `anomalyco/blood` (`v0.0.26`) and `anomalyco/bloodshot` (`v0.1.0`), the architecture of the native `florque-memory` binary (`v0.3.0-blood`), static Linux `musl` cross-compilation for remote SSH and Rex workflows, measured benchmarks against the Python baseline, and an engineering comparison across five languages.

## Primary research on Blood and Bloodshot

### Blood (`anomalyco/blood` v0.0.26)

Blood ([github.com/anomalyco/blood](https://github.com/anomalyco/blood)) is a self-hosting systems language built by Anomaly that compiles to native Mach-O and static `musl` ELF binaries through LLVM and Clang 16+. Supported targets include `macos-arm64`, `linux-x86_64`, `linux-arm64`, `x86_64-unknown-linux-musl`, `aarch64-unknown-linux-musl`, and freestanding `wasm32-unknown-unknown`. An incremental content-addressed query store allows warm type and ownership checks (`blood check`) to finish in roughly `5 ms`.

Memory management relies on compile-time value ownership (`view T` borrows by default, `mut` exclusive references, `move` transfers, `@derive(Copy)` value structs, and `linear struct` handles that must be consumed once) without garbage collection or hidden reference counting. Side effects are tracked through statically resolved capabilities (`needs { std.sys.Fs, std.sys.Clock, std.sys.Net, std.sys.Env, std.sys.Process }`), letting tests swap in hermetic in-memory filesystems, deterministic process mocks, and fixed clocks (`provide { std.sys.MemFs(), std.sys.Clock.Fixed, std.sys.Env.Empty, std.sys.Process.Test, std.sys.Stdio.Null }`) with zero runtime vtable cost. Package manifests enforce capability sandboxing at dependency boundaries: `pkg/yaml` runs with `caps: []` and zero FFI, so the compiler guarantees the YAML parser cannot touch disk, network, or environment variables.

Because Blood `0.x` is pre-1.0 and ships breaking language updates alongside `blood rewrite` codemods, `Makefile` and `mise.toml` pin the exact `v0.0.26` compiler archive by SHA-256 (`d057a989731a975d68da322a5cee546b72dff5a0553ae9a7df0bf3cdbe2bf028` on macOS arm64) inside `.toolchain/blood-0.0.26/`. End users and remote SSH servers download and run the compiled `1.38 MB` to `1.66 MB` `mem` binary directly from GitHub Releases and never install the Blood compiler.

### Bloodshot (`anomalyco/bloodshot` v0.1.0), `pkg/ui`, Truecolor `mem tui`, and Rex integration

`anomalyco/bloodshot` is a deterministic code-first film studio written in Blood where each `Scene<Rig>` is a pure function from a `u64` nanosecond timestamp to a rendered 16-bit linear frame, backed by Apple Silicon MetalRT / WGSL path tracing and 48kHz BS.1770-4 audio mastering. Its native desktop viewer (`bloodshot.viewer`) is built on Blood's first-party `pkg/ui` GPU windowing toolkit (`ui.app.run`) and uses a `#0b0d12` dark obsidian stage.

We integrated five visual, terminal, and remote SSH surfaces into `florque-memory` (`21,956` lines across 30 `.blood` source files):

1. `ui/studio.html` (compiled directly into `dist/mem` via `blood/embedded_studio.blood`, `148,028 bytes`) provides a zero-CDN browser app served by `mem ui` with both `#0b0d12` dark obsidian and light editorial themes. It opens immediately at millisecond zero onto `1. Memory map` (a stationary four-column card map covering Goals, Tasks and work, Proof shipped, and System and decisions, paired with an inline collapsible `Pending review` approval drawer and one-click impact tracing), alongside `2. Review inbox`, `3. What to track`, `4. Start and install`, and on-demand `? Tour` and `TUI preview` modals.
2. `blood/tui.blood` (`1,241` lines) provides a zero-C 24-bit Truecolor terminal UI (`mem tui`) matching the `#0b0d12` obsidian palette, with DEC Mode 2026 zero-flicker synchronized frames, SGR mouse click and scrollwheel hitboxes (`\x1b[?1000h\x1b[?1006h`), 200 ms `store_disk_fingerprint` live file-watch auto-sync, wide four-column swimlanes (`>= 108` cols) and narrow Rex split-pane focused column tabs (`< 108` cols), plus automatic non-blocking monochrome snapshots (`!isatty`, `--render`, `--act <op>`, `tui_render`, `tui_act`) so coding agents never block on stdin.
3. `blood/remote.blood` (`422` lines) integrates directly with the `rex` CLI (`mem rex tui`, `mem rex ui`, and MCP `rex_open_tui` using `rex split`, `rex window new`, and `rex open` localhost forwarding) and adds `mem remote-ui user@host`, `mem push-ssh user@host --migrate`, SSH-aware `mem ui` OSC-8 guidance, and `mem export-ui --stdout`.
4. `ui/desktop_studio/studio_app.blood` (`1,235` lines) compiles via `pkg/ui` into a `1.67 MB` (`1,756,211-byte`) native macOS Metal desktop app (`dist/florque-desktop-studio` / `dist/Florque Studio.app`) that reads and writes both sharded `.agents/memory/shards/` directories and `graph.jsonl` stores directly.
5. `mem export-bloodshot` compiles any project's JSONL actor timeline into a standalone `anomalyco/bloodshot` `Scene<MemoryReplayRig>` `.blood` program (`1080p60` or `4K60`, 8x shutter motion blur, and 48kHz proof-lock harmonic ticks).

## Architecture comparison: Python baseline vs. native Blood binary

| Area | Python `florque-memory` (`legacy/python-upstream`) | Native Blood `dist/mem` (`develop` / `exp/blood-rewrite`) |
|---|---|---|
| Runtime and remote SSH install | Requires Python 3.11 to 3.13, `uv`, and a `38 MB` `.venv`; `ladybug` C++ wheel fails on Python 3.15 | Single `1.38 MB` macOS arm64 Mach-O or `1.43 MB` / `1.66 MB` static Linux `musl` ELF installed in 1 command via `install.sh` or `mem push-ssh` |
| Primary storage and cache boundary | Binary `.lbdb` + `.wal` files ignored by Git with single-writer C++ file locks | Sharded Git JSONL (`.agents/memory/shards/_meta.json`, `<ClassName>.jsonl`, `_edges.jsonl`), per-shard `mem merge-driver`, zero in-repo binary caches, and out-of-repo XDG `.fidx` search index |
| Brownfield onboarding and doc drift | Manual greenfield ontology setup only | `mem migrate`, `mem infer-domain [--apply]`, and `mem import` discovering code manifests and modules (`Cargo.toml`, `package.json`, `src/*`, `crates/*`, `.script`, `.collection`) alongside `GLOSSARY.md`, ADRs, and Markdown links with SHA-256 `stale_docs` drift detection |
| Universal harness pickup | Manual per-client setup | Writes `.agents/skills/`, `.claude/skills/` symlink, portable relative `.mcp.json` (preserving existing servers), and a cross-OS `scripts/mem` launcher that auto-fetches Linux or macOS binaries across SSH machines |
| Agent loop and lifecycle | Multi-step manual `Deliverable` creation and full-payload `context` calls | Compact `<350`-token `mem brief "<topic>"`, default `WorkItem.kind = "task"`, `--draft` progressive mode, `mem pending`/`approve`/`reject`, and 1-call pure-Blood `mem done <id> --head` |
| Search | Substring `CONTAINS` scan | Four-field Porter-stemmed BM25 + 256-dim subword trigram and domain-concept cosine + Reciprocal Rank Fusion ($k=60$) + $1/\sqrt{\deg(v)}$ 1-hop graph boost backed by out-of-repo XDG `.fidx` |
| Visual, TUI, Rex, and SSH surfaces | Docker-based `scripts/explore.sh` cloning and building Ladybug Explorer | Immediate-open `mem ui` HTTP/SSE web app, Truecolor mouse/watch `mem tui`, `mem rex tui`/`ui`, `mem remote-ui`, `mem export-ui --stdout`, `pkg/ui` Metal desktop app, and `mem export-bloodshot` |

## Benchmarks and multi-platform binary verification

All timings were measured on Apple Silicon macOS arm64 (Apple Clang 21.0.0, Blood `v0.0.26` with `--opt z --lto full`, compared against the Python `.venv` running `ladybug 0.22.3` over 10 consecutive runs after warmup):

| Metric | Python `florque-memory` (`legacy/python-upstream`) | Native Blood `dist/mem` (`v0.3.0-blood`) | Measured difference |
|---|---|---|---|
| macOS arm64 binary (`dist/mem-macos-arm64`) | `38 MB` `.venv` + Python runtime + external YAML/UI files | `1.38 MB` (`1,451,056 bytes`), Mach-O linking `/usr/lib/libSystem.B.dylib` only (`148.0 KB` HTML UI + Truecolor TUI + 7 schemas embedded) | ~27x smaller, 0 sidecar files |
| Static Linux binaries (`dist/mem-linux-arm64`, `dist/mem-linux-x86_64`) | Requires Python + compiler toolchain on remote SSH host | `1.43 MB` (`1,502,352 bytes` `aarch64`) and `1.66 MB` (`1,739,856 bytes` `x86_64`), statically linked stripped `musl` ELF executables | 0 shared library dependencies on bare Linux |
| Cold `describe --format json` | `55.24 ms/call` | `3.26 ms/call` | 16.9x faster |
| Cold `validate` | `147.70 ms/call` (`.venv`) / `161.13 ms` (`uv run`) | `3.18 ms/call` | 46.4x to 50.7x faster |
| Cold hybrid `search --explain` / `brief` | Substring scan only (~150 ms) | `3.16 ms/call` | ~47x faster with XDG `.fidx` index and `stale_docs` check |
| Verification gate (`make check && make lint && make test`) | `pytest` (~2.8 s in `.venv`) | `0` errors, `0` lints, `0` dead definitions, `16/16` native test suites passed | Compile-time ownership and capability checks |

### Multi-platform and live GitHub Release (`v0.3.0`) verification

We verified all three platform binaries (`mem-macos-arm64`, `mem-linux-x86_64`, and `mem-linux-arm64`) in clean environments without Python, Node, external database libraries, `ontologies/`, or `ui/` folders present:

1. Executed `dist/mem-linux-x86_64` inside a bare `linux/amd64` `alpine:3.20` container and `dist/mem-linux-arm64` inside a bare `linux/arm64` `alpine:3.20` container, confirming `statically linked, stripped` ELF execution, code-only `mem migrate .`, and narrow `72`-column `mem tui --render`.
2. Published `mem-macos-arm64`, `mem-linux-x86_64`, `mem-linux-arm64`, and `checksums.txt` to GitHub Release `v0.3.0` on `andrew-vos/florque-memory` and ran `packaging/install.sh -y --migrate --mcp` in an isolated `/tmp` repository, confirming live download, SHA-256 verification, sharded JSONL migration, and portable `.mcp.json` generation.
3. Verified `./mem doctor` (`"healthy": true`), `./mem brief`, `./mem done <id> --head`, `./mem export-ui --stdout`, `./mem tui --render --ansi` (24-bit Truecolor + SGR mouse hitboxes), `./mem mcp` (`rex_open_tui`, `tui_render`, `tui_act`, `brief_context`, `complete_work_item`), and `./mem serve` (`148,028-byte` immediate-map visual app + OpenAPI `3.1.0`).

## Five-language comparison

| Criterion | Blood (`v0.0.26`, pinned) | Python | Rust (`1.85+`) | Go (`1.24+`) | Zig (`0.14+`) |
|---|---|---|---|---|---|
| Single-binary size (including embedded HTML UI, Truecolor TUI, and schemas) | `1.38 MB` macOS / `1.43 to 1.66 MB` static Linux `musl` (`--opt z --lto full`) | `38 MB` `.venv` (or `35 to 60 MB` PyInstaller bundle) | `2.4 to 4.8 MB` stripped LTO | `7 to 12 MB` static binary | `1.0 to 2.0 MB` |
| Incremental typecheck and test loop | `~5 ms` warm `blood check` + built-in `MemFs`, `Process.Test`, and `std.Tape` shrinking | Runtime checks only | `1 to 4 s` incremental cargo check/link | `<1 s` incremental `go test` | `0.5 to 2 s` `zig test` |
| Capability sandboxing | Language-level (`needs`/`provide`, `caps: []` on `pkg/yaml`) | Not enforced by language | Library convention | Library convention | Library convention |
| Native GPU, terminal, and web UI stack | First-party `pkg/ui`, zero-C Truecolor `mem tui`, `bloodshot` cinema, and embedded HTML5 | External web or Docker stack | `iced`, `ratatui`, or `tauri` | `wails`, `bubbletea`, or embedded web | C FFI |
| Toolchain stability strategy | Pin Blood `0.0.26` by SHA-256 in `Makefile` and ship static binaries via GitHub Releases | Wheel build breakage on new Python minors (e.g. 3.15) | Stable semver since 2015 | Stable Go 1 compatibility | Pre-1.0 stdlib changes |
