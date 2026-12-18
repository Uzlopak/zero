# Constrained output in the CLI

## JSON Schema

Pass `--json-schema-file FILE` to constrain a single reply or every turn in a
terminal conversation. The file contains a JSON Schema directly. Describe the
task in the prompt as usual. The CLI leaves the prompt unchanged.

```sh
cat > answer.json <<'EOF'
{
  "type": "object",
  "properties": {
    "answer": {"enum": ["yes", "no"]}
  },
  "required": ["answer"],
  "additionalProperties": false
}
EOF

build/zero -m MODEL.gguf --ple ENGRAM.gguf_file \
  --json-schema-file answer.json -p 'Is 17 a prime number?' -n 64
```

An allowed reply is `{"answer":"yes"}`. The schema controls the shape and
allowed values of the answer. It cannot verify factual accuracy.

The CLI checks and compiles the file before loading the model. The same
[GPU generation profile](tool-calls.md#gpu-generation-profile) applies as for
the server's JSON Schema responses. For the HTTP API, use
[`response_format`](server.md) on the request.

During generation, the GPU restricts token selection and verifies speculative
drafts against the grammar. Each turn starts from the initial grammar state.
The CLI buffers the answer and validates it once before writing it to standard
output. Diagnostics go to standard error. If a token or context limit leaves
the JSON incomplete, the command fails without printing the partial answer.
Increase `--predict` or shorten the prompt and retry.

## Grammar files

Use `--grammar-file FILE` for text that follows the supported subset of
[GBNF](https://github.com/ggml-org/llama.cpp/blob/master/grammars/README.md).
Choose one of `--grammar-file` and `--json-schema-file` per invocation.

```sh
cat > ticket.gbnf <<'EOF'
# One rule per line. A ticket ID has a project code and three digits.
root ::= project "-" [0-9]{3}
project ::= "OPS" | "WEB"
EOF

build/zero -m MODEL.gguf --ple ENGRAM.gguf_file \
  --grammar-file ticket.gbnf -p 'Extract the ticket ID from "fixed in WEB-321".'
```

The `root` rule matches the whole answer. Rule names start with a lowercase
ASCII letter and can also contain digits and hyphens. A rule can span multiple
lines. Start each definition on a new line.
Forward references, blank lines and `#` comments are allowed.

- Use double-quoted UTF-8 literals, character classes such as `[a-z]` or
  `[^0-9]`, grouping with parentheses and alternatives with `|`.
  A dot matches one Unicode scalar, including a newline.
- Supported escapes include `\n`, `\r`, `\t`, `\\`, `\"`, `\[`, `\]`, `\-`,
  `\^`, `\xXX`, `\uXXXX` and `\UXXXXXXXX` for Unicode scalar values.
- Use `?`, `*`, `+`, `{m}`, `{m,}` or `{m,n}` for repetition. Explicit
  counts range from 0 to 1024. Use `""` for an empty alternative.

## Recursive rules

By default, the GPU tracks nested calls as it generates. A rule can call
itself directly or through other rules. Each recursive cycle must consume
input and have a way to finish. Left recursion and unbounded repetitions
that can repeatedly match empty input are rejected on the stack path.

```sh
cat > nested.gbnf <<'EOF'
root ::= "x"
       | "(" root ")"
       | "[" root "]"
EOF

build/zero -m "$MODEL" --ple "$PLE" --grammar-file nested.gbnf \
  -p 'Please copy this expression exactly: [(x)]'
```

For byte grammars, `--grammar-depth N` optionally bounds simultaneously
active named rules, including `root`, to a value from 1 to 64. Sibling calls
reuse the same depth. At depth 4, the grammar above allows up to three
matching pairs around `x`. Zero expands the bounded calls into a byte
automaton before generation and removes paths that cannot finish at that depth.

## Whole-token matches

Use `<[32]>` for one token ID or `<[32,34-36]>` for a list including a range.
A name such as `<think>` must encode to one token, including the angle
brackets. Prefix a token rule with `!` to exclude the specified tokens.

```text
root ::= <think> !</think>* </think> "done"
```

A token rule consumes one entire token at a token boundary. IDs mentioned
by a token rule cannot also match character rules. End-of-sequence IDs
remain reserved for stopping after a complete match. Omit `--grammar-depth`
when using token rules.

## Limits

Files are limited to 64 KiB, parenthesis nesting to 48 levels and explicit
repetition counts to 1024. The byte automaton supports 8,192 live states.
The stack program supports up to 16 MiB of instructions and allocates about
96 MiB of GPU workspace per active sequence on first use. A sequence can
store 4,194,304 return frames. Each token search can visit 65,536 instructions,
hold 1,024 pending alternatives and use 2,048 temporary return frames. A row
retains up to 1,024 configurations. Exceeding these limits fails generation.
Simplify ambiguous alternatives or use a bounded byte grammar if needed.

The GPU allows a stop token only after a complete match. Leave room for
that token in the generation budget. If a limit cuts off generation before
the stop token, the CLI reports failure and withholds the answer.
