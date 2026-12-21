# Zero Calculator

This Rust MCP server provides exact arithmetic, selected symbolic operations,
unit conversion and explicitly approximate scientific calculations. It
replaces the former TypeScript calculator; its supported symbolic and unit
coverage differs from Cortex as described below.

The stdio MCP server exposes `calculate` for exact rational arithmetic,
including roots, rational powers, rounding, integer and bit operations,
statistics, base conversion and exact unit conversion. Decimal and scientific literals are parsed
without floating point. Results include a reduced fraction and, for terminating
fractions, an exact decimal. Requests and arithmetic are bounded. One
calculation at a time runs on a blocking worker, with at most eight waiting
requests across the process; additional requests return a busy error.
Cancellation removes a waiting request, while a calculation already running
retains its slot until it finishes.
Errors include structured `code`, `message` and `hint` fields.
The MCP tool's [input schema](schemas/calculate.schema.json) and
[success output schema](schemas/calculate.output.schema.json) are embedded in
the binary and returned by tool discovery. Error responses use the structured
error fields rather than the success output schema.
Expression length is additionally limited to 2,048 UTF-16 code units to match
the existing TypeScript server; JSON Schema's `maxLength` counts Unicode code
points, so the server can reject an otherwise schema-valid non-BMP string.

Stdio bounds incoming frames to 1 MiB and active requests and notifications to
16. It remaps request IDs internally so a cancelled ID can be reused without
an older response being mistaken for the new one. If admission or stdout stays
blocked for 30 seconds the session closes. At saturation, a held frame can
delay later cancellation notifications until capacity is available. Frames
containing JSON numbers outside the parser's representable range close the
session without an uncorrelated reply.

`simplify`, `expand`, `differentiate` and `integrate` accept a deliberately restricted
univariate polynomial grammar with rational coefficients and a maximum degree
of 64. Division is allowed only by a nonzero constant; negative powers and
variable-to-zero powers are rejected to avoid dropping domain restrictions.
Integration returns an antiderivative with `+ C`. The variable defaults to `x`
and can be a single lowercase letter except `e`. Unsupported expressions
return errors. This is not a general-purpose computer algebra system.

`factor` supports common variable powers, differences of rational squares,
perfect-square trinomials and sums or differences of rational cubes; other forms return an error. Differentiation and
integration additionally support a single `sin`, `cos` or `exp` of an affine
rational argument. Other elementary combinations return an error.
`simplify` also handles a standalone `sqrt` or `root` of an exact rational,
retaining an irrational result as a symbolic root rather than approximating it.

`convert` uses exact rational scales and offsets for supported length, mass,
time, temperature, volume and selected derived units. Unit products, quotients
and powers are supported; affine Celsius and Fahrenheit units must stand alone.
Unknown, incompatible or unsupported units return errors.

`approximate` is opt-in and returns `exact: false`, a requested precision of
1–100 significant digits, and text prefixed with `≈`. Decimal rounding uses
nearest, ties to even. Rational-only results are rounded directly from their
integer numerator and denominator. Other results use arbitrary-precision
arithmetic, fold rational subexpressions exactly, check results at two working
precisions, and rejects some numerically unstable cancellations. Agreement is a
stability check, not a proof of correctly rounded results. Exact and symbolic
operations never silently fall back to approximate arithmetic.

`solve` accepts linear and quadratic equations over the same restricted rational polynomial
grammar, with an omitted right-hand side treated as zero. It distinguishes a
set of exact rational solutions, no solutions and identities with infinitely
many solutions. Each side must independently have degree at most two.
Irrational real roots are returned as exact `sqrt` expressions. Complex roots
and domain-restricted expressions are rejected explicitly rather than approximated.

General symbolic simplification and factoring, higher-degree solving, broader
nonpolynomial calculus, additional units and full error compatibility remain
unimplemented. Cancellation cannot forcibly stop a calculation already running
on the worker.

From the repository root, build and test using the native-CPU configuration:

```sh
cargo --config mcps/.cargo/config.toml test --manifest-path mcps/calculator/Cargo.toml
cargo --config mcps/.cargo/config.toml test --manifest-path mcps/calculator/Cargo.toml --features http
cargo --config mcps/.cargo/config.toml build --release --manifest-path mcps/calculator/Cargo.toml
```

The exact-arithmetic differential tests use checked-in reference fixtures
captured from the former TypeScript server and do not require Node.js. Run the
resulting `mcps/calculator/target/release/zero-calculator` binary without
arguments for stdio. An optional Node MCP SDK compatibility check uses the
Web Tools test client: run `npm ci --prefix mcps/web-tools` once, then
`node mcps/calculator/tests/sdk.mjs`.

HTTP is an optional Cargo feature, disabled by default. Build it from the
repository root with:

```sh
cargo --config mcps/.cargo/config.toml build --release --features http --manifest-path mcps/calculator/Cargo.toml
```

Start the binary with `--http`. The listener binds
to `127.0.0.1`; `CALCULATOR_PORT` defaults to `3101`, `CALCULATOR_ORIGIN`
defaults to `http://127.0.0.1:8080`, and `CALCULATOR_TOKEN` optionally sets a
bearer token. Requests are limited to 64 KiB, and host and origin are checked.
HTTP accepts at most 64 initialized sessions, 64 TCP connections, 32 active SSE
streams, and 32 POST requests being read or processed at a time. First request
headers and each POST body must arrive within five seconds. An idle keep-alive
connection occupies one of the connection slots; later request headers do not
have a separate deadline.
Stdio remains the default even in a build with HTTP enabled.

For Zero chat, build with `--features http`, run
`mcps/calculator/target/release/zero-calculator --http`, and start `zero serve`
with `--mcp-origin http://127.0.0.1:3101`. Enable MCP in chat settings and add
the server at `http://127.0.0.1:3101/mcp`. Set `CALCULATOR_TOKEN` and supply
the same bearer token in the chat server settings when authentication is needed.

See [the memory comparison](benchmarks/RESULTS.md) for a limited comparison
against the TypeScript stdio server.
