# Provisional Web Tools comparison

**This is not a final benchmark.** The measurements below are one fresh
process per implementation, taken while other work shared the same core.
The Rust source-tree digest changed during the two release builds, so the
exact state of each binary is not established by the current worktree. A
stable-source rebuild and repeated isolated runs are still required. The
pilot used the 1,000-row synthetic table; the current harness uses 4,000
rows, so this pilot cannot be directly reproduced with the current settings.

On 2026-12-20 at approximately 10:20 UTC, three public documentation pages
were fetched once with a 15-second timeout and a 512 KiB per-response cap.
Both extractors received the same captured bytes and original page URLs.
The captured HTML and generated Markdown are in the ignored
`mcps/web-tools/target/benchmark-live/` directory, **not in this
repository**. They may change or disappear upstream. SHA-256 values below
identify the captured inputs; they are not security claims.

| Captured source | Bytes | SHA-256 |
| --- | ---: | --- |
| [Rust Book installation page](https://doc.rust-lang.org/book/ch01-01-installation.html) | 30,726 | `a36167aea30bd22e4adc3d9e0a5c8ae5040f4ac8f78b2ac7dad6f720d1686a1c` |
| [When to use SQLite](https://www.sqlite.org/whentouse.html) | 21,223 | `d0850096c26e9c888acaf2d6e2ac029e86f66f51a87461b77b94f1639d309b79` |
| [MDN Promise.resolve()](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Promise/resolve) | 170,717 | `80d95244deead8bfbb1c0623a220eab46d895f622926cd49b7b66a0f5d07de3b` |

The workers called the respective production extraction functions in the same
fixture order. The per-page elapsed time below is measured inside each worker,
after module initialization and prior fixtures, and excludes JSON transport.
It is a single noisy observation rather than a latency estimate.

| Input | TypeScript Markdown characters | Rust Markdown characters | TypeScript elapsed | Rust elapsed |
| --- | ---: | ---: | ---: | ---: |
| Rust Book | 6,942 | 6,694 | 104.40 ms | 0.99 ms |
| SQLite | 13,950 | 13,764 | 34.96 ms | 1.06 ms |
| MDN | 9,311 | 9,274 | 94.96 ms | 2.83 ms |

All three pages were extracted successfully by both implementations. Their
titles, author/date metadata and discovered same-origin link lists matched.
Their Markdown did not match exactly, even after whitespace normalization:

- **Rust Book:** TypeScript retained keyboard-shortcut help and the page's
  installation heading; Rust omitted both while retaining the main prose.
  Rust rendered some emphasis with `*` where TypeScript used `_`. The missing
  heading is a substantive extraction difference; removing shortcut help may
  be desirable, but this sample cannot establish which selection is better.
- **SQLite:** Main prose and lists remained present. The observed differences
  were trailing paragraph spaces, blank-line spacing, and emphasis syntax,
  for example `_ad hoc_` versus `*ad hoc*`.
- **MDN:** Main prose and code examples remained present. TypeScript emitted
  a standalone `js` label before several code blocks; Rust removed that
  label. Both emitted unannotated code fences in this snapshot. One table link
  used `\#` in TypeScript and `#` in Rust, and emphasis markers differed.

A case-insensitive multiset comparison of alphanumeric tokens gave Rust
recall against the TypeScript text of 96.6%, 100%, and 99.3%, respectively,
and precision against it of 100% on all three. This ignores token order and
Markdown structure and treats TypeScript as the reference; it is **not** an
independent correctness, relevance or completeness score.

Across all 29 pilot inputs, both implementations agreed on success versus
error. One input failed in both. Markdown was byte-identical for 24 of 28
successful inputs and metadata/link lists agreed for all 28. The four
Markdown differences were the three public pages above and a generated
article where Rust retained a trailing space on each paragraph; that generated
article matched after whitespace normalization. These counts do not establish
general page-extraction quality.

The MCP pilot used local SearXNG and deterministic model fixtures with external
DNS denied. Both servers returned the fixture's three search URLs in order and
the expected report citation; the search card strings differed. This checks
functional agreement on synthetic results, **not live search relevance or
research-answer quality**.

## Public search feasibility

On the same date, one non-sensitive documentation query with `format=json`
was sent to each of ten public SearXNG candidates. In this environment five
returned HTTP 429 with HTML, four produced no HTTP response, and one returned HTTP 200
with HTML rather than a JSON results object. No rate limit or challenge was
bypassed. This is a small, time- and network-dependent sample; no working JSON
endpoint was established, so no live search-quality comparison is claimed.
The [SearXNG API documentation](https://docs.searxng.org/dev/search_api.html)
notes that public instances may disable JSON, and the [instance directory](https://searx.space/)
lists instances without guaranteeing JSON API access.

| Candidate | Observed response |
| --- | --- |
| `https://searx.tiekoetter.com/search` | 429, HTML |
| `https://search.bus-hit.me/search` | No HTTP response |
| `https://priv.au/search` | 429, HTML |
| `https://searxng.site/search` | No HTTP response |
| `https://search.sapti.me/search` | No HTTP response |
| `https://anonsearch.win/search` | 429, HTML |
| `https://baresearch.org/search` | No HTTP response |
| `https://grep.vim.wtf/search` | 429, HTML |
| `https://kantan.cat/search` | 429, HTML |
| `https://libresearch.space/search` | 200, HTML, not a JSON result object |

Each probe had a 7–8 second timeout and a 512 KiB response cap. “No HTTP
response” means the request failed or timed out before an HTTP status was
obtained; it is not a diagnosis of the remote server.

The pilot used Node v26.14.0 on Linux x86-64, Intel Core Ultra 7 265H. The
Rust server binary SHA-256 was
`fbfefc2230b9857f02a67b611661d328453463b8c2965450adc27ba5d6efa8a6`; the
extractor binary was
`2b4d87594d78a96d9b179982512bdb9e1bd9934bf5aac3c7396d21478b1e0276`.
The checkout HEAD was `67ab251e6603a23f8f8835f4933dfe5fdaf707a1`, with
Web Tools Rust changes both staged and unstaged. The combined Rust source
digest changed from
`69a366fa8b4b5c1c81e7a32b56df3e2b2a8b1bb89bda42fed4bcf9494a804c87`
before the builds to
`d7dbc00d94b2e7cc1843ace5bb87b89cfbf754fe53063fa8d6471f37f7a266e4`
afterward. The TypeScript production files in the dependency-bearing copy
matched the checkout. The on-disk temporary SQLite files were on `tmpfs` and
are not counted in process RSS/PSS.
