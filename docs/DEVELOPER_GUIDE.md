# Developer guide

Florque Memory (`mem`) is a schema-validated graph memory engine for AI coding agents. It compiles from Blood (`anomalyco/blood` `v0.0.26`) into a single `<1.5 MB` native executable that links only `/usr/lib/libSystem.B.dylib` on macOS (or static `musl` on Linux) and runs without Python, Node native compilation, or Docker.

The binary packs four subsystems into one file:
1. Pre-write schema and lifecycle validation (`proposed` to `active` to `done` requiring a linked `Deliverable` URI, plus load-time fixpoint checks for circular required links, with zero internal LLM calls).
2. Git-tracked canonical `graph.jsonl` storage paired with a 3-way semantic Git merge driver (`mem merge-driver`).
3. Lock-free hybrid search combining BM25 with a Porter stemmer, subword cosine similarity, Reciprocal Rank Fusion ($k=60$), and a degree-damped ($1/\sqrt{\deg(v)}$) 1-hop graph boost.
4. A stdio MCP server (`mem mcp`), an OpenAPI 3.1 Actions server (`/openapi.json`), and a live HTTP/SSE visual app (`mem ui`, plus `ui/desktop_studio/` on native `pkg/ui`).

## 1. Install in 60 seconds

### Option A: `npx` (macOS, Linux, Windows prebuilt binaries)
```sh
npx @florque/memory@latest install -y
```

### Option B: POSIX `curl | sh` installer
```sh
curl -fsSL https://github.com/Florque/florque-memory/releases/latest/download/install.sh | sh -s -- -y
```

Running `mem install -y` performs four setup steps without interactive prompts:
1. Places the SHA-256-verified `mem` binary at `~/.local/share/memory-engine/bin/<version>/mem` and updates the `current` symlink atomically.
2. Walks up to the nearest `.git` root, derives the project slug, and checks project markers (`Cargo.toml`, `package.json`, `pyproject.toml`, `go.mod`, `package.blood`) to enable `workgraph`, `architecture`, and `workgraph-architecture` bridges automatically.
3. Writes one canonical skill folder at `.agents/skills/<slug>-memory/` (read directly by Codex, Antigravity, Cursor, Gemini CLI, Copilot, OpenCode, Pi, and Devin) and creates one relative symlink `.claude/skills/<slug>-memory -> ../../.agents/skills/<slug>-memory` for Claude Code.
4. Generates a self-healing POSIX `.agents/skills/<slug>-memory/scripts/mem` wrapper so teammates who pull the repository auto-download the pinned binary on first tool use.

## 2. Build from source (pinned Blood `v0.0.26`)

End users only run the compiled `mem` executable. Contributors building from source use `Makefile` or `mise` to fetch the SHA-256-pinned Blood `v0.0.26` compiler into `.toolchain/` (gitignored):

```sh
# 1. Download and verify pinned Blood v0.0.26 into .toolchain/
make setup          # or: mise run setup

# 2. Run incremental type/ownership checks and dead-code lints
make check
make lint

# 3. Run hermetic MemFs and property-based shrinking tests (native codegen)
make test

# 4. Compile size-optimized LTO single binary -> dist/mem (<1.5 MB)
make build

# 5. Typecheck and test the native desktop GPU viewer (pkg/ui)
cd ui/desktop_studio && ../../.toolchain/blood pkg lock && ../../.toolchain/blood check --all-errors
```

## 3. Architecture and repository layout

```mermaid
flowchart LR
  Agent["Coding Agent (Claude / Codex / Antigravity / OpenCode)"]
  MCP["mem mcp (Stdio JSON-RPC) or scripts/mem CLI"]
  Engine["Blood OntologyEngine (<1.5 MB native binary)"]
  JSONL["graph.jsonl (Committed Sorted Git Store)"]
  Cache[".cache/index.sqlite (Gitignored Search Cache)"]
  Studio["mem ui (127.0.0.1:8420 HTTP + SSE Visual App)"]

  Agent --> MCP --> Engine
  Engine <-->|"Atomic sorted write / 3-way merge"| JSONL
  Engine <-->|"Lock-free read & RRF search"| Cache
  JSONL -.->|"mtime_ns watch -> SSE push"| Studio
```

An initialized repository uses relative paths so worktrees and moved folders keep working:

```text
<repo>/
├── .agents/
│   ├── .gitignore                         # Ignores memory/.cache/ (tracks project.yaml and graph.jsonl)
│   ├── memory/
│   │   ├── project.yaml                   # Relative manifest (`store: ./graph.jsonl`)
│   │   ├── graph.jsonl                    # Committed deterministic sorted graph state
│   │   ├── .gitattributes                 # `graph.jsonl merge=florque-memory`
│   │   └── .cache/                        # Gitignored local search/query cache
│   └── skills/
│       └── <slug>-memory/                 # Canonical Agent Skill
│           ├── SKILL.md
│           ├── references/
│           └── scripts/mem                # Self-healing POSIX wrapper
└── .claude/
    └── skills/
        └── <slug>-memory -> ../../.agents/skills/<slug>-memory
```

