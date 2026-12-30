# Florque memory marketing film (Bloodshot)

This folder contains the reproducible 1080p60 product demo film for `florque-memory`, authored in Blood using [`anomalyco/bloodshot`](https://github.com/anomalyco/bloodshot).

## Structure

- `florque_memory_demo/main.blood`: timeline clock, editorial cuts, camera moves, caption bar, and CLI entry point.
- `florque_memory_demo/palette.blood`: Studio dark palette (`#0b0d12` stage, `#131824` chrome, `#192030` cards) and shared vector widgets.
- `florque_memory_demo/soundtrack.blood`: 48 kHz stereo procedural score and frame-accurate UI foley mastered to BS.1770-4 loudness.
- `florque_memory_demo/act1_amnesia.blood`: Act 1 (0:00 to 0:11), piling Markdown notes and an unread save-version rule breaking `Save store`.
- `florque_memory_demo/act2_memory_map.blood`: Act 2 (0:11 to 0:27), stationary four-column `2. Memory map` and `Show what breaks` impact trace.
- `florque_memory_demo/act3_review_inbox.blood`: Act 3 (0:27 to 0:42), `3. Review inbox` one-click draft approval and `Deliverable required` proof check.
- `florque_memory_demo/act4_git_blood.blood`: Act 4 (0:42 to 0:53), sorted `graph.jsonl` Git diff beside the `1.11 MB` Blood binary running `3.2 ms` queries.
- `florque_memory_demo/act5_setup_lenses.blood`: Act 5 (0:53 to 1:03), 30-second setup in `1. Start and install` and five domain templates in `4. What to track`.
- `florque_memory_demo/act6_endcard.blood`: Act 6 (1:03 to 1:08), `#0b0d12` obsidian end card with `mem install -y`.
- `build_video.sh`: pins `anomalyco/bloodshot` inside `.toolchain/`, runs `blood check`, `blood lint`, and CPU frame/audio verification, and renders `dist/florque-memory-demo.mp4`.

## Commands

From the repository root:

```sh
make video
```

Or invoke `video/build_video.sh` directly:

```sh
./video/build_video.sh check
./video/build_video.sh lint
./video/build_video.sh stills /tmp/frames f120,f420,f900,f1320,f1860,f2280,f2760,f3360,f3900
./video/build_video.sh render dist/florque-memory-demo.mp4
```
