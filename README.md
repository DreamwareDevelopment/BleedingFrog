[![BloodPkg](https://bloodpkg.org/badge/dreamwaredevelopment/bleedingfrog.svg)](https://bloodpkg.org/pkg/dreamwaredevelopment/bleedingfrog/)

<div align="center">

<img src="https://github.com/DreamwareDevelopment/BleedingFrog/releases/download/v0.1.0/bleedingfrog-hero.png" alt="Bleeding Frog — Headless Site Intelligence Engine for AI Agents & CI, written in Blood 0.0.28" width="100%">

<p>
  <strong>The headless Site Intelligence Engine &amp; "Screaming Frog for AI Agents and CI"</strong><br>
  An <strong>8.2 MB</strong>, zero-GC, zero-<code>unsafe</code>, zero-C-FFI site crawler, 58-rule SEO + GEO + Security + Performance + CWV auditor, link-graph triage engine, and 12-tool stdio MCP server written in <a href="https://github.com/anomalyco/blood"><strong>Blood</strong></a> (<code>0.0.28</code>).
</p>

<p>
  <a href="https://github.com/DreamwareDevelopment/BleedingFrog/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/DreamwareDevelopment/BleedingFrog/ci.yml?branch=main&style=flat-square&label=CI&color=dc1d34" alt="CI status"></a>
  <a href="https://github.com/DreamwareDevelopment/BleedingFrog/actions/workflows/blood-scan.yml"><img src="https://img.shields.io/github/actions/workflow/status/DreamwareDevelopment/BleedingFrog/blood-scan.yml?branch=main&style=flat-square&label=Blood%20Scan&color=dc1d34" alt="HOL Blood Scan"></a>
  <a href="https://hol.org/registry/blood-lang/awesome-bleeding-frog"><img src="https://img.shields.io/endpoint?url=https%3A%2F%2Fhol.org%2Fapi%2Fregistry%2Fbadges%2Fblood%2Fawesome-bleeding-frog&style=flat-square" alt="HOL Blood Registry score"></a>
  <a href="https://github.com/DreamwareDevelopment/BleedingFrog/releases/latest"><img src="https://img.shields.io/github/v/release/DreamwareDevelopment/BleedingFrog?style=flat-square&color=dc1d34&label=release" alt="Latest release"></a>
  <a href="https://github.com/anomalyco/blood/releases/tag/v0.0.28"><img src="https://img.shields.io/badge/Blood-0.0.28-dc1d34?style=flat-square" alt="Blood 0.0.28"></a>
  <img src="https://img.shields.io/badge/binary-8.2_MB-18181b?style=flat-square" alt="8.2 MB single binary">
  <img src="https://img.shields.io/badge/safety-0_unsafe_%C2%B7_0_C_FFI-18181b?style=flat-square" alt="Zero unsafe, zero C FFI">
  <img src="https://img.shields.io/badge/MCP-12_tools-18181b?style=flat-square" alt="12 MCP tools">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-18181b?style=flat-square" alt="MIT License"></a>
</p>

<p>
  <a href="#install"><strong>Install</strong></a>
  &nbsp;·&nbsp;
  <a href="#why-bleeding-frog">Why Bleeding Frog</a>
  &nbsp;·&nbsp;
  <a href="#verified-benchmarks-v010-macos-arm64-blood-0026">Benchmarks</a>
  &nbsp;·&nbsp;
  <a href="#quick-start-all-15-cli-commands">Quick Start</a>
  &nbsp;·&nbsp;
  <a href="#mcp-client-configuration-bleedingfrog-mcp">MCP Server</a>
  &nbsp;·&nbsp;
  <a href="SKILL.md">Agent Skill</a>
  &nbsp;·&nbsp;
  <a href="SECURITY.md">Security</a>
</p>

<br>

<img src="docs/assets/demo-terminal.svg" alt="Bleeding Frog terminal demo: 2,500 pages in 5.41s, 46.8x triage noise reduction, blood-lang.org Grade A (93/100)" width="880">

</div>

<br>

> [!WARNING]
> **Early open-source release (`v0.1.x`, MIT) built on Blood `0.0.28` (pre-alpha).**
> CLI flags, MCP schemas, and SQLite tables may evolve before `1.0`. Blood's `pkg/http` and `pkg/tls` are pre-alpha and unaudited—intended for public sites, staging previews, and authorized read-only audits (see [`SECURITY.md`](SECURITY.md)). Not affiliated with Screaming Frog Ltd.

> [!TIP]
> **Using an AI coding agent?** Point Claude Code, Codex, OpenCode, Cursor, or Antigravity straight at [`SKILL.md`](SKILL.md) (`Read https://raw.githubusercontent.com/DreamwareDevelopment/BleedingFrog/main/SKILL.md`), or wire `bleedingfrog mcp` directly into your MCP config.

---

No GUI, no JVM, no Chromium bloat, no `unsafe`, no C FFI. Crawls **2,500 live HTTPS pages and 387,570 link edges in 5.41 seconds (461 pages/s) under 236 MB RAM** into a portable streaming WAL SQLite 3 (`.db`) snapshot (`pkg/bsqlite`), collapses **12,607 raw issues into 269 PageRank × traffic-weighted root-cause fixes in 130 ms (46.8× noise reduction)**, grades your site across 5 axes (0–100 + p50/p95/p99 latency), enriches snapshots with **PageSpeed Insights / CrUX CWV, GSC, GA4, and Ahrefs** (live API or zero-OAuth CSV), supports **RFC 6265 cookies, authenticated sessions, and fail-closed HTTP/HTTPS/SOCKS5 proxies**, emits **SARIF 2.1.0**, **XML sitemaps**, **`llms.txt`**, **RFC 4180 CSV/JSONL**, and **executive Markdown + Mermaid reports**, and integrates seamlessly with `blood-browser` for **SPA JS rendering, local lab Web Vitals (`--vitals`), SSR-vs-CSR diffing, and automatic TLS 1.2 fallback**.

---

## Install

### Homebrew (macOS Apple Silicon · Linux x86_64)

```sh
brew install DreamwareDevelopment/tap/bleedingfrog
```

### 1-Line Prebuilt Binary (macOS arm64 · Linux x86_64)

Downloads the latest GitHub Release archive, verifies its SHA-256 checksum fail-closed, and installs `bleedingfrog` into `~/.local/bin`:

```sh
curl -fsSL https://raw.githubusercontent.com/DreamwareDevelopment/BleedingFrog/main/install.sh | sh
```

Or download an archive directly from [GitHub Releases](https://github.com/DreamwareDevelopment/BleedingFrog/releases/latest) (verified against `.sha256` checksums).

### Build from Source (Blood `0.0.28`)

Requires **Blood `0.0.28`** (`https://blood-lang.org`):

```sh
git clone https://github.com/DreamwareDevelopment/BleedingFrog.git
cd BleedingFrog
./install.sh                    # checks, lints, builds --release & installs to ~/.local/bin/bleedingfrog
```

Manual verification commands:

```sh
blood check && blood lint       # ok: check | ok: 0 lint findings (lexicon: true)
blood lint --dead --entry bleedingfrog.main --entry bleedingfrog.bench_html_extract --entry bleedingfrog.bench_html_css_selectors --entry bleedingfrog.bench_simhash64 --entry bleedingfrog.bench_url_normalize --entry bleedingfrog.bench_robots_match --entry bleedingfrog.bench_url_fingerprint_128 --entry bleedingfrog.bench_csr_pagerank
blood test --show-output        # 79 deterministic offline tests (incl. security, pkg/verify properties & streaming parity)
blood test --guard              # runtime invariant checks
blood test --release --asan     # AddressSanitizer on -O3
blood bench --samples 10        # 7 core kernel microbenchmarks
blood build --release bleedingfrog.main -o ./bleedingfrog
```

---

## Why Bleeding Frog?

| Capability | **Bleeding Frog (`v0.1.0`)** | Screaming Frog SEO Spider | DIY Python / Playwright Scripts |
|---|---|---|---|
| **Runtime & footprint** | **8.2 MB** single native Blood binary (zero GC, zero `unsafe`, zero C FFI) | ~500+ MB JVM desktop app + multi-GB RAM | Python venv + 300–600 MB headless Chromium |
| **Throughput & memory** | **461 pages/s** (`2,500` pages + `387k` edges in `5.41 s`, `236 MB` RAM) | GUI-bound; requires DB storage mode + high RAM for large crawls | Slow per-tab overhead; fragile concurrency |
| **Output & queryability** | Portable **WAL SQLite 3 (`.db`)** + direct SQL + CSV/JSONL + SARIF + Mermaid | Proprietary `.seospider` project + manual CSV exports | Ad-hoc JSON/CSV dumps |
| **AI-agent integration** | Built-in **12-tool confined stdio MCP server** + `--no-page-text` hygiene + `SKILL.md` | Desktop GUI (no native MCP) | Custom glue per agent |
| **Root-cause triage** | **46.8× compression** (`12,607 → 269` PageRank × traffic-weighted fix clusters in `130 ms`) | Flat issue tables | Manual post-processing |
| **GEO / AI-search checks** | Native AI-bot matrix (`GPTBot`, `ClaudeBot`, `PerplexityBot`, `OAI-SearchBot`), `llms.txt` validator & generator, JSON-LD & token estimates | Limited / manual custom extraction | Must build from scratch |
| **CI regression gates** | `diff --fail-on-regression` + **SARIF 2.1.0** for GitHub Code Scanning | Paid CLI license | Custom assertions |
| **License** | **MIT** (free, open-source) | Free up to 500 URLs; paid annual license | Varies |

---

## Verified Benchmarks (`v0.1.0`, macOS arm64, Blood `0.0.26`)

Measured on Apple Silicon arm64 (macOS, release build `8.2 MB` Mach-O):

| Target | Coverage & Graph | Crawl Speed / Wall | Peak Memory | Intelligence & Artifact Timings |
|---|---|---:|---:|---|
| **`docs.python.org/3/`** (`--max-pages 2500 -j 32 --delay-ms 0`) | **2,500 crawled** / 3,901 discovered · **387,570 edges** · 12,607 issues | **5.41 s crawl** (**461 pages/s**) · 6.51 s total | **236.0 MB** | 49 MB `.db` (`integrity_check=ok`) · `score` **130 ms** · `triage` **130 ms** (46.8× compression) |
| **`docs.python.org/3/`** (`--max-pages 1000 -j 32 --delay-ms 0`) | **1,000 crawled** / 3,774 discovered · **162,062 edges** · 4,999 issues | **2.38 s crawl** (**419 pages/s**) · 2.92 s total | **135.5 MB** | 21 MB `.db` (`ok`) · `score` **30 ms** · `triage` **40 ms** · `link-ops` **60 ms** |
| **`docs.python.org/3/`** (`--include '^https://docs\.python\.org/3/'`, 2-pass `--resume`) | Pass 1: 500p → Pass 2 `--resume`: **576 / 576 complete** (`graph_usable=true`) · 88,033 edges | 6.90 s + 5.17 s | **102.9 MB** | 0 duplicate URLs · 44.5× triage compression (`#1` broken changelog link) |
| **`blood-lang.org`** (`--check-images --select "h1=h1"`) | **3 / 3 complete** (`graph_usable=true`) · `llms.txt` (`4` links, `0` broken) · `4/4` AI bots allowed | **1.81 s** (`35 ms` p50) | **11.4 MB** (`256 KB` `.db`) | Grade **A (93/100)** · 0 errors · 0 warnings · 3 minor `info` tips |

**Why it is 10× faster and lighter than legacy crawlers:**
- Zero-GC native Blood binary (`8.2 MB`) backed by 15 verified first-party Blood packages (`http`, `bsqlite`, `html`, `xml`, `csv`, `graph`, `ratelimit`, `schedule`, `mcp`, `mcp.stdio`, `regex`, `tls`, `tls.io`, `jsonrpc`, and `verify` for property testing).
- Single-pass zero-DOM streaming HTML5 tokenizer + CSS selector engine (`--select`) + linear-time ReDoS-safe regex search/extract all run **100% lock-free in parallel across worker threads** outside the frontier mutex.
- $O(N)$ 4-band LSH 64-bit SimHash duplicate detection (stack-allocated `[0i64; 64]` accumulator + `@budget(max_heap_allocs: 0)` Hamming kernel) instead of $O(N^2)$ pairwise comparisons.

### Core Kernel Microbenchmarks (`blood bench --samples 10`, `-O3`, macOS arm64)

| Benchmark (`benches/core_bench.blood`) | Median (`ns/iter`) | p95 (`ns/iter`) | Peak RSS | Throughput |
|---|---:|---:|---:|---:|
| `bench_url_fingerprint_128` (compact 128-bit seen-set) | **3.33 ns** | 6.58 ns | 1.9 MiB | ~300M / sec |
| `bench_robots_match` (RFC 9309 + AI-bot match) | **204.7 ns** | 286.0 ns | 2.0 MiB | ~4.88M / sec |
| `bench_url_normalize` (scheme/host/port/tracking strip) | **468.4 ns** | 724.3 ns | 2.0 MiB | ~2.13M / sec |
| `bench_simhash64` (250-word 3-shingle SimHash) | **13,649 ns** | 24,718 ns | 1.9 MiB | ~73.3K / sec |
| `bench_html_extract` (~8 KB HTML5 + Schema + SimHash) | **137,173 ns** | 216,674 ns | 2.4 MiB | ~7.3K pages/s |
| `bench_csr_pagerank` (1,000 nodes / 4,000 edges × 20 iters, `u32` CSR) | **155,325 ns** | 182,872 ns | 2.1 MiB | ~6.4K solves/s |
| `bench_html_css_selectors` (+ 3 streaming CSS selectors) | **172,490 ns** | 270,667 ns | 2.4 MiB | ~5.8K pages/s |

---

## Architecture & Idiomatic Blood Engineering

Bleeding Frog is structured as a single-namespace (`namespace bleedingfrog`), zero-`unsafe`, zero-C-FFI Blood `0.0.28` showcase package organized into clean domain layers:

```text
bleedingfrog/
├── package.blood          # Capability-scoped manifest (11 runtime + 1 test first-party Blood deps)
├── blood-lint.json        # Strict {"lexicon": true} public API naming enforcement
├── error.blood            # Canonical Error + Error.Kind companion pattern
├── types.blood            # Exhaustive @derive(Copy, Eq, Show) domain enums & @derive(Json) schemas
├── parse/                 # Pure zero-IO parsers: url, robots, sitemap, css, schema, simhash, html
├── crawl/                 # shareable service Browser (SPA + vitals + auto TLS fallback), session, proxy, config, fetch, engine, post_db
├── store/                 # SQLite schema v1, streaming WAL batcher + 128-bit SeenUrlSet + chunked frontier, pkg/csv exporters
├── audit/                 # Single canonical 58-rule engine (55 crawl + 3 CrUX CWV), packed u32 CSR PageRank, enrich, templates, triage, scorecard, diff, report
├── mcp/                   # 12-tool stdio MCP server (build_mcp_catalog testable in-process)
├── cli/                   # Thin CLI shell (main, args, crawl_cmd, enrich_cmd, intel_cmd, data_cmd; dispatch_cli testable via Stdio.Capture)
├── benches/               # 7 statistical blood bench microbenchmarks
└── tests/                 # 79 deterministic offline unit, integration, security, browser-stub, parity, @budget & property tests
```

Key Blood language & systems patterns demonstrated across the codebase:
- **3-tier enterprise streaming architecture (`store/stream.blood`, `audit/graph.blood`):** Wave-batched WAL SQLite writes (`--batch-size 250`), compact 128-bit `UrlFingerprint` seen-set (`16B/URL`), disk-backed chunked `frontier_queue` spill/refill, SQL-driven duplicate grouping, and flat packed `u32` CSR PageRank (`4B/edge`) keep RAM bounded for 500k–5M URL crawls and crash-safe at every checkpoint.
- **Compiler-verified concurrent effects (`pub shareable service Browser`):** `crawl/browser.blood` resolves `blood-browser` once on the main thread and provides `Browser.Live(bin: Option<str>)`, enabling automatic TLS 1.2 fallback (default on, opt-out via `--no-browser-fallback`), SPA hydration (`--js --wait-until --wait-for`), local lab Web Vitals (`--vitals`), and deterministic offline tests (`Browser.Stub` / `Browser.Unavailable`).
- **RFC 6265 sessions & fail-closed proxies (`crawl/session.blood`, `crawl/proxy.blood`):** Composes Blood's first-party `http.Client.Cookies(jar)` layer with multi-format cookie loading (Netscape/JSON/`name=value`), `--bearer`/`--basic-auth`, pre-crawl `--login-url` POST sessions, and fail-closed `--proxy`/`--no-proxy` routing (never leaks direct IP).
- **Enrichment engine (`audit/enrich.blood`):** Joins Google PageSpeed Insights v5 / real-user CrUX (`cwv.poor_lcp/inp/cls`), GSC, GA4, and Ahrefs (live HTTPS APIs or zero-OAuth `pkg/csv` imports) directly into `page_enrichments`, boosting `triage` rankings and executive Markdown reports.
- **Strict static hygiene:** Passes `blood check`, `blood lint` with `{"lexicon": true}` (`0` findings), `blood lint --dead` (`0` dead definitions, `0` test-only prod functions), `@budget(max_heap_allocs: 0)` allocation proofs, `blood test --guard`, `blood test --release --asan`, and scratch-copy mutation proofs.

---

## What Makes Bleeding Frog 10× Better Than a Raw Crawler

Raw crawlers dump 12,000 rows of noise and leave you to figure out what matters. Bleeding Frog turns a crawl into an **actionable Site Intelligence briefing** in milliseconds:

1. **Automatic URL Template Clustering:** Infers structural URL patterns across the whole site (`/3/{slug}/{page}.html`, `/blog/{slug}`, `/items/{id}`, `/{date}/{id}/{slug}`, `/tag/{slug}`) without manual config.
2. **PageRank × Blast-Radius Root-Cause Triage (`bleedingfrog triage`):** Collapses thousands of raw issues into ranked engineering fix clusters—grouping broken internal links by **dead target URL** (*"Add 1 redirect for `/whatsnew/changelog.html` to fix 23 broken links"*) and template-wide defects by **`(rule, url_template)`**, weighted by severity, PageRank share, and blast radius.
3. **5-Axis 0–100 Site Health & GEO Scorecard (`bleedingfrog score`):** Grades `Crawlability (25%)`, `Architecture (20%)`, `On-Page Quality (20%)`, `GEO & AI-Search Readiness (20%)`, and `Security & Latency (15%)` alongside `p50 / p95 / p99` fetch latency, Flesch readability, estimated LLM tokens, schema coverage, AI-bot openness, and per-template rollups.
4. **Internal Link-Opportunity Recommender (`bleedingfrog link-ops`):** Finds orphan, underlinked, and deep indexable pages and pairs each with top-PageRank donor pages that don't already link to them, scored by topical token overlap × donor PageRank.
5. **Executive Markdown + Mermaid Reports (`bleedingfrog report`):** One command outputs a publication-ready audit report with Scorecard tables, a `mermaid flowchart LR` Site Architecture & Template Map, Top-12 Triage Fix Plan, AI-Bot Access Matrix, Link Opportunities, and Top PageRank pages.
6. **Ready-to-Deploy Artifact Generators:**
   - `bleedingfrog sitemap <DB>` — generates a valid XML `<urlset>` from crawled 200 indexable self-canonical pages.
   - `bleedingfrog llms-txt <DB>` — synthesizes a ready-to-publish [`llmstxt.org`](https://llmstxt.org) `/llms.txt` grouped by section and ordered by PageRank.
   - `bleedingfrog issues <DB> --format sarif` — emits valid **SARIF 2.1.0** for GitHub Code Scanning & CI annotations.
7. **Resumable, Polite, Production-Grade Crawling:**
   - `--resume <OLD.db>` continues any truncated/interrupted crawl cleanly from the persisted `frontier_queue` table (including atomic in-place `--resume ./site.db -o ./site.db`).
   - Adaptive transient retries (`--retries N`) on `429 / 502 / 503 / 504` and timeouts, honoring numeric `Retry-After` headers.
   - `--include <REGEX>` and `--exclude <REGEX>` URL scoping, `--select <NAME=CSS>` streaming CSS selector extraction (supporting `tag`, `.class`, `#id`, `[attr=val]`, `>`, descendant, and `::attr(name)`), `--grep`, `--grep-missing`, `--extract`, List Mode (`--urls-file` / `--url`), repeatable `-H` headers, and fail-closed RFC 6890 SSRF + cleartext blocking.
8. **58 Deterministic SEO + GEO + Security + Performance + CWV Audit Rules** (55 crawl + 3 CrUX enrichment):
   - *Crawlability & redirects (7):* `http.5xx`, `http.4xx`, `http.fetch_error`, `http.tls12_only`, `redirect.chain`, `redirect.loop`, `redirect.to_error`
   - *Indexability, canonicals & URL hygiene (7):* `canonical.mismatch`, `canonical.non_200`, `canonical.chain`, `canonical.missing`, `url.trailing_slash_dup`, `robots.sitemap_noindex`, `robots.linked_but_blocked`
   - *Hreflang (3):* `hreflang.invalid_code`, `hreflang.non_200`, `hreflang.missing_return_tag`
   - *Link graph (`pkg/graph`) (5):* `graph.orphan_page`, `graph.broken_internal_link`, `graph.broken_external_link`, `graph.deep_page`, `sitemap.missing_from_crawl`
   - *On-page, readability, social & duplicates (13):* `meta.missing_title`, `meta.duplicate_title`, `meta.title_length`, `meta.missing_description`, `meta.duplicate_description`, `social.missing_og`, `social.missing_twitter_card`, `heading.missing_h1`, `heading.multiple_h1`, `heading.skipped_level`, `content.thin`, `content.exact_duplicate`, `content.near_duplicate`
   - *Security, media & performance (9):* `security.missing_hsts`, `security.missing_xcto`, `security.missing_csp`, `security.mixed_content`, `media.broken_image`, `media.missing_alt`, `media.img_missing_dimensions`, `perf.slow_page`, `perf.large_html`
   - *GEO / AI-search & custom (11):* `geo.ai_bot_blocked`, `geo.page_ai_blocked`, `geo.missing_llms_txt`, `geo.llms_txt_broken_link`, `geo.missing_schema`, `geo.invalid_jsonld`, `geo.schema_incomplete`, `geo.js_only_content`, `geo.high_html_bloat`, `custom.grep_match`, `custom.grep_missing`
   - *Core Web Vitals / CrUX enrichment (3):* `cwv.poor_lcp`, `cwv.poor_inp`, `cwv.poor_cls`

---

## Live Output Example (`bleedingfrog triage` on 2,500 Pages of `docs.python.org/3/`)

```text
Root-Cause Triage: https://docs.python.org/3/ (2500 pages)
Compressed 12607 raw issues -> 269 root-cause clusters (46.8x noise reduction)

#1 [impact=64/100 | error] graph.broken_internal_link @ https://docs.python.org/3.16/whatsnew/changelog.html (24 issues, 24p, 45bp PR)
    Fix: Add a 301 redirect or update links targeting 'https://docs.python.org/3.16/whatsnew/changelog.html' (fixes 24 broken internal link(s)).
#2 [impact=64/100 | error] graph.broken_internal_link @ https://docs.python.org/3/whatsnew/changelog.html (23 issues, 23p, 132bp PR)
    Fix: Add a 301 redirect or update links targeting 'https://docs.python.org/3/whatsnew/changelog.html' (fixes 23 broken internal link(s)).
```

---

## Quick Start (All 15 CLI Commands)

```sh
# 1. Streaming WAL spider crawl with auth cookies, proxy, CSS selectors, SPA/vitals & image checks
bleedingfrog crawl https://example.com -o site.db \
  --max-pages 1000 -j 32 --delay-ms 50 --batch-size 250 \
  --cookie-file cookies.txt --cookie-jar session.json \
  --proxy http://user:pass@proxy.corp:8080 --no-proxy localhost,.internal \
  --select 'hero=main > h1' \
  --vitals 10 --check-images --json

# 2. Enrich snapshot with Google PSI/CrUX CWV, GSC, GA4, and Ahrefs (live API or offline CSV)
bleedingfrog enrich site.db --psi --psi-limit 20 \
  --gsc-csv gsc-pages.csv --ga4-csv ga4-pages.csv --ahrefs-csv ahrefs-top.csv --json

# 3. Resume a truncated crawl from its saved frontier_queue
bleedingfrog crawl --resume site.db --max-pages 2500 -j 32 -o site_full.db

# 4. 5-axis 0-100 Scorecard + latency percentiles + template breakdown
bleedingfrog score site.db

# 5. PageRank-weighted Root-Cause Triage
bleedingfrog triage site.db --top 15

# 6. Executive Markdown + Mermaid site architecture & triage report
bleedingfrog report site.db -o audit-report.md

# 7. Internal Link Opportunities (donor -> orphan/underlinked target)
bleedingfrog link-ops site.db --limit 20

# 8. Filter issues in text, JSON, or SARIF 2.1.0 for GitHub Code Scanning
bleedingfrog issues site.db --format sarif --no-page-text > bleedingfrog.sarif
bleedingfrog issues site.db --severity error --fail-on error --json

# 9. Generate clean XML sitemap or llmstxt.org /llms.txt from crawl data
bleedingfrog sitemap site.db -o sitemap.xml
bleedingfrog llms-txt site.db -o llms.txt

# 10. Link graph analytics (PageRank, depth histogram, Tarjan SCCs, orphans)
bleedingfrog graph site.db --top 20 --json

# 11. Export any table to RFC 4180 CSV or JSONL (61 page columns)
bleedingfrog export site.db --table pages --format csv --no-page-text -o pages.csv

# 12. Direct read-only SQL (also 100% compatible with standard sqlite3)
bleedingfrog query site.db "SELECT url_template, count(*), avg(word_count) FROM pages GROUP BY url_template;" --json

# 13. Regression diff across deploys
bleedingfrog diff baseline.db staging.db --fail-on-regression --json

# 14. Standalone AI-bot & parsed llms.txt check
bleedingfrog ai-access https://example.com --json

# 15. Start 12-tool stdio MCP server (confined to CWD by default; pass --mcp-root DIR)
bleedingfrog mcp
```

### MCP Client Configuration (`bleedingfrog mcp`)

```json
{
  "mcpServers": {
    "bleedingfrog": {
      "command": "bleedingfrog",
      "args": ["mcp"]
    }
  }
}
```

Exposes **12 MCP tools**: `bleedingfrog_crawl`, `bleedingfrog_enrich`, `bleedingfrog_triage`, `bleedingfrog_score`, `bleedingfrog_link_ops`, `bleedingfrog_report`, `bleedingfrog_issues`, `bleedingfrog_diff`, `bleedingfrog_graph`, `bleedingfrog_query`, `bleedingfrog_export`, and `bleedingfrog_ai_access`.

---

## Pre-Alpha TLS & Security Model

- **Origin-scoped auth & fail-closed proxies:** `--bearer`, `--basic-auth`, and sensitive `-H` headers (`Authorization`, `Cookie`, `X-Api-Key`) are attached **only** to requests matching the exact authenticated seed origin—never leaked to `--check-external`, off-origin `--check-images`, `/llms.txt` probes, off-origin sitemaps, cross-origin redirects, or HTTPS→HTTP downgrades. Pass credentials via `BLEEDINGFROG_BEARER_TOKEN`, `BLEEDINGFROG_BASIC_AUTH`, or `BLEEDINGFROG_PROXY` to avoid shell history / `ps` `argv` exposure; `--cookie-jar` is written atomically with mode `0600`.
- **Confined MCP server (`bleedingfrog mcp`):** Confines all paths to `--mcp-root` (default: current directory), refuses overwriting non-SQLite files, restricts `bleedingfrog_query` to verified Bleeding Frog snapshots with row/byte bounds, neutralizes spreadsheet formulas in CSV exports, and disables `cookie_file`, `allow_private_ips`, `allow_http`, `proxy`, and `blood-browser` modes by default unless explicitly unlocked on `bleedingfrog mcp`.
- **Pre-alpha TLS caveat:** Bleeding Frog uses Blood's first-party `pkg/http` and `pkg/tls` (currently **pre-alpha, unaudited, and TLS 1.3-only**). Use Bleeding Frog for public sites, staging previews, and authorized read-only audits; avoid passing high-privilege production user credentials or long-lived OAuth tokens (`GSC_ACCESS_TOKEN`, `GA4_ACCESS_TOKEN`, `AHREFS_API_KEY`) outside authorized security boundaries. Store snapshots and cookie jars in private (`0700`) directories rather than shared `/tmp`. See [`SECURITY.md`](SECURITY.md) for the full security policy and vulnerability reporting instructions.

---

## Contributing & License

Contributions are welcome — see [`CONTRIBUTING.md`](CONTRIBUTING.md) and [`CHANGELOG.md`](CHANGELOG.md).

MIT — see [`LICENSE`](LICENSE).
