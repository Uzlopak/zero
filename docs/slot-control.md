# Saving and restoring a server slot

Use slot controls to save a particular conversation under a name, resume it
on another slot or clear the active sequence. Zero follows the
[llama.cpp slot action URLs](https://github.com/ggml-org/llama.cpp/blob/master/tools/server/README.md#post-slotsid_slotactionsave-save-the-prompt-cache-of-the-specified-slot-to-a-file).
Loading the model state is deferred until a matching prompt arrives.

Enable the routes at startup with a dedicated private directory and
`--api-key` or `--api-key-file`. Every configured key can control every slot.
Use separate server instances if clients must be isolated from one another.

```sh
build/zero serve -m "$MODEL" --ple "$PLE" \
  --api-key-file "$KEY_FILE" --slot-save-path "$HOME/.zero-slots"
```

Zero creates the final directory if its parent exists. The directory must
belong to the server user, have mode `0700` and be available for an exclusive
lock. Use a separate location for the [automatic disk cache](disk-cache.md).
Saved files contain plaintext prompt tokens and model state, potentially
including older checkpoints held in that slot. They have no automatic size
limit or expiry. Treat them as private data.

## Example

Set `ZERO_API_KEY` to an authorized key. Use `GET /slots` to find an idle
slot with a conversation. These commands save slot 0, erase its live state
and request a restore from the saved file.

```sh
base=http://127.0.0.1:8080
curl -H "Authorization: Bearer $ZERO_API_KEY" "$base/slots"

curl -H "Authorization: Bearer $ZERO_API_KEY" \
  -H 'Content-Type: application/json' -d '{"filename":"session-01.bin"}' \
  "$base/slots/0?action=save"

curl -H "Authorization: Bearer $ZERO_API_KEY" \
  -H 'Content-Type: application/json' -d '{}' \
  "$base/slots/0?action=erase"

curl -H "Authorization: Bearer $ZERO_API_KEY" \
  -H 'Content-Type: application/json' -d '{"filename":"session-01.bin"}' \
  "$base/slots/0?action=restore"
```

- **Save** writes the current sequence and retained checkpoints atomically.
  `n_saved` counts tokens consumed by the model. `n_written` counts file
  bytes. Use a new filename each time. Names start with an ASCII letter or
  digit and may contain letters, digits, dots, underscores and hyphens, up to
  255 characters. Paths, links and overwrites are refused.
- **Restore** checks the file structure, indexes the saved token prefixes
  and keeps the file open. The response includes `pending: true`,
  `n_restored: 0` and the logical index size in `n_read`. Send the full
  conversation on the next completion request. The scheduler prefers an
  idle slot with a matching pending restore. The saved checkpoint must be
  a strict prefix of the prompt because Zero processes at least one token
  to select a reply. Unrelated requests leave the restore pending.
  The first matching request checks [model compatibility](cache-identity.md)
  and the state checksum. A miss starts cold. Check
  `usage.prompt_tokens_details.cached_tokens` on the completion response.
  A new restore replaces a pending one. Model unload and restart discard
  pending restores. The named files remain available.
- **Erase** rewinds the active sequence, cancels a pending restore and
  returns `n_erased`. The next request assigned to that slot skips automatic
  reuse unless an explicit restore matches. Automatic checkpoints can be
  reused on later requests. Erase leaves named files, per-slot prompt
  files and shared cache entries in place. It provides no secure deletion.

A busy slot returns HTTP 409 immediately. Saving an empty slot or reusing a
filename also returns 409. Unknown slot IDs and missing files return 404.
A malformed action or unsafe name returns 400. Without the startup option
the control routes are disabled.
