# All-In Blood Architecture, Single-Binary Verification & Engineering Comparison

This document records the primary research, architectural transformation, empirical benchmarks, and single-binary verification for the **100% Blood-native `florque-memory` platform** on branch `exp/blood-rewrite` (built with `anomalyco/blood` `v0.0.26` and integrated with `anomalyco/bloodshot` + `pkg/ui`).

---

## 1. Primary Research Summary: `anomalyco/blood` (`v0.0.26`) & `anomalyco/bloodshot` (`v0.1.0`)

### 1.1 `anomalyco/blood` (`v0.0.26`)
- **Compiler & Targets:** Self-hosting systems language by Anomaly ([github.com/anomalyco/blood](https://github.com/anomalyco/blood)) compiling to native Mach-O/ELF executables via LLVM/Clang 16+ (`macos-arm64`, `linux-x86_64`, `linux-arm64`, `x86_64-unknown-linux-musl`, `aarch64-unknown-linux-musl`, `wasm32-unknown-unknown`) backed by a content-addressed incremental query store.
- **Memory & Capability Model:** Compile-time value ownership (`view T` default borrow, `mut` exclusive, `move` transfer, `@derive(Copy)`, `linear struct`) with zero GC and zero hidden refcounting, paired with statically resolved algebraic capabilities (`needs { std.sys.Fs, std.sys.Clock, std.sys.Net }`, `provide { std.sys.MemFs(), std.sys.Clock.Fixed }`) and manifest-level capability sandboxing (`pkg/yaml` runs with `caps: []` and zero FFI).
- **Shielding End Users From Pre-Alpha Churn:** Because Blood `0.x` evolves rapidly pre-1.0, `Makefile` and `mise.toml` pin the exact `v0.0.26` compiler archive by SHA-256 (`d057a989731a975d68da322a5cee546b72dff5a0553ae9a7df0bf3cdbe2bf028` on macOS arm64) inside `.toolchain/blood-0.0.26/`, while **end users only ever download or run the compiled `1.13 MB` native `mem` binary**.

### 1.2 `anomalyco/bloodshot` (`v0.1.0`) & `pkg/ui`
- **What `bloodshot` Is:** A deterministic code-first film studio written in Blood (`Scene<Rig>: u64_ns -> Frame`) with Apple Silicon MetalRT / WGSL path tracing, 48kHz BS.1770-4 audio mastering, and a `#0b0d12` obsidian desktop viewer built on Blood's `pkg/ui` GPU toolkit.
- **How We Leveraged Both:**
  1. **Embedded 4-Step Visual Memory Map & Setup Guide (`ui/studio.html` -> `blood/embedded_studio.blood`):** Adopts a calm `#0b0d12` obsidian / Light Editorial aesthetic across a jargon-free 4-step newcomer flow—`1. Start & Install` (30-second Guided Tour + 1-click platform setup), `2. Memory Map` (100% stationary 4-column rounded-card map: *Goals -> Tasks & Work -> Proof Shipped -> System & Decisions* with *"Show What Breaks If This Changes"* impact tracing and zero idle physics/hover jitter), `3. Review Inbox` (1-click approval & proof-backed completion gate), and `4. What to Track` (5 plain-English templates + collapsible Developer/Bloodshot tools)—compiled directly inside `dist/mem` (`128,514 bytes`) and served over `mem ui`.
  2. **Native Blood `pkg/ui` GPU Desktop Studio (`ui/desktop_studio/studio_app.blood`):** Native Metal/WGPU desktop viewer reading/writing canonical `graph.jsonl` with a stationary 4-column card stage, impact highlighting, and headless frame verification (`blood test --engine native`).
  3. **Deterministic Bloodshot Film Exporter (`mem export-bloodshot` & Lens 4):** Compiles any live `graph.jsonl` actor mutation timeline into a standalone `anomalyco/bloodshot` `Scene<MemoryReplayRig>` `.blood` program (`1080p60` / `4K60`, 8x shutter motion blur, 48kHz proof-lock harmonic ticks).

---

## 2. How Every Legacy Python Failure Mode Was Eliminated

| Legacy Python `florque-memory` Pain Point | 100% Blood Single-Binary Solution (`dist/mem`) |
|---|---|
| **Python 3.15 / CMake / `ladybug` C++ wheel build crash & OpenSSL dylib leaks** | Compiled Ahead-of-Time to a **`1,151,008-byte` (`1.10 MB`)** Mach-O/ELF binary linking **only** `/usr/lib/libSystem.B.dylib` (`otool -L` verified). Zero Python, zero `uv`, zero C++ wheel builds. |
| **Opaque binary `.lbdb` + `.wal` (gitignored, single-writer lock crashes)** | Primary storage is canonical deterministic sorted **`graph.jsonl`** (`meta` header + sorted `node` & `edge` records) with advisory `.lock`, `.bak` self-healing recovery, atomic rename (`write_atomic`), and a built-in **3-way semantic Git merge driver** (`mem merge-driver %O %A %B`). |
| **Rigid LinkML YAML wall & destructive schema changes** | Supports **both** LinkML (`*_linkml.yaml`) and **Zero-LinkML Friendly YAML** (`types`/`fields`/`links`/`rules` with `when`/`require`), plus zero-YAML `configure_memory_space` MCP/HTTP tool, `mem schema-diff`, auto-upgrade from work-only to work+domain, in-place `domain_prefix` rename, and non-bricking `_unmigrated` field quarantine. |
| **Strict all-or-nothing writes blocking early brainstorming + multi-call roundtrips** | **Progressive Validation (`--draft` / `MEMORY_VALIDATION=progressive`)** accepts incomplete `proposed` drafts with structured `"warnings"` while strictly enforcing rules & `Deliverable` proof-of-work on `active`/`done`. **`remember-batch`** commits mutually-linked nodes out-of-order in 1 atomic transaction. |
| **Substring-only `CONTAINS` search** | Pure-Blood **4-field graph-enriched BM25** + Porter stemmer + **256-dim L2-normalized subword trigram & domain-concept cosine similarity** + **Reciprocal Rank Fusion ($k=60$)** + **degree-damped ($1/\sqrt{\deg(v)}$) 1-hop graph boost** (`--mode hybrid|lexical|semantic --explain`). |
| **Clunky Docker-dependent `scripts/explore.sh` Ladybug Explorer** | Zero-Docker **`mem ui`** live HTTP/SSE 4-Lens Studio + static **`mem export-ui`** + native GPU **`ui/desktop_studio/`** + **`mem export-bloodshot`**. |
| **Non-technical user friction (Claude Desktop, Antigravity, ChatGPT)** | Embedded single binary powers **Claude Desktop `.mcpb`** (`packaging/mcpb/`), **Antigravity plugin** (`packaging/antigravity-plugin/`), and **ChatGPT Custom GPT Actions** (`GET /openapi.json` + `POST /v1/tools/<tool>` + `FROM scratch` ~1.1 MB Docker image in `packaging/chatgpt-custom-gpt/`). |

---

## 3. Empirical Benchmarks & Empty-`/tmp` Single-Binary Verification

Measured on Apple Silicon macOS arm64 (Apple Clang 21.0.0, Blood `v0.0.26`, `--opt z --lto full` vs. legacy Python `.venv` with `ladybug 0.22.3`):

| Metric | Python `florque-memory` (`develop`) | All-In Blood Single Binary (`dist/mem`) | Improvement |
|---|---|---|---|
| **Total Distributable Footprint** | `38 MB` `.venv` + Python runtime + YAML/UI files | **`1.10 MB` (`1,151,008 bytes`) single file** (embeds all 7 ontologies, bridges & 128.5 KB 4-Step Visual Studio!) | **~35x smaller**, zero external files |
| **Shared Library Dependencies (`otool -L`)** | `libpython`, `_ladybug.so`, `libc++`, OpenSSL | **`/usr/lib/libSystem.B.dylib` only** | **0 third-party dylibs** |
| **Cold `describe --format json` (merged work+arch)** | `55.24 ms/call` | **`3.26 ms/call`** | **16.9x faster** |
| **Cold `validate` (full graph & rules check)** | `147.70 ms/call` (`.venv`) / `161.13 ms` (`uv run`) | **`3.18 ms/call`** | **46.4x – 50.7x faster** |
| **Cold Hybrid `search --explain` (BM25 + Cosine + RRF + 1-Hop)** | Substring scan only (~150 ms) | **`3.16 ms/call`** | **~47x faster + semantic/graph ranking** |
| **Compiler Verification Gate (`make check && make lint && make test`)** | `pytest` (~2.8 s, requires `.venv`) | **`0` errors, `0` lints, `0` dead code, `11/11` native suites passed** (`blood/` + `ui/desktop_studio/`) | Compile-time capability & ownership safety |

### Empty-`/tmp` Zero-Sidecar Isolation Proof
Copied `dist/mem` **alone** into an empty `/tmp/mem-single-bin-verify` directory and executed under `env -i HOME=/tmp/mem-single-bin-verify PATH=/usr/bin:/bin` (no Python, no `ontologies/`, no `ui/` directory on disk):
1. `./mem install -y --preset software_architecture` -> created `.agents/memory/project.yaml`, `.agents/memory/graph.jsonl`, `.agents/skills/...` (`SKILL.md`, `references/ontology.md`, `scripts/mem`), `.claude/skills/...` relative symlink, and `.gitattributes`.
2. `./mem doctor` -> `"healthy": true` across all 6 checks (`embedded_catalog`, `schema_loaded`, `graph_store_and_locks`, `canonical_skill_symlinks`, `git_merge_driver`, `graph_validation`).
3. `./mem remember-batch -j '[...]'` -> atomically persisted 7 bridged Work + Architecture nodes & 10 edges with `Deliverable` proof-of-work.
4. `./mem search "database retries" --explain` -> ranked bridged `WorkItem:task` #1 (`score: 0.0385`, `bm25: 1.035`, `cosine: 0.174`, `graph_boost: 0.0091`).
5. `./mem mcp` -> completed JSON-RPC 2.0 `initialize` + `tools/call` (`validate_memory`) over `stdio`.
6. `./mem serve --port 18429 --token supersecret` -> served `128,514-byte` 4-Step Visual Memory Map & Guided Tour Studio on `GET /`, dynamic OpenAPI `3.1.0` on `GET /openapi.json`, enforced `401 Unauthorized` on unauthenticated tool calls, and returned `200 OK` (`"valid": true`) with `Authorization: Bearer supersecret`.

---

## 4. 5-Language Engineering Matrix (Context & Trade-Offs)

| Criterion | Blood (`v0.0.26`, Pinned) | Python (Legacy) | Rust (`1.85+`) | Go (`1.24+`) | Zig (`0.14+`) |
|---|---|---|---|---|---|
| **Single-Binary Footprint (incl. Embedded Studio & Schemas)** | **`1.10 MB`** (`--opt z --lto full`) | 38 MB `.venv` (or 35–60 MB PyInstaller bundle) | 2.0–4.0 MB stripped LTO | 7–12 MB static binary | 0.8–1.8 MB |
| **Agent Edit-Verify Feedback Loop** | **`~5 ms` incremental `blood check` + built-in `MemFs` & `std.Tape` property shrinking** | Dynamic only (runtime errors) | 1–4 s incremental cargo check/link | <1 s incremental go test | 0.5–2 s zig test |
| **Capability Sandboxing** | **Language-native (`needs`/`provide`, `caps: []` on `pkg/yaml`)** | None | Convention only | Convention only | Convention only |
| **Native GPU + Web UI Stack** | **First-party `pkg/ui` + `bloodshot` cinema + embedded HTML5** | External Docker / web stack | `iced` / `egui` / `tauri` | `wails` / web | C FFI |
| **Pre-1.0 Compiler Churn Mitigation** | **Solved via SHA-256 toolchain pin in `Makefile` + shipping compiled binary to users** | N/A (wheel churn on Python 3.15 instead) | Stable semver | Stable Go 1 | Pre-1.0 stdlib churn |
