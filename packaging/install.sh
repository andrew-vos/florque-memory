#!/usr/bin/env sh
# Zero-dependency POSIX installer for Florque Memory (`mem` static native Blood binary).
# Works on bare SSH Linux (`x86_64`, `arm64`) and macOS (`arm64`, `x86_64`) without Python, Node, or sudo.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/andrew-vos/florque-memory/develop/packaging/install.sh | sh
#   curl -fsSL https://raw.githubusercontent.com/andrew-vos/florque-memory/develop/packaging/install.sh | sh -s -- -y --migrate
#   sh packaging/install.sh -y [--migrate] [--dir /path/to/repo] [--mcp] [--preset software_architecture]
#
# Environment overrides:
#   FLORQUE_REPO         GitHub owner/repo (default: andrew-vos/florque-memory)
#   FLORQUE_VERSION      Explicit release tag without 'v' (e.g. 0.3.0; default: latest release)
#   FLORQUE_BASE_URL     Override release download base URL (for air-gapped mirrors or local tests)
#   FLORQUE_BIN_SOURCE   Local prebuilt `mem` binary path (skips network download when set)
#   MEMORY_DATA_DIR      Data root (default: ${XDG_DATA_HOME:-$HOME/.local/share}/memory-engine)
#   FLORQUE_BIN_LINK_DIR Symlink bin dir on PATH (default: $HOME/.local/bin)
#   FLORQUE_SKIP_SETUP   Set to 1 to install only the engine binary without running project setup

set -eu

REPO="${FLORQUE_REPO:-andrew-vos/florque-memory}"
DATA_DIR="${MEMORY_DATA_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/memory-engine}"
BIN_LINK_DIR="${FLORQUE_BIN_LINK_DIR:-$HOME/.local/bin}"

DO_YES=0
DO_MIGRATE=0
DO_MCP=0
DO_BIN_ONLY=0
EXPLICIT_SETUP=0
TARGET_DIR=""
PRESET=""
EXTRA_ARGS=""

log() {
  printf '[florque-memory] %s\n' "$*" >&2
}

die() {
  printf '[florque-memory] error: %s\n' "$*" >&2
  exit 1
}

usage() {
  cat <<'EOF'
Usage: install.sh [options]

Options:
  -y, --yes              Non-interactive install and workspace wiring
  --migrate              Run `mem migrate` on the target repository (infers domain + imports docs/code)
  --dir <path>           Target repository directory (default: current directory)
  --mcp                  Ensure portable relative `.mcp.json` is written alongside agent skills
  --preset <name>        Starter preset for `mem install` (e.g. software_architecture)
  --bin-only             Install `~/.local/bin/mem` only without initializing a project folder
  -h, --help             Show this help message
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    -y|--yes)
      DO_YES=1
      EXPLICIT_SETUP=1
      shift
      ;;
    --migrate)
      DO_MIGRATE=1
      EXPLICIT_SETUP=1
      shift
      ;;
    --mcp)
      DO_MCP=1
      EXPLICIT_SETUP=1
      shift
      ;;
    --bin-only)
      DO_BIN_ONLY=1
      shift
      ;;
    --dir|--project)
      [ "$#" -ge 2 ] || die "$1 requires a directory path"
      TARGET_DIR="$2"
      EXPLICIT_SETUP=1
      shift 2
      ;;
    --dir=*|--project=*)
      TARGET_DIR="${1#*=}"
      EXPLICIT_SETUP=1
      shift
      ;;
    --preset|--domain)
      [ "$#" -ge 2 ] || die "$1 requires a preset name"
      PRESET="$2"
      EXPLICIT_SETUP=1
      shift 2
      ;;
    --preset=*|--domain=*)
      PRESET="${1#*=}"
      EXPLICIT_SETUP=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      EXTRA_ARGS="${EXTRA_ARGS} $1"
      EXPLICIT_SETUP=1
      shift
      ;;
  esac
done

detect_os_tag() {
  uname_s="$(uname -s 2>/dev/null || echo unknown)"
  case "$uname_s" in
    Darwin) echo "macos" ;;
    Linux) echo "linux" ;;
    MINGW*|MSYS*|CYGWIN*) echo "windows" ;;
    *) die "Unsupported operating system: $uname_s" ;;
  esac
}

detect_legacy_os() {
  case "$1" in
    macos) echo "darwin" ;;
    *) echo "$1" ;;
  esac
}

detect_arch_tag() {
  uname_m="$(uname -m 2>/dev/null || echo unknown)"
  case "$uname_m" in
    arm64|aarch64) echo "arm64" ;;
    x86_64|amd64) echo "x86_64" ;;
    *) die "Unsupported CPU architecture: $uname_m" ;;
  esac
}

