# Inkling chat token references

`tokenizers.tar.xz` contains two GGUF v3 files with zero tensors. The checkpoint fixture contains `general.architecture`, `tokenizer.chat_template` and every `tokenizer.ggml.*` field, copied from the Inkling-2-Mini NVFP4 GGUF. The UD-Q4_K_XL GGUF has identical values for all of these fields. The second fixture uses the same tokenizer and reformats the embedded template by renaming a macro, changing quoting and spacing, and adding a Jinja comment. The tokenizer assets are distributed under the Apache 2.0 license. [Pinned checkpoint](https://huggingface.co/thinkingmachines/Inkling-2-Mini/tree/fcd43a4241eb71e9f56f5f4d4bb125438cc613d9) · [License](LICENSE)

The expected IDs in `reference.json` were generated with Jinja2 3.1.6 and Hugging Face Tokenizers 0.23.3. The checkpoint template and tokenizer have the following SHA-256 digests.

| Input | SHA-256 |
|---|---|
| `chat_template.jinja` | `53a9035f3255945704b5857657cfb00c1165090c0641c4f782a0cbf268cc16dc` |
| `tokenizer.json` | `7f332727f9a3f093dd452a39cc978e6757627e5dad1b0673aa4e75174f236dd6` |

The reference renderer uses a Jinja sandbox with `trim_blocks` and `lstrip_blocks`, Python JSON serialization with `ensure_ascii=False`, and the CLI default effort of zero. It preserves literal control spellings by marking externally supplied `<` characters during rendering. It then maps template-authored special tokens to their checkpoint IDs, restores the literal characters and encodes the ordinary spans with the checkpoint tokenizer (`encode_special_tokens=True`, `add_special_tokens=False`). For example, a template-authored `<|end_message|>` has ID `200010`. The same standalone string supplied by the user has IDs `27 91 406 62 65752 91 29`.

The `first` cases check the complete prompt for an interactive turn. The `followup` case checks the suffix appended after the previous turns are in the KV cache. Both modes open the assistant text channel. The structured `request` cases open the assistant role so the model can select a channel.

`assistant-masks.json` contains four CPU CLI cases covering Unicode, tool history, a conversation with two assistant turns, and a conversation without assistant history. The expected IDs and masks were generated with the pinned checkpoint, the Transformers 5.25.1 Jinja compiler and assistant-index tracker, and Hugging Face Tokenizers 0.23.3. Each mask bit tests whether the token offset overlaps a reported generation span. [Transformers tracker](https://github.com/huggingface/transformers/blob/v5.25.1/src/transformers/utils/chat_template_utils.py)

Run the CPU regression suite from the repository root.

```sh
cmake --build build --parallel 2 --target zero jinja_template_reference_test
ctest --test-dir build -R '^jinja_(reference|assistant_masks_cli)' --output-on-failure
```

To check the same expected IDs against a full model file, pass its path directly.

```sh
./build/jinja_template_reference_test /path/to/Inkling-2-Mini-NVFP4.gguf evidence/jinja/reference.json
```
