---
name: florque-memory
description: Query and update deterministic, schema-validated project & domain graph memory via the native Florque Memory (`mem`) MCP server or CLI — lookup context, record progressive drafts, attach Deliverable proof-of-work, analyze architectural blast radius, and configure custom memory spaces without YAML.
---

# Florque Structured Memory Workflow

Florque Memory stores project plans (`WorkItem`, `Goal`, `Deliverable`, `Signal`, `Document`) and custom domain graphs (`Component`, `Finding`, `Decision`, or user-defined types) in a deterministic, Git-mergeable `graph.jsonl` store backed by a `<1.5 MB` native Blood binary (`mem`).

## 1. Lookup First (Zero-Lock Reads)

Always check existing context before proposing overlapping entities:

1. **Hybrid Search**: Call `search_memory(query="<topic>", mode="hybrid")` (or `mem search "<topic>"`) to combine BM25 lexical ranking, subword similarity, and 1-hop graph context boost.
2. **Ancestry & Blast Radius**: Call `get_context(id="<node-id>")` (or `mem context <node-id>`) to retrieve the full containment chain to root, inherited goals (`serves`), and cross-domain bridge links (`targets`, `addresses`, `implements`).

## 2. Progressive Writes (`proposed -> active -> done`)

- **Drafts & Agent Suggestions (`status: "proposed"`)**:
  Use `remember_entity` or `remember_batch` with `status: "proposed"`. Progressive validation records incomplete early leads immediately and returns non-blocking `warnings` telling you which links or fields are needed before activation.
- **Multi-Node Upserts in One Turn (`remember_batch`)**:
  When creating a parent and child together (or a completed task plus its `Deliverable`), submit them atomically in a single `remember_batch` call instead of sequential round-trips.
- **Proof-of-Work Completion Gate (`status: "done"`)**:
  Transitioning a `WorkItem` to `done` deterministically requires a `produces` link to a `Deliverable` carrying a verifiable `uri` (commit SHA, PR link, or document path).

## 3. Plain-English Custom Domains (Zero YAML)

If the user asks to track a new kind of project or non-software subject (worldbuilding, marketing claims, family history, compliance):

1. Call `configure_memory_space` choosing one of the 5 starter presets (`software_architecture`, `story_worldbuilding`, `marketing_claims`, `genealogy_sources`, `compliance_audit`) or passing friendly `types`, `fields`, `links`, and `rules`.
2. Direct users who want to inspect or edit visually to run `mem ui` (opening the 4-Lens Obsidian Studio on `http://127.0.0.1:8420`).
