---
name: bleedingfrog
description: Headless Site Intelligence Engine & "Screaming Frog for AI agents" (0.1.0) — crawl websites (or URL lists, or --resume snapshots) into streaming WAL SQLite at 460+ pages/s with RFC 6265 cookies, auth sessions, fail-closed proxies, auto TLS 1.2 fallback, SPA rendering & lab Web Vitals, run 58 deterministic SEO + GEO + Security + Performance + CrUX CWV checks, enrich snapshots with PSI/CrUX, GSC, GA4, and Ahrefs (live API or CSV), run PageRank x traffic-weighted root-cause triage, grade sites 0-100 across 5 axes, recommend internal links, and emit SARIF 2.1.0, XML sitemaps, llms.txt, RFC 4180 CSV/JSONL, and executive Markdown+Mermaid reports via 15 CLI commands or a 12-tool stdio MCP server.
---

# Bleeding Frog (`bleedingfrog` `0.1.0`)

Single-binary (`8.2 MB`), zero-GC headless site intelligence engine, SEO + GEO + CWV auditor, and link-graph crawler written in Blood (`0.0.26`). Crawls **2,500 live HTTPS pages + 387k edges in 5.41s (461 pages/s) under 236 MB RAM** into portable streaming WAL SQLite 3 (`.db`, schema v1, 61 page columns), enriches snapshots with PSI/CrUX, GSC, GA4, and Ahrefs, and integrates with `blood-browser` for SPA rendering, local lab Web Vitals (`--vitals`), SSR-vs-CSR diffing, and automatic TLS 1.2 fallback.

## Recommended Agent Workflow

1. **Crawl** into a streaming SQLite snapshot (`crawl --json`), optionally configured with `--include`/`--exclude`, `--select`, `--grep`, `--check-images`, `--cookie-file`/`--login-url`, `--proxy`, `--js`, `--vitals`, or `--resume`.
2. **Optionally Enrich** (`enrich <DB> --psi --gsc-csv ... --ga4-csv ... --ahrefs-csv ...`) to join real-user CrUX CWV, search clicks, conversions, and referring domains into `page_enrichments` and generate `cwv.poor_lcp/inp/cls` findings.
3. **Score & Triage first** (`score --json` + `triage --top 15 --json`) instead of dumping thousands of raw issue rows into context — `triage` collapses raw issues into PageRank × traffic-weighted root-cause fix clusters (20×–47× noise reduction).
4. **Act / Deliver:**
   - Generate executive briefing with Mermaid architecture diagram, CWV & triage tables: `report <DB> --no-page-text`
   - Get high-ROI internal linking edits: `link-ops <DB> --json`
   - Emit CI annotations or deploy gates: `issues <DB> --format sarif` / `diff <OLD> <NEW> --fail-on-regression`
   - Synthesize missing discovery files: `sitemap <DB>` / `llms-txt <DB>`
   - Drill into exact pages with read-only SQL: `query <DB> "SELECT ..."`

## Quick Commands

```sh
# 1. Streaming WAL spider crawl (cookies, proxy, CSS selectors, lab vitals & JSON summary)
bleedingfrog crawl https://example.com -o ./site.db --max-pages 1000 -j 32 --delay-ms 50 \
  --include '^https://example\.com/' --select 'h1=main > h1' --vitals 10 --check-images --json

# 2. Enrich snapshot with Google PSI/CrUX, GSC, GA4, and Ahrefs (live API or zero-OAuth CSV)
bleedingfrog enrich ./site.db --psi --psi-limit 20 \
  --gsc-csv ./gsc.csv --ga4-csv ./ga4.csv --ahrefs-csv ./ahrefs.csv --json

# 3. Resume a truncated crawl from its disk-backed frontier_queue
bleedingfrog crawl --resume ./site.db --max-pages 2500 -j 32 -o ./site_full.db --json

# 4. 5-axis 0-100 Scorecard + latency p50/p95/p99 + URL template summary
bleedingfrog score ./site.db --json

# 5. PageRank x traffic-weighted Root-Cause Triage (ranked fix clusters)
bleedingfrog triage ./site.db --top 15 --json

# 6. Executive Markdown + Mermaid audit report
bleedingfrog report ./site.db --no-page-text -o ./audit.md

# 7. Internal Link Opportunity Recommender (high-PR donor -> orphan/underlinked target)
bleedingfrog link-ops ./site.db --limit 20 --json

# 8. Filter issues (text, JSON, or SARIF 2.1.0 for GitHub Code Scanning)
bleedingfrog issues ./site.db --severity error --no-page-text --json
bleedingfrog issues ./site.db --format sarif --no-page-text > ./bleedingfrog.sarif

# 9. Generate XML sitemap or llmstxt.org /llms.txt
bleedingfrog sitemap ./site.db -o ./sitemap.xml
bleedingfrog llms-txt ./site.db -o ./llms.txt

# 10. Link graph (packed-CSR PageRank, depth histogram, orphans, Tarjan SCCs)
bleedingfrog graph ./site.db --top 20 --json

# 11. Export RFC 4180 CSV or JSONL (pages, issues, edges, vitals, enrichments, ...)
bleedingfrog export ./site.db --table pages --format csv --no-page-text -o ./pages.csv

# 12. Read-only SQL over the crawl snapshot
bleedingfrog query ./site.db "SELECT url_template, count(*), avg(readability_bps) FROM pages GROUP BY url_template;" --json

# 13. Deploy regression diff (exit 1 on new errors, new noindex, or lost JSON-LD)
bleedingfrog diff ./baseline.db ./staging.db --fail-on-regression --json

# 14. Standalone robots.txt AI-bot matrix + parsed llms.txt check
bleedingfrog ai-access https://example.com --json

# 15. Run as a 12-tool stdio MCP server
bleedingfrog mcp
```

