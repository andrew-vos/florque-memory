# Florque Memory — Developer Guide (Blood Native Engine)

Florque Memory (`mem`) is a zero-Python, zero-Docker, ontology-governed graph memory engine for AI coding agents, compiled from **Blood (`anomalyco/blood` `v0.0.26`)** into a single **`<1.5 MB` native binary** linking only system libraries (`/usr/lib/libSystem.B.dylib` on macOS).

It combines:
- **Deterministic Pre-Write Schema & Rule Enforcement** (`proposed → active → done` with mandatory `Deliverable` proof-of-work and static fixpoint grounding-cycle checks — zero internal LLM calls).
- **Git-Native Canonical `graph.jsonl` Storage** + **3-Way Semantic Git Merge Driver** (`mem merge-driver`).
- **Lock-Free Hybrid Search** (BM25 + Porter stemmer + subword cosine vectors fused via Reciprocal Rank Fusion $k=60$ + degree-damped $1/\sqrt{\deg(v)}$ 1-hop graph boost).
- **Native Stdio MCP Server (`mem mcp`)** & **4-Lens Live SSE / GPU Studio (`mem ui` + `ui/desktop_studio/`)**.

---

## 1. 60-Second Installation (Zero Python Required)

### Option A: `npx` (macOS, Linux, Windows — uses prebuilt platform binaries, zero `node-gyp`)
```sh
npx @florque/memory@latest install -y
```

### Option B: Zero-Node POSIX `curl | sh` Installer
```sh
curl -fsSL https://github.com/Florque/florque-memory/releases/latest/download/install.sh | sh -s -- -y
```

What `mem install -y` does automatically (zero 8-question interactive quiz):
1. Installs the verified `<1.5 MB` native `mem` binary once at `~/.local/share/memory-engine/bin/<version>/mem` (`current` atomic symlink).
2. Detects your nearest `.git` root, project slug, and stack markers (`Cargo.toml`, `package.json`, `pyproject.toml`, `go.mod`, `package.blood` → auto-enables `workgraph` + `architecture` + `workgraph-architecture` bridges).
3. Creates **one canonical skill directory** at `.agents/skills/<slug>-memory/` (read natively by Codex, Antigravity, Cursor, Gemini CLI, Copilot, OpenCode, Pi, and Devin) and **one relative symlink** `.claude/skills/<slug>-memory -> ../../.agents/skills/<slug>-memory` for Claude Code — eliminating duplicate skill folders and absolute path breakage across machines and git worktrees.
4. Writes a self-healing POSIX `.agents/skills/<slug>-memory/scripts/mem` launcher so teammates who `git pull` auto-bootstrap the pinned engine binary on first tool invocation.

---

## 2. Building From Source (Pinned Blood `v0.0.26` via `mise` + `Makefile`)

End users never install the Blood compiler. Contributors building `mem` from source get a 100% reproducible, SHA-256-verified local `.toolchain/` without polluting system state:

```sh
# 1. Download & SHA-256 verify pinned Blood v0.0.26 into .toolchain/ (gitignored)
make setup          # or: mise run setup

# 2. Sub-10ms incremental type + ownership check & dead-code lint
make check
make lint

# 3. Run hermetic MemFs + property-based shrinking tests (native LLVM codegen)
make test

# 4. Compile size-optimized LTO single binary -> dist/mem (<1.5 MB)
make build

# 5. Check native desktop GPU studio module (pkg/ui)
cd ui/desktop_studio && ../../.toolchain/blood pkg lock && ../../.toolchain/blood check --all-errors
```

---

## 3. Architecture & Directory Layout

```mermaid
flowchart LR
  Agent["Coding Agent (Claude / Codex / Antigravity / OpenCode)"]
  MCP["mem mcp (Stdio JSON-RPC) or scripts/mem CLI"]
  Engine["Blood OntologyEngine (<1.5 MB native binary)"]
  JSONL["graph.jsonl (Committed Sorted Git Truth)"]
  Cache[".cache/index.sqlite (Gitignored FTS5 + Vector Cache)"]
  Studio["mem ui (127.0.0.1:8420 HTTP + SSE 4-Lens Studio)"]

  Agent --> MCP --> Engine
  Engine <-->|"Atomic sorted write / 3-way merge"| JSONL
  Engine <-->|"Lock-free read & RRF search"| Cache
  JSONL -.->|"mtime_ns watch -> SSE push"| Studio
```

Inside an initialized repository:

```text
<repo>/
├── .agents/
│   ├── .gitignore                         # Ignores ONLY memory/.cache/ (never project.yaml or graph.jsonl!)
│   ├── memory/
│   │   ├── project.yaml                   # Portable relative manifest (`store: ./graph.jsonl`)
│   │   ├── graph.jsonl                    # Committed deterministic sorted graph state
│   │   ├── .gitattributes                 # `graph.jsonl merge=florque-memory`
│   │   └── .cache/                        # Gitignored disposable search/query index
│   └── skills/
│       └── <slug>-memory/                 # Single canonical Agent Skill
│           ├── SKILL.md
│           ├── references/
│           └── scripts/mem                # Self-healing POSIX launcher
└── .claude/
    └── skills/
        └── <slug>-memory -> ../../.agents/skills/<slug>-memory
```

