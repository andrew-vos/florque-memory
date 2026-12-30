# florque-memory

Every new AI chat starts with a blank slate. Your assistant forgets project goals, earlier architecture decisions, and which tasks depend on which components. `florque-memory` gives AI assistants and humans a shared, rule-checked project graph stored in your repository and shipped as one `1.11 MB` executable (`mem`). It runs on macOS and Linux without Python, Docker, or a cloud account.

## Get started in 30 seconds

### 1. Install the mem binary

If you use Claude Desktop without a terminal, double-click `Florque-Memory.mcpb` in [`packaging/mcpb/`](packaging/mcpb/). If you use Google Antigravity, install the plugin in [`packaging/antigravity-plugin/`](packaging/antigravity-plugin/).

On macOS or Linux, you can install the standalone `mem` binary from a terminal with one command:

```sh
curl -fsSL https://raw.githubusercontent.com/Florque/florque-memory/exp/blood-rewrite/packaging/install.sh | sh -s -- -y
```

If you already have Node.js installed, `npx @florque/memory install -y` downloads the matching platform binary and sets up your folder in one step.

### 2. Initialize your project folder

Open any project folder (a codebase, novel draft, marketing launch, family history, or compliance audit) and run:

```sh
mem install -y
```

This command creates `.agents/memory/graph.jsonl` and links a generated skill so Claude Code, Codex, Antigravity, Cursor, and OpenCode can read and update project memory automatically. To connect ChatGPT Custom GPTs, run `mem serve --port 8420` and import `http://127.0.0.1:8420/openapi.json` into Custom GPT Actions.

### 3. Chat with your AI and review changes visually

Most of your day-to-day work stays inside your normal AI chat. You can ask questions and assign tasks in plain English:

- "Before editing checkout, check project memory to see what depends on Payment Gateway."
- "Break our Q2 launch into tasks and save them as drafts so I can review them."
- "Mark the Stripe retry task done and attach commit `abc1234` as proof."

Whenever you want to inspect connections or approve AI drafts, open the built-in visual app:

```sh
mem ui
```

Running `mem ui` starts a local server at `http://127.0.0.1:8420` with a 30-second interactive tour and four views:

| Tab | What you can do there |
|---|---|
| `1. Start and install` | Copy setup commands and starter prompts for Claude, Cursor, Antigravity, Codex, or ChatGPT. |
| `2. Memory map` | Browse a stationary four-column card map (Goals, Tasks and work, Proof shipped, System and decisions) and trace what breaks if a card changes. |
| `3. Review inbox` | Approve or discard AI-suggested drafts in one click, and attach proof to complete active tasks. |
| `4. What to track` | Switch between five starter templates or customize card types, fields, links, and rules visually. |

For step-by-step setup screenshots and non-coding examples, read the [non-technical quickstart](docs/QUICKSTART_NON_TECHNICAL.md) and the [template cookbook](docs/SCHEMA_COOKBOOK.md). To compile from source, open the native macOS Metal desktop app (`Florque Studio.app`), run the HTML server, or render the `bloodshot` demo video (`video/florque-memory-demo.mp4`), follow the [build, run, and verification guide](docs/BUILD_AND_RUN_GUIDE.md) or open the offline [engineering blueprint](docs/BLUEPRINT.html).

## Why use a checked graph instead of Markdown notes

A folder of `.md` files grows contradictory over time, and relationships between tasks, decisions, and systems stay buried inside paragraphs.

![Six Markdown files on the left, the same items connected as a graph on the right](docs/img/plain-vs-graph.svg)

In `florque-memory`, each card has a defined type (such as `Goal`, `WorkItem`, `Deliverable`, `Component`, `Decision`, `Character`, or `Claim`) and named links (such as `serves`, `targets`, `addresses`, or `backed_by`). Two built-in checks keep agents honest before anything is written to disk.

First, new AI suggestions can be saved with `--draft` in `proposed` status. They wait in your review inbox with clear warnings instead of mixing unverified ideas into active project truth. Second, the engine blocks any attempt to mark a task `done` until it links a `Deliverable` card carrying a commit SHA, pull request URL, document path, or artifact link.

## Developer reference

`mem` is compiled ahead of time in Blood `v0.0.26` (`--opt z --lto full`) into a `1,167,536-byte` (`1.11 MB`) native Mach-O binary on macOS (linking only `/usr/lib/libSystem.B.dylib`) or a static `musl` ELF binary on Linux. Cold CLI validation completes in `3.18 ms`, which is 46x faster than the Python `.venv` baseline. Full details live in the [developer guide](docs/DEVELOPER_GUIDE.md) and the [Blood architecture and benchmark report](BLOOD_COMPARISON.md).

### Common CLI commands

```sh
mem install -y --preset software_architecture   # Create .agents/memory/graph.jsonl and .agents/.claude skill links
mem doctor --fix                                # Check and repair workspace files, locks, and skill symlinks
mem ui --port 8420                              # Start the visual web app, SSE live updates, and OpenAPI 3.1 server
mem mcp                                         # Start the JSON-RPC 2.0 stdio MCP server

# Query memory (~3.2 ms cold)
mem search "payment retries" --explain          # Hybrid BM25, subword/concept cosine, and 1-hop graph boost
mem context task-1                              # Ancestors to root, inherited goals, proof, and linked components
mem describe                                    # Markdown or JSON reference for active card types, fields, and rules

# Write and audit
mem remember WorkItem --draft -p title="Add webhook circuit breaker" -p kind=task -p part_of=init-1
mem remember-batch -j '[...]'                   # Save multiple mutually linked cards in one atomic write
mem validate                                    # Audit every stored card, link, rule, and quarantined field
```

### Git storage and 3-way semantic merges

All memory lives in `.agents/memory/graph.jsonl` as deterministic, sorted UTF-8 lines (`meta` header on line 1, followed by sorted `node` and `edge` records). Writes use an advisory `.lock` file, a `.bak` recovery snapshot, and atomic file replacement.

When you evolve a schema, `mem` upgrades work-only stores to bridged work-and-domain stores automatically and renames `domain_prefix` labels in place. If you narrow a field's type (for example from `string` to `integer`), existing values that cannot convert are preserved under `_unmigrated` so nothing is lost and the store continues to open cleanly.

Running `mem install` also configures `.gitattributes` to use `mem merge-driver %O %A %B`. When two Git branches edit `graph.jsonl` concurrently, the merge driver combines scalar fields by timestamp, unions multivalued lists and edges, breaks containment cycles, and moves any post-merge rule conflict back to `proposed` status for human review.

### Build from source

`Makefile` and `mise.toml` download and verify the pinned Blood `0.0.26` compiler archive by SHA-256 into `.toolchain/blood-0.0.26/`. You do not need Python or `uv` to build or test the repository. See [`docs/BUILD_AND_RUN_GUIDE.md`](docs/BUILD_AND_RUN_GUIDE.md) for every target (`make help`).

```sh
make setup          # Download and SHA-256-verify Blood 0.0.26 into .toolchain/
make build          # Build the 1.11 MB LTO single binary at dist/mem
make build-desktop  # Build dist/florque-desktop-studio and dist/Florque Studio.app
make open-desktop   # Launch the native macOS Metal desktop app with a sample graph
make serve          # Start the live HTML visual app and OpenAPI server on port 8420
make open-html      # Open zero-server ui/studio.html directly in your browser
make check-all      # Run check, lint, 11/11 native tests, video verify, and empty-/tmp binary test
```
