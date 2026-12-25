# Responses and Messages APIs

`zero serve` accepts text and client-side function tools in two additional
wire formats. Both use the same chat template, context, scheduler, sampler,
tool validators and prompt cache as [Chat Completions](server.md). The server
never executes a function. Clients supply previous turns on each request.

| Format | Generate | Count input tokens |
| --- | --- | --- |
| OpenAI Responses | `POST /v1/responses` | `POST /v1/responses/input_tokens` |
| Anthropic Messages | `POST /v1/messages` | `POST /v1/messages/count_tokens` |

Point an OpenAI client at `http://127.0.0.1:8080/v1`. The Anthropic SDK appends
`/v1` itself, so use `http://127.0.0.1:8080`. Set the client's API key to the
server key. Messages accepts either `x-api-key` or bearer authentication.

## Try both formats

Start `build/zero serve --fake --api-key local-test` to check the HTTP
transport without loading a model. The fake engine echoes the last message
and counts bytes with synthetic message markers. Use the real model for
token budgeting and constrained generation.

```sh
curl -sS http://127.0.0.1:8080/v1/responses \
  -H 'Authorization: Bearer local-test' -H 'Content-Type: application/json' \
  -d '{"model":"zero-fake","input":"Hello","max_output_tokens":32}'

curl -sS -N http://127.0.0.1:8080/v1/messages \
  -H 'x-api-key: local-test' -H 'Content-Type: application/json' \
  -d '{"model":"zero-fake","messages":[{"role":"user","content":"Hello"}],"max_tokens":32,"stream":true}'
```

Send the same history, instructions, tool definitions and formatting settings
to the corresponding count route. Its `input_tokens` includes the rendered
template and any injected tool or schema instructions. Counting does not
acquire a generation slot, and Messages counting may omit `max_tokens`.

## OpenAI Responses

- `input` accepts a string or message items with `user`, `assistant`, `system`
  or `developer` roles. Text blocks may be `input_text`, `output_text` or `text`.
  Optional `instructions` supplies a system message.
- Use `max_output_tokens`, `temperature`, `top_p`, `reasoning.effort` and
  `text.format` with `text`, `json_object` or `json_schema`. The same
  [schema limits](tool-calls.md) apply as for chat.
- Request `"include":["message.output_text.logprobs"]` for selected token
  probabilities. Setting `top_logprobs` from 0 to 20 also enables the report
  and requests that many alternatives. Visible text uses the same
  [scores and byte alignment](sampling.md) as Chat Completions. Each
  `response.output_text.delta` carries only its own scores. The done events
  and final response include the accumulated scores for each text block.
- Supply flat `function` tools with `name`, `description`, `parameters` and
  optional `strict`. Choose `auto`, `none`, `required` or a named function.
  `parallel_tool_calls` controls whether more than one call may be returned.
- Append the response's `output` items to history, then append one
  `function_call_output` per tool. Copy each `call_id` exactly. The item's
  `id` identifies the output item and is distinct from the call ID.
- `stream: true` emits named events with increasing sequence numbers, including
  text and function argument deltas. The terminal response carries usage and
  status. A length limit gives `response.incomplete` with reason
  `max_output_tokens`. Streaming failures emit `error`.

Example follow-up after the client executes a function locally.

```json
{
  "model": "qwen4",
  "input": [
    {"role": "user", "content": "Read line 4."},
    {"type": "function_call", "name": "read", "arguments": "{\"line\":4}", "call_id": "call_1"},
    {"type": "function_call_output", "call_id": "call_1", "output": "Hello"}
  ]
}
```

## Anthropic Messages

- Use `messages` with `user` and `assistant` roles plus optional top-level
  `system`. Generation requires a positive `max_tokens`. Text may be a string
  or a sequence of text blocks.
- Use `temperature`, `top_p`, [`top_k`](sampling.md), `stop_sequences` and client tools with
  `name`, `description` and `input_schema`. Supported `tool_choice.type`
  values are `auto`, `none`, `any` and `tool`. Named selection uses `name`.
  Set `disable_parallel_tool_use` in the choice to request one call.
