# Web search and agent evaluation

Run from `mcps/web-tools` with Node 26 and development dependencies installed.
The [36 tasks](tasks.ts) cover documentation, current releases, comparisons,
conflicting information, troubleshooting and recovery. Each group has six tasks.
The suite uses the production MCP registry over an in-memory connection.

## Start offline

```sh
npm run eval -- list
npm run eval -- smoke --out eval-results/smoke
npm run eval -- report eval-results/smoke
```

Smoke mode uses three fictional tasks, a loopback search and chat fixture, and
a local HTML reader. It ignores provider settings. It exercises normal execution
and one failed search and fetch apiece. These scores only check the harness.

## Evaluate retrieval without inference

```sh
SEARXNG_URL=http://127.0.0.1:8888/search npm run eval -- search --group documentation --out eval-results/docs
```

Search mode sends each fixed query to SearXNG, requests five results, then
opens the first three through the production public page reader. It never
contacts a model. Test different engines by changing your SearXNG configuration
or the endpoint's engines parameter. Supply a descriptive `--label` for each run.

## Evaluate an agent

Only the explicit `agent` command sends requests to a real model. It can incur
inference costs and use the hardware of the configured server.

```sh
export SEARXNG_URL=http://127.0.0.1:8888/search
export MODEL_URL=http://127.0.0.1:8080/v1/chat/completions
npm run eval -- agent --task node-test --out eval-results/one
npm run eval -- agent --group recovery --out eval-results/recovery
npm run eval -- agent --label baseline --out eval-results/baseline
```

Use a tool-capable Zero server or compatible endpoint. Set `MODEL_NAME` and
`MODEL_KEY` as needed. The runner sends the question and a fixed instruction
at temperature zero with seed 42, requesting at most 2,048 tokens per turn.
It withholds the fixed query, target domains and review rubric. The model
chooses calls to `web_search` and `web_fetch`. The harness fixes search depth
at five results and fetch length at 3,000 characters, accepts one previously
returned URL per fetch and permits eight calls plus a final answer. These
calls run automatically. No other tools are available. The suite measures
this tool loop independently of the browser and the background research API.

Tasks run sequentially with a 120-second deadline each. In the recovery group
the first valid call of the designated kind receives a synthetic temporary
failure before dispatch. Ordinary network retry behavior still applies to
real calls. Search mode never injects failures.

## Review and compare

Use a new output directory each time. The default is under `eval-results/`.
Each run saves the task definitions, calls, URLs, excerpts, source numbers,
claims, errors and timings in `run.json`. Treat these files as untrusted and
potentially sensitive. Provider credentials and endpoint settings are omitted.
`partial.json` holds the most recent checkpoint during a run. `summary.json`
is the initial automatic report. Only edit `review.json`, which is tied to
the saved run by a digest.

- **Search** — For a reviewed task, set every hit's `relevant` and
  `authoritative` fields to JSON booleans. Check whether each result helps
  answer the specific question and whether its publisher is a primary or
  otherwise qualified source. Leave all fields null to defer a task.
- **Agent** — Check the rubric against the evidence and evaluation date.
  Set `success` to true only for a complete and correct answer, or false for
  failures including timeouts. For each claim, mark `supported` according to
  the available evidence. Mark each boolean in `citations` in the same order
  as `evidence` according to whether the identified source actually supports
  that claim. Leave `success` null to defer the task. Record uncertainty in
  `notes`. Review all tasks before comparing overall success rates.

```sh
npm run --silent eval -- report eval-results/baseline
npm run --silent eval -- report eval-results/candidate --baseline eval-results/baseline
```

Reports recompute scores without network access. Deltas are candidate minus
baseline. Compare matching modes, suite fingerprints, task IDs, reviewed
subsets and dates. Use `--date YYYY-MM-DD` to fix the reference date for
both runs. It defaults to UTC today. Live sites and rankings can change.
Keep the provider configuration, model build and run conditions with your
experiment notes. Use nonsecret labels to identify them.

## Interpret the scores

Rates range from zero to one. Null means no applicable observations.
Per-group and per-task results accompany the overall scores.

- `hitAt5` and `mrr` measure whether and how early a reference domain or
  path appeared in the first nonempty search. Missing matches score zero.
  `targetCoverage` averages the fraction of target sites located across all
  queries for each task. These are discovery signals. Reviewers assess relevance.
- `precisionAt5` and `authoritativeAt5` count relevant results and relevant
  authoritative results respectively, divided by five per reviewed search.
  Empty ranks score zero. Empty searches count automatically.
- `fetchSuccess` measures reads returning text. `blocked` counts HTTP 401,
  403, 429 and 451. `unreadable` includes unsupported content and empty pages.
  Neither count conclusively identifies a JavaScript requirement.
- `completion` requires a parseable, nonempty answer. `quoteMatch` checks
  whitespace-normalized excerpts in their cited page bodies. `evidencePass`
  requires every claim to have citations and every quote to match.
  `recoveryRate` measures that same check among tasks that encountered an
  injected fault. Check `injected` against the six planned failures.
- `taskSuccess`, `citationAccuracy` and `hallucinationRate` use reviewer
  judgments. The last measures the share of unsupported claims, including
  claims that may be true but lack evidence. Review counts show denominators.
- `meanCalls`, `meanTurns`, `meanRepeats`, `toolFailures` and nearest-rank
  `p50Ms` and `p95Ms` include failed tasks. Repeats include deliberate
  retries. Injected failures count as calls and are excluded from tool failures.

The command exits unsuccessfully for setup errors, a failed smoke check or a
run in which every task errored. Partial failures remain visible in the report.
