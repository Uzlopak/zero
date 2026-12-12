# Hugging Face chat templates and Rust MiniJinja

This reference covers the chat-template API in **Hugging Face Transformers 5.25.1**, the Jinja environment it provides, and the options used by Inkling 2 Mini. The public API has a fixed signature. Each checkpoint can also read arbitrary named variables from its template, so the complete list for a model comes from the API **and** that model's template. For byte-exact compatibility, use the tagged Transformers implementation as the reference. [Hugging Face template guide](https://huggingface.co/docs/transformers/en/chat_templating_writing) · [Transformers 5.25.1](https://github.com/huggingface/transformers/releases/tag/v5.25.1)

## Text tokenizer options

`tokenizer.apply_chat_template()` takes these 15 named parameters and accepts additional template variables through `**kwargs`. Defaults below use Python notation. [Tokenizer signature and parameter reference](https://github.com/huggingface/transformers/blob/v5.25.1/src/transformers/tokenization_utils_base.py#L3044-L3135)

| Parameter | Default | Effect |
| --- | --- | --- |
| `conversation` | Required | One message history or a batch of histories. Each history is rendered separately as `messages`. |
| `tools` | `None` | Tool definitions. Accepts JSON schemas or Python functions or methods that Transformers can convert to schemas. The template receives the schemas. |
| `documents` | `None` | Documents for retrieval-augmented generation. The convention is a list of objects with `title` and `text`. |
| `chat_template` | `None` | Override the checkpoint template with Jinja source or select one of its named templates. |
| `add_generation_prompt` | `False` | Ask the template to emit the opening of a new assistant message. Its effect depends on the template. |
| `continue_final_message` | `False` | Leave the final message open at its `content` field when set to `True`. A string selects another field, such as `"reasoning_content"`. |
| `tokenize` | `True` | Encode the rendered prompt. Set to `False` for text, or a list of strings for a batch. |
| `sanitize_control_tokens` | `None` | Encode literal control-token spellings in input strings as ordinary text. The default follows the tokenizer configuration when tokenizing without an assistant mask. |
| `padding` | `False` | `False` or `"do_not_pad"` leaves lengths unchanged. `True` or `"longest"` pads to the longest sequence in the batch. `"max_length"` pads to the selected maximum. |
| `truncation` | `False` | Truncate tokenized sequences at the applicable maximum length. |
| `max_length` | `None` | Token limit for padding or truncation. When omitted, the tokenizer uses its configured maximum where applicable. |
| `return_tensors` | `None` | Select a tensor backend. The implementation supports PyTorch (`"pt"`), NumPy (`"np"`) and MLX (`"mlx"`). |
| `return_dict` | `True` | Return named tokenizer outputs such as `input_ids`. With tokenization enabled, `False` returns the IDs alone. |
| `return_assistant_tokens_mask` | `False` | Add `assistant_masks` to the result. A token overlapping a span marked by `{% generation %}` receives a 1. |
| `tokenizer_kwargs` | `None` | Additional **tokenizer** settings, such as `return_offsets_mapping`, `return_attention_mask` or `pad_to_multiple_of`. |
| `**kwargs` | Empty | Additional **template** variables, such as Inkling's `reasoning_effort`. The checkpoint determines their names and accepted values. |

With multiple templates and no explicit selection, Transformers chooses `tool_use` when `tools` is supplied and that template exists. Otherwise it selects `default`. If neither rule selects a template, the caller must choose one. [Template selection](https://github.com/huggingface/transformers/blob/v5.25.1/src/transformers/tokenization_utils_base.py#L3369-L3400)

An assistant mask requires both `tokenize=True` and `return_dict=True`. Continuing the last message is mutually exclusive with starting a new assistant message or requesting the mask. Explicit `sanitize_control_tokens=True` requires tokenization with the assistant mask disabled. The tokenizer encodes the rendered prompt with `add_special_tokens=False` because the template supplies the delimiters. [Validation and tokenization](https://github.com/huggingface/transformers/blob/v5.25.1/src/transformers/tokenization_utils_base.py#L3144-L3265) · [Tensor backends](https://github.com/huggingface/transformers/blob/v5.25.1/src/transformers/tokenization_utils_base.py#L680-L726)

## What the Jinja renderer receives

Transformers passes `messages`, `tools`, `documents` and `add_generation_prompt` on every render. It also passes the tokenizer's configured, named special tokens and the caller's extra template variables. The standard token names are `bos_token`, `eos_token`, `unk_token`, `sep_token`, `pad_token`, `cls_token` and `mask_token`. Explicit template variables take precedence over a special token with the same name. [Renderer call](https://github.com/huggingface/transformers/blob/v5.25.1/src/transformers/tokenization_utils_base.py#L3181-L3214) · [Standard token names](https://github.com/huggingface/transformers/blob/v5.25.1/src/transformers/tokenization_utils_base.py#L995-L1004)

| Feature | Behavior to reproduce in a compatible renderer |
| --- | --- |
| `{% generation %}…{% endgeneration %}` | Render the body as usual. When a mask is requested, record its character span so the tokenizer can identify the corresponding tokens. |
| `raise_exception(message)` | Stop rendering and return the template author's error message. |
| `strftime_now(format)` | Format the current local date and time using the supplied format string. |
| `tojson` | Use Python `json.dumps` semantics with `ensure_ascii=False`, `indent=None`, `separators=None` and `sort_keys=False`. Honor overrides, including compact separators. HTML characters such as `<` and `&` remain literal. |
| `break`, `continue` | Enable Jinja's loop-control extension. |
| `dict`, `namespace` | Use the sandboxed variants. The dictionary helper exposes `fromkeys`. Namespace attributes beginning with an underscore are rejected. |
| Whitespace | Use `trim_blocks=True` and `lstrip_blocks=True` and honor explicit whitespace control such as `{%-` and `-%}`. Whitespace changes can alter token IDs. |

The generation block and the generation-prompt flag serve independent purposes. A template can mark historical assistant messages for a mask even if it always leaves the next assistant header to the model. [Transformers Jinja environment](https://github.com/huggingface/transformers/blob/v5.25.1/src/transformers/utils/chat_template_utils.py#L575-L670)

## Multimodal processor options

`processor.apply_chat_template()` shares `conversation`, `chat_template`, `tools`, `documents`, `add_generation_prompt`, `continue_final_message`, `return_assistant_tokens_mask`, `sanitize_control_tokens` and `**kwargs` with the tokenizer. The remaining parameters of its signature are listed below. [Processor signature and implementation](https://github.com/huggingface/transformers/blob/v5.25.1/src/transformers/processing_utils.py#L2421-L2572)

| Parameter | Processor default | Effect |
| --- | --- | --- |
| `tokenize` | `False` | Return rendered text by default. Enable to process text and media. |
| `return_tensors` | `"auto"` | Use the selected processor's own tensor default. |
| `return_dict` | `False` | When tokenizing, enable to receive all named outputs, including available media features. |
| `load_audio_from_video` | `False` | Load the audio track from video inputs for processing. |
| `processor_kwargs` | `None` | Forward preprocessing options, including `padding`, `truncation` and `max_length`. Media-specific options depend on the processor. |

## Inkling 2 Mini

The NVFP4 and UD-Q4_K_XL GGUFs embed the same template as the upstream Inkling 2 Mini checkpoint. It reads `messages`, `tools` and one extra top-level option, **`reasoning_effort`**. Missing or null effort selects `0.9`. A numeric value can range from `0.0` to `0.99`, inclusive. Named values are case-sensitive. [Pinned Inkling template](https://huggingface.co/thinkingmachines/Inkling-2-Mini/blob/fcd43a4241eb71e9f56f5f4d4bb125438cc613d9/chat_template.jinja)

| Name | `none` | `minimal` | `low` | `medium` | `high` | `xhigh` | `max` |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Value | 0.0 | 0.1 | 0.2 | 0.7 | 0.9 | 0.99 | 0.99 |

Inkling accepts the roles `system`, `user`, `assistant` and `tool`. Fields such as `reasoning_content`, `tool_calls`, `tool_call_id` and `name` belong to individual messages. A tool call's `function.arguments` must be a parsed object. The template accepts text parts, emits an image placeholder for user or tool image parts, and rejects audio. It wraps historical assistant messages in `{% generation %}`. Toggling `add_generation_prompt` has no effect on the rendered bytes because the template never reads the flag. [Inkling message rendering](https://huggingface.co/thinkingmachines/Inkling-2-Mini/blob/fcd43a4241eb71e9f56f5f4d4bb125438cc613d9/chat_template.jinja#L40)

## MiniJinja in the Zero binary

CMake invokes Cargo to build the Rust crate in `jinja/` as a static library and links it into `zero`. Rust and Cargo are build tools. Running the engine requires no separate Jinja library, Rust installation or Python interpreter. The production crate depends directly on MiniJinja 2.24.0, with its versions locked in Cargo. The JSON filter uses Zero's existing simdjson 5.3.0. The optional JSON benchmark uses `serde_json` as a development dependency. CMake reads the static library path from Cargo. Set `ZERO_RUST_TARGET` to the Rust target triple when cross-compiling, or supply `CARGO_BUILD_TARGET`. [Cargo manifest](../jinja/Cargo.toml) · [CMake integration](../cmake/JinjaTemplate.cmake)

At chat creation, Zero checks the `inkling2_loop` architecture, the GPT-2 tokenizer, the Inkling control IDs and the EOS/EOT mapping. It compiles the embedded default template and renders a short user message to check the resulting token sequence. A selected template that raises an error because it needs more input can still render when the caller supplies that input. If the GGUF lists several templates without a default, exactly one distinct template must pass the probe. A structured request with a non-null `tools` array selects the named `tool_use` template when present. An empty array also selects it. [Template selection](../src/inkling_chat_template.cpp)

The interactive CLI renders the conversation history on each turn, including prior assistant answers. It reuses the KV cache when its tokens match the rendered prefix and rebuilds the cache when a template changes earlier tokens. It preserves an assistant channel already opened by the template. The CLI passes effort `0` by default. Pass `0.9` to the prompt builder to reproduce the checkpoint default. [Renderer](../jinja/src/template.rs) · [Tokenization](../src/text/jinja_template.cpp) · [CLI integration](../src/model_cli.cpp)

Templates can call `{{ strftime_now('%Y-%m-%d') }}` to insert the local date at render time. The C++ implementation takes one clock snapshot per template application and uses the platform's `strftime` directives. It supports six-digit microseconds (`%f`) and follows the timezone-naive Hugging Face helper for `%z`, `%:z` and `%Z`, which expand to empty strings. [Time formatting](../src/text/jinja_template_time.cpp)

Zero's simdjson-backed `tojson` filter accepts `ensure_ascii`, `indent`, `separators` and `sort_keys` in Hugging Face's positional order or by keyword. For example, `{{ data | tojson(indent=2, ensure_ascii=true) }}` indents each level by two spaces and escapes Unicode in keys and values. By default the filter preserves UTF-8. A string indent is repeated literally at each level. Zero, negative and empty-string indents insert line breaks with no padding. Explicit separators are preserved, including whitespace before a line break. The filter limits generated indentation to 100 million bytes per call. Float spelling follows simdjson. [JSON filter](../jinja/src/tojson.rs) · [Chat regression tests](../src/model_cli_test.cpp)

Generation blocks emit their body. The interactive CLI reports a message rejected by `raise_exception` and accepts a corrected message with the same history. The chat CLI accepts text and text parts. Multimodal preprocessing is outside its interface.

### Applying a template on the CPU

`zero --conversation --model MODEL.gguf --chat-request request.json --apply-chat-template` writes a JSON object with the template's `input_ids` to stdout. This mode needs only Inkling tokenizer and template metadata. It adds no inference-only assistant header. Use `--chat-request -` to read the same JSON from stdin.

The JSON request passes `messages`, `tools`, `documents`, `add_generation_prompt`, `reasoning_effort` and extra top-level variables to the template. The defaults are null for tools and documents, false for the generation prompt and zero for effort. Configured GGUF tokens are available under their Hugging Face names, such as `bos_token` and `eos_token`. Request values take precedence. The renderer recognizes configured special-token spellings such as `[MASK]` in template output and encodes the same spelling in user text as ordinary BPE. It evaluates Jinja expressions on the original UTF-8 strings. When an input contains a possible control spelling, a separate render traces which occurrences came from the input. Templates whose control-token sequence changes during this trace can return an alignment error. Historical assistant messages accept `thinking` and `reasoning` as aliases for `reasoning_content`.

Set `"return_assistant_tokens_mask": true` in the request to also receive `assistant_masks`. This tokenizer option is private to the application. Each mask entry corresponds to one input ID. A token overlapping output from a `{% generation %}` block receives 1, including a BPE token spanning the block boundary. A template with no emitted generation blocks returns all zeros. Templates that transform captured text in ways that prevent reliable alignment can return a mask error. [Tokenization](../src/text/jinja_template_tokens.cpp) · [Reference cases](../evidence/jinja/assistant-masks.json)

Pass `--jinja-dir DIR` to resolve template names such as `{% from "helpers.jinja" import render_tool %}` and `{% include "header.jinja" %}` under an explicit directory. The GGUF still supplies the main template. Relative names can include subdirectories. Imported templates support the same generation blocks and plain-text rendering as the main template, including imports named with an HTML extension. [Template loader](../jinja/src/template.rs)

## Inkling tool calling

`zero --conversation --model MODEL.gguf --chat-request request.json` reads one conversation, generates one complete assistant message and writes it as JSON on stdout. Set `--chat-request -` to read JSON from stdin. Diagnostics go to stderr. Each invocation renders the supplied history from the beginning. Sampling options such as `--temp 0` and `--predict 256` also apply.

```json
{
  "messages": [{"role": "user", "content": "What is the stored value of cobalt?"}],
  "tools": [{"type": "function", "function": {"name": "lookup", "description": "Look up a stored value.", "parameters": {"type": "object", "properties": {"key": {"type": "string"}}, "required": ["key"]}}}]
}
```

A possible assistant response is `{"role":"assistant","content":"","tool_calls":[{"id":"call_1","type":"function","function":{"name":"lookup","arguments":{"key":"cobalt"}}}]}`. Append that message unchanged, then append `{"role":"tool","tool_call_id":"call_1","content":"blue"}` and submit the updated request. Keep the tool definitions with the conversation. The template uses the call ID to recover the function name.

Zero checks that each generated call names a tool declared in this request and carries a JSON object of arguments. An incomplete call or a response cut off at the token limit produces an error before any reply is written. The caller owns tool execution, including validating arguments against its schema and checking the current user's permission for the operation and resource. [Request handling](../src/text/jinja_template_request.cpp) · [Response handling](../src/inkling_chat_reply.cpp)

The initial prototype matched 12 Jinja2 prompt fixtures, three validation errors and five native token-ID fixtures per GGUF. After static integration, a separate comparison against the previous C++ formatter found identical token sequences in 45 cases per GGUF, covering system and user messages, follow-ups, effort values, literal control spellings and non-UTF-8 input bytes.

CTest also checks ten fixed token sequences against both the checkpoint template and an equivalent reformatted version. These CPU tests use the real vocabulary, merges and control IDs. They cover first and subsequent turns, tools and out-of-order tool results, reasoning history and literal control spellings in user-supplied data. [Reference data and test commands](../evidence/jinja/README.md)

## CPU benchmarks

From the repository root, run the prompt benchmark against a local Inkling GGUF and the optional JSON filter comparison separately.

The `history` and `history_with_mask` benchmark cases apply the same three-message request on the CPU. They measure the incremental cost of populating `assistant_masks` for the same input IDs.

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel 2 --target jinja_template_bench
./build/jinja_template_bench /path/to/Inkling-2-Mini-NVFP4.gguf 401
cmake --build build --parallel 2 --target jinja_template_json_bench
```

The prompt benchmark reports median and p95 CPU time. GGUF opening and vocabulary loading happen before timing. `chat_create` includes constructing and destroying the chat formatter. The remaining cases reuse one formatter and measure rendering plus tokenization. A local Release comparison used four runs of 401 samples per implementation, alternating order on the same CPU core. The table shows medians of the four run medians for the NVFP4 GGUF. [Prompt benchmark](../src/jinja_template_bench.cpp)

| Operation | Previous native formatter | Embedded MiniJinja |
| --- | ---: | ---: |
| Create chat | 2.94 µs | 88.17 µs |
| Single user prompt | 2.06 µs | 7.42 µs |
| System and user prompt | 2.35 µs | 9.69 µs |
| Follow-up turn | 1.31 µs | 6.43 µs |

The JSON benchmark times both filters on the same in-memory MiniJinja values. It checks output equality before timing, warms each arm, and reports medians over 16 alternating paired blocks. The serde arm serializes unsorted values directly and materializes an ordered JSON value for recursive sorting. These are filter timings for the specified inputs. The ordinary Inkling text-chat path does not call this filter. [JSON benchmark](../jinja/examples/jinja_template_json_bench.rs)

| Input | Output | simdjson | serde_json |
| --- | ---: | ---: | ---: |
| Tool key | 13 bytes | 0.174 µs | 0.158 µs |
| Unsorted arguments | 73 bytes | 0.753 µs | 0.508 µs |
| 1 sorted tool declaration | 205 bytes | 1.32 µs | 1.67 µs |
| 8 sorted tool declarations | 1,633 bytes | 8.27 µs | 12.25 µs |
| 32 sorted tool declarations | 6,551 bytes | 31.90 µs | 47.91 µs |
