# Changelog

All notable changes to `bloodcrawler` are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html) (pre-1.0: minor or patch releases may still evolve CLI flags, MCP schemas, and SQLite tables before `1.0.0`).

## [0.2.0] - 2027-01-01

### Changed
- **Project Rename to `bloodcrawler`:** Renamed the repository, Blood package/namespace, CLI binary (`bloodcrawler`), Homebrew formula (`DreamwareDevelopment/tap/bloodcrawler`), MCP server and 12 tool names (`bloodcrawler_*`), environment variables (`BLOODCRAWLER_BEARER_TOKEN`, `BLOODCRAWLER_BASIC_AUTH`, `BLOODCRAWLER_PROXY`), SARIF tool metadata, User-Agent (`Bloodcrawler/0.2`), and brand artwork.
- **Comparison Table Accuracy:** Updated the README comparison table to note that Screaming Frog SEO Spider includes a built-in native MCP server as of version 24.0 (May 2026).

### Fixed
- **Parser Mutation Hardening:** Added targeted unit tests covering empty-host scope checks, HTTPS default port normalization, uppercase hex boundaries, negative/over-limit `Crawl-delay` bounds, `$`-anchored robots patterns, and empty exact-hash inputs (`100%` kill rate on sampled parser mutants).

## [0.1.1] - 2026-12-30

### Added
- **IP-Pinned Loopback Fallback Proxy (`crawl/pin_proxy.blood`):** Whenever `blood-browser` runs without an explicit user `--proxy` (and `--allow-private-ips` is off), the crawler spins up a pure-Blood ephemeral `127.0.0.1:<port>` HTTP `CONNECT` proxy that resolves DNS once, blocks reserved local hostnames, RFC 6890 IPv4, IPv6 loopback/ULA (`fc00::/7`, e.g. `fdaa::`), link-local (`fe80::/10`), and IPv4-mapped IPv6 (`::ffff:...`), and dials directly by vetted IP literal, eliminating DNS-rebinding TOCTOU windows and private-IP redirect bypasses across `--browser-fallback`, `--js`, `--vitals`, and `--diff-js`.
- **Strict Redirect & Wall-Clock Controls:** Added `--same-site-only` (refuses off-site redirect hops and off-site `blood-browser` tunnels) and `--max-wall-ms <MS>` (hard wall-clock deadline that flushes remaining `frontier_queue` cleanly for `--resume`).
- **Linux arm64 Release Asset:** Added `build-linux-arm64` job (`ubuntu-24.04-arm`, SHA-256-verified Blood arm64 toolchain) to `.github/workflows/release.yml`.

### Fixed
- **Unicode Character Counts for `title_len` / `desc_len`:** `pages.title_len` and `pages.desc_len` now count UTF-8 Unicode scalar values instead of raw UTF-8 bytes (fixing off-by-1/2 lengths on multibyte punctuation).

## [0.1.0] - 2026-12-30

### Added
- **Streaming WAL SQLite Crawler (`crawl`):** Single-binary, zero-GC, zero-`unsafe`, zero-C-FFI spider, List Mode (`--urls-file` / `--url`), and atomic in-place `--resume` crawler writing portable SQLite 3 snapshots (`schema v1`, 61 page columns), backed by 128-bit `SeenUrlSet` fingerprinting and chunked disk-backed `frontier_queue` spill/refill.
- **58 Deterministic Audit Rules:** 55 built-in crawl checks across crawlability, redirects, indexability, canonicals, hreflang, link graph, on-page/readability/social/SimHash duplicates, security headers, media, performance, GEO/AI-search (`robots.txt` AI bots, `llms.txt`, JSON-LD), and custom `--grep` rules, plus 3 CrUX Core Web Vitals rules (`cwv.poor_lcp`, `cwv.poor_inp`, `cwv.poor_cls`).
- **Site Intelligence & Artifact Engines:** Packed `u32` CSR PageRank (`graph`), PageRank x traffic-weighted root-cause triage (`triage`), 5-axis 0-100 Scorecard (`score`), internal link-opportunity recommender (`link-ops`), deploy regression diff (`diff`), SARIF 2.1.0 (`issues --format sarif`), XML sitemaps (`sitemap`), `llms.txt` synthesizer (`llms-txt`), RFC 4180 CSV/JSONL exports (`export`), read-only SQL (`query`), standalone AI-bot checker (`ai-access`), and executive Markdown + Mermaid reports (`report`).
- **Enrichment, Sessions, Proxies & `blood-browser` Integration:** Optional PageSpeed Insights v5 / CrUX, GSC, GA4, and Ahrefs enrichment (`enrich`, live API or offline CSV); RFC 6265 cookie sessions, origin-scoped auth, and fail-closed HTTP/HTTPS/SOCKS5 proxies; `shareable service Browser` integration for SPA hydration (`--js`), local lab Web Vitals (`--vitals`), SSR-vs-CSR diffing (`--diff-js`), and automatic TLS 1.2 fallback.
- **Confined 12-Tool Stdio MCP Server (`mcp`):** Path-confined to `--mcp-root` (default CWD), non-SQLite overwrite protection, verified snapshot gating for read-only SQL, CSV formula neutralization, `--no-page-text` redaction, and explicit CLI opt-ins for privileged network flags.
- **Verification & Security Hardening:** Deterministic offline test suite (`blood test`, `--guard`, `--release --asan`, `@budget` zero-alloc proofs, `pkg/verify` property tests), 7 `blood bench` microbenchmarks, `blood lint` (`lexicon: true`, 0 findings), 0 dead definitions, and [`SECURITY.md`](SECURITY.md).
