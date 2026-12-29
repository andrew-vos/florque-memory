# `florque-memory` — Blood Language Port (`v0.0.26`)

A complete, compiling, zero-lint, zero-runtime-dependency port of `florque-memory`'s core LinkML ontology parser, project/bridge merger, deterministic validation engine, Git-friendly graph store, CLI, agent tool dispatcher, and zero-Docker HTML5 Graph Studio generator — written in [Blood](https://github.com/anomalyco/blood) (`v0.0.26`).

## Measured Highlights (macOS arm64, Apple Silicon)

| Metric | Python `florque-memory` (`develop`) | Blood Port (`blood/`) |
|---|---:|---:|
| Standalone binary size (`--opt z --lto full`) | N/A (`38 MB` `.venv` + Python 3.11–3.13) | **636 KB** (`1.1 MB` default `-O2`) |
| Runtime dynamic libraries (`otool -L`) | Python + `ladybug` C++ extension (`libc++`) | **`/usr/lib/libSystem.B.dylib` only** |
| Cold CLI `describe --format json` (merged project) | `55.24 ms` | **`2.74 ms` (20.2x faster)** |
| Cold CLI `validate` (merged project + DB open) | `147.70 ms` (`.venv`) / `161.13 ms` (`uv run`) | **`3.21 ms` (46.0x–50.2x faster)** |
| Incremental `blood check` across all 5,704 LOC | N/A | **`4.94 ms` (`16.2 MiB` peak RSS)** |
| Lint & dead-code audit (`blood lint --dead`) | N/A | **`0` lint findings, `0` dead definitions** |

## Module Map

| File | LOC | Responsibility |
|---|---:|---|
| [`package.blood`](./package.blood) | 6 | Package manifest; depends only on pure-Blood `pkg/yaml` (`caps: []`, zero FFI) |
| [`errors.blood`](./errors.blood) | 241 | Error codes, exit statuses (`0`/`1`/`2`), JSON error envelopes, string utilities |
| [`casting.blood`](./casting.blood) | 400 | `PropVal` DOM & LinkML coercions (`string`, `integer`, `float`, `boolean`, `date`, `datetime`, normalized enums) |
| [`ontology.blood`](./ontology.blood) | 1,676 | LinkML subset YAML parser (`pkg/yaml`), `is_a` lineage induction, discriminator & `edge_properties` inference, rules, fixpoint grounding-cycle prover, and `project.yaml` + bridges merger |
| [`store.blood`](./store.blood) | 615 | Capability-injected (`needs { std.sys.Fs, std.sys.Clock }`) deterministic JSON graph store, database identity stamp (`ontology_mismatch` guard), upserts, filters, substring search |
| [`engine.blood`](./engine.blood) | 1,518 | `OntologyEngine` (`init`, `describe`, `remember`, `link`, `unlink`, `recall`, `search`, `get`, `context`, `validate`), differential pre-write guard, containment cycle detection |
| [`ui_export.blood`](./ui_export.blood) | 305 | Zero-Docker self-contained HTML5 Canvas Force-Graph + Ontology Schema + Agent Activity Explorer (`export-ui`) |
| [`main.blood`](./main.blood) | 594 | CLI parser (`--ontology`, `--project`, `--db`, `--actor`, `-j`, `-p`, `-w`) and MCP/agent `call` + `tools` dispatcher |
| [`engine_tests.blood`](./engine_tests.blood) | 360 | Unit tests, bundled YAML integration tests, hermetic `std.sys.MemFs` workflow test, and `std.Tape` shrinking property-based test |

## Build, Test & Run

### 1. Install Blood `v0.0.26` (isolated in `/tmp` or `~/.local/blood`)

```sh
mkdir -p /tmp/blood-toolchain && cd /tmp/blood-toolchain
curl -fsSL -O https://github.com/anomalyco/blood/releases/download/v0.0.26/blood-0.0.26-macos-arm64.tar.gz
echo "d057a989731a975d68da322a5cee546b72dff5a0553ae9a7df0bf3cdbe2bf028  blood-0.0.26-macos-arm64.tar.gz" | shasum -a 256 -c -
tar -xzf blood-0.0.26-macos-arm64.tar.gz
export PATH="/tmp/blood-toolchain:$PATH"
```

### 2. Typecheck, Lint, Test & Build

```sh
cd blood
blood check --all-errors
blood lint --dead --entry florque_memory.main
blood test --engine native

# Build standalone native executable (636 KB size-optimized, or 1.1 MB default -O2)
blood build --opt z --lto full -o ./florque-mem
```

### 3. Run End-to-End Against Bundled Ontologies & Project Mode

```sh
cd ..
./blood/florque-mem --project projects/florque/project.yaml --db /tmp/florque.mem.json --actor claude init
./blood/florque-mem --project projects/florque/project.yaml --db /tmp/florque.mem.json --actor claude \
  remember Project -p id=florque -p title="Florque Memory" -p summary="Ontology-governed memory"
./blood/florque-mem --project projects/florque/project.yaml --db /tmp/florque.mem.json --actor claude \
  remember Goal -p id=g1 -p title="Zero-Python Binary" -p summary="Single native binary" -p level=objective -p part_of=florque
./blood/florque-mem --project projects/florque/project.yaml --db /tmp/florque.mem.json --actor claude \
  remember Component -p id=c-engine -p name="OntologyEngine" -p kind=library
./blood/florque-mem --project projects/florque/project.yaml --db /tmp/florque.mem.json --actor claude \
  remember WorkItem -p id=w1 -p title="Blood Rewrite" -p summary="Port core engine" \
  -p kind=initiative -p part_of=florque -p serves=g1 -p targets=c-engine

./blood/florque-mem --project projects/florque/project.yaml --db /tmp/florque.mem.json context w1
./blood/florque-mem --project projects/florque/project.yaml --db /tmp/florque.mem.json validate
./blood/florque-mem --project projects/florque/project.yaml --db /tmp/florque.mem.json export-ui --out /tmp/florque-studio.html
```

See [`../BLOOD_COMPARISON.md`](../BLOOD_COMPARISON.md) for the complete architectural comparison against Python, Rust, Go, and Zig, plus the deep-dive evaluation of [`anomalyco/bloodshot`](https://github.com/anomalyco/bloodshot) and interactive UI options.
