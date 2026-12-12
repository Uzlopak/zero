# Hugging Face chat templates and Rust MiniJinja

This reference covers the chat-template API in **Hugging Face Transformers 5.25.1** and the Jinja environment it provides. The public API has a fixed signature. Each checkpoint can also read arbitrary named variables from its template, so the complete list for a model comes from the API **and** that model's template. For byte-exact compatibility, use the tagged Transformers implementation as the reference. [Hugging Face template guide](https://huggingface.co/docs/transformers/en/chat_templating_writing) · [Transformers 5.25.1](https://github.com/huggingface/transformers/releases/tag/v5.25.1)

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
| `**kwargs` | Empty | Additional **template** variables, such as a checkpoint's `reasoning_effort`. The checkpoint determines their names and accepted values. |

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

## MiniJinja in the Zero binary

CMake invokes Cargo to build the Rust crate in `jinja/` as a static library and links it into `zero`. Rust and Cargo are build tools. Running the engine requires no separate Jinja library, Rust installation or Python interpreter. The production crate depends directly on MiniJinja 2.24.0, with its versions locked in Cargo. The JSON filter uses Zero's existing simdjson 5.3.0. CMake reads the static library path from Cargo. Set `ZERO_RUST_TARGET` to the Rust target triple when cross-compiling, or supply `CARGO_BUILD_TARGET`. [Cargo manifest](../jinja/Cargo.toml) · [CMake integration](../cmake/JinjaTemplate.cmake)

`zero serve` compiles the GGUF's `tokenizer.chat_template` when it loads a Qwen4 model and refuses a GGUF without one. Each request is rendered from its JSON (`messages`, `tools`, `documents`, `add_generation_prompt` and extra top-level variables such as `reasoning_effort`) and encoded with the model's tokenizer. A request with a non-null `tools` array selects the named `tool_use` template when the GGUF has one. [Template compilation](../src/serve/serve_backend_chatml.cpp) · [Request handling](../src/text/jinja_template_request.cpp) · [Renderer](../jinja/src/template.rs)

The interactive CLI (`zero --conversation`) does not use the template: it builds Qwen4's ChatML prompt directly, with thinking off. [Prompt builder](../src/cli/run.cpp)

Templates can call `{{ strftime_now('%Y-%m-%d') }}` to insert the local date at render time. The C++ implementation takes one clock snapshot per template application and uses the platform's `strftime` directives. It supports six-digit microseconds (`%f`) and follows the timezone-naive Hugging Face helper for `%z`, `%:z` and `%Z`, which expand to empty strings. [Time formatting](../src/text/jinja_template_time.cpp)

Zero's simdjson-backed `tojson` filter accepts `ensure_ascii`, `indent`, `separators` and `sort_keys` in Hugging Face's positional order or by keyword. For example, `{{ data | tojson(indent=2, ensure_ascii=true) }}` indents each level by two spaces and escapes Unicode in keys and values. By default the filter preserves UTF-8. A string indent is repeated literally at each level. Zero, negative and empty-string indents insert line breaks with no padding. Explicit separators are preserved, including whitespace before a line break. The filter limits generated indentation to 100 million bytes per call. Float spelling follows simdjson. [JSON filter](../jinja/src/tojson.rs)

Generation blocks emit their body and record their character span for `assistant_masks`. A message rejected by `raise_exception` ends the request with the template author's message. Multimodal preprocessing is outside the interface.
