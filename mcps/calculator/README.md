# Zero Calculator

The `calculate` MCP tool evaluates arithmetic locally. It parses numeric literals
directly into ratios of Node.js `BigInt` values and reduces each intermediate
fraction. Decimal inputs, division and large integer calculations stay exact.

## Use it with Zero chat

Use Node.js 26.13 or later in the 26.x series. Node runs the TypeScript files directly.

```sh
cd mcps/calculator
npm ci
npm start
```

1. Add `--mcp-origin http://127.0.0.1:3101` to your existing `zero serve` command.
2. Open Zero chat at `http://127.0.0.1:8080` and turn on **Enable MCP** in **Settings**.
3. In **MCP → Add New Server**, enter **Calculator** and `http://127.0.0.1:3101/mcp`.
4. Select `calculate` in **+ → Tools**. Try asking the model to calculate
   `1/3 + 1/7`. Review the expression and choose **Allow once** to run it.

The HTTP server listens on the browser's computer at `127.0.0.1`. Set
`CALCULATOR_PORT` to change the port and update both URLs above. If you use
a different chat origin, set `CALCULATOR_ORIGIN` to its exact origin, such as
`http://localhost:8080`, without a trailing slash. Set `CALCULATOR_TOKEN`
to require a bearer token and enter the same token in the chat MCP settings.

For a stdio client, use `node` as the command and pass the absolute path to
`mcps/calculator/main.ts` followed by `--stdio`. This mode ignores the HTTP
settings and opens no listening socket. For runtime-only installs use
`npm ci --omit=dev`.

## Using the calculate tool

Pass `{"expression":"1+2"}` to get the text `3`. With no `operation`, the tool
returns exact arithmetic. Structured content contains two strings, `result`
and `fraction`. They preserve large integers even in JSON clients.

| Expression | Result | Fraction |
| --- | --- | --- |
| `0.1 + 0.2` | `0.3` | `3/10` |
| `1/3 + 1/7` | `10/21` | `10/21` |
| `10^900 + 1 - 10^900` | `1` | `1` |
| `sqrt(4/9)` | `2/3` | `2/3` |
| `250 * (1 + 7.5%)` | `268.75` | `1075/4` |
| `round(1/3, 2)` | `0.33` | `33/100` |
| `variance(1,2,3)` | `2/3` | `2/3` |

### Operations

Use the same tool for every operation. Each row gives a complete set of arguments.

| Arguments | Example result |
| --- | --- |
| `{"expression":"sqrt(2)","operation":"approximate","precision":8}` | ≈ 1.4142136 |
| `{"expression":"sin(30)","operation":"approximate","angleUnit":"degrees"}` | ≈ 0.5 |
| `{"expression":"72","operation":"convert","fromUnit":"km/h","toUnit":"m/s"}` | 20 m/s |
| `{"expression":"2^64-1","operation":"base","toBase":16}` | FFFFFFFFFFFFFFFF |
| `{"expression":"FF","operation":"base","fromBase":16,"toBase":10}` | 255 |
| `{"expression":"2*x+3*x","operation":"simplify"}` | 5x |
| `{"expression":"(x+1)^2","operation":"expand"}` | x² + 2x + 1 |
| `{"expression":"x^2-1","operation":"factor"}` | (x − 1)(x + 1) |
| `{"expression":"y^2=9","operation":"solve","variable":"y"}` | y = 3 or y = −3 |
| `{"expression":"x^3","operation":"differentiate"}` | 3x² |
| `{"expression":"x^2","operation":"integrate"}` | x³/3 |

### Exact operations

- Use explicit multiplication, parentheses, `+`, `-`, `*`, `/` and right-associative
  powers `^` or `**`. A postfix `%` divides by 100. Scientific notation such as
  `1.25e-3` is supported. Use `sqrt(x)` or `root(x,n)` for rational roots.
- Use `abs`, `floor`, `ceil`, `min`, `max`, `sum`, `avg` (or `mean`), `median`
  and `mod(x,y)` with rational inputs. The remainder takes the dividend's sign.
  `round(x,places)` accepts 0 to 50 decimal places, defaults to 0 and rounds
  ties away from zero.
- `variance` and `stdev` use the population denominator. `sampleVariance` and
  `sampleStdev` divide by n − 1 and need at least two observations.
- Integer functions include `gcd`, `lcm`, `factorial(n)`, `choose(n,k)`,
  `bitAnd`, `bitOr`, `bitXor`, `bitNot`, `shl` and `shr`. Bitwise operations
  use signed BigInts with arithmetic right shift. `idiv(x,y)` or `x//y`
  truncates toward zero.
- For `base`, specify `toBase` from 2 through 36. Omit `fromBase` to evaluate
  an integer expression. Supplying `fromBase` selects signed digits in that
  radix without a prefix. The response includes the output `base`.

### Cortex operations

The first advanced call starts a reusable worker with Cortex Compute Engine.
The restricted parser builds MathJSON from allowed operations and evaluates
rational subexpressions with BigInt first. It accepts no JavaScript or assignments.

- An irrational root or standard deviation raises an error in exact mode.
  Use `simplify` to keep a symbolic result such as `sqrt(2)`, or `approximate`
  to request a real decimal. The latter always returns `exact: false` and
  `precision`, with an ≈ prefix in the text response. Precision is 1–100
  significant digits, default 30. Cortex uses 120 working digits. This is a
  display target, not a guarantee of accuracy after cancellation.
- Scientific functions include `sin`, `cos`, `tan`, `asin`, `acos`, `atan`,
  `ln`, `exp`, `log2`, `log10` and `log(x,base)`. One-argument `log` uses base
  10. Constants include `pi`, `π` and `e`. Angles default to radians.
  `angleUnit` applies to trig inputs and inverse trig outputs in `approximate`.
- Algebra uses single lowercase variables except `e`. For `solve`,
  `differentiate` and `integrate`, the variable defaults to `x`. Supply a
  single equation or an expression equal to zero for `solve`. Its response
  includes `solutions`. A solver error does not prove that no solution exists.
  `integrate` returns an antiderivative without a constant of integration.
- For `convert`, use an exact value expression and case-sensitive unit names.
  Examples include `in`, `cm`, `degF`, `degC`, `m^2` and `km/h`. Cortex can
  use floating-point conversion factors. Inexact conversions include
  `exact: false` and an ≈ prefix. No exchange-rate service is contacted.

### Errors and limits

Calculation failures return `isError` with a readable message and structured
`code`, `message` and recovery `hint`. The MCP SDK handles schema violations.

Limits include 2,048 characters, 256 tokens and 32 parser levels per expression.
Reduced numerator and denominator magnitudes are capped at 10^1000, literal
exponents at ±1,000 and power numerators at ±10,000. Factorials and combinations
accept n from 0 to 10,000 subject to the same result limits. Direct rational
trig arguments are bounded by 10^12 in magnitude. The worker allows eight
waiting calls, an eight-second execution timeout and 8,192 output characters.
Exact calls run independently while the worker is busy.

## Verification

Run the following commands after a full `npm ci`.

```sh
npm run check
npm test
ZERO_BROWSER_TEST=1 node --test browser.test.ts
npm run bench
```

The optional browser test checks discovery, approvals and exact and approximate
responses using `build/zero serve --fake`. It needs a build with the chat UI,
the chat app's Playwright dependency, Chrome and port 18550 available.

The separate CPU benchmark reports median microseconds per direct expression
and per local HTTP tool call on an established session. Use the same Node
version, CPU affinity and harness when comparing revisions.
