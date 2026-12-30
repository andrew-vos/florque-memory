---
name: florque-memory
description: Query and update schema-validated project and domain graph memory via the Florque Memory (mem) MCP server or CLI. Look up context, record proposed drafts, attach Deliverable proof links, check downstream impact, and configure custom memory spaces without YAML.
---

# Florque memory workflow

Florque Memory stores project plans (`WorkItem`, `Goal`, `Deliverable`, `Signal`, `Document`) and domain records (`Component`, `Finding`, `Decision`, or custom types) in a Git-mergeable `graph.jsonl` file managed by the native `mem` binary.

## 1. Look up context first

Check existing records before creating new entities so you do not duplicate IDs or contradict accepted decisions:

1. Run `search_memory(query="<topic>", mode="hybrid")` (or `mem search "<topic>"`) to search across titles, summaries, enums, and 1-hop neighbors.
2. Run `get_context(id="<node-id>")` (or `mem context <node-id>`) to read the parent chain to root, inherited `serves` goals, and cross-domain links (`targets`, `addresses`, `implements`).

## 2. Record progressive drafts and proof

Save early ideas and agent suggestions with `remember_entity` or `remember_batch` using `status: "proposed"`. Progressive validation accepts incomplete drafts immediately and returns non-blocking `warnings` listing any fields or links needed before activation.

When creating a parent and child together (or a finished task and its `Deliverable`), pass them in one `remember_batch` call so all nodes and links commit together.

Moving a `WorkItem` to `status: "done"` requires a `produces` link to a `Deliverable` with a verifiable `uri` (commit SHA, pull request link, or document path).

## 3. Configure custom domains without YAML

When the user asks to track a new project structure or non-software subject (worldbuilding, marketing claims, family history, compliance):

1. Call `configure_memory_space` with one of the five starter presets (`software_architecture`, `story_worldbuilding`, `marketing_claims`, `genealogy_sources`, `compliance_audit`) or pass friendly `types`, `fields`, `links`, and `rules`.
2. Let users know they can run `mem ui` (or open `ui/studio.html`) to view the four-column memory map and approve pending suggestions in a browser.
