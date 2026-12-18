# Named CLI presets

`--preset FILE NAME` loads defaults from one INI section. The same mechanism
works for single prompts, conversations, `zero serve`, `zero bench` and
`zero bench --generate`. Only include options supported by the command.

Save the following as `local.ini`, replacing the paths with your local files.

```ini
[agent]
model=/models/qwen4.gguf
ple=/models/engram.gguf_file
ctx-size=8192
fit-target=4096
draft=true
top-k=40
min-p=0.05

[code]
model=/models/qwen4.gguf
ple=/models/engram.gguf_file
prompt-file=prompts/bench-code.txt
modes=plain,mtp
n-gen=128
```

```sh
./build/zero serve --preset local.ini agent --fit-dry-run
./build/zero serve --preset local.ini agent -c 16384 --port 8081
./build/zero bench --generate --preset local.ini code -n 64 -r 3
```

- Write long option names without the leading dashes. A command-line value
  overrides the corresponding preset value, including aliases such as `-c`.
- Use `true` to include a switch such as `draft` and `false` to omit it.
  A positive switch has no implicit negative form on the command line.
- Values are literal. Spaces inside a path are allowed. Leave out shell quotes.
  Environment variables and home-directory shortcuts are not expanded.
- Blank lines and lines beginning with `#` or `;` are comments. Duplicate
  sections, duplicate keys and nested presets are errors.
- Use `api-key-file` for server secrets and restrict that file's permissions.

To inspect the local model independently of a preset, run
`./build/zero --inspect-model -m "$MODEL"`. For downloading public model files,
see [the download guide](download.md).
