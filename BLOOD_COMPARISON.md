# Blood architecture, single-binary verification, and language comparison

This report documents primary research on `anomalyco/blood` (`v0.0.26`) and `anomalyco/bloodshot` (`v0.1.0`), the architecture of the native `florque-memory` binary (`v0.4.0-blood`), the zero-command anti-reskin creative divergence and conversational pivot engine, static Linux `musl` cross-compilation for remote SSH and Rex workflows, measured benchmarks against the Python baseline, and an engineering comparison across five languages.

## Primary research on Blood and Bloodshot

### Blood (`anomalyco/blood` v0.0.26)

Blood ([github.com/anomalyco/blood](https://github.com/anomalyco/blood)) is a self-hosting systems language built by Anomaly that compiles to native Mach-O and static `musl` ELF binaries through LLVM and Clang 16+. Supported targets include `macos-arm64`, `linux-x86_64`, `linux-arm64`, `x86_64-unknown-linux-musl`, `aarch64-unknown-linux-musl`, and freestanding `wasm32-unknown-unknown`. An incremental content-addressed query store allows warm type and ownership checks (`blood check`) to finish in roughly `5 ms`.

Memory management relies on compile-time value ownership (`view T` borrows by default, `mut` exclusive references, `move` transfers, `@derive(Copy)` value structs, and `linear struct` handles that must be consumed once) without garbage collection or hidden reference counting. Side effects are tracked through statically resolved capabilities (`needs { std.sys.Fs, std.sys.Clock, std.sys.Net, std.sys.Env, std.sys.Process }`), letting tests swap in hermetic in-memory filesystems, deterministic process mocks, and fixed clocks (`provide { std.sys.MemFs(), std.sys.Clock.Fixed, std.sys.Env.Empty, std.sys.Process.Test, std.sys.Stdio.Null }`) with zero runtime vtable cost. Package manifests enforce capability sandboxing at dependency boundaries: `pkg/yaml` runs with `caps: []` and zero FFI, so the compiler guarantees the YAML parser cannot touch disk, network, or environment variables.

Because Blood `0.x` is pre-1.0 and ships breaking language updates alongside `blood rewrite` codemods, `Makefile` and `mise.toml` pin the exact `v0.0.26` compiler archive by SHA-256 (`d057a989731a975d68da322a5cee546b72dff5a0553ae9a7df0bf3cdbe2bf028` on macOS arm64) inside `.toolchain/blood-0.0.26/`. End users and remote SSH servers download and run the compiled `1.54 MB` to `1.87 MB` `mem` binary directly from GitHub Releases and never install the Blood compiler.

### Bloodshot (`anomalyco/bloodshot` v0.1.0), `pkg/ui`, Truecolor `mem tui`, Ephemeral Auto-GC `mem ui`, and `diverge.blood`

`anomalyco/bloodshot` is a deterministic code-first film studio written in Blood where each `Scene<Rig>` is a pure function from a `u64` nanosecond timestamp to a rendered 16-bit linear frame, backed by Apple Silicon MetalRT / WGSL path tracing and 48kHz BS.1770-4 audio mastering. Its native desktop viewer (`bloodshot.viewer`) is built on Blood's first-party `pkg/ui` GPU windowing toolkit (`ui.app.run`) and uses a `#0b0d12` dark obsidian stage.

We integrated six subsystems into `florque-memory` (`25,618` lines across 31 `.blood` source files):

1. `blood/diverge.blood` (`1,137` lines) implements the Zero-Command Anti-Reskin Creative Divergence and Conversational Pivot Engine (`mem diverge` / `diverge_options`, `mem pivot` / `pivot_direction`, and `mem apply` / `apply_review_patch`). It auto-infers `aspect` (`voice`, `ui`, `gameplay`, `arch`, `ops`) and `rigidity` (`hard`, `soft`, `bet`) across English and Russian prompts, preserves `voice` copywriting rules and `hard` safety invariants, masks `soft` ADR bodies into short `anti_anchors` to eliminate Pink-Elephant anchoring, allocates `3..12` mandatory non-overlapping 3-tier structural mechanisms (`canon_refinement`, `orthogonal_mechanism_swap`, `out_of_frame_wildcard`) plus a clean-room `blind_subagent_prompt`, and parks retired `soft` ADRs as `superseded` with 1-step `mem pivot --undo`.
2. `ui/studio.html` (compiled directly into `dist/mem` via `blood/embedded_studio.blood`, `172,651 bytes`) and `blood/ui_server.blood` (`1,083` lines) provide a zero-CDN browser app served by an implicit, single-instance-per-workspace ephemeral loopback server (`$XDG_CACHE_HOME/florque-memory/<xxh64>.ui.json`). Every approval, task completion, discard, and `soft` vs. `hard` rigidity toggle saves directly to `.agents/memory/shards/` and `.agents/memory/OVERVIEW.md` in real time (`Saved to disk`), and four deterministic garbage-collection triggers (`pagehide` `sendBeacon('/api/bye')` + 6s reload grace window, `Done and close` `/api/shutdown`, 90s unconnected timeout, and 600s mobile-lock idle timeout) shut the server down automatically with zero leftover processes. In air-gapped `file://` snapshots (`mem export-ui`), an automatic `florque apply: ...` bar pairs with `mem apply`.
3. `blood/tui.blood` (`1,364` lines) provides a zero-C 24-bit Truecolor terminal UI (`mem tui`) with full direct-disk action parity (`a`/`A` approve, `x` reject, `g` toggle `soft` and `hard` rigidity, `d` done with Git `HEAD` proof, `b` impact), DEC Mode 2026 zero-flicker synchronized frames, SGR mouse and touch hitboxes, 200 ms `store_disk_fingerprint` live file-watch auto-sync, wide four-column swimlanes (`>= 108` cols), narrow Rex split-pane tabs (`< 108` cols), `<= 46`-column phone mode (`mem tui --mobile`), revoked-PTY / dropped-SSH EOF exit protection, and automatic non-blocking monochrome snapshots for coding agents.
4. `blood/remote.blood` (`705` lines) and `blood/installer.blood` (`626` lines) integrate directly with the `rex` CLI (`mem rex tui`, `mem rex ui` tunneling the ephemeral auto-GC server to phone or laptop via `rex open`, and MCP `rex_open_tui`), couple `mem remote-ui user@host` SSH tunnels to remote `_serve-ephemeral` so closing the local tab exits both processes cleanly, push static binaries over SSH (`mem push-ssh`), and install the global `~/.agents/skills/florque/SKILL.md` bootstrapper (`mem install-global`).
5. `ui/desktop_studio/studio_app.blood` (`1,236` lines) compiles via `pkg/ui` into a `1.67 MB` (`1,756,211-byte`) native macOS Metal desktop app (`dist/florque-desktop-studio` / `dist/Florque Studio.app`) reading and writing sharded `.agents/memory/shards/` directories and `graph.jsonl` directly.
6. `mem export-bloodshot` compiles any project's JSONL actor timeline into a standalone `anomalyco/bloodshot` `Scene<MemoryReplayRig>` `.blood` program (`1080p60` or `4K60`, 8x shutter motion blur, and 48kHz proof-lock harmonic ticks).

## Architecture comparison: Python baseline vs. native Blood binary

| Area | Python `florque-memory` (`legacy/python-upstream`) | Native Blood `dist/mem` (`v0.4.0-blood` on `develop` / `exp/blood-rewrite`) |
|---|---|---|
| Runtime and remote SSH install | Requires Python 3.11 to 3.13, `uv`, and a `38 MB` `.venv`; `ladybug` C++ wheel fails on Python 3.15 | Single `1.54 MB` macOS arm64 Mach-O or `1.67 MB` / `1.87 MB` static Linux `musl` ELF installed in 1 command via `install.sh` or `mem push-ssh` |
| Primary storage and cache boundary | Binary `.lbdb` + `.wal` files ignored by Git with single-writer C++ file locks | Sharded Git JSONL (`.agents/memory/shards/_meta.json`, `<ClassName>.jsonl`, `_edges.jsonl`), auto-generated GitHub-mobile `.agents/memory/OVERVIEW.md`, per-shard `mem merge-driver`, and out-of-repo XDG `.fidx` search index |
| Ideation and direction pivots | Static ADR text causes LLMs to output 10 reskins of existing designs | `rigidity` (`hard \| soft \| bet`) + `aspect` (`voice \| ui \| gameplay \| arch \| ops`), automatic `diverge_options` soft-ADR masking and 3-tier orthogonal axes, `brief --wild`, and 1-step reversible `pivot_direction` (`--undo`) |
| Brownfield onboarding and doc drift | Manual greenfield ontology setup only | `mem migrate`, `mem infer-domain [--apply]`, and `mem import` discovering code manifests and modules alongside `GLOSSARY.md`, ADRs, and Markdown links with SHA-256 `stale_docs` drift detection |
| Universal harness pickup | Manual per-client setup | Global `~/.agents/skills/florque` bootstrapper (`mem install-global`), repo `.agents/skills/` + `.claude/skills/` symlink, portable relative `.mcp.json`, and self-healing cross-OS `scripts/mem` |
| Search | Substring `CONTAINS` scan | Four-field Porter-stemmed BM25 + 256-dim subword trigram and domain-concept cosine + Reciprocal Rank Fusion ($k=60$) + $1/\sqrt{\deg(v)}$ 1-hop graph boost backed by out-of-repo XDG `.fidx` |
| Visual, TUI, Rex, and SSH surfaces | Docker-based `scripts/explore.sh` cloning and building Ladybug Explorer | Live-saving 4-trigger auto-GC `mem ui` / `mem rex ui`, coupled `mem remote-ui`, direct-disk Truecolor + `--mobile` `mem tui`, `pkg/ui` Metal desktop app, and `mem export-bloodshot` |

## Benchmarks and multi-platform binary verification

All timings were measured on Apple Silicon macOS arm64 (Apple Clang 21.0.0, Blood `v0.0.26` with `--opt z --lto full`, compared against the Python `.venv` running `ladybug 0.22.3` over 10 consecutive runs after warmup):

| Metric | Python `florque-memory` (`legacy/python-upstream`) | Native Blood `dist/mem` (`v0.4.0-blood`) | Measured difference |
|---|---|---|---|
| macOS arm64 binary (`dist/mem-macos-arm64`) | `38 MB` `.venv` + Python runtime + external YAML/UI files | `1.54 MB` (`1,617,104 bytes`), Mach-O linking `/usr/lib/libSystem.B.dylib` only (`172.7 KB` mobile+desktop HTML UI + Truecolor TUI + divergence engine + global skill + 7 schemas embedded) | ~25x smaller, 0 sidecar files |
| Static Linux binaries (`dist/mem-linux-arm64`, `dist/mem-linux-x86_64`) | Requires Python + compiler toolchain on remote SSH host | `1.67 MB` (`1,748,816 bytes` `aarch64`) and `1.87 MB` (`1,960,624 bytes` `x86_64`), statically linked stripped `musl` ELF executables | 0 shared library dependencies on bare Linux |
| Cold `describe --format json` | `55.24 ms/call` | `3.26 ms/call` | 16.9x faster |
| Cold `validate` | `147.70 ms/call` (`.venv`) / `161.13 ms` (`uv run`) | `3.18 ms/call` | 46.4x to 50.7x faster |
| Cold hybrid `search --explain` / `brief` / `diverge` | Substring scan only (~150 ms) | `3.16 ms/call` | ~47x faster with XDG `.fidx` index and soft-ADR context masking |
| Verification gate (`make check && make lint && make test`) | `pytest` (~2.8 s in `.venv`) | `0` errors, `0` lints, `0` dead definitions, `18/18` native test suites passed | Compile-time ownership and capability checks |

## Five-language comparison

| Criterion | Blood (`v0.0.26`, pinned) | Python | Rust (`1.85+`) | Go (`1.24+`) | Zig (`0.14+`) |
|---|---|---|---|---|---|
| Single-binary size (including embedded HTML UI, Truecolor TUI, divergence engine, and schemas) | `1.54 MB` macOS / `1.67 to 1.87 MB` static Linux `musl` (`--opt z --lto full`) | `38 MB` `.venv` (or `35 to 60 MB` PyInstaller bundle) | `2.5 to 5.0 MB` stripped LTO | `7 to 12 MB` static binary | `1.0 to 2.1 MB` |
| Incremental typecheck and test loop | `~5 ms` warm `blood check` + built-in `MemFs`, `Process.Test`, and `std.Tape` shrinking | Runtime checks only | `1 to 4 s` incremental cargo check/link | `<1 s` incremental `go test` | `0.5 to 2 s` `zig test` |
| Capability sandboxing | Language-level (`needs`/`provide`, `caps: []` on `pkg/yaml`) | Not enforced by language | Library convention | Library convention | Library convention |
| Native GPU, terminal, and web UI stack | First-party `pkg/ui`, zero-C Truecolor `mem tui`, `bloodshot` cinema, and embedded HTML5 | External web or Docker stack | `iced`, `ratatui`, or `tauri` | `wails`, `bubbletea`, or embedded web | C FFI |
| Toolchain stability strategy | Pin Blood `0.0.26` by SHA-256 in `Makefile` and ship static binaries via GitHub Releases | Wheel build breakage on new Python minors (e.g. 3.15) | Stable semver since 2015 | Stable Go 1 compatibility | Pre-1.0 stdlib changes |
