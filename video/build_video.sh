#!/usr/bin/env bash
# Build, verify, lint, and render the florque-memory 1080p60 marketing demo film
# using anomalyco/bloodshot and its pinned Blood toolchain (zero Python).
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VIDEO_DIR="$REPO_ROOT/video"
FILM_NAME="florque_memory_demo"
FILM_SRC_DIR="$VIDEO_DIR/$FILM_NAME"

BLOODSHOT_REPO="${BLOODSHOT_REPO:-https://github.com/anomalyco/bloodshot.git}"
BLOODSHOT_SHA="c5612c0df46951f28f5bdbe543177db1345400e1"
BLOODSHOT_SHORT="${BLOODSHOT_SHA:0:9}"
TOOLCHAIN_ROOT="$REPO_ROOT/.toolchain"
BS_DIR="$TOOLCHAIN_ROOT/bloodshot-$BLOODSHOT_SHORT"
BS_CACHE="${BLOODSHOT_CACHE_DIR:-/tmp/florque-bloodshot-cache-$BLOODSHOT_SHORT}"

ensure_bloodshot() {
  mkdir -p "$TOOLCHAIN_ROOT" "$BS_CACHE"
  chmod 700 "$BS_CACHE" 2>/dev/null || true

  if [[ ! -x "$BS_DIR/scripts/bloodshot" ]]; then
    rm -rf "$BS_DIR"
    if [[ -d "/tmp/bloodshot/.git" ]] && [[ "$(git -C /tmp/bloodshot rev-parse HEAD 2>/dev/null || true)" == "$BLOODSHOT_SHA" ]]; then
      echo "video: staging pinned bloodshot ($BLOODSHOT_SHORT) from /tmp/bloodshot -> $BS_DIR" >&2
      cp -cR /tmp/bloodshot "$BS_DIR" 2>/dev/null || cp -R /tmp/bloodshot "$BS_DIR"
    else
      echo "video: cloning $BLOODSHOT_REPO ($BLOODSHOT_SHORT) -> $BS_DIR" >&2
      git clone "$BLOODSHOT_REPO" "$BS_DIR"
      git -C "$BS_DIR" checkout --detach "$BLOODSHOT_SHA"
    fi
  fi

  local blood_sha
  blood_sha="$(tr -d '[:space:]' < "$BS_DIR/scripts/BLOOD_SHA")"
  local tc_dir="$BS_DIR/.toolchain/blood-0.0.23-${blood_sha:0:9}"
  if [[ ! -x "$tc_dir/bin/blood" || ! -d "$BS_DIR/pkg/ui" ]]; then
    echo "video: running bloodshot toolchain setup ($BLOODSHOT_SHORT)..." >&2
    (cd "$BS_DIR" && BLOOD_CACHE_DIR="$BS_CACHE" ./scripts/bloodshot setup --no-oidn)
  fi
}

sync_film_sources() {
  ensure_bloodshot
  local dst="$BS_DIR/src/examples/flagship/$FILM_NAME"
  mkdir -p "$dst"
  rm -f "$dst"/*.blood
  cp -f "$FILM_SRC_DIR"/*.blood "$dst/"
}

blood_bin() {
  local blood_sha
  blood_sha="$(tr -d '[:space:]' < "$BS_DIR/scripts/BLOOD_SHA")"
  printf '%s\n' "$BS_DIR/.toolchain/blood-0.0.23-${blood_sha:0:9}/bin/blood"
}

blood_std_store() {
  local blood_sha
  blood_sha="$(tr -d '[:space:]' < "$BS_DIR/scripts/BLOOD_SHA")"
  printf '%s\n' "$BS_DIR/.toolchain/blood-0.0.23-${blood_sha:0:9}/bin/std-store"
}

cmd="${1:-render}"
shift || true

case "$cmd" in
  setup)
    sync_film_sources
    echo "ok: bloodshot ($BLOODSHOT_SHORT) ready at $BS_DIR"
    ;;
  check)
    sync_film_sources
    BLOOD="$(blood_bin)"
    STD_STORE="$(blood_std_store)"
    (
      cd "$BS_DIR"
      BLOOD_CACHE_DIR="$BS_CACHE" BLOOD_STD_STORE="$STD_STORE" "$BLOOD" check --all-errors "src/examples/flagship/$FILM_NAME"
      BLOOD_CACHE_DIR="$BS_CACHE" ./scripts/bloodshot verify "$FILM_NAME"
    )
    ;;
  lint)
    sync_film_sources
    BLOOD="$(blood_bin)"
    STD_STORE="$(blood_std_store)"
    (
      cd "$BS_DIR"
      BLOOD_CACHE_DIR="$BS_CACHE" BLOOD_STD_STORE="$STD_STORE" "$BLOOD" lint "src/examples/flagship/$FILM_NAME"
    )
    ;;
  build)
    sync_film_sources
    (
      cd "$BS_DIR"
      BLOOD_CACHE_DIR="$BS_CACHE" ./scripts/bloodshot build "$FILM_NAME"
    )
    ;;
  stills)
    out_dir="${1:?usage: build_video.sh stills <out_dir> <at_frames> [extra flags...]}"
    at_spec="${2:?usage: build_video.sh stills <out_dir> <at_frames> [extra flags...]}"
    shift 2
    if [[ "$out_dir" != /* ]]; then out_dir="$PWD/$out_dir"; fi
    sync_film_sources
    (
      cd "$BS_DIR"
      BLOOD_CACHE_DIR="$BS_CACHE" ./scripts/bloodshot build "$FILM_NAME"
      BLOOD_CACHE_DIR="$BS_CACHE" "./target/$FILM_NAME" --stills "$out_dir" --at "$at_spec" "$@"
    )
    ;;
  render)
    out_mp4="${1:-$REPO_ROOT/dist/florque-memory-demo.mp4}"
    if [[ $# -gt 0 ]]; then shift; fi
    if [[ "$out_mp4" != /* ]]; then out_mp4="$PWD/$out_mp4"; fi
    mkdir -p "$(dirname "$out_mp4")"
    sync_film_sources
    (
      cd "$BS_DIR"
      BLOOD_CACHE_DIR="$BS_CACHE" ./scripts/bloodshot verify "$FILM_NAME"
      BLOOD_CACHE_DIR="$BS_CACHE" ./scripts/bloodshot render "$FILM_NAME" "$out_mp4" --preset print --crf 16 "$@"
    )
    ls -lh "$out_mp4"
    ;;
  qa)
    target_mp4="${1:-$REPO_ROOT/dist/florque-memory-demo.mp4}"
    if [[ "$target_mp4" != /* ]]; then target_mp4="$PWD/$target_mp4"; fi
    sync_film_sources
    (
      cd "$BS_DIR"
      mkdir -p "$BS_DIR/target/qa-check"
      ffmpeg -v error -y -nostdin -i "$target_mp4" -map 0:a:0 -c:a pcm_s16le "$BS_DIR/target/qa-check/audio.wav"
      BLOOD_CACHE_DIR="$BS_CACHE" ./scripts/bloodshot qa --video "$target_mp4" --audio "$BS_DIR/target/qa-check/audio.wav" --hold 63.8s..68s --allow-sof-cut --json
    )
    ;;
  *)
    echo "usage: $0 {setup|check|lint|build|stills|render|qa}" >&2
    exit 2
    ;;
esac
