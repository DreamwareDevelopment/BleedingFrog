#!/bin/sh
set -eu

REPO="DreamwareDevelopment/bloodcrawler"
PREFIX="${PREFIX:-$HOME/.local}"
BLOOD_BIN="${BLOOD_BIN:-}"
VERSION="${VERSION:-latest}"
MODE="auto"

usage() {
  cat <<'EOF'
Usage: install.sh [OPTIONS]

Installs the 'bloodcrawler' binary into <prefix>/bin (default: ~/.local/bin).
When run standalone outside a source checkout, downloads the SHA-256 verified
prebuilt release archive for your platform (macOS arm64, Linux x86_64, Linux arm64).
When run from a local source checkout, builds from source with Blood 0.0.28+.

Options:
  --prefix <dir>       Install prefix (default: $HOME/.local)
  --version <vX.Y.Z>   Release tag to install (default: latest)
  --binary             Force downloading a prebuilt GitHub Release binary
  --from-source        Force building from local source with Blood
  --blood <path>       Path to blood compiler binary (for --from-source)
  -h, --help           Show this help message
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --prefix)
      [ "$#" -ge 2 ] || { echo "error: --prefix requires a value" >&2; exit 2; }
      PREFIX="$2"
      shift 2
      ;;
    --version)
      [ "$#" -ge 2 ] || { echo "error: --version requires a value" >&2; exit 2; }
      VERSION="$2"
      shift 2
      ;;
    --binary)
      MODE="binary"
      shift 1
      ;;
    --from-source)
      MODE="source"
      shift 1
      ;;
    --blood)
      [ "$#" -ge 2 ] || { echo "error: --blood requires a value" >&2; exit 2; }
      BLOOD_BIN="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

detect_target() {
  os="$(uname -s)"
  arch="$(uname -m)"
  case "${os}:${arch}" in
    Darwin:arm64|Darwin:aarch64) echo "macos-arm64" ;;
    Linux:x86_64|Linux:amd64)    echo "linux-x86_64" ;;
    Linux:aarch64|Linux:arm64)   echo "linux-arm64" ;;
    *)                           echo "" ;;
  esac
}

verify_sha256() {
  file="$1"
  expected="$2"
  if command -v sha256sum >/dev/null 2>&1; then
    actual="$(sha256sum "$file" | awk '{print $1}')"
  elif command -v shasum >/dev/null 2>&1; then
    actual="$(shasum -a 256 "$file" | awk '{print $1}')"
  else
    echo "error: sha256sum or shasum is required to verify release checksums." >&2
    exit 1
  fi
  if [ "$actual" != "$expected" ]; then
    echo "error: SHA-256 mismatch for $(basename "$file")" >&2
    echo "  expected: $expected" >&2
    echo "  actual:   $actual" >&2
    exit 1
  fi
}

install_from_source() {
  src_dir="$1"
  if [ -z "$BLOOD_BIN" ]; then
    if command -v blood >/dev/null 2>&1; then
      BLOOD_BIN="$(command -v blood)"
    else
      BLOOD_BIN="$HOME/.blood/bin/blood"
    fi
  fi
  if [ ! -x "$BLOOD_BIN" ]; then
    echo "error: Blood 0.0.28+ toolchain not found at '$BLOOD_BIN'." >&2
    echo "Install Blood first: https://blood-lang.org" >&2
    exit 1
  fi

  cd "$src_dir"
  echo "Checking bloodcrawler with $("$BLOOD_BIN" --version)..."
  "$BLOOD_BIN" check
  "$BLOOD_BIN" lint
  "$BLOOD_BIN" lint --dead \
    --entry bloodcrawler.main \
    --entry bloodcrawler.bench_html_extract \
    --entry bloodcrawler.bench_html_css_selectors \
    --entry bloodcrawler.bench_simhash64 \
    --entry bloodcrawler.bench_url_normalize \
    --entry bloodcrawler.bench_robots_match \
    --entry bloodcrawler.bench_url_fingerprint_128 \
    --entry bloodcrawler.bench_csr_pagerank

  echo "Building release binary..."
  "$BLOOD_BIN" build --release bloodcrawler.main -o bloodcrawler

  mkdir -p "$PREFIX/bin"
  install -m 0755 bloodcrawler "$PREFIX/bin/bloodcrawler"
}

install_from_release() {
  target="$(detect_target)"
  if [ -z "$target" ]; then
    echo "error: no prebuilt release binary for $(uname -s)/$(uname -m). Clone the repo and run './install.sh --from-source'." >&2
    exit 1
  fi
  if ! command -v curl >/dev/null 2>&1; then
    echo "error: curl is required to download prebuilt release binaries." >&2
    exit 1
  fi

  tag="$VERSION"
  if [ "$tag" = "latest" ]; then
    tag="$(curl -fsSL "https://api.github.com/repos/${REPO}/releases/latest" | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
    if [ -z "$tag" ]; then
      echo "error: failed to resolve latest release tag from GitHub." >&2
      exit 1
    fi
  fi
  ver="${tag#v}"
  archive="bloodcrawler-${ver}-${target}.tar.gz"
  base_url="https://github.com/${REPO}/releases/download/${tag}"

  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT

  echo "Downloading bloodcrawler ${tag} (${target})..."
  curl -fsSL "${base_url}/${archive}" -o "${tmp}/${archive}"
  curl -fsSL "${base_url}/${archive}.sha256" -o "${tmp}/${archive}.sha256"

  expected="$(awk '{print $1}' "${tmp}/${archive}.sha256" | head -n 1)"
  if [ -z "$expected" ]; then
    echo "error: empty checksum file '${archive}.sha256'." >&2
    exit 1
  fi
  verify_sha256 "${tmp}/${archive}" "$expected"
  echo "SHA-256 verified: ${archive}"

  tar -xzf "${tmp}/${archive}" -C "$tmp"
  if [ ! -f "${tmp}/bloodcrawler" ]; then
    echo "error: expected 'bloodcrawler' executable inside ${archive}." >&2
    exit 1
  fi

  mkdir -p "$PREFIX/bin"
  install -m 0755 "${tmp}/bloodcrawler" "$PREFIX/bin/bloodcrawler"
}

# Detect whether invoked directly from a local bloodcrawler source checkout
SCRIPT_DIR=""
if [ -f "$0" ]; then
  SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
fi

if [ "$MODE" = "source" ]; then
  if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/package.blood" ]; then
    install_from_source "$SCRIPT_DIR"
  elif [ -f "./package.blood" ]; then
    install_from_source "$(pwd)"
  else
    echo "error: --from-source requires running inside a bloodcrawler checkout." >&2
    exit 1
  fi
elif [ "$MODE" = "binary" ]; then
  install_from_release
else
  if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/package.blood" ]; then
    install_from_source "$SCRIPT_DIR"
  else
    install_from_release
  fi
fi

echo ""
echo "Installed: $PREFIX/bin/bloodcrawler ($("$PREFIX/bin/bloodcrawler" version))"
echo ""
echo "Quick start:"
echo "  bloodcrawler crawl https://example.com -o site.db"
echo "  bloodcrawler score site.db"
echo "  bloodcrawler triage site.db"
echo "  bloodcrawler report site.db -o audit.md"
echo "  bloodcrawler mcp   # stdio MCP server (12 tools, confined to CWD by default)"
