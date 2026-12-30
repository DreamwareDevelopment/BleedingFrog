# Security Policy

## Supported Versions

Bleeding Frog is currently in early open-source pre-1.0 development (`0.1.x`) targeting Blood `0.0.26`.

| Version | Supported |
| --- | --- |
| `0.1.x` | Yes |
| `< 0.1.0` | No |

## Reporting a Vulnerability

Please do **not** open a public GitHub issue for suspected security vulnerabilities.

Report security issues privately via GitHub Security Advisories:
- https://github.com/DreamwareDevelopment/BleedingFrog/security/advisories/new

Include reproduction steps, affected CLI command or MCP tool, expected vs. actual behavior, and (if possible) a minimal offline test case.

## Security Model & Trust Boundaries

Bleeding Frog is designed with defense-in-depth defaults for agentic and CI environments:

- **Fail-closed SSRF & cleartext blocking:** Refuses `http://` and RFC 6890 private, loopback, link-local, and multicast IP ranges across `http.Client`, `blood-browser`, and direct proxy tunnels unless `--allow-http` or `--allow-private-ips` is explicitly provided.
- **Origin-scoped credentials:** `--bearer`, `--basic-auth`, and sensitive `-H` headers (`Authorization`, `Cookie`, `X-Api-Key`) are sent only to requests matching the authenticated seed origin and are never forwarded to cross-origin redirects, HTTPS-to-HTTP downgrades, off-origin sitemaps, external probes, image probes, or `/llms.txt` probes.
- **Fail-closed proxy routing:** When `--proxy` (or `BLEEDINGFROG_PROXY`) is configured, every outbound HTTP/HTTPS call path either routes through the configured proxy (subject to `--no-proxy`) or fails closed—never silently falling back to a direct connection.
- **Confined MCP server (`bleedingfrog mcp`):** All filesystem paths are confined inside `--mcp-root` (default: current working directory); non-SQLite files cannot be overwritten; `bleedingfrog_query` operates read-only on verified Bleeding Frog snapshots with row/byte caps; and privileged network parameters (`cookie_file`, `allow_private_ips`, `allow_http`, `proxy`, and `blood-browser` modes) are disabled by default unless explicitly unlocked at server startup.
- **Output & secret hygiene:** `--cookie-jar` is written atomically with mode `0600`; PSI API keys travel via `X-Goog-Api-Key` headers rather than URL query strings; CSV exports neutralize spreadsheet formulas (`=`, `+`, `-`, `@`); Mermaid and `llms.txt` outputs escape injection delimiters; and `--no-page-text` redacts untrusted page prose across reports, issues, exports, and MCP defaults.

## Pre-Alpha TLS Caveat

Bleeding Frog links against Blood's first-party `pkg/http` and `pkg/tls` packages, which are currently **pre-alpha, unaudited, and TLS 1.3-only**.

- Intended use: public websites, staging previews, and authorized read-only audits.
- Avoid passing high-privilege production user sessions or long-lived OAuth tokens (`GSC_ACCESS_TOKEN`, `GA4_ACCESS_TOKEN`, `AHREFS_API_KEY`) outside authorized security boundaries.
- Prefer environment variables (`BLEEDINGFROG_BEARER_TOKEN`, `BLEEDINGFROG_BASIC_AUTH`, `BLEEDINGFROG_PROXY`) over CLI arguments so secrets do not appear in shell history or process listings, and keep crawl `.db` files and cookie jars inside private (`0700`) directories.