---

## 4. Git-Native `graph.jsonl` & 3-Way Semantic Branch Merging

Unlike opaque binary `.lbdb` files that cannot be diffed in pull requests and crash under concurrent readers, `graph.jsonl` serializes one deterministic UTF-8 JSON record per line:
1. **Line 1 (`_type: "meta"`)**: `schema: 2`, `schema_hash`, and project identity (`work-only` projects upgrade cleanly in place to `work + domain` without `ontology_mismatch` dead-ends; removed/retyped fields are preserved non-destructively in `_unmigrated`).
2. **Sorted `_type: "node"` lines**: Ordered lexicographically by `(class, id)` with sorted property keys, so modifying one task produces a clean 1-line Git diff.
3. **Sorted `_type: "edge"` lines**: Ordered lexicographically by `(src, rel, dst)`.

Enable semantic 3-way Git merges across feature branches once per clone:

```sh
mem git-init
```

This registers `mem merge-driver %O %A %B` for `graph.jsonl`:
- **Multivalued fields**: 3-way set union `(ours ∪ theirs) \ removed_from_base`.
- **Scalar fields**: Slot-by-slot Last-Writer-Wins using RFC 3339 `updated_at` timestamps.
- **Edges**: Observed-Remove Set (OR-Set) semantics + automatic `part_of` containment-cycle detection.
- **Post-merge rule safety**: If two clean branch edits combine into an ontology rule conflict, the merged node automatically downgrades to `status: "proposed"` with warning metadata rather than corrupting the repository or blocking `git merge`.

---

## 5. Progressive Validation & Multi-Node Batch Writes

Agents can capture early leads without fighting 5-turn validation ceremony, while production state stays strictly governed:

```sh
# 1. Progressive Draft (`status=proposed` or `--draft`): succeeds immediately with non-blocking warnings
mem remember WorkItem -j '{"id":"wi-retry","kind":"task","title":"Harden webhook retries","summary":"Add jittered backoff","status":"proposed"}' --draft

# 2. Single-Call Atomic Multi-Node Upsert (`remember-batch`): creates parent, task, Deliverable, and links in 1 turn!
mem remember-batch -j '[
  {"type":"Deliverable","id":"deliv-pr-88","kind":"pull_request","title":"PR #88: Webhook backoff","summary":" exponential backoff + tests","status":"done","uri":"https://github.com/org/repo/pull/88","part_of":"proj-core"},
  {"type":"WorkItem","id":"wi-retry","kind":"task","title":"Harden webhook retries","summary":"Add jittered backoff","status":"done","part_of":"proj-core","produces":["deliv-pr-88"],"targets":["comp-webhooks"]}
]'

# 3. Hybrid Lexical + Subword + 1-Hop Graph Search
mem search "webhook retry backoff" --mode hybrid --explain

# 4. Self-Heal & Drift Check
mem doctor --fix
```

---

## 6. Live `mem ui` HTTP/SSE Studio & `bloodshot` Replay Export

Replace Docker-based explorers with the zero-dependency Studio:

```sh
# Launch live lock-free HTTP + SSE Studio on http://127.0.0.1:8420
mem ui --port 8420

# Export standalone offline HTML snapshot for CI / PR attachments
mem export-ui --out studio-snapshot.html
```

### `mem ui` HTTP & SSE Endpoints
| Endpoint | Method | Purpose |
|---|---|---|
| `/` | `GET` | Serves `ui/studio.html` (zero external CDN requests) |
| `/api/ontology` | `GET` | Schema types, fields, links, conditional rules, enums, and `Work ↔ Domain` bridges |
| `/api/graph` | `GET` | Current nodes, edges, revision hash, and per-node rule diagnostics |
| `/api/context?id=<id>` | `GET` | Root ancestry chain, children, inherited `serves` goals, and incident edges |
| `/api/remember` | `POST` | Validated node/link upsert (`proposed → active` approvals & `Deliverable` completions) |
| `/api/approve` | `POST` | Shortcut transition `{ id, status, deliverable? }` |
| `/api/events` | `GET` | `text/event-stream` pushing `graph_updated` events whenever `graph.jsonl` mutates |
| `/openapi.json` | `GET` | Dynamic OpenAPI 3.1.0 spec for **ChatGPT Custom GPT Actions** (zero external wrappers) |
| `/v1/tools/<tool>` | `POST` | Authenticated (`Authorization: Bearer <token>`) JSON REST execution for every graph & `configure_memory_space` tool |

> **Zero-Sidecar Single Binary**: Every bundled ontology (`workgraph`, `architecture`, `family_tree`, `workgraph-architecture`, and all 5 plain-English starter schemas) plus `ui/studio.html` and `/openapi.json` are compiled directly into `dist/mem`. You can copy `dist/mem` alone into an empty directory or a 4-line `FROM scratch` Docker container (`packaging/chatgpt-custom-gpt/Dockerfile`) and run `mem init`, `mem install -y`, `mem mcp`, `mem ui`, and `mem serve` with zero external files.