detect_legacy_arch() {
  case "$1" in
    x86_64) echo "x64" ;;
    *) echo "$1" ;;
  esac
}

sha256_file() {
  target="$1"
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$target" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$target" | awk '{print $1}'
  elif command -v openssl >/dev/null 2>&1; then
    openssl dgst -sha256 "$target" | awk '{print $NF}'
  else
    die "No SHA-256 utility found (expected sha256sum, shasum, or openssl)"
  fi
}

file_size_bytes() {
  wc -c < "$1" | tr -d '[:space:]'
}

fetch_url() {
  url="$1"
  out="$2"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$url" -o "$out"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "$out" "$url"
  else
    die "Neither curl nor wget is installed"
  fi
}

try_fetch_url() {
  url="$1"
  out="$2"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$url" -o "$out" 2>/dev/null
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "$out" "$url" 2>/dev/null
  else
    return 1
  fi
}

verify_checksum_if_listed() {
  checksum_file="$1"
  asset_name="$2"
  downloaded_file="$3"
  expected="$(awk -v asset="$asset_name" '
    {
      name = $2
      sub(/^\*/, "", name)
      sub(/^dist\//, "", name)
      sub(/^\.\//, "", name)
      if (name == asset) { print $1; exit }
    }
  ' "$checksum_file")"
  [ -n "$expected" ] || die "Asset ${asset_name} missing from checksums.txt"
  actual="$(sha256_file "$downloaded_file")"
  [ "$actual" = "$expected" ] || die "SHA-256 mismatch for ${asset_name}: expected ${expected}, got ${actual}"
}

OS_TAG="$(detect_os_tag)"
ARCH_TAG="$(detect_arch_tag)"
EXE="mem"
[ "$OS_TAG" = "windows" ] && EXE="mem.exe"

TMP_DIR="$(mktemp -d 2>/dev/null || mktemp -d -t florque-install)"
cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT INT TERM

if [ -n "${FLORQUE_BIN_SOURCE:-}" ]; then
  [ -f "$FLORQUE_BIN_SOURCE" ] || die "FLORQUE_BIN_SOURCE does not exist: $FLORQUE_BIN_SOURCE"
  STAGE_BIN="$TMP_DIR/$EXE"
  cp "$FLORQUE_BIN_SOURCE" "$STAGE_BIN"
else
  if [ -n "${FLORQUE_BASE_URL:-}" ]; then
    BASE_URL="${FLORQUE_BASE_URL%/}"
  elif [ -n "${FLORQUE_VERSION:-}" ]; then
    CLEAN_VER="${FLORQUE_VERSION#v}"
    BASE_URL="https://github.com/${REPO}/releases/download/v${CLEAN_VER}"
  else
    BASE_URL="https://github.com/${REPO}/releases/latest/download"
  fi

  RAW_ASSET="mem-${OS_TAG}-${ARCH_TAG}"
  [ "$OS_TAG" = "windows" ] && RAW_ASSET="${RAW_ASSET}.exe"
  LEGACY_OS="$(detect_legacy_os "$OS_TAG")"
  LEGACY_ARCH="$(detect_legacy_arch "$ARCH_TAG")"
  TAR_ASSET="florque-memory-${LEGACY_OS}-${LEGACY_ARCH}.tar.gz"

  log "Fetching checksums from ${BASE_URL}/checksums.txt..."
  fetch_url "${BASE_URL}/checksums.txt" "$TMP_DIR/checksums.txt"

  if try_fetch_url "${BASE_URL}/${RAW_ASSET}" "$TMP_DIR/${RAW_ASSET}"; then
    log "Downloaded static binary ${RAW_ASSET}; verifying SHA-256..."
    verify_checksum_if_listed "$TMP_DIR/checksums.txt" "$RAW_ASSET" "$TMP_DIR/${RAW_ASSET}"
    STAGE_BIN="$TMP_DIR/${RAW_ASSET}"
  elif try_fetch_url "${BASE_URL}/${TAR_ASSET}" "$TMP_DIR/${TAR_ASSET}"; then
    log "Downloaded archive ${TAR_ASSET}; verifying SHA-256..."
    verify_checksum_if_listed "$TMP_DIR/checksums.txt" "$TAR_ASSET" "$TMP_DIR/${TAR_ASSET}"
    EXTRACT_DIR="$TMP_DIR/extract"
    mkdir -p "$EXTRACT_DIR"
    tar -xzf "$TMP_DIR/${TAR_ASSET}" -C "$EXTRACT_DIR"
    if [ -f "$EXTRACT_DIR/$EXE" ]; then
      STAGE_BIN="$EXTRACT_DIR/$EXE"
    elif [ -f "$EXTRACT_DIR/bin/$EXE" ]; then
      STAGE_BIN="$EXTRACT_DIR/bin/$EXE"
    else
      die "Archive ${TAR_ASSET} did not contain ${EXE}"
    fi
  else
    die "Could not download ${RAW_ASSET} or ${TAR_ASSET} from ${BASE_URL}"
  fi
fi

chmod 0755 "$STAGE_BIN"

# Smoke-test binary before atomic symlink promotion.
if ! "$STAGE_BIN" --version >/dev/null 2>&1 && ! "$STAGE_BIN" engine-probe >/dev/null 2>&1 && ! "$STAGE_BIN" tools >/dev/null 2>&1; then
  die "Binary failed self-probe on ${OS_TAG}-${ARCH_TAG}"
fi

DETECTED_VER="$("$STAGE_BIN" --version 2>/dev/null | awk '{
  for (i = 1; i <= NF; i++) {
    tok = $i
    sub(/^v/, "", tok)
    if (tok ~ /^[0-9]+\.[0-9]+\.[0-9]+/) {
      sub(/[^0-9.].*$/, "", tok)
      print tok
      exit
    }
  }
}' || true)"
VERSION="${FLORQUE_VERSION:-${DETECTED_VER:-0.3.0}}"
VERSION="${VERSION#v}"

ACTUAL_SHA="$(sha256_file "$STAGE_BIN")"
DEST_DIR="${DATA_DIR}/bin/${VERSION}"
mkdir -p "$DEST_DIR" "${DATA_DIR}/bin" "$BIN_LINK_DIR"

TMP_TARGET="${DEST_DIR}/.${EXE}.part.$$"
cp "$STAGE_BIN" "$TMP_TARGET"
chmod 0755 "$TMP_TARGET"
mv -f "$TMP_TARGET" "${DEST_DIR}/${EXE}"

BYTE_SIZE="$(file_size_bytes "${DEST_DIR}/${EXE}")"
printf '%s %s\n' "$ACTUAL_SHA" "$BYTE_SIZE" > "${DEST_DIR}/${EXE}.verified"

ln -sfn "${VERSION}/${EXE}" "${DATA_DIR}/bin/current"
ln -sfn "${DATA_DIR}/bin/current" "${BIN_LINK_DIR}/${EXE}"
ln -sfn "${DATA_DIR}/bin/current" "${BIN_LINK_DIR}/florque-mem"

log "Installed mem v${VERSION} (${OS_TAG}-${ARCH_TAG}, ${BYTE_SIZE} bytes) -> ${BIN_LINK_DIR}/${EXE}"

install_global_florque_skill() {
  [ -n "${HOME:-}" ] || return 0
  if "${DEST_DIR}/${EXE}" install-global >/dev/null 2>&1; then
    log "Installed global florque skill (~/.agents/skills/florque & ~/.claude/skills/florque)"
    return 0
  fi
  global_skill_dir="${HOME}/.agents/skills/florque"
  claude_skills_dir="${HOME}/.claude/skills"
  mkdir -p "$global_skill_dir" "$claude_skills_dir"
  script_self_dir=""
  if [ -n "${0:-}" ] && [ -f "$0" ]; then
    script_self_dir="$(cd "$(dirname "$0")" 2>/dev/null && pwd || true)"
  fi
  if [ -n "$script_self_dir" ] && [ -f "${script_self_dir}/global-skill/florque/SKILL.md" ]; then
    cp "${script_self_dir}/global-skill/florque/SKILL.md" "${global_skill_dir}/SKILL.md"
  else
    cat > "${global_skill_dir}/SKILL.md" <<'GSKILL'
---
name: florque
description: Install, migrate, query, and open Florque Memory (mem) for any project anywhere (local folders, remote SSH hosts, Rex sessions, or GitHub repositories) from mobile or desktop chat. Uses direct-disk mem tui or mem ui's implicit ephemeral auto-garbage-collected live server so every UI edit saves automatically and shuts down cleanly when closed.
---

# Florque global bootstrapper and anywhere workflow

1. Find the requested project locally (`$PWD`, `~/Projects/<name>`), across Rex hosts (`rex hosts check --json` and `rex -S <host> ls --json`), or on GitHub (`gh repo list --limit 50 --json nameWithOwner,url`).
2. Install and migrate with zero dependencies:
   `curl -fsSL https://raw.githubusercontent.com/andrew-vos/florque-memory/develop/packaging/install.sh | sh -s -- -y --migrate --mcp --dir "<project_dir>"`
   (or `~/.local/bin/mem migrate "<project_dir>"` when `mem` is already installed).
3. Open the UI with automatic disk persistence and automatic server cleanup:
   - Run `mem ui` inside the project (or on the remote Rex host). `mem ui` transparently launches a per-workspace ephemeral loopback server (`127.0.0.1:<free_port>`), opens it on the user's phone or computer (`rex open http://127.0.0.1:<port>/` inside Rex, or `open`/`xdg-open` locally), saves every tap (`Approve`, `Reject`, `Done`, `soft`/`hard`) directly to `.agents/memory/shards/` in real time, and shuts itself down automatically 6 seconds after the browser tab closes (or immediately on `Done and close` / `mem ui --stop`).
   - Over plain SSH without Rex, `mem remote-ui user@host --dir <remote_dir>` couples the tunnel to the ephemeral server and auto-exits on both machines when closed.
   - In terminal or inline agent chat, `mem tui` (`mem rex tui`, `mem tui --mobile`, or non-blocking `mem tui --act approve|reject|done|rigidity|blast|filter`) writes directly to `.agents/memory/shards/` with zero servers.
   - For air-gapped static `export-ui` snapshots, run `mem apply "<florque apply: ...>"` (`apply_review_patch`) if the user pastes a staged token.
4. For multi-option requests, run `mem diverge "<user words>" -n 8` (`diverge_options`); for direction changes, run `mem pivot "<chosen option>"` (`pivot_direction`).
GSKILL
  fi
  ln -sfn "../../.agents/skills/florque" "${claude_skills_dir}/florque"
  log "Installed global florque skill -> ${global_skill_dir}/SKILL.md"
}

install_global_florque_skill

case ":${PATH}:" in
  *":${BIN_LINK_DIR}:"*) ;;
  *)
    log "PATH notice: ${BIN_LINK_DIR} is not in your current PATH."
    log "Add it for SSH and interactive shells:"
    log "  export PATH=\"\$HOME/.local/bin:\$PATH\""
    log "  printf '\\nexport PATH=\"\$HOME/.local/bin:\$PATH\"\\n' >> ~/.profile"
    ;;
