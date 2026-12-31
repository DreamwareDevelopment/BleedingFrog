# Contributing to Bleeding Frog

Thanks for your interest in contributing to Bleeding Frog (`bleedingfrog`)!

## Principles

- **Pure Blood, zero `unsafe`, zero C FFI:** Bleeding Frog targets Blood `0.0.28` with capability-scoped first-party Blood packages (`package.blood` / `package.lock`). Do not introduce `unsafe` blocks or native C FFI bridges.
- **Strict static hygiene:** Every pull request must pass `blood check`, `blood lint` (`{"lexicon": true}`), and `blood lint --dead` with `0` findings.
- **Deterministic offline tests:** All tests in `tests/` must run offline without live network access using `http.StubClient`, `Browser.Stub`, `Browser.Unavailable`, and `std.sys.Stdio.Capture`.
- **Security invariants:** Preserve fail-closed SSRF/cleartext blocking, origin-scoped authentication headers, fail-closed `--proxy` routing, and `--mcp-root` path confinement. See [`SECURITY.md`](SECURITY.md) for private vulnerability reporting.

## Development Workflow

1. Fork the repository and create a topic branch from `main`.
2. Make focused changes with accompanying offline tests in `tests/`.
3. Run the full verification suite locally before opening a pull request:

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
blood build --release bleedingfrog.main -o bleedingfrog
```

4. Open a pull request describing the problem, expected behavior, and verification output.