## Key Safety & Accuracy Invariants

- **Fail-closed SSRF, cleartext & proxy defaults:** Refuses `http://` and RFC 6890 private/loopback/link-local IPs across `http.Client`, `blood-browser`, and direct proxy dials unless `--allow-http` / `--allow-private-ips` are explicitly passed; `--proxy` fails closed across pages, `--login-url`, sitemaps, external links, images, and `/llms.txt` probes.
- **Origin-scoped auth & `0600` cookie jars:** `Authorization` and sensitive `-H` headers are strictly origin-scoped (never leaked to external probes, off-origin redirects, or HTTPS→HTTP downgrades); prefer `BLEEDINGFROG_BEARER_TOKEN` / `BLEEDINGFROG_BASIC_AUTH` / `BLEEDINGFROG_PROXY` env vars; `--cookie-jar` is written atomically mode `0600`; PSI API keys travel in `X-Goog-Api-Key`.
- **Confined MCP server (`bleedingfrog mcp`):** Confines all paths to `--mcp-root` (default CWD), blocks non-SQLite overwrites, requires verified Bleeding Frog snapshots in `bleedingfrog_query`, and gates `cookie_file` / `allow_private_ips` / `allow_http` / `proxy` / `blood-browser` behind explicit CLI opt-in flags.
- **Enterprise streaming & true truncation accounting:** Wave-batched WAL writes (`--batch-size 250`), 128-bit `SeenUrlSet`, chunked `frontier_queue` spill/refill, and packed `u32` CSR PageRank keep RAM bounded; `graph_usable = 0` suppresses false-positive orphan findings until `--resume` completes the queue.
- **Prompt-injection & export hygiene:** `--no-page-text` redacts untrusted prose across `issues`, `export`, `link-ops`, `report`, and MCP defaults; `export --format csv` neutralizes spreadsheet formulas (`=`, `+`, `-`, `@`); Mermaid and `llms.txt` outputs escape injection delimiters.
- **Exit codes:** `0` clean · `1` `--fail-on` / `--fail-on-regression` tripped · `2` usage · `3` I/O or SQLite error · `4` policy block (`robots.txt` / SSRF / cleartext) · `5` seed unreachable.

## MCP Server (`bleedingfrog mcp`)

Exposes **12 tools** over newline-delimited JSON-RPC stdio:
- `bleedingfrog_crawl`
- `bleedingfrog_enrich`
- `bleedingfrog_triage`
- `bleedingfrog_score`
- `bleedingfrog_link_ops`
- `bleedingfrog_report`
- `bleedingfrog_issues`
- `bleedingfrog_diff`
- `bleedingfrog_graph`
- `bleedingfrog_query`
- `bleedingfrog_export`
- `bleedingfrog_ai_access`

## Pre-Alpha TLS Caveat

Uses Blood's first-party `pkg/http` and `pkg/tls` (TLS 1.3 only, pre-alpha and unaudited). Intended for public/staging read-only auditing—avoid using high-privilege production credentials or long-lived OAuth tokens (`GSC_ACCESS_TOKEN`, `GA4_ACCESS_TOKEN`, `AHREFS_API_KEY`) outside authorized boundaries, and keep snapshots/cookie jars in private (`0700`) directories.