esac

if [ "${FLORQUE_SKIP_SETUP:-0}" = "1" ] || [ "$DO_BIN_ONLY" = "1" ]; then
  exit 0
fi

WORK_DIR="${TARGET_DIR:-$PWD}"
if [ ! -d "$WORK_DIR" ]; then
  die "Target directory does not exist: $WORK_DIR"
fi
WORK_ABS="$(cd "$WORK_DIR" && pwd)"

# If invoked with no flags from bare $HOME or / (where no .git exists), do not clutter $HOME.
if [ "$EXPLICIT_SETUP" = "0" ] && { [ "$WORK_ABS" = "${HOME:-}" ] || [ "$WORK_ABS" = "/" ]; } && [ ! -d "${WORK_ABS}/.git" ]; then
  log "Binary ready. To onboard any project over SSH or locally, run:"
  log "  cd /path/to/your-project && ${BIN_LINK_DIR}/${EXE} migrate ."
  exit 0
fi

ensure_portable_mcp_json() {
  repo_dir="$1"
  mcp_file="${repo_dir}/.mcp.json"
  launcher_rel=""
  for cand in "${repo_dir}"/.agents/skills/*-memory/scripts/mem; do
    if [ -f "$cand" ]; then
      skill_folder="$(basename "$(dirname "$(dirname "$cand")")")"
      launcher_rel="./.agents/skills/${skill_folder}/scripts/mem"
      break
    fi
  done
  [ -n "$launcher_rel" ] || launcher_rel="mem"

  if [ ! -f "$mcp_file" ]; then
    cat > "$mcp_file" <<EOF
{
  "mcpServers": {
    "florque-memory": {
      "command": "${launcher_rel}",
      "args": ["mcp"]
    }
  }
}
EOF
    log "Wrote portable ${mcp_file} -> ${launcher_rel} mcp"
  fi
}

if [ "$DO_MIGRATE" = "1" ]; then
  log "Running brownfield migration in ${WORK_ABS} (mem migrate)..."
  if [ "$DO_MCP" = "1" ]; then
    "${DEST_DIR}/${EXE}" migrate "$WORK_ABS" --mcp 2>/dev/null || "${DEST_DIR}/${EXE}" migrate "$WORK_ABS"
  else
    "${DEST_DIR}/${EXE}" migrate "$WORK_ABS"
  fi
  ensure_portable_mcp_json "$WORK_ABS"
else
  log "Initializing Florque Memory in ${WORK_ABS} (mem install -y)..."
  set -- install -y --dir "$WORK_ABS"
  if [ -n "$PRESET" ]; then
    set -- "$@" --preset "$PRESET"
  fi
  if [ "$DO_MCP" = "1" ]; then
    "${DEST_DIR}/${EXE}" "$@" --mcp 2>/dev/null || "${DEST_DIR}/${EXE}" "$@"
  else
    "${DEST_DIR}/${EXE}" "$@"
  fi
  ensure_portable_mcp_json "$WORK_ABS"
fi

log "Ready. Try 'mem tui' (or 'mem rex tui' in Rex) and 'mem brief \"architecture\"'."
