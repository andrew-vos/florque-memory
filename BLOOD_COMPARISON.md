# Blood Language Port & `anomalyco/bloodshot` UI Evaluation (Items #9 & #10)

This report documents:
1. **Primary source research** into the **Blood programming language** (`anomalyco/blood`, `v0.0.26`) and **`anomalyco/bloodshot`** (`v0.1.0`), verified directly against upstream repositories, release binaries, and source code.
2. **Item #9 — A real, compiling, zero-lint Blood port of `florque-memory`** (`blood/`) built and tested on macOS arm64, with empirical benchmarks and a 5-language engineering comparison (Python vs. Blood vs. Rust vs. Go vs. Zig).
3. **Item #10 — Fancy Interactive UI evaluation** analyzing `anomalyco/bloodshot`, Anomaly's UI stack (`pkg/ui`, `blood-web`, `pkg/tui`, `anomalyco/rune`), and a concrete step-by-step architecture to replace the Docker-based `scripts/explore.sh` Ladybug Explorer.

---

## 1. Primary Research: What Blood & `anomalyco/bloodshot` Actually Are

### 1.1 The Blood Programming Language (`https://github.com/anomalyco/blood`)

**Blood** ([blood-lang.org](https://blood-lang.org), MIT licensed, developed by **Anomaly** — the team behind OpenCode) is an early **pre-alpha** (`v0.0.26`, published Dec 28, 2026) general-purpose systems programming language designed specifically around **instantaneous incremental feedback for AI coding agents**.

*(Disambiguation: `anomalyco/blood` is Anomaly's production monorepo and self-hosting compiler; an older unrelated single-author research repo `jkindrix/blood` also explored algebraic effects under the same name, whereas `anomalyco/bloodshot` is written in and pins `anomalyco/blood`.)*

Key verified technical properties of `anomalyco/blood` (`v0.0.26`):

- **Self-Hosting Compiler + Content-Addressed Store**:
  - Written in Blood (`compiler/`), emitting native code via LLVM / host Clang 16+ (`$BLOOD_CC`) for `macos-arm64` (macOS 15+), `linux-x86_64` (`x86-64-v3` or `BLOOD_CPU=generic`), `linux-arm64`, experimental `windows-x86_64`, and freestanding `wasm32-unknown-unknown` (25–27% smaller gzipped WASM than equivalent Rust in `bench/wasm/`).
  - Backed by a persistent query/IR store (`~/.cache/blood` or `BLOOD_CACHE_DIR` / `--db`). In Blood's own 3.6M LOC monorepo, `blood check` re-verifies a 1-line edit in ~0.2s, and `blood test` runs only tests reachable in the call graph from modified definitions (on either a fast BIR bytecode VM or native LLVM codegen via `--engine vm|native`).
- **Compile-Time Ownership Without GC or Lifetime Annotations (`'a`)**:
  - Values use explicit parameter modes: read-borrow by default (`view T`), exclusive mutation (`mut`), and ownership transfer (`move`), plus `@derive(Copy)` value types and `linear struct` values that must be explicitly consumed once.
  - Zero-refcount 24-byte `buf<T>` (`{ ptr, len, cap }`) and `str` (with `<= 23`-byte inline small-string optimization); opt-in atomic refcounting exists only on explicit `linear` types (`Shared<T>`, `Channel<T>`).
  - **Honest pre-alpha caveat**: `README.md` and `.github/SECURITY.md` explicitly warn that Blood is early pre-alpha with **no backward compatibility before 1.0** (shipping `blood rewrite --to X.Y.Z` codemods with releases), known ownership-checker soundness gaps, and unaudited cryptography/TLS (`std.crypto`, `pkg/tls`).
- **Statically Resolved Algebraic Capabilities / Services (`service` / `layer` / `provide` / `needs` / `fails`)**:
  - Functions declare required host/application services and checked error types in their signature:
    ```blood
    pub fn GraphStore.write_node(...) needs { std.sys.Fs, std.sys.Clock } fails { EngineError }
    ```
  - Entry points (`main` and `test` blocks) wire concrete or fake implementations via `provide { std.sys.Host } { ... }` or `provide { std.sys.MemFs(), std.sys.Clock.Fixed } { ... }`, resolved at compile time without vtable overhead or monkey-patching.
  - **Package-level capability sandboxing**: `package.blood` restricts third-party dependencies to explicit host capabilities (`caps: [.Clock, .Fs, .Stdio]` and transitive `Grant` rules). Pure libraries like `pkg/yaml` declare `caps: []` and zero FFI — the compiler statically guarantees they cannot touch disk, network, or environment variables.
- **Built-In Property-Based Testing & Model Checking**:
  - Parameterized `test "name" (seed: u64, mut random: std.Tape)` blocks run randomized trials with automatic failure shrinking and deterministic `bt1_...` replay tokens (`blood test --replay`), alongside `pkg/verify` finite-state model checking.
- **Monorepo Batteries (`std/` + 93 First-Party Packages in `pkg/`)**:
  - Ships `std.json` (`@derive(std.Json)`, zero-copy tape `Doc`, streaming `Writer`), `std.time` (Neri-Schneider civil dates + SIMD RFC 3339), `std.Uuid` (RFC 9562 v4/v7), `pkg/yaml` (SIMD YAML 1.2.2), `pkg/bsqlite` (a **pure-Blood SQLite 3 + WAL + FTS5 engine** with zero `unsafe` and zero C!), `pkg/sql`, `pkg/mcp` + `pkg/mcp/stdio` (sans-I/O Model Context Protocol server supporting `2025-06-18`, `2025-11-25`, and `2026-07-28`), `pkg/http` (`@derive(http.Api)`, SSE, WebSockets), `pkg/ui` (native GPU desktop UI), `pkg/tui` (zero-C terminal UI), `pkg/mermaid`, and `pkg/graph`.

### 1.2 What `https://github.com/anomalyco/bloodshot` Actually Is

**`anomalyco/bloodshot`** (`v0.1.0`, MIT licensed, targeting Blood `0.0.23`) is **NOT** a general-purpose web/desktop CRUD framework or database UI. It is **"A code-first film studio written in Blood"** — a programmatic alternative to Blender + Houdini + After Effects + Premiere + DaVinci Resolve:

- **Core Paradigm**: *"A film is a Blood program whose `Scene` is a pure function from a `u64` nanosecond timestamp to one frame."* Each film compiles into a standalone ~5 MB native binary that deterministically renders any frame in any order.
- ** Engine Stack (`ARCHITECTURE.md`)**:
  - **5-batch compile-time DAG**: `core < scene < verify < host < leaf`.
  - **3D & Rendering**: Procedural meshes, sparse `1024³` SDF sculpting, glTF/GLB I/O, Apple Silicon hardware **MetalRT** path tracing (`src/mac/pathtrace_mac.m`) + Linux/Windows WGSL/CPU path tracing, OpenPBR materials, 16-bit float linear radiance compositing, 64-tap bokeh (`MacroLens`), multi-tap motion-blur shutter, AgX/OCIO grading, and ProRes 4444 / HEVC / EXR delivery.
  - **Physics & Audio**: MLS-MPM (sand/snow/mud), narrow-band APIC 3D liquids, XPBD/AVBD cloth, implicit Cosserat hair, 21-joint character rigging/visemes, and zero-allocation 48kHz DSP synthesis + BS.1770-4 loudness mastering (`pkg/audio`).
  - **Native Desktop Viewer (`src/host/viewer/` + `tools/viewer.blood`)**: Built *on top of* Blood's `pkg/ui` GPU windowing package, `bloodshot.viewer` provides a dark "calm obsidian stage" (`#0b0d12` aesthetic, floating frosted HUD clear of macOS traffic lights) for scrubbing `film`, `video`, `image`, `compare` (split-curtain / side-by-side), and 3D `glb` assets (with interactive orbit camera, part picking, spatial annotation pins, and `tools/viewer.blood` atomic JSON IPC that can `steer` an OpenCode coding agent!).

---

## 2. Item #9: Building `florque-memory` in Blood & Head-to-Head Comparison

### 2.1 What We Built & Compiled (`blood/`)

Using the official prebuilt `blood-0.0.26-macos-arm64.tar.gz` toolchain (SHA-256 verified, isolated in `/tmp/blood-toolchain` with `BLOOD_CACHE_DIR=/tmp/blood-cache`), we built, tested, linted, and compiled a complete Blood port of `florque-memory` in [`blood/`](./blood/):

- **LinkML YAML Parser & Validator ([`blood/ontology.blood`](./blood/ontology.blood))**:
  - Uses `pkg/yaml` (zero FFI, `caps: []`) to parse the **exact** bundled `ontologies/workgraph_linkml.yaml`, `ontologies/architecture_linkml.yaml`, `ontologies/family_tree_linkml.yaml`, `ontologies/bridges/workgraph-architecture.yaml`, and `projects/florque/project.yaml`.
  - Implements strict allowed-key validation, `is_a` lineage induction & cycle detection, `slot_usage` overrides, `any_of` unions, `edge_properties` (`role: Role (required)`), discriminator inference, conditional `rules`, **fixpoint grounding-cycle detection** (`grounding_errors`), and `dom_`-prefixed project/bridge merging (including bare class resolution `Component -> dom_Component`).
- **Type & Enum Casting ([`blood/casting.blood`](./blood/casting.blood))**:
  - Coerces `string`, `integer` (rejecting booleans, accepting `"42.0"` and underscores), `float`, `boolean` (`true/yes/y/1/on`), `date` (`std.time.parse_date`), `datetime` (`std.time.parse_rfc3339` normalized to UTC), `multivalued` lists, and normalized enum tokens (`[\s-]+ -> _`).
- **Capability-Injected Git-Friendly Graph Store ([`blood/store.blood`](./blood/store.blood))**:
  - Declares `needs { std.sys.Fs, std.sys.Clock }`. Stores nodes, edges, and the database identity stamp (`check_identity` raising `ontology_mismatch` exit code `2`) in deterministic, sorted-key, Git-diffable JSON (`.mem.json`) — simultaneously eliminating `.lbdb`'s binary opacity and single-writer C++ lock crashes.
- **Validation Engine, CLI & Agent Tools ([`blood/engine.blood`](./blood/engine.blood), [`blood/main.blood`](./blood/main.blood), [`blood/ui_export.blood`](./blood/ui_export.blood))**:
  - Full pre-write ontology validation (`allowed_parent` containment hierarchy, discriminator `requires`, conditional `rules`, required edge properties, single vs. multivalued cardinality, containment-cycle prevention, and differential `_guard` semantics).
  - Full CLI & JSON envelope parity (`init`, `describe --format md|json`, `remember`, `link`, `unlink`, `recall`, `search`, `get --depth 0..3`, `context`, `validate`, `call`, `tools`, `db-path`), plus `export-ui` (zero-Docker HTML5 Graph Studio).
- **Automated Verification ([`blood/engine_tests.blood`](./blood/engine_tests.blood))**:
  - `blood check --all-errors`: **ok** (`4.94 ms` warm incremental check, `16.2 MiB` peak RSS).
  - `blood lint --dead --entry florque_memory.main`: **`0` lint findings, `0` dead definitions**.
  - `blood test --engine native`: **5/5 test suites passed** (including real bundled YAML parsing, hermetic `provide { std.sys.MemFs(), std.sys.Clock.Fixed }` full workflow, and 8 seeded trials of a `std.Tape` shrinking property-based test).

### 2.2 Empirical Benchmarks: Python (`develop`) vs. Blood (`exp/blood-rewrite`)

All measurements taken on this machine (Apple Silicon macOS arm64, Apple Clang 21.0.0, Blood `0.0.26`, Python `.venv` with `ladybug 0.22.3`), averaged over 10 consecutive runs after warmup against `--project projects/florque/project.yaml` (merging 4 YAML files: manifest + `workgraph` + `architecture` + `workgraph-architecture` bridges):

| Dimension | Python `florque-memory` (`develop`) | Blood Port (`blood/`) | Measured Delta |
|---|---|---|---|
| **Binary / Install Footprint** | `38 MB` `.venv` + Python 3.11–3.13 runtime | **`636 KB`** (`--opt z --lto full`) / `1.1 MB` (`-O2`) | **~60x smaller**, zero runtime |
| **Dynamic Shared Libraries (`otool -L`)** | `libpython`, `_ladybug.so`, `libc++`, OpenSSL | **`/usr/lib/libSystem.B.dylib` only** | Zero third-party dylibs |
| **Python 3.15 Compatibility** | **Broken** (`ladybug` lacks cp315 wheel; falls back to failing CMake build) | **Immune** (native Mach-O arm64 binary) | Eliminates #1/#3 install failure |
| **Cold `describe --format json`** | `55.24 ms/call` (`.venv/bin/memory-engine`) | **`2.74 ms/call`** (`-O2`) / `6.59 ms` (`--opt z`) | **20.2x faster** |
| **Cold `validate` (with DB open)** | `147.70 ms/call` (`.venv`) / `161.13 ms/call` (`uv run`) | **`3.21 ms/call`** | **46.0x – 50.2x faster** |
| **Cold `remember` write** | ~155–180 ms/call | **`~16.3 ms/call`** (with pretty JSON fsync) | **~10x faster** |
| **Source Lines of Code (LOC)** | `4,752` LOC across 20 `.py` files (core+cli+drivers+installer) | **`5,344` app LOC** (+ `360` test LOC = `5,704` total across 9 `.blood` files) | ~1.12x–1.20x LOC (remarkably close) |
| **Storage Artifact** | `110 KB` opaque binary `.lbdb` + `.wal` (gitignored, single-writer lock) | `2.7 KB` deterministic sorted JSON (diffable, mergeable) | Git-native |

### 2.3 5-Language Engineering Matrix for Single-Binary `florque-memory`

Should `florque-memory` actually migrate to Blood in production, stay in Python, or use Rust / Go / Zig for zero-Python single-binary distribution?

| Criterion | Python (Current) | Blood (`v0.0.26`) | Rust (`1.85+`) | Go (`1.24+`) | Zig (`0.14+`) |
|---|---|---|---|---|---|
| **Compiler & Language Stability** | Very High (but packaging/wheel churn on new Python minors) | **Very Low (Pre-alpha `0.0.26`)**: 8 releases in 7 days, explicit *"no backward compatibility before 1.0"*, known ownership soundness gaps, closed to outside PRs | **Very High**: strict stability guarantees since 2015, fearless upgrades | **Very High**: strict Go 1 compatibility guarantee, 2-sec builds | **Low–Medium**: pre-1.0 breaking stdlib changes across minor releases |
| **Single-Binary Packaging & Size** | Poor (`uv` + Python 3.13 pin needed; PyInstaller/Nuitka bundles are 25–60 MB) | **Excellent**: `636 KB`–`1.1 MB` native Mach-O/ELF, zero libc++ | **Excellent**: `1.5–3.5 MB` stripped LTO static/System binary; cross-compiles cleanly (`cargo-dist`) | **Very Good**: `6–11 MB` static binary (`CGO_ENABLED=0`), trivial cross-compile to all OS/arch | **Excellent**: `400 KB–1.5 MB` + best-in-class cross C/C++ compiler (`zig cc`) |
| **YAML + JSON + CLI + MCP Ecosystem** | `PyYAML`, `json`, `click`, `mcp` SDK | **Surprisingly rich in-tree**: `pkg/yaml`, `std.json`, `std.cli`, `pkg/mcp` (`2026-07-28`!) | **Best-in-class**: `serde_yaml`/`saphyr`, `serde_json`, `clap`, `rmcp` | **Very Good**: `gopkg.in/yaml.v3`, `encoding/json`, `cobra`, `mcp-go` | **Sparse**: community YAML/MCP libraries are young/fragmented |
| **Storage: SQLite / Ladybug / Kuzu** | `ladybug` wheel (fragile), built-in `sqlite3` | **`pkg/bsqlite`** (pure-Blood SQLite 3 + WAL + FTS5, checked in 2.11s, zero C!); no Ladybug/Kuzu binding without writing C FFI | `rusqlite` (bundled SQLite + FTS5), `sqlite-vec`, official `kuzu` crate | `modernc.org/sqlite` (pure-Go C-transpiled SQLite + FTS5, zero cgo!) | Easy C `@cImport("sqlite3.h")` bundled in one binary |
| **Local Embeddings / Semantic Search (#6)** | `fastembed` / `onnxruntime` / `sentence-transformers` (200 MB+ wheels) | **Major Gap**: no ONNX Runtime, Candle, or embedding library (`pkg/gguf` only parses headers; would require hand-rolling C FFI to `libonnxruntime` or `llama.cpp`) | **Best-in-class**: `fastembed-rs`, `ort` (ONNX), `candle` (pure Rust safetensors/GGUF embeddings, zero C++ runtime!) | Medium: requires cgo for ONNX/`llama.cpp` or pure-Go HuggingFace inference/API fallback | Medium: C/C++ FFI to `ggml` / `llama.cpp` |
| **Code Clarity & Agent Testability** | Very concise (`4.7k` LOC), dynamic dicts, easy prototyping | Clean ML/Rust hybrid (`5.3k` LOC); **`provide { MemFs }` + `std.Tape` shrinking + 5ms `blood check` is phenomenal for AI agents** | Explicit lifetimes/borrows add boilerplate (~4.5k–6k LOC), slower incremental linking (1–4s) | Simple, readable, verbose error handling (~4.5k–5.5k LOC), sub-second builds | Manual allocators/strings make YAML + schema manipulation verbose (~7k+ LOC) |
| **Maintenance & Bus-Factor Risk** | Low (standard Python, minus `ladybug` wheel risk) | **High**: single-vendor pre-alpha toolchain, frequent codemod upgrades (`to-0.0.26.blood`), unaudited crypto/TLS | **Very Low**: industry standard for agent CLI tooling (`ripgrep`, `uv`, `ruff`) | **Very Low**: industry standard for portable agent CLIs (`beads`/`bd`, `gh`) | Medium–High |

### 2.4 Verdict on Blood for `florque-memory` (#9)

1. **As an agent-ergonomics and performance experiment, Blood exceeded expectations**: We went from zero to a full 5,700-line, zero-lint, property-tested LinkML + graph memory engine + HTML5 visualizer compiling to a **636 KB** zero-dependency binary running **20x–50x faster** than Python, with **4.94 ms** incremental type/ownership checks. Blood's `needs`/`provide` capability system (`MemFs` + `Clock.Fixed`) and `pkg/yaml` + `pkg/bsqlite` + `pkg/mcp` monorepo prove Anomaly's thesis that languages designed for coding agents dramatically compress edit-verify loops.
2. **Do NOT bet `florque-memory`'s main production distribution on Blood pre-1.0**:
   - Blood `v0.0.26` explicitly breaks syntax/stdlib APIs every few days without semver compatibility before `1.0`.
   - Crucially, Blood lacks a native local embedding runtime (`candle` / `ort` / `fastembed`), which blocks pure-Blood local vector search (#6) without shipping external C/C++ shared libraries.
3. **Practical Recommendation**:
   - Keep this working Blood implementation on `exp/blood-rewrite` as a **reference benchmark and behavioral oracle** (its JSON envelope + LinkML validation test suite executes in milliseconds).
   - If `florque-memory` stays in Python short-term, fix `uv` Python 3.13 pinning (#1) and move source-of-truth storage to Git-tracked JSONL + SQLite FTS5 (#4).
   - If `florque-memory` commits to a **production zero-Python single binary** (#3) with built-in local embeddings (#6), **Rust** (`clap` + `saphyr` + `rusqlite` + `sqlite-vec` + `candle` pure-Rust MiniLM/BGE embeddings) or **Go** (`modernc.org/sqlite`, following `steveyegge/beads`) gives 95% of Blood's binary simplicity with 100x lower toolchain maintenance risk.

---

## 3. Item #10: Fancy Interactive UI Evaluation & `anomalyco/bloodshot`

### 3.1 Why the Current `scripts/explore.sh` UX Fails

Inspecting [`scripts/explore.sh`](./scripts/explore.sh) reveals five severe friction points:
1. **Hard Docker Daemon Dependency**: Requires Docker Desktop running locally just to view a 100 KB embedded graph.
2. **Multi-Minute Source Build on Version Bump**: Because `ghcr.io/ladybugdb/explorer` lags behind `@ladybugdb/core`, `explore.sh` clones `LadybugDB/explorer` at a pinned commit into `mktemp -d`, `sed`-rewrites `package.json`, and runs `docker build` (failing outright if `@ladybugdb/core` isn't published on npm yet for that version).
3. **Dead Snapshot vs. Unsafe Live Lock**: By default it copies `.lbdb` + `.lbdb.wal` to `<data_dir>/explorer/<name>/` (refusing to run if `lsof` sees any open handle), so the view is immediately stale; `--live` warns *"avoid mem writes while Explorer runs"* because the Linux container cannot coordinate POSIX/macOS process locks safely with host writers.
4. **Generic Cypher Table/Force Dump**: Users must manually paste `MATCH (a)-[r]->(b) RETURN a, r, b LIMIT 300;` — Ladybug Explorer has zero awareness of LinkML classes, `part_of` trees, `proposed -> active -> done` status lifecycles, conditional ontology rules, or `work -> domain` bridges (`targets`, `addresses`, `implements`).

### 3.2 Can `anomalyco/bloodshot` Drive a Fancy UI for `florque-memory`?

**Direct answer**:
- **`bloodshot` itself is a 3D/2D film studio and deterministic frame renderer (`Scene: u64_ns -> Frame`), NOT a reactive application widget/DOM toolkit.** Using `bloodshot`'s path-tracing and timeline engine as an everyday CRUD/search/schema explorer would be architectural mismatch (requiring Xcode Metal toolchains / `wgpu-native` + FFmpeg and rendering frames as video/textures rather than searchable, copy-pasteable text and trees).
- **HOWEVER, inspecting `bloodshot` uncovered two genuinely valuable assets**:
  1. **The actual UI engine underneath `bloodshot.viewer` is Blood's first-party `pkg/ui` (`ui.app.run`)** — a 60/120fps GPU-accelerated retained/immediate hybrid native window toolkit (`v.col`, `v.row`, `v.scroll`, `v.canvas`, `v.field`, `ui.Style`, spring animations `v.spring`, and headless PNG/tree testing via `ui.Window.headless(.Dark)`), paired in Anomaly's ecosystem with **`anomalyco/blood-web`** (freestanding 40–74 KB Brotli WASM islands + `blood-dom.min.js`), **`pkg/tui`** (zero-C terminal UI), and **`anomalyco/rune`** (74-crate GPU-rendered Rust UI framework with built-in Mermaid diagrams `rune-ui-mermaid` and headless agent driving!).
  2. **Specialized "Memory Replay Cinema" integration with `bloodshot`**: Because every node and edge in `florque-memory` carries `created_at`, `updated_at`, and `created_by`/`updated_by` timestamps, a small generator (`mem export-bloodshot-film`) can emit a 120-line `.blood` scene mapping the chronological growth of a project's workgraph (`Goal -> Initiative -> Task -> Deliverable` + `Architecture` blast-radius pulses) onto `bloodshot.BeatGrid`, rendering deterministic 1080p60 MP4 sprint-review reels or interactive 3D GLB ontology constellations viewable in `bloodshot.viewer` (even letting a human drop spatial review pins and run `bloodshot viewer steer` to send feedback straight into OpenCode!). Great for demos and visual retrospectives — just not a replacement for the daily live inspector.

### 3.3 Comparing the 4 Real UI Architectures to Replace `scripts/explore.sh`

| Option | Stack | Pros | Cons | Verdict |
|---|---|---|---|---|
| **A. Zero-Docker Embedded Web Studio (`mem ui` / `mem export-ui`)** | Local HTTP + SSE endpoint in `mem` (`127.0.0.1:8420`) + embedded single-file HTML5/Canvas/Cytoscape bundle (zero npm/Docker at runtime) | Works identically for Python OR Blood/Rust/Go backends; zero native GPU build deps; copy-pasteable URLs; instant live updates over SSE when agents run `mem remember`; static `export-ui` works in CI/PR artifacts | Runs in browser tab rather than standalone native window | **Primary Recommendation (Build First)** |
| **B. Blood `pkg/ui` Native GPU App** (same engine as `bloodshot.viewer`) | `pkg/ui` + `pkg/watch` (`bloodshot.viewer`'s obsidian HUD pattern + `v.canvas` graph) | ~1.5 MB native Metal app, 120fps spring physics, headless-testable | Requires Blood pre-alpha + Linux `wgpu-native` v29 setup | Best pure-Blood showcase |
| **C. `anomalyco/rune` Native Desktop App** | Rust + `anomalyco/rune` + `rune-ui-mermaid` | Native GPU app + headless PNG/element-tree agent QA + built-in Mermaid schema rendering | Pulls a 74-crate pre-release Rust git dependency for a viewer | Overkill unless already rewriting core in Rust |
| **D. Terminal Graph TUI (`mem tui`)** | Blood `pkg/tui` (zero C) or Python `textual` | Runs right inside SSH / split terminal pane beside Claude Code / OpenCode | Cannot render rich 200-node spatial force/DAG blast-radius maps | Great secondary companion |

*(Note: As a concrete working proof-of-concept for **Option A**, our Blood port in [`blood/ui_export.blood`](./blood/ui_export.blood) already implements `florque-mem export-ui --out studio.html`, producing a 25 KB zero-CDN dark-theme HTML5 Canvas Force-Graph + Ontology Class Filter + Rule Inspector + Agent Activity Feed in <5 ms!)*

### 3.4 Step-by-Step Blueprint to Build the Full Live `mem ui` Studio (Option A)

Replace `scripts/explore.sh` and `docker-compose.yml` Explorer workflows with a built-in `mem ui [--port 8420] [--open]` command:

#### Step 1: Lock-Free Read Path & File Watcher Backend
- **Why**: The UI server must never hold a write lock that blocks an agent running `mem remember` in another process.
- **How**:
  - If using JSON/JSONL or SQLite WAL (#4), open read snapshots per request (`bsqlite.Database.open` read-only or stat `mtime_ns` + atomic file read). If still using Ladybug `.lbdb` temporarily, open a short-lived `read_only=True` connection per poll only when `(st_mtime_ns, wal_mtime_ns)` changes, caching the serialized graph JSON in memory so idle UI tabs hold **zero** file locks on `.lbdb`!
  - Expose 5 lightweight read-only endpoints on `127.0.0.1:8420`:
    1. `GET /` — Serves the single embedded `index.html` asset.
    2. `GET /api/ontology` — Output of `describe_json(ontology)` (classes, discriminators, `allowed_parent` hierarchy, `bridges`, `rules`, `enums`).
    3. `GET /api/graph?include_archived=false` — All nodes, edges, and current `validate()` issues map (`node_id -> [violations]`) + graph `revision` hash.
    4. `GET /api/context/:id` — Output of `engine.context(id)` (ancestors, children, `via` inherited goals/signals).
    5. `GET /api/events` — Server-Sent Events (`text/event-stream`) watching the DB/JSONL `mtime_ns` (250ms poll or `kqueue`/`inotify` via `pkg/watch`) and pushing `event: graph_updated` diffs whenever an agent mutates memory.

#### Step 2: Purpose-Built 4-Lens Interface (Ontology-Aware, Not Raw Cypher)
Design the frontend specifically around `florque-memory`'s two-tree + bridge semantics (adopting `bloodshot.viewer`'s calm `#0b0d12` obsidian canvas and floating inspector panels):
1. **Left Pane — Dual Hierarchy Tree (`Project` & `System` Navigator)**:
   - Collapsible `part_of` tree split by ontology branch (`root`, `goals`, `execution`, `knowledge`, `evidence`, `organization`, plus `dom_*` architecture systems/components).
   - Status pills (`proposed` amber pulse for unreviewed agent proposals, `active` blue, `done` emerald, `archived` muted toggle).
2. **Center Stage — Semantic Graph & Blast-Radius Canvas**:
   - **Layout switcher**:
     - *Hierarchy DAG mode* (Dagre / Sugiyama layered top-down `Project -> Objective -> Key Result <-[serves]- Initiative -> Epic -> Task -> Deliverable`), with cross-domain bridge edges (`targets`, `addresses`, `implements`) drawn as distinct dashed accent arcs into the `dom_Component` / `dom_Finding` cluster.
     - *Blast-Radius Focus mode*: Clicking a `dom_Component` or `dom_Finding` dims unrelated nodes and highlights N-hop `Interaction` dependencies + every `WorkItem` targeting it.
   - **Validation Overlay**: Nodes with `validate()` rule violations (e.g., `done` task missing `Deliverable`, or broken rule) render a crisp warning ring with inline fix tooltip.
3. **Right Pane — Context & Rule Inspector**:
   - Shows the exact payload an agent sees when calling `mem context <id>`: full ancestry breadcrumb, inherited `serves` goals (`via`), linked `Document`/`Signal` URIs (clickable!), and active LinkML class rules/enums.
   - Optional one-click **"Approve Proposal"** (`proposed -> active`) and **"Archive"** human-in-the-loop actions (calling `POST /api/status` via `engine.remember`).
4. **Bottom Drawer — Live Agent Activity Scrubber**:
   - Real-time chronological stream grouped by `updated_by` / `created_by` actor (`claude`, `opencode`, `human`), letting the user scrub or filter "what did the agent just remember/link in the last 5 minutes?" (inspired directly by `bloodshot.viewer`'s bottom transport scrubber).

#### Step 3: Deprecate `scripts/explore.sh`
- Replace `scripts/explore.sh` with a 3-line shim calling `exec memory-engine ui "$@"` (or `florque-mem export-ui` for static headless environments), removing the Docker build, npm registry check, and `.lbdb` snapshot copy entirely.
