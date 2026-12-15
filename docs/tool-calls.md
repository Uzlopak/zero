# Tool calls and JSON Schema validation

`zero serve` checks completed tool calls against the functions offered in the
current request. OpenCode owns tool execution. Validation does not execute tools
or constrain which tokens the model selects.

## Request definitions

Each function's `parameters` is compiled once per request with
[`jsonschema` 0.58.6](https://docs.rs/jsonschema/0.58.6/jsonschema/), through a
small Rust FFI library. The dependency is version-pinned and its Cargo lockfile
is checked in. C++ retains the engine's `Result`/`Status` error contract.

The dialect is Draft 2020-12; omit `$schema` or use
`https://json-schema.org/draft/2020-12/schema`. Checks include nested objects and
arrays, required properties, additional properties, types and nullable unions,
enum/const, numeric and length limits, combinators, conditions, patterns, known
formats and local references. Format assertions are enabled; unknown formats
are rejected. Regex backtracking is limited to 10000 steps. JSON nesting uses
serde_json's normal recursion limit and number range.

Schema references are resolved offline. Local definitions and embedded
resources are allowed; unresolved references are rejected without fetching
network URLs or files. Malformed schemas, duplicate tool names and invalid
function definitions return HTTP 400 before streaming begins. Missing
`parameters` means an empty argument object. Parameter schemas must be objects.
Duplicate JSON members are rejected in schemas and completed arguments.

The Qwen XML parser preserves declared string parameters and decodes JSON for
other declared types, including nullable unions and local JSON Pointer type
references. Argument validation then checks the entire resulting object.

## Generated calls

Before a tool-call delta reaches the client, the server verifies its function
name and arguments. Only functions offered in the current request are callable;
`tool_choice: "none"` leaves none available. Both tagged Qwen replies and
control-token channel replies use the same validation.

An invalid generated call returns HTTP 500 for a non-streamed response. A stream
that already began carries an `error` object and closes without a successful
finish or `[DONE]`. The invalid call is not delivered as an executable tool.
Previously delivered valid calls are not retracted. Validation failures,
including those detected when the reply ends, count as generation errors in
`/metrics`; a following request can continue normally.

Malformed XML and incomplete tool blocks at ordinary end of generation are
errors. An intentional token limit drops the unfinished block and reports
`finish_reason: "length"`, including when an earlier call completed. Stop strings
can discard calls that follow the matched stop before validation or delivery.

## Generation constraints still pending

`tool_choice` supports `auto` and `none`. Required/named tool selection,
`response_format: {"type":"json_schema",...}` and `function.strict: true` are not
implemented. The strict server rejects those requests before streaming.
`--ignore-unsupported` does not bypass argument validation or the rejection of
`function.strict: true`. An absent, null or false `strict` flag uses ordinary
automatic tool generation with completed-argument validation.

The next layer is a schema/grammar compiler and GPU token masks, including state
updates during MTP verification and acceptance. Completed-argument validation
on the CPU remains a final check; it does not replace GPU constraints or provide
guaranteed schema-constrained generation.
