# Florque memory marketing film (Bloodshot)

This folder contains the 1080p60 product demo video (`florque-memory-demo.mp4`) and its reproducible Blood source code, built with [`anomalyco/bloodshot`](https://github.com/anomalyco/bloodshot).

## Framing and typography

Every shot uses tight Screen Studio-style macro framing and 2x focal zooms so labels and code stay legible inside small embedded players (`12.5 pt` / `25 px` minimum badge floor, `21.5 pt` / `43 px` short captions, and `24 to 48 pt` titles and metrics).

- `florque_memory_demo/main.blood`: timeline clock, editorial cuts, caption overlay, and CLI entry point.
- `florque_memory_demo/palette.blood`: Studio dark palette (`#0b0d12` stage, `#131824` chrome, `#192030` cards) and macro header/pill widgets.
- `florque_memory_demo/soundtrack.blood`: 48 kHz stereo procedural score and frame-accurate UI foley mastered to BS.1770-4 loudness.
- `florque_memory_demo/act1_amnesia.blood`: Act 1 (0:00 to 0:11), drifting Markdown notes and a 2x punch-in on an unread rule breaking `Save store`.
- `florque_memory_demo/act2_memory_map.blood`: Act 2 (0:11 to 0:27), 2.4-second four-column orientation followed by a 2x zoom into `Save store` and `Show what breaks`.
- `florque_memory_demo/act3_review_inbox.blood`: Act 3 (0:27 to 0:42), one focused `Review inbox` card showing draft approval and the `Deliverable required` proof check (`commit:daeb6e0`).
- `florque_memory_demo/act4_git_blood.blood`: Act 4 (0:42 to 0:53), `36 pt` hero metrics (`1.11 MB`, `3.2 ms`, `0 Python`) over `git diff graph.jsonl` and `$ mem context`.
- `florque_memory_demo/act5_setup_lenses.blood`: Act 5 (0:53 to 1:03), `28 pt` `$ mem install -y` setup card and five domain starter templates.
- `florque_memory_demo/act6_endcard.blood`: Act 6 (1:03 to 1:08), `#0b0d12` obsidian end card with `48 pt` `florque-memory` and `$ mem install -y`.
- `build_video.sh`: pins `anomalyco/bloodshot` inside `.toolchain/`, runs `blood check`, `blood lint`, and CPU frame/audio verification, and renders the 1080p60 `.mp4`.

## Commands

From the repository root:

```sh
make video
```

Or invoke `video/build_video.sh` directly:

```sh
./video/build_video.sh check
./video/build_video.sh lint
./video/build_video.sh stills /tmp/frames f120,f420,f720,f900,f1320,f1860,f2160,f2340,f2760,f3360,f3600,f3900
./video/build_video.sh render video/florque-memory-demo.mp4
```
