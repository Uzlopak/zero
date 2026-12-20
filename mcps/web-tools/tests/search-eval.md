# Opt-in SearXNG search evaluation

This standalone probe sends reviewed corpus queries to the operator's explicit
SearXNG JSON endpoint through the real stdio server's `web_search` tool. It
records each outcome, elapsed time, number of returned result cards and the
first rank for each expected domain. When a provider HTTP error is exposed
by the tool, the numeric status is also recorded; other provider and tool
errors share a category. A result matches an expected domain or a
subdomain; ranks refer to normalized, deduplicated and truncated Web Tools
results, not the provider's raw list. The positional rank array corresponds to
the `expected_domains` order in the private corpus. A null means no match.

The included example is public and non-sensitive. It demonstrates the format;
it is not a reviewed deployment corpus, an expected outcome, or an acceptance
threshold. Replace it with operator-reviewed queries and expected domains.
The corpus permits 1–50 entries and 1–10 expected domains per entry. The
operator must verify the provider's ownership, JSON/API support, permission,
quota and policy before any live run.

Live runs occur only when an endpoint and corpus are explicitly supplied. Set
`SEARCH_EVAL_SEARXNG_URL` in the environment rather than passing it on the
command line; userinfo and fragments are not accepted. The binary and corpus
must already exist, the evidence file must not exist, and its parent directory
must exist. For example, after setting the endpoint in your environment:

```sh
nice -n 19 taskset -c 0 node mcps/web-tools/tests/search-eval.mjs \
  --binary "$PWD/mcps/web-tools/target/debug/zero-web-tools" \
  --corpus "$PWD/mcps/web-tools/tests/search-eval.example.json" \
  --output "$PWD/mcps/web-tools/target/search-eval-live.json" \
  --interval-ms 1000 --timeout-seconds 60
```

The server's search implementation may retry transient provider failures,
so one corpus query can cause multiple provider attempts. The interval is the
wait after each completed query (default 1000 ms, range 0–10000), and the
per-query probe timeout is 1–120 seconds (default 60). On timeout or transport
failure the probe stops the run and shuts down the server rather than start
another query while a previous request might still be active. A completed run
can contain `provider_or_tool_error` or `empty` outcomes; it does not mean the
provider met a quality target.

For a local-only wiring smoke test, `--mock` starts a loopback SearXNG fixture
that fabricates results using the corpus's expected domains. It never uses the
live endpoint, reads returned pages, or makes external requests:

```sh
nice -n 19 taskset -c 0 node mcps/web-tools/tests/search-eval.mjs \
  --binary "$PWD/mcps/web-tools/target/debug/zero-web-tools" \
  --corpus "$PWD/mcps/web-tools/tests/search-eval.example.json" \
  --output "$PWD/mcps/web-tools/target/search-eval-mock.json" \
  --mock --interval-ms 0
```

This mock tests wiring only. It cannot establish provider quality, availability,
retry behavior, permitted request rates or quotas. The real `web_search` mode
used here does not read result pages. Evidence files are created with mode 0600
and contain only numeric query indices, timings, counts, rank numbers and
outcome categories; they exclude endpoint, query text, credentials, raw URLs,
and provider error messages. Preserve the reviewed corpus separately so the
indices can be interpreted. Even with this omission, timings and ranks may
reveal operational patterns, so store evidence appropriately.
