# Structured-output regression fixtures

These fixtures adapt the useful schema and server scenarios from ggml-org/llama.cpp
at revision `9a576d6078994d9aa1af51e33daaa3bba677a5b2`. The upstream MIT license is
retained in `LICENSE.llama.cpp`. No upstream test code or Python runtime is needed.

| Upstream source | Adaptation |
| --- | --- |
| `tests/test-grammar-integration.cpp` | JSON Schema positive/negative instances; unrelated GBNF/token-rule tests are excluded. |
| `tests/test-json-schema-to-grammar.cpp` | Literal schema fixtures, with boundary/type instances replacing GBNF text snapshots. |
| `tests/test-json-schema.cpp` | Invalid schema, reference, type and resource-boundary cases; private C++ AST assertions do not apply to our compiler. |
| `tools/server/tests/unit/test_tool_call.py` | Required/none tool selection, continuation, streamed results and typed arguments; named selection is an additional Zero case. |
| `scripts/server-test-structured.py` | Book, sentiment, recipe, shopping and research scenarios, plus semantic checks after canned tool results. |

Further chat, request-validation and cache/usage adaptations are mapped by named
upstream scenario in [the server coverage inventory](llama-server-coverage.md),
including unsupported features and cases still requiring real-model checks.

`schema-cases.json` records schema validity separately from generation acceptance.
JSON Schema does not make object order significant or impose llama.cpp's former
integer digit limit. The adapted instances use Zero's canonical key order,
whitespace and escape spelling. A semantically valid instance can still be
outside the documented generation subset: undeclared property names, alternative
string encodings, or combinations of keys from separate top-level union branches.
Such examples retain `valid: true` and explicitly expect `generated: false`.
The separate CPU validator checks the semantic expectations; GPU masks are checked
against an independent byte-table interpreter, including all 256 byte tokens,
composite values, UTF-8 fragments, EOS, blocked tokens and speculative rows 1/4/8.

Legacy tuple/homogeneous-array spellings are rejected as invalid Draft 2020-12
schemas; valid homogeneous `items` adaptations are provided separately. Recursive
refs, untyped generators, regex lookarounds/shorthands/dot, general uniqueness,
formats and compiler resource limits receive explicit rejection expectations.
The upstream `json_object` product case needs an untyped object and a different
API format; it remains a negative API/profile test, not a claimed supported case.
The dynamically constructed 1000-character property name is covered directly;
the 128-level grammar recursion case is replaced by our bounded resource test.

The scripted API matrix is a transport/state regression test, not a model-quality
measurement and not GPU MTP proof. The native corpus checks GPU selection. Live
model scenarios verify actual function choice, argument validity, canned-result
use, schema-valid final answers and normalized transcript equality with MTP on/off.
Canned tools return fixture data only; the live suite never executes generated
shell commands or accesses external services.
The `none` scenario asserts absence of executable calls, as upstream does;
capitalization or punctuation of a greeting is not part of that oracle.

Run fast tests through the normal build/ctest gates. For the live model matrix:

```sh
bash scripts/check_structured.sh --model MODEL.gguf --ple ENGRAM.gguf_file \
  --out build/structured/candidate
```

This starts serial plain/MTP servers with NVFP4 KV and 262144 context capacity;
`--context N` changes capacity. Eight scenarios run with temperature 0/0.7,
streaming off/on and MTP off/on (64 cases), seed 123. Prompts are short; this is
not a filled-262k quality check. Artifacts retain every request, raw response,
normalized transcript, argument and final-value checks, metrics and binary hash.
No profiler or throughput acceptance is part of this correctness matrix.
`scripts/recheck_structured.sh OUT CASES CHECKER` evaluates archived raw responses
again without touching the model. It retains original outcomes, reconstructs SSE
and tool arguments, and checks transcript equality separately from semantic task
success. Its fast fixture test rejects stale transcripts after a failed replay.

The first full model matrix passed 56/64 semantic cases; the eight shopping
variants exposed a premature final answer before the second detail lookup.
All 32 normalized plain/MTP transcript pairs were identical. A test failure here
is retained as a quality signal rather than weakening the lookup requirement.
The initial over-strict greeting oracle was corrected and the same archived
responses re-evaluated. Artifacts and the correction note are under
`build/structured/llama-adapted-20261215/`.

The constrained-history follow-up passes 8/8 shopping variants and 4/4 plain/MTP
transcript comparisons, without changing the scenario or lookup requirement.
Historical calls now use the same JSON format as newly generated calls, while
call/result IDs remain validated. Focused artifacts are under
`build/structured/shopping-history-20261215/`. Use `--cases FILE` on
`check_structured.sh` to run a nonempty named subset with the same matrix.

The subsequent full matrix at the constrained-history checkpoint `8667d8b`
passes 64/64 scenarios and all 32 plain/MTP transcript comparisons. Artifacts are
under `build/structured/history-regression-20261215/`; the matching OpenCode run
passes all three independent task checks under
`build/agentic/opencode-history-20261215/`. These are archived model runs, not
additional model runs performed by the fast CPU compatibility tests.
