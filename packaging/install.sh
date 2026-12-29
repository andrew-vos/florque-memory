#!/usr/bin/env sh
# Impeccable-style zero-Python POSIX installer for Florque Memory (`mem` native Blood binary).
# Usage:
#   curl -fsSL https://github.com/Florque/florque-memory/releases/latest/download/install.sh | sh -s -- -y
#   sh packaging/install.sh -y [--domain=architecture] [--project=/path/to/repo]
#
# Environment overrides:
#   FLORQUE_REPO         GitHub owner/repo (default: Florque/florque-memory)
#   FLORQUE_VERSION      Explicit release version (e.g. 0.2.0; default: latest release)
#   FLORQUE_BASE_URL     Override release download base URL (for air-gapped mirrors / tests)
#   FLORQUE_BIN_SOURCE   Local prebuilt `mem` binary path (skips network download when set)
#   MEMORY_DATA_DIR      Data root (default: ${XDG_DATA_HOME:-$HOME/.local/share}/memory-engine)
#   FLORQUE_BIN_LINK_DIR Symlink bin dir on PATH (default: $HOME/.local/bin)
#   FLORQUE_SKIP_SETUP   Set to 1 to install only the engine binary without running `mem install`

set -eu

REPO="${FLORQUE_REPO:-Florque/florque-memory}"
DATA_DIR="${MEMORY_DATA_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/memory-engine}"
BIN_LINK_DIR="${FLORQUE_BIN_LINK_DIR:-$HOME/.local/bin}"

log() {
  printf '[florque-memory] %s\n' "$*" >&2
}

die() {
  printf '[florque-memory] error: %s\n' "$*" >&2
  exit 1
}

detect_os() {
  uname_s="$(uname -s 2>/dev/null || echo unknown)"
  case "$uname_s" in
    Darwin) echo "darwin" ;;
    Linux) echo "linux" ;;
    MINGW*|MSYS*|CYGWIN*) echo "windows" ;;
    *) die "Unsupported operating system: $uname_s" ;;
  esac
}

detect_arch() {
  uname_m="$(uname -m 2>/dev/null || echo unknown)"
  case "$uname_m" in
    arm64|aarch64) echo "arm64" ;;
    x86_64|amd64) echo "x64" ;;
    *) die "Unsupported CPU architecture: $uname_m" ;;
  esac
}

