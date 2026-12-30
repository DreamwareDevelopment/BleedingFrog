# Bleeding Frog — Blood Package Guide (`bleedingfrog` `0.1.0`)

This is a Blood `0.0.26` package (`package.blood`, `blood-lint.json`, and 45 `.blood` modules — 46 `.blood` files total — all sharing `namespace bleedingfrog`).

Run `blood guide` for syntax/laws, `blood guide std` for typed stdlib signatures, and `blood guide list` for all topics.

## Repository Layout

- `package.blood` / `blood-lint.json` — Package manifest (11 direct runtime + 1 test first-party Blood deps; 15 verified in `package.lock`) and strict `{"lexicon": true}` API naming lint config.
- `error.blood` — Typed recoverable `Error` + `Error.Kind` companion pattern (`InvalidInput`, `InvalidRegex`, `InvalidSelector`, `UnknownTable`, `InternalState`).
- `types.blood` — Exhaustive `@derive(Copy, std.Eq, std.Show)` domain enums (`ExitCode`, `Severity`, `CrawlMode`, `LinkDirection`, `LinkKind`, `Transport`, `CustomMatchKind`, `ExportTable`, `ExportFormat`, `IssuesFormat`, `FailOnLevel`) and core `@derive(std.Json)` record structs (schema v1, including `LabVitalsRecord` and `PageEnrichmentRecord`).
- `parse/` — Pure, zero-IO parsers and kernels:
  - `url.blood` (RFC 3986 normalization, tracking param strip, host scoping)
  - `robots.blood` (RFC 9309 robots.txt & AI-bot matrix, `llms.txt` parser)
  - `sitemap.blood` (`pkg/xml` streaming sitemap parser & XML generator)
  - `css.blood` (streaming CSS selector parser & matcher)
  - `schema.blood` (JSON-LD Schema.org extractor & required-property validator)
  - `simhash.blood` (64-bit 3-shingle SimHash with stack-allocated `[0i64; 64]` accumulator + `@budget`-verified Hamming distance)
  - `html.blood` (single-pass streaming HTML5 extractor + GEO readability/token metrics)
- `crawl/` — Effectful crawler, auth sessions, proxies & pluggable browser transport:
  - `browser.blood` (`pub shareable service Browser` + `Browser.Live(bin: Option<str>)`, auto TLS 1.2 fallback, SPA `--wait-until`/`--wait-for`, `blood-browser render --timings` lab Web Vitals)
  - `session.blood` (RFC 4648 Base64, Bearer/Basic auth headers, `http.CookieJar` multi-format loader/saver, pre-crawl `--login-url` session bootstrap)
  - `proxy.blood` (HTTP/HTTPS/SOCKS5 proxy spec parser, `NO_PROXY` matcher, direct HTTP/1.1 proxy client, fail-closed browser delegation)
  - `config.blood` (`CrawlConfig`, fluent `with_*` builders, upfront regex/CSS/proxy/`wait_until` validation)
  - `fetch.blood` (hop-by-hop redirect tracer, `pkg/schedule` retry driver honoring `Retry-After`, proxy enforcement, security header capture, auto `Browser` TLS 1.2 fallback)
  - `engine.blood` (wave-batched streaming WAL crawler `run_crawl_to_db` + in-memory `run_crawl`, sitemap discovery, shared rate-limiter & external/image probes)
  - `post_db.blood` (DB-backed post-crawl samplers for streaming snapshots: `--vitals`, `--diff-js`, `/llms.txt` probes)
- `store/` — SQLite 3 (`.db`, schema v1) persistence, streaming WAL & exporters:
  - `schema.blood` (DDL for core crawl tables, `page_vitals`, `page_enrichments`, performance indexes, `ensure_enrichment_tables`)
  - `snapshot.blood` (shared prepared-statement batch inserters, atomic single-shot writer & `--resume` hydrator)
  - `stream.blood` (128-bit `UrlFingerprint`/`SeenUrlSet`, batched WAL writer, disk-backed chunked `frontier_queue` spill/refill, SQL-driven + CSR post-crawl finalizer)
  - `export.blood` (`pkg/csv` RFC 4180 CSV, `std.json.push_str` JSONL, read-only SQL query runners)
- `audit/` — Site intelligence, enrichment & artifact generators:
  - `graph.blood` (single canonical packed `u32` CSR PageRank `run_pagerank_csr` + CSR BFS `run_bfs_depths_csr`, Tarjan SCCs, worker-order-independent `seed_idx`)
  - `rules.blood` (single canonical 55-rule crawl SEO/GEO/Security/Performance evaluator + hreflang + O(N) 4-band LSH SimHash shared by both in-memory and streaming WAL finalizers; plus 3 CrUX CWV rules in `enrich.blood` = 58 total)
  - `templates.blood` (automatic URL template clustering + remediation catalog incl. `cwv.poor_lcp/inp/cls`)
  - `enrich.blood` (PSI v5 / CrUX, GSC, GA4, and Ahrefs enrichment via live HTTPS APIs or offline `pkg/csv` imports + CrUX CWV rule synthesis)
  - `triage.blood` (PageRank × blast-radius × GSC clicks × Ahrefs ref-domains root-cause triage engine)
  - `scorecard.blood` (5-axis 0–100 health scorecard, latency percentiles, internal link-ops recommender)
  - `diff.blood` (issue filters, SARIF 2.1.0 emitter, deploy regression diff)
  - `report.blood` (executive Markdown + Mermaid report with CrUX/Traffic/Authority & Lab Web Vitals tables + `llms.txt` synthesizer)
- `mcp/server.blood` — Hardened 12-tool stdio MCP server (`McpSecurityPolicy`, `--mcp-root` path confinement, non-SQLite overwrite guard, verified DB gating, and opt-in privileged network flags).
- `cli/` — Thin CLI shell (`main.blood` with testable `dispatch_cli`, `args.blood`, `crawl_cmd.blood`, `enrich_cmd.blood`, `intel_cmd.blood`, `data_cmd.blood`).
- `benches/core_bench.blood` — 7 `blood bench` microbenchmarks over hot pure kernels (incl. `bench_url_fingerprint_128` and `bench_csr_pagerank`).
- `tests/` — Deterministic offline tests across 9 `*_tests.blood` suites (incl. `security_tests.blood`, `http.StubClient`, `http.Client.Cookies`, `Browser.Stub`, `Browser.Unavailable`, `std.sys.Stdio.Capture`, `@budget(max_heap_allocs: 0)` proofs, `pkg/verify` shrinking property tests, and exact streaming-WAL vs in-memory parity checks).

## Verification Commands

Run after every edit (no live network required):

```sh
blood check
blood lint
blood lint --dead \
  --entry bleedingfrog.main \
  --entry bleedingfrog.bench_html_extract \
  --entry bleedingfrog.bench_html_css_selectors \
  --entry bleedingfrog.bench_simhash64 \
  --entry bleedingfrog.bench_url_normalize \
  --entry bleedingfrog.bench_robots_match \
  --entry bleedingfrog.bench_url_fingerprint_128 \
  --entry bleedingfrog.bench_csr_pagerank
blood test --show-output
blood test --guard
blood test --release --asan
blood bench --samples 10
blood build --release bleedingfrog.main -o bleedingfrog
```
