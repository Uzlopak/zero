# Idle sleep and wake

Use `--sleep-idle-seconds N` to let [zero serve](server.md) release the
loaded model and its sequence state after N idle seconds. The HTTP listener
stays up. The option is off by default. Both `0` and `-1` disable it.

```sh
build/zero serve -m MODEL.gguf --ple ENGRAM.gguf_file \
  --sleep-idle-seconds 300 --prompt-cache /path/to/prompt.cache
```

The server loads the model at startup. The timer starts when the model is
ready and restarts when a request that needs the model finishes. Active
requests and requests queued for a slot keep the model resident. If you use
`--prompt-cache`, the server saves eligible state before unloading. If a
save fails, the server logs the error, keeps the model resident and retries
after another idle period. Without a cache file, in-memory prompt reuse ends
when the server unloads the model.

## What wakes the model

Generation, token counting, tokenization, detokenization and template rendering
all need the model. The first such request waits for the reload. Concurrent
requests share that reload. Allow for startup time in the client's timeout
and keep the model files available. A failed reload returns HTTP 503 with
error code `model_unavailable` to the waiting clients. The server logs the
cause and retries on the next model request.

Host, route, method, authentication and JSON content type checks run before
wake. Request bodies are validated after the model becomes available.
Health checks, the web interface's monitoring requests, model metadata and
stream lookups neither wake the model nor restart the timer.

## Sleep and wake on request

`POST /sleep` releases the model now and keeps the server running, for example
to free the GPU for a benchmark. `POST /wake` loads it again. Neither needs
`--sleep-idle-seconds`.

```sh
curl -sS -X POST http://127.0.0.1:8080/sleep -H 'Content-Type: application/json'
curl -sS -X POST http://127.0.0.1:8080/wake -H 'Content-Type: application/json'
```

Add `-H 'Authorization: Bearer KEY'` when the server has an API key.

`/sleep` waits for the replies in progress, saves the prompt cache if there is
one, releases the model and answers `{"status":"asleep"}`. From the moment it
is asked until `/wake`, requests that need the model get HTTP 503 with error
code `model_asleep`, and picture requests fail too: nothing else loads a model.
This differs from idle sleep, where the next request wakes the model. Health,
metrics and model metadata keep working.

`/wake` answers `{"status":"awake"}` once the model is loaded, also after an
idle sleep. If loading fails it returns 503 and the server stays asleep. Both
routes are safe to repeat. If the prompt cache cannot be saved, `/sleep`
returns 503 and the server goes on answering.

## Making room for a picture

`zero serve --model ... --diffusion-model ... --llm ... --vae ... [--image-mmproj ...]` (or `qwen4 + qwen-image` in the `zero` menu)
serves the chat and Qwen-Image together, with the pictures at `/image`. A picture request waits for the replies in progress; replies
asked for meanwhile wait for the picture. If the picture's largest stage does not fit in the free memory, Qwen4 is saved and unloaded
first, as above, and the next request that needs it loads it again. This needs no idle timeout. Prompts cached in RAM are lost then;
those in `--cache-disk` are not.

## Check the state

`GET /health` stays public and returns HTTP 200. While the model is unavailable
for immediate use, including during reload, its response includes
`"sleeping":true`. The `zero_sleeping` gauge on `/metrics` is then 1.
`/props` still reports the configured slot count, while `/slots` returns an
empty array. Request history and per-model counters start fresh on reload.

To try a sleep cycle without model files, run
`build/zero serve --fake --sleep-idle-seconds 2` and use a second terminal.

```sh
sleep 3
curl -sS http://127.0.0.1:8080/health
curl -sS http://127.0.0.1:8080/tokenize \
  -H 'Content-Type: application/json' -d '{"content":"hello"}'
curl -sS http://127.0.0.1:8080/health
```

For a real model, compare the process's `Pss` in `/proc/PID/smaps_rollup`
before and after sleep, alongside available system memory. Measure the time
from sending a streaming request to the first generated text both after
sleep and while warm. Use the same prompt and cache settings for both.

## Arc 140T wake check

A local HTTP client measured time from sending a request to receiving the
first nonempty text delta for the same short prompt. Qwen4 used MTP, one
sequence, 16 expert slots per layer, a 2,048-token context and a two-second
idle timeout. No prompt-cache file or disk directory was enabled.

| Model state at request arrival | Time to first text |
| --- | ---: |
| Ready | 1.84 s |
| Asleep, confirmed with `/health` | 5.67 s |

Both replies were `Hello.`. The second interval includes reloading. These
are single observations on a shared machine. A [separate cache check](disk-cache.md#arc-140t-check)
measured the change in available memory and reuse after waking.