- Set `thinking` to `{"type":"enabled","budget_tokens":256}` to limit
  reasoning before the final answer, or `{"type":"disabled"}` to turn it off.
  The overall `max_tokens` limit includes reasoning.
- Preserve the assistant's `tool_use` blocks and send a `tool_result` block
  for each `tool_use_id` at the start of the next user message. A tool input
  is a JSON object. Set `is_error: true` to identify a failed tool result.
- Streams follow `message_start`, content block events, `message_delta` and
  `message_stop`. The initial event reports the full input count. The final
  delta includes output usage and the stop reason (`end_turn`, `tool_use`,
  `max_tokens` or `stop_sequence`). Local thinking blocks have no signature.

## Compacting a conversation

`POST /v1/responses/compact` takes the same body as `/v1/responses` and returns
a summary of it. The server renders the body exactly as `/v1/responses` would,
with the same instructions, tools and reasoning setting, and then appends one
user message that asks for a summary. The prompt cache already holds the
conversation, so only that message is read.

- The summary is free text of at most `max_output_tokens`, or 2048 tokens when
  the field is absent. Tool calls are ignored. `stream: true`, JSON output
  formats and `tool_choice` other than `auto` or `none` give a 400 error.
- The reply is `{"id":"resp_...","object":"response.compaction","created_at":...,
  "output":[{"type":"compaction","id":"cmp_...","encrypted_content":"<summary>"}],
  "usage":{...}}`. The usage object has the same fields as `/v1/responses`.
  The `encrypted_content` is plain text.
- `/v1/responses` and `/v1/responses/compact` accept input items of type
  `compaction` or `context_compaction`. Their string `encrypted_content`
  becomes a user message that starts with "This conversation was compacted.
  Summary of the earlier exchange:". Other content gives a 400 error.
- The reply holds only the compaction item. It does not return the recent user
  messages that the OpenAI service may keep.
- Codex 0.179 does not call `/v1/responses/compact`. With
  `remote_compaction = "v2"` it sends `/v1/responses` with a last input item
  `{"type":"compaction_trigger"}`. Zero renders that request like the compact
  endpoint, keeping the tools, and answers with one `compaction` item, streamed
  when asked. `zero connect codex` writes this setting.
- Zero takes function tools only, so `zero connect codex` also turns off
  Codex's web search, subagent, goal and user-question tools.
- `/v1/messages` takes what Claude Code 2.1.354 sends: `output_config.effort`
  (checked, not applied), `thinking: {"type": "adaptive"}` (the server's
  default), a `context_management` edit that keeps all thinking,
  `defer_loading` on tools (they are offered as usual) and `system` messages
  between turns.
  `zero connect claude-code` sets `CLAUDE_CODE_ATTRIBUTION_HEADER=0`: that
  line opens the system prompt and changes after compaction, so nothing would
  be reused. With `--constrain-tools`, two of Claude Code 2.1.358's print-mode
  tools are outside the GPU grammar and take
  [any object](tool-calls.md#requests): `Workflow` (a 524,288-character bound
  and an untyped field) and `ReportFindings` (too many states). The other
  tools are exact.
- `/v1/responses` accepts and ignores `prompt_cache_key`, `client_metadata`,
  `reasoning.summary` and `include: ["reasoning.encrypted_content"]`.

## Boundaries and verification

Both adapters deliver function arguments only after the chat path validates
the complete call. Never execute a partial call or a response interrupted
by a disconnect or error. Media, hosted tools, server-side conversation IDs,
background generation, response storage and encrypted reasoning are outside
this subset. Cache hints do not change Zero's prefix-reuse policy.

Run `ctest --test-dir build -R '^serve_protocol$' --output-on-failure` for the
in-process protocol fixtures. They exercise stream order, cancellation,
truncation, errors, counting and tool history. Transport checks also passed
against a loopback fake server with Node packages `openai` 7.77.0 and
`@anthropic-ai/sdk` 1.22.0 for text, counts, streaming and tool replay.

See the [Responses API](https://developers.openai.com/api/reference/resources/responses/methods/create),
[Responses events](https://developers.openai.com/api/reference/resources/responses/streaming-events)
and [Messages events](https://platform.claude.com/docs/en/build-with-claude/streaming)
for full protocol definitions.
