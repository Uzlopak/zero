# Migrating the MCP servers to Rust

Assessment of the three standalone servers in `mcps/`, based on their checked-in
manifests and source, 19 December 2026. The separate `fend-core` probe below is
not integrated in Zero.
The browser-side client in `web-ui/lib/mcp` is outside this scope; it remains a
TypeScript client and is an important interoperability target.

**Implementation update, 20 December 2026:** the Rust Web Tools server
now lives at [`mcps/web-tools`](../mcps/web-tools/README.md). It
implements the 13 tool contracts, stdio and optional HTTP transports, and
SQLite-backed research jobs. Its README records tests, known differences and
preliminary memory measurements. The assessment and probes below describe the
earlier evaluation and should not be read as the current implementation status.
The TypeScript server was removed from the working tree; its historical source
is available in Git. Broader real-world quality and compatibility evaluation is
still useful.
The [matched stdio and extraction measurements](../mcps/web-tools/benchmarks/RESULTS.md)
compare runtime, RAM and fixture output, including the optional coordinator's
overhead and the limits of an offline, contended-machine benchmark.

**Calculator implementation update, 21 December 2026:** [`mcps/calculator`](../mcps/calculator/README.md)
contains a stdio MCP server, bounded exact-rational arithmetic, statistics, base
conversion, exact supported unit conversion, explicit arbitrary-precision
approximation, restricted polynomial factoring and calculus, elementary affine
function calculus, and exact linear and real quadratic solving. The Rust
server replaces the TypeScript calculator, defaults to stdio and has an
optional HTTP feature. General symbolic algebra, other advanced operations,
and broader compatibility tests remain; unsupported inputs return errors.
The TypeScript implementation remains available in Git history, and its
exact-arithmetic reference cases are preserved as Rust test fixtures. The
analysis below describes the earlier assessment and probes. See the
[preliminary matched-request memory comparison](../mcps/calculator/benchmarks/RESULTS.md).

Opt-in same-host rate limits for multiple stdio processes use a separate
coordination database, described in the [Web Tools coordination plan](web-tools-coordination-plan.md).
The job store itself remains process-specific.

## Recommendation

A Rust migration is feasible, but replacing the MCP transport is a much smaller
job than reproducing the tool behavior. Start with **Logic**, preserving Z3 and
using it to validate the shared MCP service. Evaluate `fend-core` as the basis
for Calculator, and treat symbolic operations as a separate decision.
Port Web Tools incrementally, with its network security and page extraction as
explicit gates. Do not promise identical results or remove the TypeScript
servers until the intended behavior is agreed and tested. Exact parity is not
required: improvements are welcome, provided differences are deliberate and
accurate. A transitional Rust server can delegate
advanced calculation to the existing isolated Node worker; that reduces initial
risk but does not eliminate the Node runtime.

The hardest replacements are **Cortex Compute Engine**, because it supplies a
wide symbolic/numeric/units API with observable formatting and limitations,
and **the combined jsdom/Readability/Turndown pipeline**, because page selection,
DOM behavior and Markdown are observable throughout search and research.
Native Z3 is the same solver family, not a new Rust solver. Verify the actual
Z3 version packaged by `z3-solver` against the proposed native build before
assuming equal results.

For symbolic operations, exact integer and rational inputs must remain exact
through parsing, transformation and output. Preserve symbolic irrational
values where supported; otherwise return a clear unsupported or unresolved
result. Do not silently substitute floating-point approximations. Numeric
approximation remains available when explicitly requested and must be labeled
as approximate, with a stated precision policy. Exact representation alone
does not prove a transformation correct: verify domains and results separately.

## Direct production dependencies

Versions below are those declared in the three `package.json` files; the lock
files define their transitive trees. Candidates are starting points, not audited
or selected dependencies. Risk assesses replacement *for this repository*.

