# zero-server: OpenAI-compatible endpoint

```sh
cmake --build build --parallel --target zero-server
build/zero-server --fake                       # no weights, no GPU: for client development
build/zero-server --gguf MODEL.gguf            # Inkling or Qwen3.5, on http://127.0.0.1:8080/v1
```

Options: `--host`, `--port`, `--context`, `--alias`, `--api-key`, `--temp`, `--top-p`,
`--max-tokens`, `--think`, and for Qwen3.5 `--int8` and `--draft`.

## Routes

- `POST /v1/chat/completions`: streaming and not, tools, `reasoning_content`, `stop`, `usage`.
- `POST /v1/completions`: a raw string prompt.
- `GET /v1/models`, `GET /health`.

Per request: `temperature`, `top_p`, `seed`, `max_tokens` / `max_completion_tokens`, `stop`,
`tool_choice` (`auto`, `none`), `reasoning_effort`, `enable_thinking`. Options that would change
the reply but are not implemented (`n` > 1, penalties, `logit_bias`, `logprobs`,
`response_format`, forced tool calls) are rejected with HTTP 400.

## The fake model

It repeats the last message, one token per byte. Put `<think>...</think>` or a
`<tool_call>` block in the message to get reasoning or tool calls back:

```
<tool_call>
<function=get_weather>
<parameter=city>
Oslo
</parameter>
</function>
</tool_call>
```

## Behaviour

- One reply is generated at a time; other requests wait.
- A conversation that extends the previous one only processes the new tokens. Inkling can also
  rewind; Qwen3.5 cannot, so any change to earlier tokens processes the whole prompt again.
- A client that disconnects ends a streaming reply. A non-streaming reply runs to completion.
- Listening beyond this computer requires `--api-key`. There are no CORS headers, `POST` requires
  `Content-Type: application/json`, and a loopback server refuses other `Host` names.
- The HTTP layer is civetweb. The engine itself still builds only on Linux.
