# florque-memory — Permanent, Visual Memory for Your AI

Every time you start a new chat, your AI assistant forgets your project's goals, past decisions, and what connects to what. **florque-memory** gives your AI a shared, rule-checked memory that lives right in your folder—shipped as **one `1.1 MB` file (`mem`)** with zero Python, zero Docker, and zero accounts.

## Your 3-Step User Journey (30 Seconds)

### Step 1: Install 1 File (No Python or Coding Setup Needed)
- **Claude Desktop (No Terminal):** Double-click `Florque-Memory.mcpb` ([`packaging/mcpb/`](packaging/mcpb/)) or install the **Google Antigravity Plugin** ([`packaging/antigravity-plugin/`](packaging/antigravity-plugin/)).
- **Mac / Linux Terminal (1 Command):**
  ```sh
  curl -fsSL https://raw.githubusercontent.com/Florque/florque-memory/exp/blood-rewrite/packaging/install.sh | sh -s -- -y
  ```
  *(Or run `npx @florque/memory install -y`.)*

### Step 2: Connect Your Folder (or Pick a Template)
Inside any project folder (software, writing a book, marketing, family history, research), run:
```sh
mem install -y
```
That creates your folder's memory file (`.agents/memory/graph.jsonl`) and teaches **Claude Code, Codex, Antigravity, Cursor, and OpenCode** how to use it automatically. *(Using ChatGPT? Run `mem serve --port 8420` and paste `http://127.0.0.1:8420/openapi.json` into Custom GPT Actions.)*

### Step 3: Talk to Your AI Normally — Review Visually Anytime
- **95% of your work happens in normal AI chat.** Just talk in plain English:
  - *"Before changing checkout, check project memory to see what depends on Payment Gateway."*
  - *"Break our Q2 launch into tasks and save them as drafts for me to review."*
  - *"Mark the Stripe retry task done and attach commit `abc1234` as proof."*
- **Open the visual app anytime** to explore the map or approve AI suggestions:
  ```sh
  mem ui
  ```
  Opens **`http://127.0.0.1:8420`** with a **30-Second Guided Tour** and 4 clear tabs:
  1. **`1. Start & Install`** — Plain-English setup cards & copyable starter prompts for every AI tool.
  2. **`2. Memory Map`** — Calm, stationary 4-column card map (**Goals -> Tasks & Work -> Proof -> System & Knowledge**) with 1-click **"Show What Breaks If This Changes"** impact tracing.
  3. **`3. Review Inbox`** — Approve or discard AI-suggested drafts in 1 click so hallucinations never become settled truth, and verify proof before tasks are marked Done.
  4. **`4. What to Track`** — 5 ready-made templates (*Software Project*, *Story & Worldbuilding*, *Marketing & Claims*, *Family Tree*, *Compliance & Research*).

More plain-English examples: **[15-Second Non-Technical Quickstart](docs/QUICKSTART_NON_TECHNICAL.md)** · **[Template Cookbook](docs/SCHEMA_COOKBOOK.md)**

---

## Why a Connected Memory Map Instead of Markdown Notes?

A pile of `.md` notes gets long and contradictory, and connections stay buried inside sentences.

![Six Markdown files on the left, the same items connected as a graph on the right](docs/img/plain-vs-graph.svg)

With **florque-memory**, every card has a clear **Type** (*Goal, Task, Proof/Deliverable, Component, Decision, Character, Claim*) and named **Connections** (*serves, changes, depends on, backed by*), checked by two built-in safety nets:

1. **AI Drafts Wait in Your Review Inbox (`proposed` -> `active`):** Your AI can brainstorm multi-step plans rapidly (`--draft`) without polluting official project memory until you approve them.
2. **Proof Before "Done" (`Deliverable` Gate):** An AI cannot mark a task `done` unless it attaches a real commit, pull request, document, or link showing what was actually produced.

---

## For Developers & Technical Teams

Under the friendly surface, `mem` is a deterministic systems engine compiled Ahead-of-Time in **Blood `v0.0.26`** (`--opt z --lto full`) to a single zero-dependency Mach-O / static `musl` ELF binary (`~3.2 ms` cold CLI latency — **17x–46x faster** than legacy Python).

- **Full technical reference:** **[Developer Guide](docs/DEVELOPER_GUIDE.md)** & **[Blood Engineering & Benchmark Report](BLOOD_COMPARISON.md)**.

### Common CLI Commands

```sh
mem install -y --preset software_architecture   # Initialize .agents/memory/graph.jsonl + deduplicated .agents/.claude skills
mem doctor --fix                                # 6-check self-healing workspace & symlink diagnostic
mem ui --port 8420                              # Launch zero-Docker Visual App + live SSE + OpenAPI 3.1 server
mem mcp                                         # Run native JSON-RPC 2.0 stdio MCP server

# Read & query (~3.2 ms cold)
mem search "payment retries" --explain          # Hybrid BM25 + subword/concept cosine + 1-hop graph boost
mem context task-1                              # Ancestors to root, goals, proof, and connected components
mem describe                                    # Markdown or JSON guide of active types, fields, links & rules

# Write & validate
mem remember WorkItem --draft -p title="Add webhook circuit breaker" -p kind=task -p part_of=init-1
mem remember-batch -j '[...]'                   # Atomic multi-card + mutual-link transaction
mem validate                                    # Verify all cards, connections, and safety rules
```

### Git-Native `graph.jsonl` & 3-Way Semantic Merge Driver
- **Human-readable & Git-diffable:** Stored in `.agents/memory/graph.jsonl` (sorted deterministic lines, advisory `.lock`, `.bak` recovery, atomic rename).
- **Non-bricking schema updates:** Evolving templates auto-upgrades in place and quarantines incompatible old field values under `_unmigrated` with zero data loss.
- **Zero-conflict branch merges:** `mem merge-driver %O %A %B` (configured in `.gitattributes`) merges concurrent Git branches at the field & connection level, breaks containment cycles, and downgrades rule clashes to `proposed` for review.

### Build From Source (Pinned Blood `v0.0.26`, Zero Python)

```sh
make setup          # Download & SHA-256-verify pinned Blood 0.0.26 into .toolchain/
make check          # Compile-time type & ownership check across blood/ and ui/desktop_studio/
make lint           # Zero-warning soundness, style, and dead-code gate
make test           # Run all native Blood unit, MemFs integration, and property test suites
make build          # Compile standalone LTO single binary -> dist/mem
```