sha256_file() {
  target="$1"
  if command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$target" | awk '{print $1}'
  elif command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$target" | awk '{print $1}'
  elif command -v openssl >/dev/null 2>&1; then
    openssl dgst -sha256 "$target" | awk '{print $NF}'
  else
    die "No SHA-256 tool found (expected shasum, sha256sum, or openssl)"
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

resolve_version() {
  if [ -n "${FLORQUE_VERSION:-}" ]; then
    printf '%s\n' "${FLORQUE_VERSION#v}"
    return 0
  fi
  api_url="https://api.github.com/repos/${REPO}/releases/latest"
  tmp_json="$TMP_DIR/latest.json"
  fetch_url "$api_url" "$tmp_json"
  ver="$(sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"v\{0,1\}\([^"]*\)".*/\1/p' "$tmp_json" | head -n 1)"
  [ -n "$ver" ] || die "Could not resolve latest release version from $api_url (set FLORQUE_VERSION)"
  printf '%s\n' "$ver"
}

OS="$(detect_os)"
ARCH="$(detect_arch)"
EXE="mem"
[ "$OS" = "windows" ] && EXE="mem.exe"

TMP_DIR="$(mktemp -d 2>/dev/null || mktemp -d -t florque-install)"
cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT INT TERM

if [ -n "${FLORQUE_BIN_SOURCE:-}" ]; then
  [ -f "$FLORQUE_BIN_SOURCE" ] || die "FLORQUE_BIN_SOURCE does not exist: $FLORQUE_BIN_SOURCE"
  VERSION="${FLORQUE_VERSION:-0.2.0}"
  VERSION="${VERSION#v}"
  STAGE_BIN="$TMP_DIR/$EXE"
  cp "$FLORQUE_BIN_SOURCE" "$STAGE_BIN"
  ACTUAL_SHA="$(sha256_file "$STAGE_BIN")"
else
  VERSION="$(resolve_version)"
  ASSET="florque-memory-${OS}-${ARCH}.tar.gz"
  BASE_URL="${FLORQUE_BASE_URL:-https://github.com/${REPO}/releases/download/v${VERSION}}"

  log "Downloading native Blood binary ${ASSET} (v${VERSION})..."
  fetch_url "${BASE_URL}/${ASSET}" "$TMP_DIR/$ASSET"
  fetch_url "${BASE_URL}/checksums.txt" "$TMP_DIR/checksums.txt"

  EXPECTED_SHA="$(awk -v asset="$ASSET" '$2 == asset || $2 == ("*" asset) {print $1; exit}' "$TMP_DIR/checksums.txt")"
  [ -n "$EXPECTED_SHA" ] || die "Asset ${ASSET} missing from checksums.txt"

  ACTUAL_SHA="$(sha256_file "$TMP_DIR/$ASSET")"
  [ "$ACTUAL_SHA" = "$EXPECTED_SHA" ] || die "SHA-256 mismatch for ${ASSET}: expected ${EXPECTED_SHA}, got ${ACTUAL_SHA}"

  EXTRACT_DIR="$TMP_DIR/extract"
  mkdir -p "$EXTRACT_DIR"
  tar -xzf "$TMP_DIR/$ASSET" -C "$EXTRACT_DIR"
  if [ -f "$EXTRACT_DIR/$EXE" ]; then
    STAGE_BIN="$EXTRACT_DIR/$EXE"
  elif [ -f "$EXTRACT_DIR/bin/$EXE" ]; then
    STAGE_BIN="$EXTRACT_DIR/bin/$EXE"
  else
    die "Archive ${ASSET} did not contain ${EXE}"
  fi
  ACTUAL_SHA="$(sha256_file "$STAGE_BIN")"
fi

chmod 0755 "$STAGE_BIN"

# Smoke-test binary before atomic promotion so a bad binary never replaces a working `current` symlink.
if ! "$STAGE_BIN" engine-probe >/dev/null 2>&1 && ! "$STAGE_BIN" --version >/dev/null 2>&1 && ! "$STAGE_BIN" tools >/dev/null 2>&1; then
  die "Downloaded binary failed self-probe on ${OS}-${ARCH}"
fi

DEST_DIR="${DATA_DIR}/bin/${VERSION}"
mkdir -p "$DEST_DIR" "${DATA_DIR}/bin" "$BIN_LINK_DIR"

TMP_TARGET="${DEST_DIR}/.${EXE}.part.$$"
cp "$STAGE_BIN" "$TMP_TARGET"
chmod 0755 "$TMP_TARGET"
mv -f "$TMP_TARGET" "${DEST_DIR}/${EXE}"

BYTE_SIZE="$(file_size_bytes "${DEST_DIR}/${EXE}")"
printf '%s %s\n' "$ACTUAL_SHA" "$BYTE_SIZE" > "${DEST_DIR}/${EXE}.verified"

# Atomically update `current` symlink (preserving older `<ver>/mem` directories for live MCP sessions).
ln -sfn "${VERSION}/${EXE}" "${DATA_DIR}/bin/current"
ln -sfn "${DATA_DIR}/bin/current" "${BIN_LINK_DIR}/${EXE}"
ln -sfn "${DATA_DIR}/bin/current" "${BIN_LINK_DIR}/florque-mem"

log "Installed mem v${VERSION} (${BYTE_SIZE} bytes, sha256:${ACTUAL_SHA})"

case ":${PATH}:" in
  *":${BIN_LINK_DIR}:"*) ;;
  *) log "Note: add ${BIN_LINK_DIR} to your PATH to invoke 'mem' globally." ;;
esac

if [ "${FLORQUE_SKIP_SETUP:-0}" = "1" ]; then
  exit 0
fi

if [ "$#" -eq 0 ]; then
  set -- -y
fi

log "Configuring project memory (`mem install $*`)..."
exec "${DEST_DIR}/${EXE}" install "$@"
