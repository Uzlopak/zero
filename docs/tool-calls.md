# Tool calls and JSON Schema constraints

`zero serve` validates completed calls against the functions offered in the
current request. OpenCode owns execution. GPU token constraints additionally
apply to JSON Schema responses, required/named tool selection, strict functions,
and automatic tool selection when the server uses `--constrain-tools`.

## Requests

`tool_choice` accepts `auto`, `none`, `required`, or
`{"type":"function","function":{"name":"read"}}`. Required/named choices
must reference offered functions. With constraints active, the model emits one
tool call or a final answer per turn. The server converts the internal JSON
envelope into ordinary OpenAI-compatible `tool_calls`; clients do not parse it.
`function.strict: true` enables constraints for the offered tool set.

Constraints the client asks for (a required or named choice, `strict`, a response format) are exact or refused.
`--constrain-tools` alone is a best effort, since the client asked for nothing: a tool whose parameters are outside
the [generation profile](#gpu-generation-profile) takes any JSON object, and if the offered tools as a whole are
beyond it (more than 31, or too many states), the request is served as without the flag. The server says which on
stderr, once per compiled tool list. Completed calls are checked against the whole schema either way.

Native automatic tool selection allows multiple calls by default. Set
`"parallel_tool_calls": false` to end generation at the first complete call.
The same schema checks apply before delivery in streaming and ordinary replies.
Constrained selection always emits at most one call. When resuming a session,
send the original tool-call IDs with their results. Zero checks IDs against
the supplied history and gives each server instance a fresh prefix so that a
restart does not reuse the counter alone after compaction removes old calls.
When constrained generation resumes a native parallel turn, Zero puts each
contiguous group of text results in the original call order if every ID matches
the preceding assistant turn. A name-only result keeps the group in arrival
order. Unknown IDs still fail validation.

For automatic constrained calls with a plain text answer, Zero inserts a short
system reminder before each follow-up user message. This separates a summary
or earlier answer from the new task. It asks the model to use current tool
results as evidence for actions and permits direct answers to questions that
need no tools. The reminder stays before the request as tool results arrive.
The grammar validates the response shape. Clients should still verify claimed
actions against the tool results.

For structured answers, chat requests accept:

```json
{
  "model": "zero-agent",
  "messages": [{"role": "user", "content": "What is 2 + 3?"}],
  "response_format": {
    "type": "json_schema",
    "json_schema": {
      "name": "answer",
      "strict": true,
      "schema": {
        "type": "object",
        "properties": {"answer": {"type": "integer"}},
        "required": ["answer"],
        "additionalProperties": false
      }
    }
  }
}
```

The response content contains JSON. Automatic tools may be combined with a JSON
response schema; final answers then follow that schema. Combining a JSON
response schema with required/named tool selection is rejected. Custom stop
strings are rejected for constrained requests. Raw `/v1/completions` does not
support JSON Schema formatting. Unsupported schemas in a requested constraint fail
with HTTP 400 before streaming, including with `--ignore-unsupported`; they are
not weakened.

OpenCode 2.4.3 advertises its functions with `strict: false`. Use the server's
`--constrain-tools` flag to constrain that automatic tool loop. Without the flag,
ordinary `auto`/`none` requests retain the existing token-selection path and
completed-call validation. An explicit JSON response schema or required/strict
tools enables constraints independently of the flag.

## GPU generation profile

The compiler builds a byte DFA once per request. GPU kernels mask vocabulary
logits, derive speculative row states, and commit only the accepted MTP prefix
and its selected token. Greedy and temperature/top-p sampling use the same
constraints. No CPU vocabulary scan or grammar-state update runs per token.
Reasoning may precede the JSON value when thinking is enabled; constraints
require the closing `</think>` before the structured answer.

Constrained tool requests present historical calls in that same JSON envelope.
Zero validates their original call IDs and argument metadata before suppressing
the template's XML tool rendering. Ordinary tool requests retain their native
template.

For ordinary text replies the model uses `{"final_answer":"..."}`, and the
server renders previous standalone answers in that form too. Text accompanying
a call stays separate from a finished answer. Clients continue to receive the
usual `message.content` or streamed `delta.content` fields. Schema-formatted
answers retain their existing structured envelope.

Zero defaults to Draft 2020-12. For an explicit Draft 7 schema it applies
Draft 7 reference rules before composing the tool envelope. Draft 7 tuple
items and dependencies are available only for completed-call validation.

The generation profile supports these features.

- Typed scalar values and nullable type unions, finite `enum` and `const`.
- Declared object properties, required/additional-property rules, property
  counts, `propertyNames`, `patternProperties` over declared names, and
  `dependentRequired`/`dependentSchemas`.
- Typed arrays, `prefixItems`, item counts, and `contains` with match counts.
- Exact decimal numeric bounds, Unicode string lengths and regular patterns
  using explicit literals/classes, grouping, alternation and repetition.
- Local JSON Pointer references, `allOf`/`anyOf`/`oneOf`, `not`, and
  `if`/`then`/`else`.

Generation sorts declared object keys, emits decimals without redundant
zeros and uses canonical string escapes. Objects with declared properties
generate only those names. A free-form object with no declared fields and
`additionalProperties` omitted, true or an empty schema can generate arbitrary
keys. Its values can be scalars, arrays or objects, up to four container
levels including the map itself. The final JSON parser rejects duplicate
keys before a tool call is delivered.

Simple string fields with a maximum length from 512 to 65,535 use a device
counter for Unicode scalars, and shorter bounds do too when spelling them out
would exceed a compiler budget. A split UTF-8 character or escape consumes one
unit across token boundaries. The counter travels with each speculative
row and only the accepted prefix commits. Other requests use the original
DFA kernels. This counter and the free-form map generator apply to direct
fields and array items, including in separate named tool branches. They
cannot be combined with overlapping predicates on the same value.

Typed dynamic property maps, recursive or anchor references, untyped generators,
`format`, `multipleOf`, general `uniqueItems: true`, regex dot or shorthand,
lookarounds and flags remain outside the generation profile. A finite enum
or const can still compile when its values can be checked directly.

Resource limits include 8192 live DFA states, 16 nested value levels, 32 declared
properties per object, 32 union branches and bounded compiler work. String bounds
without a counter are limited to 4096 characters and the DFA state budget.
Array count tracking is limited to 256 positions and 32 contains matches. Large schema literals also have a digit
budget. A valid schema exceeding a compiler budget receives an explicit error.

## Completed-result validation

For automatic tool calls, Zero retains one compiled catalog per server. It
requires the same tool definitions, thinking mode and constraint policy.
Named or required choices, custom stops, response schemas and catalogs larger
than 256 KiB bypass reuse. The cache holds no messages or model state. Each
sequence can reuse the immutable grammar on the device and resets its position
and string counter before starting a new reply.

Zero validates function parameters and the generated response schema with pinned
[`jsonschema` 0.58.6](https://docs.rs/jsonschema/0.58.6/jsonschema/) through Rust
FFI. C++ retains checked `Result`/`Status` errors. The validator supports
Draft 7 and Draft 2020-12, including known format assertions and offline
embedded or local resources. Unknown formats and unresolved
references are rejected; network URLs and files are never fetched. Regex
backtracking is limited to 10000 steps. JSON nesting is limited to 128; decimal
values retain arbitrary precision. Duplicate JSON members, duplicate tool names
and malformed definitions are errors. Missing parameters mean an empty object.

Completed tool calls must name an offered function and pass its parameter
schema before delivery. An invalid generated call returns HTTP 500 for a
non-streamed response. A stream already begun emits an error and closes without
a successful finish or `[DONE]`. Invalid calls are not delivered for execution.
Already delivered valid calls are not retracted. Validation failures count as
errors in `/metrics`; subsequent requests can continue.

An intentional token limit drops unfinished tool blocks and reports
`finish_reason: "length"`. Partial JSON answer text can be returned with that
finish reason and is not advertised as a completed schema-valid value. Ordinary
end-of-generation with malformed/incomplete output is an error. Constrained
tool envelopes are buffered until complete; JSON answer text can stream.

## Validation and native comparison

Routine tests cover the compiler, exact-number parsing, request validation,
reply conversion, greedy/sampling masks and MTP accepted-state commits. Native
kernels use SIMD8 and 128 registers without spills/private scratch.

The [adapted llama.cpp corpus](../tests/structured/README.md) and one case of
Zero's own make 129 schema fixtures and 4838 output expectations, including explicit unsupported/invalid
cases. Native masks use the same fixtures, all byte tokens and composite values,
with accepted/rejected speculative prefixes, UTF-8 fragments and EOS. A scripted
48-request matrix checks API continuation, streaming, sampling, failure recovery
and grammar clearing. These scripted checks are distinct from live-model quality.

The opt-in live suite runs 64 cases with NVFP4, 262144 context capacity,
temperature 0/0.7, streaming off/on and MTP off/on. On 2026-12-15, 56/64 semantic
checks passed; all eight failures were the shopping scenario, where the model
ranked two products after fetching details for only one. Schemas and arguments
remained valid. All 32 normalized plain/MTP transcript pairs were bit-identical.
Artifacts are under `build/structured/llama-adapted-20261215/`. The `none` oracle
was corrected to test absence of calls rather than greeting punctuation, and the
archived responses were rechecked without new generation; the original worker
outcomes and correction record are retained. Run
`bash scripts/recheck_structured.sh OUT tests/structured/scenarios.json build/structured_check`
to reproduce the evaluation. The live suite exits unsuccessfully while the
shopping task-completion gap remains; routine correctness gates still pass.

The follow-up history correction passes all eight focused shopping variants
with the original prompt, data and lookup requirements. Each run retrieves both
products; all four plain/MTP transcript pairs are identical. Its artifacts are
under `build/structured/shopping-history-20261215/`. The general action instruction
alone still failed all eight variants; consistent historical call rendering was
needed. The full model/OpenCode regression is separate from this focused result.

The opt-in native benchmark uses the actual vocabulary, shared production
selection recording and an independent byte-transition oracle. It alternates
unprofiled selection batches and records profiling samples separately. Add
`--counted` to exercise the 32,000-character limit used by deep search.

```sh
build/ze_grammar_bench MODEL.gguf BASE_KERNEL_DIR CANDIDATE_KERNEL_DIR > samples.csv
build/ze_grammar_bench MODEL.gguf BASE_KERNEL_DIR CANDIDATE_KERNEL_DIR --counted > counted.csv
```

A native result alone does not establish model throughput. Three manual mask
experiments (combined metadata loads, four-byte caching and next-byte prefetch)
failed to show a consistent win across scalar and speculative shapes, so their
assembly changes were discarded. Local trial evidence is under
`build/agentic/grammar-asm/`.
