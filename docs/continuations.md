# Assistant continuations and code infill

Both features use [zero serve](server.md). Include the normal authorization
header when the server has an API key. Both support streaming with
`"stream": true`.

## Continue an assistant message

Set `continue_final_message` to `true` and supply the beginning of the answer
as the last assistant message.

```sh
curl -sS http://127.0.0.1:8080/v1/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{
    "messages": [
      {"role": "user", "content": "Name three planets."},
      {"role": "assistant", "content": "Mercury, Venus, and"}
    ],
    "continue_final_message": true,
    "max_tokens": 16
  }'
```

The response contains only the newly generated text. Append it to the
supplied prefix. Omitting the option or setting it to `false` keeps the
usual behavior of starting a fresh assistant turn.

The server renders the preceding history with the model's template, then
appends the prefix as ordinary text. Whitespace is preserved. A trailing space
can change the next token, as seen in the [Arc 140T checks](feature-benchmarks.md#http-features).
Literal control token spellings in the prefix stay ordinary text. The prefix counts toward
the prompt length. Use the same JSON body with `POST /apply-template` or
`POST /v1/chat/completions/count_tokens` to inspect the prompt.

Include at least one earlier message. The final assistant message needs
a nonempty string and cannot contain tool calls or a reasoning trace.
Continuation turns off the server's default thinking mode. Requests that
enable thinking, supply active tools or require structured output are
rejected before streaming.

## Fill a gap in code

`POST /infill` takes the code before and after the cursor as strings. Either
side can be empty. An optional `prompt` supplies the start of the insertion.
The response contains only the generated continuation of that insertion.

```sh
curl -sS http://127.0.0.1:8080/infill \
  -H 'Content-Type: application/json' \
  -d '{
    "input_prefix": "int square(int n) { ",
    "input_suffix": " }",
    "prompt": "return ",
    "stop": ["}"],
    "n_predict": 24
  }'
```

The server uses the tokenizer's special IDs in prefix, suffix, middle order.
The three markers and all supplied text count against the context limit.
Models missing any of `<|fim_prefix|>`, `<|fim_suffix|>` or
`<|fim_middle|>` return HTTP 400. The markers indicate tokenizer support.
Output quality also depends on the model's infill training.

Use the text completion sampling options. Set one token limit with
`max_tokens`, `max_completion_tokens` or `n_predict`. For `n_predict`, a
positive integer limits the insertion and `-1` uses the available context.
The response includes `content`, `stop` and text completion `choices`.
This subset of [llama.cpp's infill API](https://github.com/ggml-org/llama.cpp/blob/master/tools/server/README.md#post-infill-for-code-infilling)
rejects nonempty `input_extra` arrays. Send the relevant code directly in
the prefix and suffix.
