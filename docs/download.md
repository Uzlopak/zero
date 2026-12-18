# Download one model file

`zero download` fetches one public Hugging Face model repository file. Provide
the repository, the exact file path inside it and a new local filename. For
example, after setting `REPO`, `REVISION` and `FILE` from the model's file list,
run the following command.

```sh
mkdir -p models
build/zero download --repo "$REPO" --revision "$REVISION" \
  --file "$FILE" --output models/model.gguf
```

| Argument | Meaning |
| --- | --- |
| `--repo OWNER/REPO` | Public model repository, without a URL or leading slash |
| `--file PATH` | Exact repository-relative path, including any subdirectories |
| `--output FILE` | New local file in an existing directory |
| `--revision REF` | Optional branch, tag or commit, defaulting to `main` |

For reproducible downloads, use a full commit ID. For split weights, run the
command once per shard and preserve the original shard names. Download any
required engram separately. Inference uses local files and never triggers a
download automatically.

Zero launches `curl` from `PATH` with its user configuration disabled and an
empty environment. It uses HTTPS, follows up to five HTTPS redirects and
supplies no credentials. Gated and private repositories require a separate
authenticated workflow. Proxy and certificate overrides from the environment
are also absent.

A successful transfer needs a final HTTP 200 response and nonempty output.
Zero stages bytes on the destination filesystem, syncs them and publishes
the file without replacing an existing path or symlink. Filesystems without
support for unnamed staging use a temporary sibling file. A hard interruption
can leave that temporary file behind. Failed downloads do not resume.
Verify the published model's checksum against a trusted source before use.