## 4. Git-native `graph.jsonl` and 3-way semantic merges

`graph.jsonl` writes one UTF-8 JSON object per line in deterministic order:
1. Line 1 (`_type: "meta"`) records `schema: 2`, `schema_hash`, and project identity. Work-only projects upgrade in place to `work + domain` without `ontology_mismatch` errors, and removed or retyped fields stay preserved under `_unmigrated`.
2. `_type: "node"` lines sort lexicographically by `(class, id)` with sorted property keys, so editing one task produces a single-line Git diff.
3. `_type: "edge"` lines sort lexicographically by `(src, rel, dst)`.

Register the semantic 3-way Git merge driver once per clone:

```sh
mem git-init
```

When Git merges two branches that both modified `graph.jsonl`, `mem merge-driver %O %A %B` merges multivalued lists by 3-way set union `(ours U theirs) \ removed_from_base`, resolves scalar properties per slot by RFC 3339 `updated_at` timestamp, merges edges with Observed-Remove Set (OR-Set) rules plus a `part_of` cycle check, and downgrades any node whose combined edits violate a schema rule to `status: "proposed"` with structured warnings so `git merge` stays clean.

## 5. Progressive validation and batch writes

Agents can record incomplete early leads immediately with `--draft` (`status=proposed`) while `active` and `done` transitions enforce every required link and proof rule:

```sh
# 1. Progressive draft (`status=proposed` or `--draft`): saves immediately and returns non-blocking warnings
mem remember WorkItem -j '{"id":"wi-retry","kind":"task","title":"Harden webhook retries","summary":"Add jittered backoff","status":"proposed"}' --draft

# 2. Atomic multi-node batch write (`remember-batch`): creates task, Deliverable proof, and links in one call
mem remember-batch -j '[
  {"type":"Deliverable","id":"deliv-pr-88","kind":"pull_request","title":"PR #88: Webhook backoff","summary":"Exponential backoff and retry tests","status":"done","uri":"https://github.com/org/repo/pull/88","part_of":"proj-core"},
  {"type":"WorkItem","id":"wi-retry","kind":"task","title":"Harden webhook retries","summary":"Add jittered backoff","status":"done","part_of":"proj-core","produces":["deliv-pr-88"],"targets":["comp-webhooks"]}
]'

# 3. Hybrid lexical + subword + 1-hop graph search
mem search "webhook retry backoff" --mode hybrid --explain

# 4. Health check and skill/symlink repair
mem doctor --fix
```

## 6. Live `mem ui` and `mem serve` HTTP, SSE, and OpenAPI endpoints

Start the embedded web app or export a static HTML snapshot for pull requests:

```sh
# Start live lock-free HTTP + SSE server on http://127.0.0.1:8420
mem ui --port 8420

# Export standalone offline HTML snapshot
mem export-ui --out studio-snapshot.html
```

| Endpoint | Method | Purpose |
|---|---|---|
| `/` | `GET` | Serves embedded `ui/studio.html` with zero external network requests |
| `/api/ontology` | `GET` | Active types, fields, links, conditional rules, enums, and bridges |
| `/api/graph` | `GET` | Current nodes, edges, revision hash, and per-node rule checks |
| `/api/context?id=<id>` | `GET` | Containment chain to root, children, inherited `serves` goals, and connected edges |
| `/api/remember` | `POST` | Validated node and link upsert (`proposed` drafts, `active` approvals, `Deliverable` completions) |
| `/api/approve` | `POST` | Status transition helper accepting `{ id, status, deliverable? }` |
| `/api/events` | `GET` | `text/event-stream` emitting `graph_updated` whenever `graph.jsonl` changes |
| `/openapi.json` | `GET` | Dynamic OpenAPI 3.1.0 specification for ChatGPT Custom GPT Actions |
| `/v1/tools/<tool>` | `POST` | Bearer-authenticated (`Authorization: Bearer <token>`) JSON execution for all graph and `configure_memory_space` tools |

All bundled schemas (`workgraph`, `workgraph_lite`, `architecture`, `family_tree`, `workgraph-architecture`, and the five starter templates) and `ui/studio.html` are compiled directly into `dist/mem`. Copying `dist/mem` alone into an empty directory or a four-line `FROM scratch` container (`packaging/chatgpt-custom-gpt/Dockerfile`) supports `mem init`, `mem install -y`, `mem mcp`, `mem ui`, and `mem serve` without sidecar files.