| Current dependency | Actual use | Rust candidate and assessment |
| --- | --- | --- |
| `@modelcontextprotocol/server` 2.5.0 and `@modelcontextprotocol/node` 2.1.2 (all) | Tools, schemas, stdio and HTTP transport; Web Tools also exposes prompts, resources and progress | **Medium.** Official [`rmcp`](https://github.com/modelcontextprotocol/rust-sdk/blob/main/examples/servers/README.md), Tokio and an HTTP framework such as axum cover the basic transports. Explicitly verify both currently used protocol eras, session IDs, notifications, cancellation, progress, dynamic per-connection tool lists, schemas and errors. The transport alone does not provide the existing origin, host and token policy. |
| `@cortex-js/compute-engine` 0.224.0 (calculator) | Approximation, symbolic simplify/expand/factor/solve/differentiate/integrate and unit conversion, via restricted MathJSON and a worker | **High.** Prioritize [Symplex](https://github.com/cgorski/symplex) for exact symbolic arithmetic; the small probe below does not establish that it replaces the numeric, units, parser, worker and service contracts. Rule out MathCore's tested `f64`-based symbolic path. Keep Cortex as a transition option while evaluating coverage and reliability. |
| `z3-solver` 5.5.0 (logic) | Z3 WASM, typed constraints and SMT-LIB, models and unsat cores | **Medium.** [`z3`](https://github.com/prove-rs/z3.rs/blob/master/z3/README.md) provides native bindings; its `vendored` option builds and statically links Z3. This removes the system-Z3 runtime requirement but introduces native C++ build and distribution costs; Rust bindings are not a pure Rust solver. Check API gaps, solver version, model/core rendering and cancellation. |
| `@mozilla/readability` 0.6.0 (web) | Select article content and metadata after DOM cleanup | **High.** [readabilityrs](https://github.com/theiskaa/readabilityrs) and [dom_smoothie](https://github.com/niklak/dom_smoothie) are Rust port candidates, not proven equivalent to Mozilla 0.6.0 or this server's DOM mutations. The latter exposes the extracted DOM and documents differences in URL normalization, cleanup and class preservation. Compare titles, bylines, dates, selection and fallback on a representative corpus. |
| `jsdom` 31.3.0 (web) | HTML DOM, CSS selectors, style inspection, base URL and DOM mutation; scripts are not run | **High.** `dom_smoothie` can accept a [`dom_query` document](https://github.com/niklak/dom_query), which supports mutation and may avoid a second DOM library. A parser alone does not replace DOM mutation, CSS style parsing, case-insensitive selectors, malformed HTML recovery or URL resolution. Check APIs together with the chosen readability converter. |
| `turndown` 7.2.5 and `turndown-plugin-gfm` 1.0.2 (web) | HTML to Markdown including custom rules and GFM | **High.** [htmd](https://github.com/letmutex/htmd) supports conversion, tables and custom handlers; compare Zero's custom rules, code fences, links, task markers and escaping. Similar upstream tests do not establish parity with Zero's pipeline. |
| `marked` 16.4.2 (web) | Markdown tokenization for prose, links and citation handling | **Medium/high.** `pulldown-cmark` with appropriate GFM options is a candidate; token boundaries, HTML, code, deleted text and links affect truncation, discovery and citation validation. Port behavior and fixtures, not just parsing. |
| `entities` 9.0.0 (web) | Strict HTML entity decoding in Markdown prose | **Medium.** Use a compatible entity decoder or the selected HTML/Markdown parser; test strict decoding, malformed entities and Unicode. |
| `html-encoding-sniffer` 7.0.0 (web) | HTML/XML encoding sniffing with transport charset and BOM rules | **Medium/high.** `encoding_rs` supplies encodings; an HTML encoding sniffing implementation is also needed. Match BOM, charset, meta/XML precedence and the special plain-text handling in `network.ts`; decoding alone is insufficient. |
| `ipaddr.js` 2.5.0 (web) | Classify all DNS answers and literal IPs before connecting | **Medium/high, security-sensitive.** Rust `std::net::IpAddr` plus explicit range policy (or a vetted IP classification crate). Reproduce IPv4-mapped IPv6 normalization, all disallowed ranges and IPv6 global-unicast restriction; test special addresses and mixed DNS answers. |
| `undici` 8.14.1 (web) | Custom DNS lookup in the page-fetch connector, tying validated addresses to the socket | **High, security-sensitive.** `reqwest`/`hyper` with a controlled resolver or connector are candidates. Validation must occur in the connection path, retaining hostname for Host and TLS; ordinary validate-then-fetch permits DNS rebinding. Audit proxies, pooling, retries and every redirect. |

The SDK's AJV validator is also used via `@modelcontextprotocol/server` in
`web-tools/synthesis.ts` and `agent-output.ts`, although AJV is not a direct
manifest dependency. Evaluate a Rust JSON Schema validator such as
[`jsonschema`](https://github.com/Stranger6667/jsonschema), explicitly configured
for Draft 7 and the server's restricted output-schema subset. Match validation
errors and limits where clients rely on them. `@modelcontextprotocol/client` is a
dev dependency, also used by calculator benchmarking and the Web Tools eval
harness; retain the existing JS client as an independent interoperability test.

## Runtime dependencies hidden by Node

* **Exact numbers.** The calculator's `parser.ts`, `rational.ts`, `integer.ts`
  and related modules implement exact arithmetic over BigInt themselves.
  `fend-core` may replace much of this work; alternatively `num-bigint` and
  `num-rational` are building blocks for a custom path. Neither choice alone
  settles the parser, output, resource bounds or Cortex features.
* **Workers.** Calculator and Logic serialize advanced work in reusable worker
  threads, bound queues and terminate a stuck worker on cancellation or
  watchdog expiry. Rust cannot safely force-stop an arbitrary thread. Use a
  restartable child process for equivalent hard isolation, or demonstrate that
  cooperative solver interruption plus resource bounds meets the same contract.
  Preserve independent exact calculator calls while advanced work is busy.
* **SQLite.** Web Tools uses `node:sqlite` in `jobs.ts`. `rusqlite` is a
  candidate, optionally with bundled SQLite. Preserve schema, transactions,
  exclusive locking, scopes, expiry, recovery of interrupted jobs and existing
  file compatibility; test upgrades against a copy of a real database.
* **Platform services.** Replace Node HTTP, fetch, DNS, URL/IDNA, Unicode,
  timers, UUID, filesystem and constant-time token comparison deliberately.
  `url`, Tokio, `reqwest`, `uuid` and a vetted constant-time comparison library
  are candidates. JS strings count UTF-16 code units in some places and code
  points in others; Rust byte indices must not change documented limits.
  Preserve provider redirect refusal, no credential forwarding, bounded
  decompressed bodies, deadlines, cancellation and retry rules.
* **Build and packaging.** The current servers run TypeScript directly on Node
  26. Rust introduces a toolchain, lockfile, release binaries and target-specific
  CI; vendored Z3/SQLite and TLS choices affect binary size, licensing, build
  time and supported platforms. Audit transitive licenses, native libraries,
  security updates and minimum Rust version before choosing features.
  Vendored Z3 can make clean builds expensive; measure clean build time and
  release binary size on each supported platform, and cache Cargo dependencies
  and build artifacts in CI with keys that account for the toolchain, target
  and dependency versions.

## Calculator: `fend-core` evaluation

**Recommendation:** `fend-core` is a promising calculator engine, but do not
replace the current service with a thin pass-through. It offers useful new
syntax, units and exact rational calculations. Its language, rendered result
API and numerical accuracy differ materially from the present MCP contract.
Choose the intended interface and required precision before deciding whether
to combine it with another engine or keep selected existing functionality.

This assessment used `fend-core` **1.5.9**, built in release mode with Cargo
1.100.0 on Linux, in a disposable standalone program. Each expression below
was evaluated through `fend_core::evaluate` with a fresh `Context`; the current
exact results were checked directly with Node 26.14.0 against `calculate.ts`.
This is a small behavioral probe, not the existing full test suite, a benchmark
or an audit. Exact-mode outputs in the table use fend's `to exact` or `to
fraction` syntax as shown. The existing advanced Cortex operations were assessed
from the calculator source and README, not executed in this probe.

| Area | Observed result and implication |
| --- | --- |
| Rational arithmetic | `0.1+0.2` gives `0.3` in both. `10^900+1-10^900` gives `1` in both. Fend defaults to `approx. 0.4761904762` for `1/3+1/7`, but `(1/3+1/7) to exact` gives `10/21`, like the current exact result. Similarly, `(sqrt(4/9)) to exact` gives `2/3`. Formatting a rational as a rounded decimal is not the same as making the underlying rational approximate. |
| Roots and precision | The current exact path rejects `sqrt(2)` as irrational; fend defaults to an approximation. More concerning, `sqrt(2) to 50 sf` produced `1.4142135623730953675...`, whereas the true value begins `1.4142135623730950488...`: displayed digits exceed demonstrated accuracy. `sin(1) to 50 sf` likewise diverged after roughly 16 significant digits; the sampled `pi to 50 sf` also diverged beyond 30 digits. Do not equate arbitrary-precision rational storage or requested display precision with arbitrary-precision transcendental accuracy. The current Cortex path uses 120 working digits and promises a display target, not a cancellation-proof accuracy guarantee. Further numerical testing or a different numerical backend is needed before offering the current 1–100 significant-digit interface. |
| Syntax and precedence | Both give `512` for `2^3^2` and `-4` for `-2^2`. Fend accepts `2(3+4)` as `14`; the current parser requires explicit multiplication. Fend also accepts `(2+3` as `5`. Broader grammar could be useful, but malformed input tolerance needs a product decision. |
| Existing function syntax | `variance(1,2,3)` and `bitAnd(7,3)` returned unknown-identifier errors. More dangerously, `mean(1,2,3)` returned `123` and `round(1/3,2)` returned `0`, rather than the current `2` and `0.33`: commas can be digit separators, so incompatible syntax is not always rejected. An adapter must parse/validate the intended language or expose a clearly distinct fend interface; naive text substitution is unsafe. |
| Integer features | `10!`, `10 choose 3` and `7 & 3` yield `3628800`, `120` and `3`, respectively, using fend syntax. But `-7 >> 1` and `-7 mod 2` error; the current signed operations support negative inputs. Check the desired semantics and implement or document gaps rather than assume renamed operators are equivalent. |
| Units, bases and new features | `72 km/h to m/s` gives `20 m / s`; `0 °C to °F` gives `32 °F`. `2^64-1 to hex` returns `ffffffffffffffff`, rather than the current uppercase base result. Fend supports complex numbers and variables; its [manual](https://printfn.github.io/fend/documentation/) also documents many units and number formats. Verify the unit names, conversions and precision relevant to Zero. |
| Symbolic work | The probe's `(x+1)^2`, `diff(x^3,x)` and `integrate(x^2,x)` did not produce symbolic results with a fresh context. This does not prove all forms unsupported, but it does not demonstrate a replacement for Cortex simplify, expand, factor, solve, differentiate or integrate. Evaluate a CAS separately if these remain product requirements. |
| Result API | In the tested release, `FendResult` exposes a rendered main string and formatting spans, not a public typed numerator/denominator or exactness flag. The present MCP returns separate `result` and `fraction` strings for exact calculations, and explicit exactness information for other operations. Formatting through `to exact`/`to fraction` is useful, but parsing display strings or evaluating twice requires careful handling of state, units, errors and inexactness; it is not a general typed-result API. |
| State and isolation | Reusing a `Context` preserved `x=2` for a later `x+1`; fresh contexts did not. The current calculator accepts no assignments. Per-call contexts prevent accidental cross-request state; expose persistent state only as an explicit feature. Fend supports lambdas, and the probe showed an unset random source makes `roll d20` fail. Decide which language features to expose. |

The crate's [`evaluate_with_interrupt`](https://docs.rs/fend-core/1.5.9/fend_core/fn.evaluate_with_interrupt.html)
accepts a cooperative interrupt hook; its ordinary `evaluate` cannot be
interrupted. This was not a stress test of interrupt responsiveness or peak
allocation. Cancellation is not a memory cap or a guaranteed hard stop: test
large powers, nesting, recursive expressions, output sizes and concurrent
requests under deadlines and memory limits. If hard isolation is required,
use a restartable process and include it in memory measurements. Keep network
exchange-rate providers disabled unless deliberately configured.

Next, prototype the MCP-facing interface in isolation: select which syntax and
features are intentional, compare numeric accuracy with high-precision reference
values across the advertised range, test typed output needs and resource limits,
and measure complete-process idle and peak memory. Existing tests are valuable
regression cases, while explicitly approved improvements should have their own
expected results. No migration or memory claim follows from this probe alone.

### High-precision numerical probe: dashu versus Cortex

**Result:** `dashu-float` 0.6.3 is a credible candidate for the numeric
backend. On the sampled individual functions it produced about 120 relative
digits at 120 decimal digits of working precision. It was not consistently
faster than Cortex in this probe, and cancellation showed why a fixed precision
is not an accuracy guarantee for a whole expression. The experiment is too
small to establish a safe production precision policy or end-to-end memory
savings.

The probe used a disposable release-built Rust binary with `dashu-float` 0.6.3
(`dashu-int` 0.6.4), `DBig` base-10 values and 120 decimal digits, using the
default half-away rounding. The comparison used Node 26.14.0, the repository's
actual `evaluate.ts`/worker/`cortex.ts` path, locked Cortex Compute Engine
0.224.0, 120 working digits and the maximum exposed output precision of 100
significant digits. Dashu called numeric functions directly and rendered the
120-digit result; it did not parse calculator expressions, run a worker or
implement an MCP server. Cortex did all three of the first steps and returned
formatted results, but no HTTP/MCP transport. Inputs and operations were matched,
not the entire execution path or rendered digit count.

Independent references used Python `mpmath` 1.3.0 at 300 decimal digits;
recomputing at 200 digits agreed to at least 181 relative decimal digits for
the cases below. Digits in the table are `-log10(abs((result-reference)/
reference))`, rounded to the nearest whole digit, not a count of formally
certified digits or an assertion about every input. An individual 120-digit
result and a 100-digit displayed result have different maximum measurable
accuracy. [Dashu's documentation](https://docs.rs/crate/dashu-float/0.6.3)
claims correctly rounded individual operations; this probe is not a proof.

| Expression | Dashu relative digits | Cortex relative digits | Dashu median µs | Cortex median µs |
| --- | ---: | ---: | ---: | ---: |
| `sqrt(2)` | 120 | 100 | 2.5 | 107 |
| `sin(1)` | 121 | 100 | 193 | 167 |
| `cos(1)` | 121 | 100 | 170 | 107 |
| `ln(2)` | 120 | 100 | 306 | 104 |
| `exp(1)` | 120 | 100 | 91 | 36 |
| `atan(1)` | 120 | 101 | 1,402 | 120 |
| `sin(10^10)` | 120 | 100 | 154 | 95 |
| `exp(10^-40) - 1` | 81 | 99 | 92 | 611 |
| `sqrt(1 + 10^-20) - 1` | 101 | 101 | 2.8 | 461 |

For `exp(10^-40) - 1`, the direct dashu evaluation loses about 40 digits
through subtraction after rounding `exp`. Increasing its working precision to
160 produced about 119 relative digits for this case; it is not a general
solution for arbitrary cancellation. Cortex evaluates a symbolic expression and
can transform it before numerical evaluation, so its higher accuracy on this
case does not establish that it is immune to cancellation. Guard digits,
stable operations such as `expm1`, range reduction and error handling need a
defined policy and broader tests, including small inputs, poles, domain
boundaries and extreme magnitudes. `dashu-float` is a numeric library, so a
parser, units and a CAS remain separate concerns. [`rug`](https://docs.rs/crate/rug/latest)
is an MPFR-based alternative, with native build and LGPL considerations.

For timing, five sequential process runs each made five warmup calls followed
by 100 calls per expression. The table shows the median of each run's mean.
Measurements used an Intel Core Ultra 7 265H, Linux x86-64, Rust/Cargo 1.100.0;
no CPU affinity was set. They are indicative microbenchmarks, not statistically
controlled throughput or end-to-end MCP comparisons. Cortex timings include
worker messaging, parsing and output formatting; dashu includes argument
construction and formatting but no parsing or messaging. The JIT, allocation,
OS scheduling, different output precision and symbolic simplification can
change the comparison. No performance acceptance decision should use these
numbers alone.

GNU `/usr/bin/time` reported whole-process peak RSS of **3,236–3,276 KiB**
for the standalone dashu probe and **172,604–175,612 KiB** for the Node
process with the Cortex worker, across those five runs. These are maximum RSS,
not idle RSS or PSS; they include runtime, warmup and all cases, and are not
memory for the math library alone. The dashu program omits the MCP service,
parser, limits and symbolic backend, so this is not a comparison of complete
replacement servers. No concurrent requests or long-running behavior were
measured. Use matched full servers and process-tree PSS before projecting
production RAM savings.

Next, prototype numerical expression evaluation with an explicit precision and
cancellation policy, compare to independent high-precision references and the
current fixtures, then benchmark equivalent end-to-end operations. Separately
decide whether symbolic operations justify a CAS dependency or a lazily started
Node worker, and measure its active and idle lifetime. No migration has been
implemented by this probe.

### Symbolic algebra: Rust candidates versus Cortex

**Recommendation:** prioritize [Symplex](https://github.com/cgorski/symplex)
for exact symbolic work. In a small probe it handled all six existing operation
categories and preserved exact large coefficients. It is pre-1.0, has known
coverage limitations, and has not been validated enough to replace Cortex.
Rule out MathCore 0.3.1's `f64`-based expression path for symbolic arithmetic:
the probe found an integer precision loss and a precedence mismatch. An
unsupported exact operation should return a clear failure or unresolved result,
not silently fall back to floating point.

Candidates and licensing, as checked for the tested releases:

| Candidate | Scope and tradeoffs |
| --- | --- |
| [Symplex 0.60.1](https://docs.rs/symplex/0.60.1/symplex/) | Pure-Rust CAS with arbitrary-precision rational expressions, simplification, expansion, polynomial factoring, solving, differentiation and integration. Crate metadata says `MIT OR Apache-2.0`; its manifest specifies Rust 1.93. Its README says it is pre-1.0 and APIs may change. The project publishes [known limitations](https://github.com/cgorski/symplex/blob/main/book/src/reference/known-limitations.md), including unevaluated integrals. Pin and audit dependencies before adoption. |
| [MathCore 0.3.1](https://docs.rs/mathcore/0.3.1/mathcore/) | **Ruled out for symbolic arithmetic through its tested expression path.** Its main `Expr::Number` and parser use `f64`, despite separate arbitrary-precision utilities, and the probe silently changed a large exact coefficient. The MIT-licensed library also exposes differentiation, integration, factor and solve entry points; several sampled operations remained unresolved. |
| [Symbolica](https://docs.rs/symbolica/latest/symbolica/) | A broader symbolic engine worth considering only after reviewing its [source-available license and runtime terms](https://github.com/symbolica-dev/symbolica/blob/main/License.md), including redistribution and use restrictions. It was not installed, executed or benchmarked for this assessment. |
| Existing Cortex worker | Preserves current behavior and is useful for a staged rollout. It keeps Node and its packages; lazy startup saves idle memory only before startup, and retaining the worker keeps its active footprint afterward. |

**Functional and accuracy probe.** A disposable Rust release program used
Symplex 0.60.1 and MathCore 0.3.1; the Node baseline called the repository's
`evaluate.ts` and Cortex worker with Compute Engine 0.224.0. Operations were
tested as strings, with `x` as variable. Symplex created a fresh context for
each call. Reference answers for the elementary cases were checked independently
with SymPy 1.14.0 and elementary identities; this is a small example set, not a
proof of general correctness. Expressions with equivalent formatting were
accepted as equivalent. The existing MCP adapter, not raw Cortex, was tested.

| Operation / input | Symplex | MathCore | Existing Cortex adapter |
| --- | --- | --- | --- |
| simplify `2*x+3*x` | `5*x` | returns unchanged sum | `5x` |
| expand `(x+1)^2` | `x^2+2*x+1` | no tested public entry point | `x^2+2x+1` |
| factor `x^2-1` | `(x-1)*(x+1)` | equivalent factors | equivalent factors |
| solve `x^2-9=0` | `3`, `-3` | `3`, `-3` | `3`, `-3` |
| differentiate `x^3` | `3*x^2` | equivalent | `3x^2` |
| integrate `x^2` | `x^3/3` | equivalent | `x^3/3` |
| differentiate `sin(x^2)` | `2*x*cos(x^2)` | equivalent | equivalent |
| integrate `x*exp(x)` | `x*exp(x)-exp(x)` | returns unevaluated integral | equivalent antiderivative |
| integrate `exp(-x^2)` | `sqrt(pi)*erf(x)/2` | returns unevaluated integral, with `(-x)^2` in its parsed tree | equivalent antiderivative |
| simplify `(x^2-1)/(x-1)` | `x+1` | unchanged quotient | `x+1` |
| simplify `9007199254740993*x` | preserves coefficient | changes coefficient to `9007199254740992` | preserves coefficient |
| solve identity `x-x=0` | reports infinite solutions | reports infinite solutions | returns an arbitrary-constant solution |

The coefficient difference is a wrong result for that exact input, not a
formatting difference. MathCore's parsed `-x^2` subtree treats the sign as
binding before exponentiation, unlike the current parser and conventional
interpretation used in this test. Symplex and Cortex both simplify the
rational expression to `x+1`; it is equivalent only where the original is
defined (`x != 1`). A production contract needs explicit decisions about
domains, assumptions, singularities, complete versus partial solution sets,
unevaluated results, and errors. The MCP wrapper must not report an unevaluated
integral or incomplete solve as a completed result. Derivative checking,
substitution of roots, integral differentiation and independent exact oracles
should cover more than this small sample.

#### Expanded Symplex exactness and domain checks

An additional disposable probe used Symplex **0.60.1**, Rust 1.100.0 and
the default `Context` with an undeclared-assumptions symbol `x`. Each named
case ran in a fresh process through `ctx.parse`, followed by the named API;
the test imposed an eight-second external timeout per process. None of the 31
named cases timed out. The current Cortex adapter was also checked for selected
domain cases. SymPy **1.14.0** provided independent exact polynomial identities,
roots and derivative checks; elementary counterexamples checked domain claims.
SymPy and Symplex can share mathematical conventions or bugs, so agreement is
evidence rather than proof.

The probe also generated **240 deterministic cases** and compared exact
expressions with SymPy: 40 each for simplify, cubic expansion, quadratic
factoring, polynomial differentiation, polynomial integration and quadratic
solving. Coefficients and roots were small signed rationals; the random seeds
were 736291 for the first four groups and 58291 for the last two. Factored and
expanded forms were checked by exact polynomial equivalence, antiderivatives by
differentiation, and roots as sets. All 240 agreed. These low-degree cases do
not establish correctness for general expressions, branch cuts, larger inputs
or symbolic coefficients.

| Check | Observed Symplex behavior | Implication |
| --- | --- | --- |
| Exact rationals and large integers | `1/3+1/6` became `1/2`; `9007199254740993*x+1/3*x` became `27021597764222980/3*x`. `(x+1/3)^3` and `1/2*x^2-1/2` expanded/factored to exact rational forms. | These samples retain exactness; they do not prove every conversion path does. |
| Root and logarithm branches | `sqrt(x^2)` and `ln(exp(x))` remained unchanged; `sqrt(-1)` became `I`. | Keeping the first two unevaluated avoids assuming a sign or real domain. `ln(exp(x)) = x` is false for general complex `x`; for `x=4i` the principal logarithm differs by `2πi`. The current Cortex adapter simplified it to `x`, and rejects `sqrt(-1)` in its input parser. The product needs an explicit real/complex policy. |
| Undefined inputs and lost domains | `0/0` parsed to `nan`, `1/0` to `zoo`; `x/x` had already become `1` at parse time. `exp(ln(x))` became `x`, and `(x^2-1)/(x-1)` simplified to `x+1`. | These forms lose original undefined points: respectively `x=0` or `x=1`. The current Cortex adapter rejects literal division by zero but also simplified `x/x` and the quotient. A wrapper cannot recover an erased domain solely from the simplified Symplex expression; retain and validate the original AST and domain constraints if the contract requires them. Detect non-finite results explicitly. |
| Finite and excluded roots | `x^2-2` returned `±sqrt(2)`; `x^2+1` returned `±I`; `x^3-x` returned `-1, 0, 1`. Solving `(x^2-1)/(x-1)=0` returned only `-1`, correctly excluding the pole. `1/x=0` and `1=0` returned `NoSolution`; `x-x=0` returned `InfiniteSolutions`. | Polynomial and rational examples agree with exact references. Distinguish no solutions, infinite solutions, complex roots and solver failure in the API. |
| Periodic and unknown solutions | Ordinary `solve(sin(x))` returned `0, π`, omitting, for example, `2π`. The current Cortex adapter returned the same two. Symplex `solve_general` returned the two integer-parameter families, and `solve_as_set` returned `{nπ : n ∈ integers}`. For `x-cos(x)`, `solve_as_set` returned a `ConditionSet`, not a complete list. | Do not describe the ordinary `solve` list as complete. Evaluate the set/family APIs and expose or clearly label incomplete and conditional results; the current `solutions` string array cannot by itself express all these cases unambiguously. |
| Derivatives and integrals | `d(x^x)/dx` returned `x^x*(ln(x)+1)`; `integrate(1/x)` returned `ln(abs(x))`, and `integrate(1/(x^2+1))` returned `atan(x)`. `integrate(sin(x^2))` returned a Fresnel expression whose derivative SymPy confirmed for real `x`. | Results need their domains and branch conventions. `ln(abs(x))` is a real antiderivative on intervals excluding zero, not a general complex analytic antiderivative. The derivative of `abs(x)` returned `sign(x)`; `abs(x)` is not differentiable at zero even if a sign function has a value there. |
| Unresolved work and parsing | `integrate(sin(x)/ln(x))` returned an unevaluated `Integral`; malformed `x+` returned a parse error. `-x^2` retained the intended leading-minus interpretation. | Detect unresolved nodes instead of treating every returned expression as success. Parser and output-tree contracts still need an adapter audit. |
| Modest expression growth | Expanding `(x+1)^100` completed within the external timeout and rendered 2,914 characters. | This single case does not establish a bound on time, memory, or output growth. Enforce limits and test cancellation in an isolated worker before exposing arbitrary expressions. |

**Decision after the expanded probe:** Symplex remains the preferred candidate
for exact symbolic arithmetic, but is **not ready for direct substitution**.
Its richer set-valued solver improves what could be offered, while its eager
simplification means exact coefficients alone cannot preserve domains. Before
integration, define real versus complex behavior, preserve original input
constraints, choose how to represent solution families and unresolved work,
and exercise these requirements in independent correctness tests. No general
timeout, memory bound, or completeness guarantee was established by this
probe.

**Runtime and memory.** On the same Linux x86-64 / Intel Core Ultra 7 265H
and Rust 1.100.0 environment as the numerical probe, five sequential process
runs used three warmups and 30 calls per case. The following are the median of
per-run mean times, in microseconds. The standalone Rust programs include
parsing and result formatting; Symplex also creates a fresh context per call.
Cortex includes its existing parser, worker messaging and output formatting,
but no MCP or HTTP transport. Formatting differs (MathCore uses debug output),
so these are screening measurements, not matched end-to-end benchmarks.

| Case | Symplex µs | MathCore µs | Cortex µs |
| --- | ---: | ---: | ---: |
| simplify `2*x+3*x` | 56 | 0.8, unchanged | 1,308 |
| expand `(x+1)^2` | 6.3 | not measured | 910 |
| factor `x^2-1` | 10 | 1.3 | 1,354 |
| solve `x^2-9` | 8.2 | 1.0 | 1,000 |
| differentiate `sin(x^2)` | 259 | 1.1 | 1,293 |
| integrate `x*exp(x)` | 43 | 0.7, unevaluated | 2,177 |
| integrate `exp(-x^2)` | 78 | 0.8, unevaluated | 1,725 |

GNU `/usr/bin/time` reported whole-process peak RSS ranges of **10,856–11,008
KiB for Symplex**, **2,996–3,192 KiB for MathCore**, and **204,640–207,452
KiB for Node with its Cortex worker**, across the five runs. This counts the
Node worker thread in the Node process. Peak RSS includes startup, warmup and
the entire case set; it is not PSS, idle memory, or library-only allocation.
The Rust probes omit the HTTP/MCP server, request queue, hard timeout process
and other calculator features, and MathCore performs less work in some cases.
Do not treat these as complete-server savings or apples-to-apples speed ratios.
The release probe binaries were approximately 15 MiB for Symplex and 715 KiB
for MathCore; these are linked, unstripped probe artifacts, not deployed binary
sizes. Symplex's release compilation was noticeably resource-intensive on this
machine; no controlled clean-build time or build-memory benchmark was made.

Before a migration decision, build a representative symbolic corpus spanning
the current fixtures and desired improvements; verify exact integers and
rationals are preserved throughout the interface, and verify outcomes against
independent references and numerical substitutions where applicable. Include
domain/branch cases, unsupported integrals, incomplete and infinite solutions,
large coefficients, output growth and adversarial inputs. Test bounded work,
cancellation and recovery: some Symplex operations have internal budgets, but
the probe did not establish a general interrupt or memory limit. A restartable
child process remains an option for a hard timeout. Then compare full servers,
including idle/active process-tree PSS and concurrency. The prototype was
temporary; no migration has been implemented.

## Web Tools: `dom_smoothie` and `htmd` probe

**Recommendation:** continue evaluating `dom_smoothie` plus `htmd` as a
two-stage extraction candidate. The default combination produced the same
Markdown as the current pipeline for the sampled synthetic articles, and its
standalone probe used substantially less time and peak RSS. It is **not a
replacement yet**: focused cases exposed missing cleanup, unsafe link output,
lost code and task formatting, and missing metadata fallback. The probe did not
implement the custom Rust rules, so these differences identify work to do, not
necessarily limitations that cannot be fixed in the crates.

The disposable probe used `dom_smoothie` **0.20.0** (MIT) and `htmd` **0.8.0**
(Apache-2.0), release-built with Cargo/Rust 1.100.0 on Linux. For each decoded
HTML input, it called Readability with the document URL, passed the extracted
HTML to default `htmd`, and rendered Markdown. If extraction returned an error,
it used the raw HTML as a simple fallback; none of these fixtures took that
fallback. It had **no custom cleanup, link discovery, URL policy, metadata
fallback, or custom Markdown handlers**. This deliberately minimal candidate
must not be deployed as a public page reader. In particular, outputting a
blocked destination is a behavioral and security regression, even though this
probe performed no fetches.

The baseline called the repository's actual `pages.ts::extract`, with Node
26.14.0 and packages installed from the checked-in lockfile. Both programs
received identical already-decoded UTF-8 bytes and the URL
`https://docs.test/guide`; no network, encoding sniffing, MCP transport or
search/research logic was exercised. The corpus contained 12 focused small
fixtures adapted from `pages.test.ts` and `markdown.test.ts`, one synthetic
article with title, byline and publication date, and two longer synthetic
articles. This is a targeted local sample, not the full fixture suite or a
representative web corpus. The baseline uses its real cleanup and custom
Turndown rules; the proposed pipeline uses default crate behavior.

| Fixture | Observation |
| --- | --- |
| Synthetic titled article | Both selected the same article text and returned the same title, author and publication date. Both excluded the sample navigation and footer. |
| Synthetic 112,258- and 706,858-byte articles | Markdown text matched byte-for-byte, including the rewritten article links. The Rust probe did not collect the separate link list. |
| Relative links and base URL | Both resolved the normal cross-origin `<base>` case in the sample. The candidate left a same-document anchor as `#start`, where the current reader emitted an absolute URL. An empty extracted title remained empty instead of falling back to `docs.test`. |
| Blocked base URL | With `<base href="http://localhost/">`, the current reader removed the unsafe destination; the candidate produced a Markdown link to `http://localhost/api`. This candidate also does not implement the socket-level DNS and redirect checks required for fetching. |
| Hidden content and form controls | The sample's `aria-hidden="TRUE"`, `content-visibility:hidden` and `visibility:collapse` content appeared in the candidate output; the current reader excluded it. A hidden document body produced text in the candidate but an unreadable-page error in the baseline. The candidate also retained text from a form that the current reader removes. |
| Task lists and tables | Checkbox states were lost in the candidate; the baseline emitted checked and unchecked task markers. Both emitted a Markdown table with an escaped literal pipe; spacing and line-break rendering differed. |
| Code and links in examples | The candidate retained a safe four-backtick fence in the nested-fence sample but lost the `markdown` language hint. In a separate sample it rendered links from preformatted and deleted content as ordinary links; the baseline kept its code/deletion formatting and excluded those links from subpage discovery. |
| Other formatting | The candidate rendered `2³` and `H₂O` as `23` and `H2O`, and renumbered reversed/discontinuous ordered lists. Entity and link escaping also differed. These can affect meaning, not merely appearance. |

Across all 15 fixtures, **four** Markdown outputs were byte-identical: the
normal base-link case and the three synthetic articles. One additional case
was an error in the baseline but produced text in the candidate. A difference
in bytes alone is not a quality failure, and matching bytes on synthetic pages
is not evidence of equivalent extraction quality across the web. Attribution
to Readability versus Markdown conversion has not been isolated; a regression
may arise in either stage or in the absent adapter rules. The candidate also
did not return the baseline's same-origin links or labels, so those results
could not be compared.

### Runtime and peak RSS

On an Intel Core Ultra 7 265H, Linux x86-64, three sequential fresh-process
runs per fixture and implementation performed one warmup extraction followed
by three measured extractions. Each time is the median of the three per-run
means. HTML was loaded before the timer; output JSON serialization was outside
the timer. GNU `/usr/bin/time` measured whole-process peak RSS across startup,
warmup, measured work and output. No CPU affinity was set.

| Synthetic HTML | Default Rust pipeline: median per extraction | Existing Node pipeline: median per extraction | Rust peak RSS range | Node peak RSS range |
| --- | ---: | ---: | ---: | ---: |
| 112,258 bytes, 400 paragraphs | 2.62 ms | 53.74 ms | 6,184–6,288 KiB | 222,844–225,532 KiB |
| 706,858 bytes, 2,500 paragraphs | 15.46 ms | 285.94 ms | 12,324–12,480 KiB | 372,508–384,372 KiB |

These are **not equivalent complete implementations**: the Node reader also
does cleanup, URL validation and rewriting, link/label collection, custom
Markdown conversion and other work omitted by the Rust probe. The repeated
single-process Node peak includes allocations from all four extractions and
garbage-collector behavior; neither measurement is idle RSS, PSS or
per-document incremental memory. Both programs include their respective
runtime and libraries. There was no concurrency, browser, HTTP, decoding,
database or model workload, and the pages are repetitive synthetic inputs. The
numbers support building a fuller candidate, not claiming these savings for a
finished server.

The follow-up below tests a subset of cleanup and formatting rules. Further
work needs the complete link and metadata policy, HTML node and response limits,
and the current fallback. Compare a larger checked-in fixture corpus and varied
real-page snapshots at each stage, including downstream Markdown parsing,
citations and subpage discovery. Then measure matched features with fresh and
concurrent documents, separate extraction/serialization costs, and process-tree
PSS and peak RSS. No migration has been implemented by these probes.

### Follow-up: custom cleanup, links and Markdown handlers

**Result:** a disposable custom adapter addressed several observed gaps, and
remained substantially smaller in the same synthetic extraction benchmark.
It also introduced or retained correctness gaps on additional cases. This
demonstrates that the crate APIs can support important pieces of the pipeline;
it does **not** establish a complete, secure or production-ready replacement.

The follow-up used the same `dom_smoothie` 0.20.0 / `htmd` 0.8.0 and Node
baseline as above. The Rust probe added `dom_query` mutation, `url` 2.5.9 and
`ipnet` 2.12.3. It removed selected noise, hidden elements and forms; normalized
and checked links; collected a limited same-origin link list; restored a title
fallback; and used `htmd` handlers for checkbox markers, super/subscripts and
code fences. It used a **probe-only** 500-character heuristic to choose between
Readability and a cleaned document subtree; this is not the current reader's
fallback rule. Its inline-style check was a deliberately simple string check,
not a CSS parser. Its link handling did not collect link labels. Results below
describe this adapter rather than the crates in isolation.

The first 15 fixtures were the same as the prior probe; four more checked a
matrix of literal URLs, a CSS string containing `display:none`, a superscript
citation link, and code-language classes on both `pre` and `code`. Across the
19 cases, **13 readable Markdown strings matched byte-for-byte**, one produced
the same unreadable-page error, and five differed. The separate link lists
matched on all 18 readable cases in this small sample; the one error case had no
list in either result. Link labels and downstream citation equivalence were not
measured. As before, byte equality is not a complete extraction-quality metric.

| Area | Follow-up observation |
| --- | --- |
| Cleanup | The original hidden sections, hidden body, and form/task-list examples now matched the baseline. In the new CSS-string case, the probe incorrectly removed visible text because it found `display:none` inside a CSS string value. Correct CSS declaration parsing and case/whitespace handling remain necessary. |
| Links | The original localhost base and fragment examples matched the baseline. A 12-link syntactic matrix matched for loopback, private IPv4, IPv6 loopback, mapped IPv6 loopback, link-local, credentials, non-default port, localhost, a literal tab, public IPv4, a public hostname and a percent-encoded tab. These are output checks only; no request was made. |
| Formatting | The sample task states, superscript/subscript text, superscript citation link, and both tested code-language locations matched. The nested-backtick fence also matched. The candidate still lost deletion formatting, renumbered exceptional ordered lists, and emitted a differently spaced table. A matching link-discovery list did not prevent the deleted link from appearing as an ordinary link in rendered Markdown. |
| Entity handling | The candidate's entity escaping differed. When the two outputs were reparsed with the existing `marked` version, the candidate left literal `&copy;` and `&#65;` references in URL/title/image attributes where the baseline preserved them as literal entity text. This is a downstream semantic difference and needs a dedicated escaping rule plus round-trip tests. |
| Article sample | Both longer synthetic articles still produced identical Markdown and same-origin link lists. This does not test diverse real sites, malformed documents, article-scoring differences or selection quality. |

The URL checks above only validate a subset of serialized URL and literal-IP
rules. They do **not** reproduce all of `ipaddr.js`'s classifications or test
DNS answers, mixed public/private addresses, proxies, pooling, redirects,
retries, TLS hostname verification, or binding a checked address to the socket.
Those properties must be implemented and tested in the network connector; a
separate lookup followed by a normal client request is insufficient. The
prototype also lacks the current byte and element limits, labels, full
metadata/fallback behavior, complete CSS parsing, ordered-list and table
normalization, Markdown tokenization and citation validation.

For the same two long synthetic fixtures, three fresh-process runs each used
one warmup and three timed extractions. Values are the median of the per-run
means; GNU `/usr/bin/time` recorded process peak RSS over startup, all four
extractions and JSON output. Both programs loaded the HTML before the timer.

| HTML fixture | Custom Rust: median time | Existing Node: median time | Custom Rust peak RSS range | Node peak RSS range |
| --- | ---: | ---: | ---: | ---: |
| 112,258 bytes, 400 paragraphs | 2.99 ms | 54.36 ms | 6,452–6,612 KiB | 223,540–223,832 KiB |
| 706,858 bytes, 2,500 paragraphs | 17.86 ms | 280.61 ms | 14,280–14,408 KiB | 382,648–390,700 KiB |

The custom probe now does more cleanup and link processing than the original
default probe, but the implementations still do different work: Rust omits the
features listed above and uses a different fallback heuristic. Node performs
its real cleanup, URL handling and label collection. Peak RSS includes all
iterations and runtime overhead; it is not incremental document RAM or PSS.
The samples are repetitive, sequential and single-process, with no network or
MCP server. These results warrant a fuller prototype and matched concurrent
measurements, not a production savings claim. No repository implementation was
changed.

### Web search: RustXNG and Exa

**Result:** a temporary local RustXNG server worked as the Rust Web Tools
server's search backend in a small live test. RustXNG is a metasearch engine:
it queries configured external sources and combines their results; it does not
maintain a web-scale index. Its SearXNG-compatible JSON endpoint can be used as
`SEARXNG_URL`, but this requires a separate running process. No RustXNG instance
was installed or configured as a persistent provider by the test. [RustXNG](https://github.com/RustXNG/RustXNG/tree/v1.1.0)

Exa is a different search service. Exa says it operates its own crawler and
independent index; its hosted MCP exposes Exa's service, not a SearXNG JSON
endpoint. Exa's internal implementation cannot be fully verified from public
documentation, but there is no evidence here that Exa uses RustXNG. Conversely,
RustXNG offers Exa as an optional, billed provider in its `full` profile; that
provider was not used in the test. [Exa on its index](https://exa.ai/blog/exa-3),
[RustXNG profiles](https://github.com/RustXNG/RustXNG/tree/v1.1.0#profiles).

RustXNG v1.1.0's default `standard` profile includes keyless sources such as
Mwmbl, Wiby, Wikipedia, GitHub, arXiv and MDN. It sends queries to its enabled
external providers. It has a DuckDuckGo adapter, but DuckDuckGo is disabled in
both the default and `full` profiles: the project reports CAPTCHAs, access
denials or HTTP 429 responses in its tests. The successful test below does not
establish that DuckDuckGo works. Provider coverage, terms and availability vary.
[v1.1.0 settings](https://github.com/RustXNG/RustXNG/blob/v1.1.0/settings.toml),
[full-profile settings](https://github.com/RustXNG/RustXNG/blob/v1.1.0/settings.full.toml).

On 20 December 2026, the official Linux x86-64 v1.1.0 release binary was
downloaded into a temporary build-artifact directory and checked against its
published checksum. It was started on loopback with the standard profile, pinned
to one low-priority CPU core. One direct `rust programming language` JSON query
returned 109 results in 1.99 seconds. A separate `web_search` call through the
native Web Tools MCP returned five Tokio documentation results in 1.85 seconds.
The RustXNG process used 15,916 KiB RSS and 13,351 KiB PSS idle; after the two
queries it reported 21,856 KiB peak RSS and 18,977 KiB PSS. The server was
stopped afterward.

These are two single-query observations, not a relevance, availability,
throughput or production-memory benchmark. The memory figures are for the
RustXNG process alone, not the combined MCP and extraction-worker process tree;
the reported PSS after the queries is a snapshot, not peak PSS. Default sources
are not a substitute for a broad search index, and the sample does not establish
coverage comparable to Exa, Google or DuckDuckGo. A representative query corpus,
provider terms and operating costs, failure modes, and combined memory must be
evaluated before selecting RustXNG as a deployment backend.

### Web search: DuckDuckGo Lite

**Result:** direct DuckDuckGo Lite requests from Rust worked for two sampled
queries, but the tested [`duckduckgo` 0.3.5](https://crates.io/crates/duckduckgo/0.3.5)
Lite backend is not ready to replace the current search provider. Its live
results lacked snippets, a subsequent query returned an unexplained empty
success, and controlled fixtures exposed parsing and error-classification gaps.
The probe is too small to characterize DuckDuckGo's general search quality,
availability or rate limits. DuckDuckGo Lite is an HTML interface, not a
documented stable full-results API; [SearXNG's integration documentation](https://docs.searxng.org/dev/engines/online/duckduckgo.html)
notes that its interface can change and encounter bot detection. Verify
DuckDuckGo's applicable terms for the intended use before adoption.

The disposable probe used the MIT-licensed `duckduckgo` crate with its empty
default feature set, Rust 1.100.0 and Node-independent native Rust; each live
search used a fresh process, a descriptive user agent, worldwide region and a
15-second outer deadline. The queries were from the historical
`mcps/web-tools/eval/tasks.ts` documentation group. On 19 December 2026, two
queries returned ten results each, followed by one empty result; the run stopped
there without retrying. No SearXNG endpoint was configured, so **there is no
matched current-provider baseline**.

| Query | Live observation | Elapsed | Peak process RSS |
| --- | --- | ---: | ---: |
| `SQLite EXPLAIN QUERY PLAN SCAN SEARCH` | 10 links; the official SQLite query-plan page ranked first; all snippets empty | 999 ms | 9,332 KiB |
| `Node.js test runner run matching test names` | 10 links; Node's test-runner documentation ranked first; all snippets empty | 722 ms | 9,872 KiB |
| `Rust Iterator collect Result Vec errors` | empty result list returned as success | 139 ms | 9,580 KiB |

The first two top links are relevant by inspection, but no pages were fetched or
independently graded and the remaining ranking was not reviewed. Empty snippets
make the current snippet-only `web_search` substantially less useful. The third
response's raw HTTP status and body were not captured; it could reflect no
results, a challenge, a changed page or another condition, and does **not** by
itself establish blocking or its cause. Three one-shot process measurements
include startup, client setup, network and parsing. Peak RSS is not idle memory,
PSS, incremental per-query memory, or the memory of a complete MCP server.
They are not a latency or RAM comparison with SearXNG or another provider.

**Controlled parser tests.** To exercise the actual crate without further live
requests, a temporary local copy changed only the Lite endpoint URL to a loopback
test server. This was test scaffolding, not a repository change or a proposed
deployment. A synthetic Lite-style HTML response placed a result title and its
snippet in consecutive table rows, plus a separate navigation link. The crate
returned the title with an empty snippet, left its protocol-relative DuckDuckGo
redirect wrapper unchanged, and also returned the navigation link as a result.
The implementation searches for a snippet inside the same row as an arbitrary
anchor; it does not associate separate rows, restrict anchors to result links,
or unwrap destinations. This is a controlled example, not proof that every
live response has the same layout. In the two successful live calls all 20
returned snippets were empty; the live links themselves were absolute final
URLs.

A synthetic HTTP 202 challenge page and a legitimate-looking empty 200 page
both returned `Ok([])`, so the API alone did not distinguish those cases. A
429 returned an error, but its formatted error contained the full request URL
and query; public errors must not leak user queries. A 3 MiB HTML response was
accepted and read successfully in a local test, whereas the current provider
path caps decoded responses at 2 MiB. The crate's Lite method reads the body as
a string before parsing; an adapter must apply a streaming body bound rather
than assume the current limit is inherited. The local 3 MiB case reached
13,896 KiB peak RSS, including the test process and parsing, not the mock
server. No general memory limit or cancellation guarantee was established.

Before considering this backend, test result/link association on a varied,
legally usable fixture corpus; detect challenge, throttle and schema-change
responses; normalize and validate final URLs; preserve snippets and source
metadata; and implement bounded reads, deadlines, cancellation and safe error
messages. Respect access restrictions rather than attempting to bypass them.
Then run the existing 36-task evaluation and a matched SearXNG baseline with
human relevance review, controlled settings and repeated observations; measure
the complete server's PSS/RSS and concurrency separately. If the interface is
used at all, treat it as best-effort until those checks and the usage terms are
resolved. No migration was implemented.

## Measuring the RAM objective

Removing Node, V8, WASM and DOM overhead may lower memory use, but neither a
specific reduction nor the ranking of the servers has been measured. Web Tools
is a promising candidate because it builds a DOM, clones it for Readability
and converts the result; large documents and concurrent reads can increase the
peak. Native Z3 removes the WASM wrapper, but Z3 itself can still use substantial
memory on difficult problems. Exact arithmetic can grow with input magnitude.
A retained on-demand Node worker saves memory only while it is absent; measure
its startup and active footprint as part of the whole service.

Before choosing priorities, measure the existing and candidate servers on the
same machine, with the same fixtures, concurrency and warmed or cold state.
Record idle after startup, first and repeated requests, peak during work, and
post-request steady state. Include calculator exact and advanced calls; logic
startup and representative easy and difficult solves; and Web Tools small and
near-limit pages, concurrent reads and retained research jobs. Report latency
alongside memory and verify comparable outputs. On Linux, record process-tree
RSS and preferably proportional set size (PSS), including child workers, so
shared library pages are not double-counted. Note allocator behavior, build mode,
platform, sample method and whether workers remain alive. Keep peak and idle
measurements separate; do not infer them from binary size or npm package size.

## Compatibility and rollout gates

1. Capture discovery and calls from the current servers as fixtures: full tool
   names/descriptions, Draft 7 schemas, text and structured content, error flags
   and codes, defaults and environment configuration. Test stdio and HTTP from
   both the existing JS client and Zero chat, including origin/host/token checks,
   2025-era sessions and cancellation, and progress on long research jobs.
   Check supported protocol versions against the exact `rmcp` release selected;
   do not assume the latest SDK preserves every older transport behavior.
2. Port Logic first. Differential-test the existing real-solver suites and
   independent truth tables, schedules, SMT-LIB rejection, unsat cores and
   timeouts. Models and cores can have multiple valid answers: verify semantics
   and required output shape, while explicitly reviewing any textual changes.
   Exercise queue saturation, worker crash, cancellation and restart.
3. Prototype `fend-core` for Calculator against the chosen interface and the
   existing tests, plus bounded differential cases and independent numerical
   references. Evaluate advanced and symbolic operations separately: precision,
   transcendental functions, equations, symbolic forms, units, errors,
   timeouts and formatting. Decide which differences improve the product and
   whether another engine or the existing worker is needed.
4. Split Web Tools by boundary: service and SQLite/jobs; controlled fetching;
   document extraction; then search, citations, synthesis and research. Run
   the existing fixture suites and eval corpus against both implementations.
   Include malformed HTML, encodings, tables, hidden content, code and deleted
   links; check observable text, discovered links, metadata and citations.
   Compare outputs and research quality, not just successful HTTP responses.
5. Use deterministic local DNS/HTTP fixtures to test loopback/private and mapped
   addresses, mixed DNS results, rebinding, redirects, TLS hostname verification,
   proxy behavior, decompression limits, retry budget and cancellation. Verify
   job restart and SQLite recovery separately. Keep the current server available
   for rollback until these tests and browser interoperability pass.

Apart from the limited `fend-core`, `dashu-float`, symbolic, HTML and Lite probes described above,
the candidates have not been validated in a Rust prototype for this assessment. Performance,
compatibility and binary-size claims require
measurements on the intended platforms; output differences and supply-chain
tradeoffs require an explicit decision before switching defaults.
