# Changelog

All notable changes to Bleeding Frog are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html) (pre-1.0: minor or patch releases may still evolve CLI flags, MCP schemas, and SQLite tables before `1.0.0`).

## [0.1.0] - 2026-12-30

### Added
- **Streaming WAL SQLite Crawler (`bleedingfrog crawl`):** Single-binary, zero-GC, zero-`unsafe`, zero-C-FFI spider, List Mode (`--urls-file` / `--url`), and atomic in-place `--resume` crawler writing portable SQLite 3 snapshots (`schema v1`, 61 page columns), backed by 128-bit `SeenUrlSet` fingerprinting and chunked disk-backed `frontier_queue` spill/refill.
- **58 Deterministic Audit Rules:** 55 built-in crawl checks across crawlability, redirects, indexability, canonicals, hreflang, link graph, on-page/readability/social/SimHash duplicates, security headers, media, performance, GEO/AI-search (`robots.txt` AI bots, `llms.txt`, JSON-LD), and custom `--grep` rules, plus 3 CrUX Core Web Vitals rules (`cwv.poor_lcp`, `cwv.poor_inp`, `cwv.poor_cls`).
- **Site Intelligence & Artifact Engines:** Packed `u32` CSR PageRank (`graph`), PageRank × traffic-weighted root-cause triage (`triage`), 5-axis 0–100 Scorecard (`score`), internal link-opportunity recommender (`link-ops`), deploy regression diff (`diff`), SARIF 2.1.0 (`issues --format sarif`), XML sitemaps (`sitemap`), `llms.txt` synthesizer (`llms-txt`), RFC 4180 CSV/JSONL exports (`export`), read-only SQL (`query`), standalone AI-bot checker (`ai-access`), and executive Markdown + Mermaid reports (`report`).
- **Enrichment, Sessions, Proxies & `blood-browser` Integration:** Optional PageSpeed Insights v5 / CrUX, GSC, GA4, and Ahrefs enrichment (`enrich`, live API or offline CSV); RFC 6265 cookie sessions, origin-scoped auth, and fail-closed HTTP/HTTPS/SOCKS5 proxies; `shareable service Browser` integration for SPA hydration (`--js`), local lab Web Vitals (`--vitals`), SSR-vs-CSR diffing (`--diff-js`), and automatic TLS 1.2 fallback.
- **Confined 12-Tool Stdio MCP Server (`bleedingfrog mcp`):** Path-confined to `--mcp-root` (default CWD), non-SQLite overwrite protection, verified snapshot gating for read-only SQL, CSV formula neutralization, `--no-page-text` redaction, and explicit CLI opt-ins for privileged network flags.
- **Verification & Security Hardening:** 79 deterministic offline tests (`blood test`, `--guard`, `--release --asan`, `@budget` zero-alloc proofs, `pkg/verify` property tests), 7 `blood bench` microbenchmarks, `blood lint` (`lexicon: true`, 0 findings), 0 dead definitions, and [`SECURITY.md`](SECURITY.md).
