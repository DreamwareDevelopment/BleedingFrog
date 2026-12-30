#!/usr/bin/env bash
set -euo pipefail

PREFIX="${PREFIX:-$HOME/.local}"
BLOOD_BIN="${BLOOD_BIN:-$(command -v blood || echo "$HOME/.blood/bin/blood")}"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --prefix)
      PREFIX="$2"
      shift 2
      ;;
    --blood)
      BLOOD_BIN="$2"
      shift 2
      ;;
    -h|--help)
      echo "Usage: ./install.sh [--prefix <dir>] [--blood <path/to/blood>]"
      echo "Builds Bleeding Frog in release mode and installs 'bleedingfrog' into <prefix>/bin."
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 2
      ;;
  esac
done

if [[ ! -x "$BLOOD_BIN" ]]; then
  echo "error: Blood 0.0.26+ toolchain not found at '$BLOOD_BIN'." >&2
  echo "Install Blood first: https://blood-lang.org" >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "Checking Bleeding Frog with $($BLOOD_BIN --version)..."
"$BLOOD_BIN" check
"$BLOOD_BIN" lint
"$BLOOD_BIN" lint --dead \
  --entry bleedingfrog.main \
  --entry bleedingfrog.bench_html_extract \
  --entry bleedingfrog.bench_html_css_selectors \
  --entry bleedingfrog.bench_simhash64 \
  --entry bleedingfrog.bench_url_normalize \
  --entry bleedingfrog.bench_robots_match \
  --entry bleedingfrog.bench_url_fingerprint_128 \
  --entry bleedingfrog.bench_csr_pagerank

echo "Building release binary..."
"$BLOOD_BIN" build --release bleedingfrog.main -o bleedingfrog

mkdir -p "$PREFIX/bin"
install -m 0755 bleedingfrog "$PREFIX/bin/bleedingfrog"

echo ""
echo "Installed: $PREFIX/bin/bleedingfrog ($("$PREFIX/bin/bleedingfrog" version))"
echo ""
echo "Quick start:"
echo "  bleedingfrog crawl https://example.com -o site.db"
echo "  bleedingfrog score site.db"
echo "  bleedingfrog triage site.db"
echo "  bleedingfrog report site.db -o audit.md"
echo "  bleedingfrog mcp   # stdio MCP server (12 tools, confined to CWD by default)"
