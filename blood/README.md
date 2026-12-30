# `florque-memory` Blood source package (`v0.4.0-blood`)

This directory contains the native [Blood](https://github.com/anomalyco/blood) (`v0.0.26`) package that compiles into the standalone `dist/mem` single binary (`1.54 MB` on macOS arm64, `1.67 MB` static Linux arm64 `musl`, `1.87 MB` static Linux x86_64 `musl`).

## Measured highlights (macOS arm64, Apple Silicon)

| Metric | Python `florque-memory` (`legacy/python-upstream`) | Native Blood package (`blood/`) |
|---|---:|---:|
| Standalone binary size (`--opt z --lto full`) | N/A (`38 MB` `.venv` + Python 3.11 to 3.13) | `1.54 MB` (`1,617,104 bytes`, embeds `172.7 KB` HTML UI, global skill, and 7 schemas) |
| Static Linux `musl` binaries | Requires Python + compiler toolchain on host | `1.67 MB` (`aarch64`) and `1.87 MB` (`x86_64`), 0 shared libraries |
| Runtime dynamic libraries on macOS (`otool -L`) | Python + `ladybug` C++ extension (`libc++`) | `/usr/lib/libSystem.B.dylib` only |
| Cold CLI `describe --format json` | `55.24 ms` | `3.26 ms` (16.9x faster) |
| Cold CLI `validate` | `147.70 ms` (`.venv`) / `161.13 ms` (`uv run`) | `3.18 ms` (46.4x to 50.7x faster) |
| Lint and dead-code audit (`blood lint --dead`) | N/A | `0` lint findings, `0` dead definitions, `17/17` native test suites |

## Module map (`blood/`, `22,554` LOC)

| File | LOC | Responsibility |
|---|---:|---|
| [`package.blood`](./package.blood) | 6 | Package manifest; depends only on pure-Blood `pkg/yaml` (`caps: []`, zero FFI) |
| [`errors.blood`](./errors.blood) | 333 | Error codes, exit statuses (`0`/`1`/`2`), JSON error envelopes, and string helpers |
| [`casting.blood`](./casting.blood) | 388 | `PropVal` DOM and LinkML coercions (`string`, `integer`, `float`, `boolean`, `date`, `datetime`, enums) |
| [`bundled.blood`](./bundled.blood) | 898 | Embedded `workgraph`, `workgraph_lite`, `architecture`, 5 starter schemas, bridges, and global `florque` skill |
| [`ontology.blood`](./ontology.blood) | 1,980 | LinkML and friendly YAML parser, `is_a` lineage, rules, fixpoint grounding prover, and `project.yaml` merger |
| [`store.blood`](./store.blood) | 1,274 | Sharded `.agents/memory/shards/*.jsonl` and `graph.jsonl` store, auto-generated `OVERVIEW.md`, and XDG cache paths |
| [`merge.blood`](./merge.blood) | 497 | 3-way semantic Git merge driver (`mem merge-driver`) for `graph.jsonl` and per-class shards |
| [`search.blood`](./search.blood) | 617 | Porter-stemmed BM25 + 256-dim subword/concept cosine + RRF + 1-hop graph boost backed by out-of-repo XDG `.fidx` |
| [`engine.blood`](./engine.blood) | 2,467 | `OntologyEngine` (`remember`, `remember-batch`, `brief`, `done`, `approve`, `reject`, `context`, `validate`) |
| [`diverge.blood`](./diverge.blood) | 1,137 | Anti-reskin `diverge_options` soft-ADR masking, bilingual EN/RU fresh reset, `pivot_direction --undo`, and `mem apply` |
| [`importer.blood`](./importer.blood) | 1,214 | Brownfield `mem migrate`, `infer-domain`, and `import` across code manifests, `GLOSSARY.md`, and ADRs with `stale_docs` |
| [`installer.blood`](./installer.blood) | 626 | `mem install`, `mem install-global`, self-healing `scripts/mem` launcher, portable `.mcp.json`, and `mem doctor` |
| [`tui.blood`](./tui.blood) | 1,364 | 24-bit Truecolor SGR-mouse 200 ms live-watching `mem tui`, `--mobile` 46-col layout, and non-blocking agent `--act` |
| [`remote.blood`](./remote.blood) | 705 | Single-instance ephemeral UI launcher (`mem ui`), `mem rex tui`/`ui`, coupled `mem remote-ui`, and `mem push-ssh` |
| [`ui_server.blood`](./ui_server.blood) | 1,083 | HTTP/1.1 + SSE router, 4-trigger auto-GC `_serve-ephemeral`, OpenAPI 3.1.0 generator, and `export-bloodshot` |
| [`ui_export.blood`](./ui_export.blood) | 148 | Air-gapped static HTML snapshot generator (`mem export-ui`) |
| [`embedded_studio.blood`](./embedded_studio.blood) | 4,274 | Auto-embedded `ui/studio.html` (`172,651 bytes`) |
| [`mcp.blood`](./mcp.blood) | 453 | Native JSON-RPC 2.0 `stdio` MCP server (`mem mcp`) and zero-YAML `configure_memory_space` |
| [`main.blood`](./main.blood) | 1,798 | Single-binary CLI entry point and tool dispatcher |
| [`engine_tests.blood`](./engine_tests.blood) | 1,286 | 17 hermetic `MemFs` integration, divergence, mobile TUI, and `std.Tape` shrinking property test suites |

## Build, test, and verify

From the repository root, run `make check-all` and `make release-assets` (which automatically download and verify Blood `v0.0.26` into `../.toolchain/blood-0.0.26/`):

```sh
cd ..
make check-all
make release-assets
```

See [`../BLOOD_COMPARISON.md`](../BLOOD_COMPARISON.md) and [`../docs/BUILD_AND_RUN_GUIDE.md`](../docs/BUILD_AND_RUN_GUIDE.md) for benchmarks and cross-compilation details.
