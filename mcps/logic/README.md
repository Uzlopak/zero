# Zero Logic

Zero Logic checks rules, finds counterexamples, schedules tasks and solves
SMT-LIB 2 problems locally. The npm package includes Z3 WebAssembly. Node.js
26.13 or later in the 26.x series runs the TypeScript sources directly.

## Start the server

```sh
cd mcps/logic
npm ci
npm start
```

For a runtime-only install, use `npm ci --omit=dev`. No system Z3 installation
or solver service is required.

1. Add `--mcp-origin http://127.0.0.1:3102` to your existing `zero serve` command.
2. Open Zero chat at `http://127.0.0.1:8080`. In **Settings**, turn on **Enable MCP**.
3. In **MCP → Add New Server**, enter **Zero Logic** and `http://127.0.0.1:3102/mcp`.
4. Select a tool under **+ → Tools**. Try “Use check_logic to decide whether
   wet follows from rain and rain implies wet.” Review the proposed rules and
   select **Allow once**.

The HTTP server binds to `127.0.0.1` on the browser's computer. Set `LOGIC_PORT`
to change the port and update both URLs above. Set `LOGIC_ORIGIN` to the exact
chat origin if it differs from `http://127.0.0.1:8080`. Omit the trailing slash.
Set `LOGIC_TOKEN` to require a bearer token and enter the same token in chat.

For stdio use `node` as the command with the absolute path to `mcps/logic/main.ts`
and `--stdio` as arguments. This mode opens no socket and ignores the HTTP
settings. Only protocol messages go to stdout.

## Check rules and claims

Pass the following arguments to `check_logic` to prove a claim.

```json
{"rules":["rain -> wet","rain"],"claim":"wet"}
```

The verdict is `valid`. Z3 searches for a case where all the premises hold
and the claim is false. The underlying `status` is therefore `unsat` when the
claim follows. The proof applies only to the rules supplied. Review the
translation of your question into rules before relying on the result.

| Inputs | Possible verdicts for a completed check |
| --- | --- |
| `rules` only | `satisfiable` with assignments or `unsatisfiable` |
| `claim` with optional rules | `valid`, `counterexample` or `inconsistent` |
| `claim` and `equivalent_to` with optional rules | `equivalent`, `different` or `inconsistent` |

For example, compare two expressions with
`{"claim":"!(a && b)","equivalent_to":"!a || !b"}`. When the rules contradict
each other, the server reports `inconsistent` before attempting a proof.

For configuration constraints, give numeric variables explicit sorts.

```json
{
  "variables": {"replicas":"Int","unit_cost":"Real"},
  "rules": ["replicas >= 1","fast","fast -> replicas = 3","unit_cost = 2.5","replicas * unit_cost <= 10"]
}
```

Names are case-sensitive ASCII identifiers up to 64 characters. They may
contain digits after the first character and underscores. Undeclared names
are Boolean. Use `Bool`, `Int` and `Real` for explicit sorts. Model values are
SMT strings to preserve exact integers and fractions.

Use parentheses, `true`, `false`, integers and decimals. From highest to lowest
precedence, operators are unary `!` / `not` / minus, `*`, `+` / `-`, comparisons
(`=`, `==`, `!=`, `<`, `<=`, `>`, `>=`), `and` / `&&`, `xor`, `or` / `||`,
implication (`->` or `=>`) and equivalence (`<->` or `<=>`). Implication groups
to the right. Use up to 128 rules and 128 variables. Each expression allows
1,024 characters, 256 tokens and 32 parser levels.

## Find a schedule

Pass integer times in a consistent unit to `solve_schedule`. This example
uses minutes since midnight.

```json
{
  "slot_start": 540, "slot_end": 600,
  "tasks": [
    {"name":"build","duration":30,"latest":570},
    {"name":"review","duration":30,"after":["build"]},
    {"name":"backup","duration":60,"resource":"other"}
  ]
}
```

The server returns one `feasible` schedule in start order, or `infeasible`.
Tasks run continuously. Tasks on the same resource cannot overlap, and
back-to-back tasks are allowed. The default resource is `default`. An
`after` list names tasks that must finish first, even on different resources.
Use `earliest` for the earliest start and `latest` for the latest finish.
The solver accepts 1–32 uniquely named tasks with positive durations. It
finds a feasible solution without optimizing makespan.

## Solve SMT-LIB 2

Use `solve_smtlib` for general constraints, including arrays and bit vectors.

```json
{"smtlib":"(declare-const x Int) (assert (! (> x 3) :named lower)) (assert (! (< x 3) :named upper)) (check-sat) (get-unsat-core)"}
```

This returns `unsat` with `lower` and `upper` in the conflict set. Satisfiable
problems return a Z3 model as text. Z3 uses strict sorts. Use real literals
such as `(/ 1.0 3.0)` or explicit `to_real` conversions for mixed arithmetic.

- Supply one problem per call. Start with an optional `set-logic`, then use
  `declare-const`, `declare-fun`, `declare-sort`, `define-fun` or `define-sort`
  before one or more assertions. Outer `:named` labels must be unique.
- The server runs the check and fetches its result. It accepts a trailing
  `check-sat` with an optional `get-model` or `get-unsat-core`. Setting
  `:produce-models` or `:produce-unsat-cores` to true is optional.
- File access, session commands, arbitrary options and other commands are
  rejected. The reader accepts up to 32,768 characters, 12,000 tokens, 64
  nesting levels and 512 assertions. Numeric indices are limited to 4,096.

## Results and limits

The server returns JSON in text and structured content. When Z3 reports
`unsat`, the server uses the remaining budget to extract an `unsat_core`.
It can contain named assertions, one-based `assertion_N` or `rule_N` labels,
`negated_claim`, `difference`, or scheduling constraints. The core is a
conflicting subset and may include redundant constraints.

Set `timeout_ms` from 1 to 30,000 on any tool. The default solver budget is
5,000 ms. An inconclusive check returns `unknown` with a reason. Correct
invalid input using the error's `code`, `message` and `hint`.

A dedicated worker loads Z3 on the first request and reuses it across
independent checks. Eight calls can wait for the active check. Queue time
is separate from solving time. The worker watchdog allows 2.5 extra seconds
for startup and cleanup. Active cancellation or a watchdog timeout discards
the worker. The next request starts a new one. Output is capped at 32,768
characters. HTTP requests are limited to 64 KiB.

## Tests

```sh
npm run check
npm test
ZERO_BROWSER_TEST=1 node --test browser.test.ts
```

The optional chat approval test uses `build/zero serve --fake`, Chrome with GPU
acceleration disabled, the chat app's Playwright dependency, and port 18551.
The solver tests use real Z3, including comparisons with independent truth tables.

The structured tools draw on [z39](https://github.com/alejandroqh/z39).
The SMT-LIB interface draws on [yuwakisa-z3solver-mcp](https://www.npmjs.com/package/yuwakisa-z3solver-mcp).
