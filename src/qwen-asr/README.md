# Qwen3-ASR on Intel Level Zero

## Offline transcription

The default build includes `zero asr`. Point `ASR_DIR` at a local
Qwen3-ASR-0.6B directory with the model, configuration files,
`vocab.json`, `merges.txt` and `tokenizer_config.json`. Use a 16 kHz mono
or stereo PCM16 WAV file with at least 201 samples per channel.

```bash
build/zero asr --model "$ASR_DIR" --audio "$WAV"
build/zero asr --model "$ASR_DIR" --audio "$WAV" --language English \
  --context "Local names and terminology" --max-tokens 1024 --output json
```

Omit `--language` for automatic detection. Text output contains the
transcript. JSON includes `language`, `text` and `exhausted`. The output
budget defaults to 1,024 tokens per chunk. Text mode warns on stderr if
generation reaches this limit. The [transcriber](transcriber.hpp) also
accepts normalized 16 kHz mono floats and a stop token. Two independent
calls can [share decoder steps](#independent-decoder-batching). Additional
library callers wait for a slot. Cancellation is checked between submissions.

The [WAV mapping](../audio/wav_file.cpp) borrows the original PCM bytes.
Keep the file unchanged throughout transcription. The [chunk planner](chunks.cpp)
searches five seconds on either side of the 1,200-second boundary for the
lowest-energy 100 ms window. It splits at the quietest sample in that
window. The PCM path converts only this search region on the host. Split
fragments shorter than half a second get zero padding. Each chunk has
independent KV and reuses the loaded weights. Text is concatenated in
source order and adjacent duplicate language labels are collapsed.
The tests exercise the real 1,200-second split threshold on mono and
stereo PCM. An integration run with an 11-second split interval joined
the JFK and Chinese clips with both transcripts intact and language
`English,Chinese`. A separate 51.2-second input with a long silent gap
exercised multi-batch prefill.

### Long recordings

Use `--chunk-seconds N` for offline files to target 1–1,200 seconds per
recognition prompt. The default is 1,200. The search radius is the smaller
of five seconds and one quarter of the target, so chunks can exceed the
target. The CLI plans one cut at a time and releases consumed file pages
after encoding. PCM16 conversion uses the same fixed scale throughout.
The model stays loaded. Each chunk receives the supplied context, language
setting and full token budget with fresh decoder state. Check `exhausted`
for truncation in any chunk. An exhausted chunk is still followed by the
next chunk. Shorter targets can help when speech exceeds the token budget.
They cannot guarantee a complete transcript.

```bash
build/zero asr --model "$ASR_DIR" --audio speech.wav --chunk-seconds 60 --output json
```

Default joins follow Qwen's literal concatenation. With shorter targets,
the CLI inserts a space between nonempty pieces in the same recognized
language except Chinese, Cantonese, Japanese and Thai. It retains repeated
words. The boundaries are source sample positions. Word timestamps require
a separate aligner.
This option is independent of live streaming and cannot be used with `--stream`.

The split planner preserves every sample and original offset. On recordings
that need multiple chunks, the transcriber then skips whole eight-second
windows of digital silence at either edge of each chunk. Every channel
must be exactly zero. Internal gaps stay in place. At least half a second
remains for inference, including padding on short tails. Single-chunk
input follows the original reference path. Skipping leading silence
changes the decoder positions and can change the transcript.

Reproduce the production boundary case with the two corpus WAVs.

```bash
cmake -S . -B build -DZERO_BUILD_QWEN_ASR_TESTS=ON
cmake --build build --target asr_transcribe_bench asr_pcm asr_long_recording
build/asr_pcm build/ze/asr_pcm16_to_f32.bin --long
build/asr_long_recording build/asr_transcribe_bench "$ASR_DIR" build/qwen-asr/corpus \
  --save-wav build/asr-boundary.wav
```

The 1,201.2-second test places the JFK clip immediately before the first
quiet split and Chinese speech two seconds later. On Arc 140T a diagnostic
run including all 1,184 seconds of leading zeros took 517.6 s and returned
only the Chinese text. After skipping those windows the same file took
1.80 s excluding model load. Both transcripts matched their isolated
runs exactly, in order, with language labels `English,Chinese`. The process
peaked at 1.85 GiB RSS including startup. RSS excludes device allocations.
This fixture measures recovery of sparse speech. Omit `--save-wav` to
repeat without exporting the file. The tool refuses to overwrite a file.

### Sustained speech

The [Qwen reference](https://github.com/QwenLM/Qwen3-ASR/blob/main/qwen_asr/inference/utils.py)
targets 1,200 seconds. [vLLM's Qwen3-ASR adapter](https://github.com/vllm-project/vllm/blob/main/vllm/model_executor/models/qwen3_asr.py)
uses the checkpoint's [30-second chunk length](https://huggingface.co/Qwen/Qwen3-ASR-0.6B/blob/main/preprocessor_config.json)
and [searches before the limit](https://github.com/vllm-project/vllm/blob/main/vllm/multimodal/audio.py).
The 30-second experiment below uses Zero's symmetric pause search.
All timings come from Zero.

The Arc 140T experiment used seconds 30–210 of Chris Goringe's
[LibriVox reading](https://www.archive.org/download/pride_and_prejudice_librivox/prideandprejudice_01-03_austen.mp3)
of *Pride and Prejudice*. Each setting ran three times without profiling,
including the first transcription and two warm repetitions. Model load
was excluded. The baseline used the original full-file path at `de12e21`.
The new default reproduced its transcript and 644-token count.

| Target | Wall median (range) | First token median | Audio seconds/s | Peak decoder KV | Tokens |
|---|---:|---:|---:|---:|---:|
| Single prompt | 49.30 s (49.30–49.69) | 10.68 s | 3.65 | 369.6 MiB | 644 |
| 60 s near pauses | 28.15 s (26.56–28.33) | 1.75 s | 6.39 | 202.8 MiB | 658 |
| 30 s near pauses | 23.15 s (23.02–23.49) | 0.78 s | 7.78 | 161.9 MiB | 676 |

All settings produced stable text without exhaustion. Peak process RSS
including startup was about 1.85 GiB. KV figures are the largest
allocated decoder K/V buffers summed across layers for one chunk. They
exclude weights, encoder and scratch. The CLI returns text at completion.
First-token latency measures the internal decoder.

The 30-second target produced seven chunks, including a 0.64-second
tail. All 541 normalized words matched the single prompt in order, with
no repeated words at the six joins. Case and punctuation differed.
For long speech, try `--chunk-seconds 30` first and check the wording.

With a 60-second target, cuts at 58.638 and 121.338 s had no repeated words and no
edits within five words of either join relative to the single prompt.
Elsewhere, “nonsense” became “nonce” and “over scrupulous” became
“overscrupulous”. Hard cuts at 60 and 120 s also changed “Morris” to
“orders” at the first join. Against 544 normalized words from the
[printed text](https://www.gutenberg.org/ebooks/1342), the single prompt
had 2 insertions, 5 deletions and 14 substitutions. Both 60-second variants
had 2, 6 and 16 respectively. The book is an approximate reference and
includes spelling and abbreviation differences. This is one reader and
one excerpt. Keep shorter targets opt-in.

With the optional reference tools enabled, save the linked MP3 as
`source.mp3`. The 180-second WAV has SHA-256
`a96c22891200ef5e27db72808d988c764fa105038fa7fee5dcf32894976e2f85`.
The excerpt below uses the Gutenberg file with SHA-256
`3f6bb9d6f78e0293b56acd4714dd68cb7d6d1d293402031ce9d5a216bcaf9d75`.
Check the excerpt boundaries if that edition changes.

```bash
cmake --build build --parallel 4 --target asr_speech_fixture asr_transcribe_bench asr_segment_sweep
build/asr_speech_fixture source.mp3 build/speech180.wav 180
curl -fLsS https://www.gutenberg.org/cache/epub/1342/pg1342.txt -o build/novel.txt
sed -n '707,785p' build/novel.txt | \
  sed '/^\[Illustration:/,/^\[_Copyright/d; s/--though.*//; s/_//g; s/\r//g' >build/known.txt
for target in 1200 60 30; do
  build/asr_transcribe_bench "$ASR_DIR" build/speech180.wav 3 1024 "$target" build/known.txt
done
build/asr_segment_sweep --bench build/asr_transcribe_bench --model "$ASR_DIR" \
  --audio build/speech180.wav --seconds 60 --runs 2 --reference build/known.txt
```

The optional final argument scores the decoded pieces after timing.
`chunks[].end` is the exclusive split point. `offset` and `frames` describe
the retained source interval after edge trimming. All counts including
`padding` are in frames per channel.

### Recording uploads

Use the WAV exported by the bilingual check. The [upload benchmark](../bench/asr_recording_io.cpp)
plans the same 22 raw ranges for each path, including zeros, and times
delivery of 38,438,526 bytes to one reusable device buffer. Each process
uses one warmup and 15 timed passes. Running in both orders gave the
following medians. These timings exclude planning and inference.

| Source | Median per pass, forward / reverse | Peak process RSS | Extra host staging |
|---|---:|---:|---:|
| Mapped views | 51.8 / 48.6 ms | 109.6 MiB | 0 |
| Release consumed pages | 44.0 / 49.7 ms | 74.9 MiB | 0 |
| Bounded `pread` | 25.0 / 19.4 ms | 74.7 MiB | 1,760,000 bytes |

The production file path releases pages. It limits resident input without
an additional staging allocation. Explicit reads won the upload test but
the saving was only tens of milliseconds for 20 minutes of PCM. No
end-to-end speedup from an extra staging copy has been established.

```bash
cmake --build build --target asr_recording_io
for mode in view discard pread pread discard view; do
  build/asr_recording_io build/asr-boundary.wav 60 "$mode"
done
```

### Upload versus decoder context

The original long run took 515.9 s to its first token. The decoder had
already reached prefill when sampled, advancing 32 positions per batch
through a prompt of about 15,550 positions. Each query still attends to
all earlier keys. The bounded scratch buffer limits memory use while
total attention work grows quadratically with prompt length.

The separate `asr_pcm --long` benchmark stages, copies and converts
19,120,000 frames using a fresh command list and preallocated buffers.
The `device_copy` median over 15 samples was 5.32 ms for mono and 9.47 ms
for stereo. This excludes file I/O, allocation and model inference.
For a first-token check, concatenate the 11 s JFK waveform one, four
or eight times and run `build/asr_transcribe_bench "$ASR_DIR" "$WAV" 4 1`.
Median time to the first token over three warm runs was 354 ms, 1,467 ms
and 3,426 ms respectively. These runs stop at one token and do not
measure transcription accuracy.

The [sustained speech comparison](#sustained-speech) measures the effect
of bounding decoder attention work through independent prompts.

### Segment comparison

On 15.05 seconds of continuous English speech (the normalized `asr_en`
fixture converted to 16 kHz PCM16), the three warm runs gave median
transcription times of 1,715 ms for the full recording, 2,006 ms for
eight-second cuts and 2,579 ms for four-second cuts. Eight-second cuts
matched the continuous decode after ignoring case and punctuation.
Four-second cuts changed one word out of 36. Neither introduced insertions
or deletions. The comparison uses the continuous decode as a control.
This short clip gives no evidence that shorter cuts help sustained speech.

```bash
cmake --build build --parallel 4 --target asr_transcribe_bench asr_segment_sweep
build/asr_segment_sweep --bench build/asr_transcribe_bench \
  --model "$ASR_DIR" --audio "$WAV" --seconds 4 8 --runs 3
```

Each cut gets its own process. Warm times exclude model loading, lock
waiting and writing the temporary WAVs. Use `--reference transcript.txt`
to compare both paths with known words.

## Streaming transcription

```bash
build/zero asr --model "$ASR_DIR" --audio speech.wav --stream
build/zero asr --model "$ASR_DIR" --audio - --stream < microphone.pcm
```

The WAV path accepts mono or stereo. Stdin accepts signed little-endian
mono PCM16 at 16 kHz without a header. Each line is a complete replacement
hypothesis with `frames` per channel, `final`, `language`, `text` and
`exhausted`. The first partial is flushed after 32,000 frames. Updates
continue at two-second intervals across recognition windows. The first
two partials of each window can change freely. Later updates roll back five tokens and
back up further if needed to preserve UTF-8. A short last chunk keeps at
least one prior token when possible. EOF flushes the tail or marks the
last exact hop final without decoding it again. The minimum is 201 frames,
the maximum is 1,200 seconds, and partial PCM samples at EOF are rejected.
Live input is available through the CLI and [C++ API](transcriber.hpp).
HTTP uploads still take a complete WAV.

The [pause detector](stream_pause.hpp) starts listening for a quiet
100 ms interval after 25 seconds. Every 20 ms it compares the energy
of the last 100 ms across all channels with the 90th percentile of
100 ms blocks in the first 25 seconds. The threshold relaxes from
about 30 dB below that reference to 18 dB below it by 30 seconds.
The first qualifying interval ends the window. At 35 seconds the
window ends even during speech. No future samples are needed.

At each cut, the transcriber finishes the current text, releases its KV
and clears the rollback history. It keeps the model and supplied context.
`committed_frames` counts source frames through the last cut.
`committed_bytes` is the length of the stable UTF-8 prefix in `text`.
When `final` is true, the entire text is final. A truncated committed
window keeps `exhausted` true. An EOF fragment shorter than 201 frames
after a cut gets zero padding without advancing the source clock.

One stream owns its PCM, frontend buffers and decoder KV. Serialize operations
on streams sharing a transcriber. The default PCM allocation reserves at most
1,120,000 bytes mono or 2,240,000 bytes stereo. Reuse uploads only new PCM
samples and keeps a short float waveform suffix on the GPU. It retains raw
log-mel values for the active window and recomputes the mutable STFT tail.
A regular two-second update adds 200 frames and computes 203 STFT frames.
Two are halo frames and one is the previously mutable frame. The first update
computes all its frames. The frontend recalculates the global maximum and
normalizes all mel frames on every update. A new peak can change the clipping
floor for old frames, so their normalized values cannot simply be reused.

A four-byte mel peak readback determines whether encoder and decoder KV reuse
is valid. Reuse starts only after a complete eight-second encoder window plus
40 samples of right context. For every stable window, skip 104 tower rows and
their decoder KV prefill. Always recompute the mutable audio and text suffix.
A peak change forces the tower and decoder to replay the full active window,
while the frontend still reuses raw log-mel values. When KV grows in
256-position units, the decoder copies only the fixed prompt and stable audio
prefix on the GPU. It replaces one key or value buffer at a time to limit
temporary storage. Full replay mode uploads the whole active PCM window and
recomputes the frontend and model on each update.

Frontend device memory includes input and waveform buffers, raw and normalized
mel, and retained power, flags and tail scratch. Allocations can exceed live
data because buffers grow by capacity. PCM and KV are accounted separately.
A pause cut resets frontend state, KV and rollback history. EOF processes the
remaining tail or marks an exact-hop partial final, then releases the stream.
Cancellation or an error also releases the stream. The C++ API also accepts
`StreamPolicy::continuous` for unbounded history within the 1,200-second input
limit. This policy reserves the full PCM stream capacity.

### Streaming benchmarks

Build the opt-in ASR targets below first. Set `JFK_WAV` to the 11-second
mono 16 kHz JFK fixture.

```bash
cmake --build build --parallel 4 --target asr_stream_bench asr_stream_fixtures asr_stream_compare
build/asr_stream_fixtures --wav "$JFK_WAV" --out build/stream
build/asr_stream_bench "$ASR_DIR" build/stream/long.wav 3 both >build/stream/paired.jsonl
build/asr_stream_compare build/stream/paired.jsonl
ZERO_ASR_TEST_MODEL="$ASR_DIR" ZERO_ASR_TEST_WAV="$JFK_WAV" \
  ctest --test-dir build -R '^(asr_stream_cli|asr_http_overlap|qwen_asr_stream_reuse)$' --output-on-failure
```

Each `asr_stream_bench` event reports `frontend_upload_bytes` for PCM bytes
uploaded on that update, `frontend_stft_frames` for computed STFT frames,
`frontend_retained_bytes` for retained frontend device buffer capacity, and
`frontend_ms` for the frontend through normalized mel, before tower execution.
Replay reports zero retained frontend bytes because its temporary buffers are
released. The frontend count excludes host PCM and decoder KV, which have their
own counters. An exact-hop final reports zero incremental work because it does
not run another decode.

For an isolated frontend comparison, build and run the standalone benchmark.
It accepts a mono or stereo 16 kHz PCM16 WAV and does not load a model.

```bash
cmake --build build --parallel 4 --target asr_stream_frontend_bench
build/asr_stream_frontend_bench build/ze build/stream/long.wav 3 >build/stream/frontend.csv
```

The benchmark processes successive two-second prefixes and the final tail.
Each run starts with fresh incremental state. It performs one warmup run,
then alternates full and incremental execution order across runs and updates.
Timing covers allocation, upload and GPU work through normalized mel, but
excludes setup and output verification. Each update checks normalized mel and
the peak bit for bit against the full frontend. CSV rows identify the phase,
run, update and sample count, followed by full and incremental times in
milliseconds, upload bytes, STFT frame counts and retained incremental device
buffer bytes. This isolates frontend work and does not measure the tower or
decoder.

On Arc 140T, ten measured paired runs followed a separate warmup using aligned
host PCM as in the stream. Normalized mel and peak bits matched at every
update. The table shows median total frontend time through normalized mel per
clip, plus total PCM upload bytes and STFT frames across its updates. The
50-second clip ran continuously without pause cuts.

| Clip | Full / incremental time | Full / incremental upload bytes | Full / incremental STFT frames |
|---|---:|---:|---:|
| 11 s JFK | 15.04 / 10.03 ms | 1,312,000 / 352,000 | 4,100 / 1,115 |
| 22 s doubled JFK | 36.85 / 14.71 ms | 4,224,000 / 704,000 | 13,200 / 2,230 |
| 50 s continuous | 158.50 / 42.59 ms | 20,800,000 / 1,600,000 | 65,000 / 5,072 |

The 22-second clip retained at most 5,038,976 bytes in incremental frontend
buffers. An end-to-end reuse comparison of `b4da4f0` and the incremental path
used ABBA order with a warmup per arm and two timed passes per arm, producing
four observations per version. Mean time changed from 2.530 to 2.432 seconds
for 11 seconds of JFK and from 5.131 to 5.170 seconds for the doubled clip.
Token IDs and text matched at every event. The end-to-end results are mixed
and do not show a consistent gain.

The following historical measurements predate the incremental frontend. On
Arc 140T with two copies of JFK, three alternating pairs produced the same
generated IDs, text, language and exhaustion at all 12 events per run. The
benchmark uses a 256-token budget per update. It excludes model startup and
capture time.

| Mode | Median total | First partial | Partial p50 / p95 | Median close | Real-time factor | Peak retained KV |
|---|---:|---:|---:|---:|---:|---:|
| Replay | 6.714 s | 388 ms | 616 / 864 ms | <0.01 ms | 0.305 | 0 |
| Reuse | 5.579 s | 344 ms | 465 / 768 ms | 30.46 ms | 0.254 | 84 MiB |

Five updates per run reused audio rows. Both modes retained up to 704,000
PCM bytes and revised at most one byte of prior text. The first partial
executes the same path in both modes. The close time includes freeing KV
on this exact-hop recording. All 15 partials that actually reused KV
were faster, with a median paired saving of 193 ms. Early and rebuilt
updates showed mixed results.

A separate single pair used seconds 30–80 of Chris Goringe's
[LibriVox reading of Pride and Prejudice](https://www.archive.org/download/pride_and_prejudice_librivox/prideandprejudice_01-03_austen.mp3).
With the optional reference targets enabled, run
`build/asr_speech_fixture source.mp3 speech.wav` on that recording.
The [fixture tool](../../tests/asr/speech_fixture.cpp) decodes the
44.1 kHz stereo interval, averages channels in FP64, and resamples to
16 kHz mono PCM16. The resulting WAV has SHA-256
`fe69cfbaaaa78c35c0817779fcdbb4829afa06fd30686ca7ac3d90b89b4e7ca6`.
Use the same benchmark with `1 both --continuous`. All 26 events matched across modes.
Replay took 31.00 s and reuse took 21.29 s. Reuse skipped work on 17 of
25 partials and retained up to 140 MiB of KV. At 48 s the KV allocation
grew from 112 to 140 MiB and prefill restarted. That update took 2.09 s.
Each mode exceeded two seconds once. This diagnostic predates the fix
for prefix reuse across allocation growth.

The C++ benchmark records `previous_kv_bytes` and `kv_grew` on each event.
Initial allocation and final release are excluded from growth. Inspect
`reused_rows` and `update_ms` on those events to distinguish a preserved
prefix from a full replay.

On the same 50-second clip, two runs per version with `2 reuse` showed
the following update latencies. Every generated ID, language, transcript
and exhaustion flag matched the saved replay at all 26 events per run.

| Audio received | Before growth fix | After growth fix | Reused audio rows after fix |
|---|---:|---:|---:|
| 16 s | 684–694 ms | 535–550 ms | 104 |
| 32 s | 1,273–1,303 ms | 758–811 ms | 312 |
| 48 s | 2,028–2,080 ms | 1,101–1,103 ms | 520 |

Total processing time fell from 21.06–21.53 s to 18.87–19.15 s. Both
updated runs reused 20 of 25 partials and stayed below two seconds per
update. Peak retained KV stayed at 140 MiB. That counter excludes the
temporary overlap of one old buffer with its replacement.

The comparison tool also simulates a serial consumer receiving 16 kHz
audio in real time. Each event waits for both its audio and the previous
event. An exact-hop final arrives at the same time as the last partial.
The simulated delays exclude capture, scheduling and transport overhead.

[The reference driver](../../tests/asr/reference_transcript.cpp) implements
Qwen's streaming schedule with the window-masked eager CPU backend for
generation. Run `build/asr_reference stream --model "$ASR_DIR"`
and one or more WAV paths, then pass the JSON lines to `build/asr_stream_compare`
with `--reference FILE --clip BASENAME`. On JFK, Chinese speech and the
late impulse, 11 of 13 events matched. A comma in place of a semicolon
at 10 seconds on JFK carried through to the final result. With
`--native-features build` the same CPU backend matched all 13 events.
The ordinary reference comparison reports the mismatch as a failure.

### Streaming with independent windows

The default streaming policy uses pauses. On the [three-minute reading](#sustained-speech)
it cut at 30.28, 65.28, 100.18, 131.24 and 162.12 seconds. The second cut
used the 35-second fallback. Four cuts found a quiet interval. One paired
Arc 140T run matched all 91 emitted events across replay and reuse,
including the committed prefix, token IDs, language, text and exhaustion.

| Policy | Total processing | Partial p50 / p95 / max | Late partials | Peak retained KV |
|---|---:|---:|---:|---:|
| Pause cuts, replay | 84.02 s | 869 / 1,593 / 1,889 ms | 0 | 0 |
| Pause cuts, reuse | 58.68 s | 629 / 983 / 1,301 ms | 0 | 112 MiB |

Reuse skipped work on 56 of 90 partials. The final transcript had 20
word edits against the approximate book reference, the same count as
fixed 30-second cuts. No join repeated a word. The only edits within
five words of a join were “new comers” rendered as “newcomers” near
162 seconds. Every partial met the simulated two-second deadline on
this clip. A general accuracy advantage over fixed cuts remains unproven.

```bash
build/asr_stream_bench "$ASR_DIR" build/speech180.wav 1 both >build/pauses.jsonl
build/asr_stream_compare --windows build/known.txt build/pauses.jsonl
```

The same input exposed a latency limit with growing history. In a
diagnostic continuous reuse run, the first update over two
seconds arrived at 74 s. It took 3.47 s with zero reused rows. At 80 s an
update took 2.04 s despite reusing 936 audio rows. The last observed update
at 142 s took 4.45 s. We stopped this run to benchmark shorter windows.
The continuous run has no final transcript or paired replay measurement.

The benchmark can open a fresh stream for each fixed window while keeping
the normal two-second update interval. A five-second window flushes its
last second at close. A 30-second window ends on an exact update. These
cuts use no lookahead or pause search. Pass `--continuous` to suppress
additional cuts inside each fixed window.

| Window | Joins | Processing time | Partial p95 / max | Peak retained KV | Insert / delete / substitute |
|---|---:|---:|---:|---:|---:|
| 5 s | 35 | 46.54 s | 687 / 798 ms | 0 | 4 / 9 / 18 |
| 30 s | 5 | 57.22 s | 938 / 1,292 ms | 112 MiB | 2 / 5 / 13 |

These are single paired runs on Arc 140T with reuse enabled for the timed
column. Timing sums all updates and closes, excluding startup, capture,
file handling and stream creation. The 30-second test used a fresh process
per window. The five-second test kept the weights loaded. All 108 and 96
events respectively matched their own full replay in token IDs, text,
language and exhaustion. Replay took 46.22 s and 74.31 s respectively.
Five seconds is too short to reuse an eight-second encoder window. The
zero indicates no KV retained between updates. The 30-second streams
reused rows on 58 of 90 partials.

Neither setting missed a simulated two-second partial deadline. Comparing
the joined transcripts to 544 normalized book words gave 31 edits at five
seconds and 20 at 30 seconds. At 125 s, the shorter windows repeated
“of” between “share of” and “of beauty”. The 30-second joins had no repeated
words or insertions or deletions within five words of a boundary.
Differences elsewhere can also come from changed context. These results
cover one reader and an approximate reference. Longer conversations with
several speakers still need validation.

To repeat with one model load per window size, use the WAV and text from
[sustained speech](#sustained-speech) and a fresh output directory.

```bash
cmake --build build --parallel 4 --target asr_stream_bench asr_stream_fixtures asr_stream_compare
root=$(mktemp -d build/asr-windows.XXXXXX)
for seconds in 5 30; do
  dir="$root/$seconds"
  build/asr_stream_fixtures --wav build/speech180.wav --out "$dir" --split-seconds "$seconds"
  mapfile -t parts < <(printf '%s\n' "$dir"/part*.wav | sort -V)
  build/asr_stream_bench "$ASR_DIR" "${parts[0]}" 1 both "${parts[@]:1}" --continuous >"$dir/events.jsonl"
  build/asr_stream_compare --windows build/known.txt "$dir/events.jsonl"
done
```

The comparison verifies every replay/reuse pair before scoring one final
transcript per window. It also accepts multiple logs in recording order.
The simulated timeline carries unfinished work across each close. The
summary separates updates that reused audio rows from rebuilds following
a retained cache. `first_late_audio_s` and `longest_late_streak` include
queueing delay. A tail below 201 frames borrows just enough samples from
the previous window to meet the encoder minimum.

## HTTP transcription

Add `--asr-model DIR` to the server command. The transcriber loads into
a separate Level Zero context. Omit the option to disable audio and avoid
loading any ASR weights. The following example uses a CPU echo server for
chat with real GPU speech recognition. Replace `--fake` with the usual
Qwen4 model and PLE arguments to generate answers.

```bash
build/zero serve --fake --asr-model "$ASR_DIR" --port 8080
curl -fsS http://127.0.0.1:8080/v1/audio/transcriptions \
  -F "file=@$WAV;type=audio/wav" -F model=qwen3-asr -F response_format=json
```

Send one file as multipart form data. The entire body must fit in 8 MiB.
WAV requirements match the CLI. The server reads only uploaded bytes,
ignores the supplied filename and never fetches a URL. Optional fields
are `model` (`qwen3-asr`), `language` (a full language name), `prompt`
(up to 4,096 UTF-8 bytes) and `response_format` (`json` or `text`).
JSON includes `text`, `language` and `exhausted`. The limit is 1,024
generated tokens. Plain text and chat return HTTP 422 for a truncated
transcript.

For chat, include up to eight parts of the following form in user messages.
The data field contains standard base64 of the complete WAV file.

```json
{"type":"input_audio","input_audio":{"format":"wav","data":"<base64 WAV>"}}
```

The server validates all audio parts before inference, transcribes them in
order and substitutes JSON-escaped text before template rendering, token
counting and cache lookup. Count and template endpoints therefore run ASR
too. Native transcription and audio chat share two ASR slots. A third
request receives HTTP 429 immediately. Disconnects and shutdown
cancel between submissions. Idle unload drops the ASR model together with
the chat engine.

```bash
tests/asr/bench_http.sh build/zero "$ASR_DIR" "$WAV" 6
```

The loopback check measures multipart latency, verifies repeatability and
compares plain text with the transcript handed to the echo chat backend.
On the 11-second JFK clip, the first request took 1.262 s. Five warm
requests had median 1.155 s and maximum 1.168 s. These exclude startup.
The C++ loopback test also checks both slots and HTTP 429 at capacity, observes cancellation
after the client disconnects and verifies recovery. The [mixed HTTP
benchmark](../../docs/mmproj.md#http-mixed-traffic-and-image-cache-measurements)
requires room for all three models. A two-slot 512-token estimate with
checkpoints off reached 25,481 MiB including the two additional weight
payloads, before their scratch and a 2,048 MiB reserve. Only 22,588 MiB
was available at the time. Mixed throughput remains unmeasured.

## Independent decoder batching

The [queue](decoder_queue.cpp) starts a lone request immediately. A second
caller can join between generated tokens. Encoding and prompt prefill run
separately on the same queue, then the [decoder](decoder_select.cpp) combines
one ready token from each request. When either request finishes, exhausts
its budget or fails preparation, the other proceeds alone. A failed shared
GPU submission returns an error to both participants. Audio boundaries,
prompt history, language and stop decisions remain per request.

The paired [projections](../../shaders/qwen-asr/asr_decoder_linear_pair.cl)
and [vocabulary head](../../shaders/qwen-asr/asr_decoder_head_pair.cl)
load the weights once for both inputs. Their Xe assembly uses SIMD8, 128 GRFs
and no spills. It advances the packed projection offsets by a fixed stride
and loads four dwords per lane in the head. All 28 layers preserve the
single-step BF16 rounding and FP32 reduction order. Private normalization,
attention and activation dispatches can overlap. A barrier after the second
dispatch protects their consumers. Two steps take 399 dispatches instead
of 512. The common weights stay resident, while each request allocates its
own KV, hidden rows, scratch and selected IDs. Offline KV is released at
the end of each chunk.

On Arc 140T with Qwen3-ASR-0.6B, the unprofiled benchmark alternated serial
and concurrent waves after one warmup each. Each arm ran six times with a
1,024-token budget per clip. Wall times cover both complete transcriptions
from the start of the wave, excluding model load, file opening and HTTP.
Throughput is total audio duration divided by total wall time. Every ID,
language, transcript and exhaustion flag matched the serial control.

| Clip pair | Shared steps | Mean wall time, serial → paired | Audio seconds/s, serial → paired | Gain |
|---|---:|---:|---:|---:|
| JFK twice, 30 + 30 tokens | 29 | 1.990 → 1.401 s | 11.06 → 15.71 | 42.1% |
| JFK and Chinese, 30 + 11 tokens | 10 | 1.424 → 1.239 s | 10.67 → 12.27 | 14.9% |

With equal clips the first complete result arrived later (1.000 → 1.369 s).
The second request started GPU work sooner (1.000 → 0.322 s). Each clip
used 129.3 MiB of KV, so both live states used 258.6 MiB together. The
Chinese clip used 119.7 MiB. On the unequal pair the first result arrived
at 0.777 s versus 1.000 s with JFK first serially. A separate six-run
solo JFK control averaged 1.004 s before and 1.010 s after the change.

For 143 and 142 projected audio rows, twelve alternating warm runs took
48.34 ms median for two prepared serial steps and 24.65 ms for the pair.
Before removing barriers between independent dispatches the pair took
about 30 ms. The assembly edits together changed that result by less than
1% after overlap. Profiling uses separate runs because event timestamps
can serialize the dispatches.

```bash
cmake -S . -B build -DZERO_BUILD_QWEN_ASR_TESTS=ON
cmake --build build --parallel 4 --target asr_pair_bench asr_generation_bench \
  qwen_asr_decoder_pair_test qwen_asr_transcriber_test asr_http_overlap_test
build/asr_pair_bench "$ASR_DIR" "$JFK_WAV" "$JFK_WAV" 6
build/asr_pair_bench "$ASR_DIR" "$JFK_WAV" "$CHINESE_WAV" 6
build/asr_generation_bench "$ASR_DIR/model.safetensors" "$TOWER_BF16" 12 --pair
build/asr_generation_bench "$ASR_DIR/model.safetensors" "$TOWER_BF16" 12 --profile-pair
ZERO_ASR_TEST_MODEL="$ASR_DIR" ZERO_ASR_TEST_WAV="$JFK_WAV" \
  ctest --test-dir build -R '^(qwen_asr_decoder_pair|qwen_asr_transcriber|asr_http_overlap)$' --output-on-failure
```

Use absolute paths for the test fixtures. The generation benchmark takes
projected BF16 rows, each 1,024 channels wide. Its second input omits the
last row when possible. The transcription benchmark reports warmup as run
zero and peak process RSS as a cumulative high-water mark. Use the separate
KV byte counts to compare device allocations.

## Build and tests

These opt-in tests cover the input, model, frontend, encoder and decoder contracts
in the [ASR plan](PLAN.md). The input and model checks run on the CPU.
The GPU tests also need the Level Zero device and the
assembled ASR kernels.

```bash
cmake -S . -B build -DZERO_BUILD_QWEN_ASR_TESTS=ON
cmake --build build --parallel 4
ctest --test-dir build -R '^(asr_|qwen_asr_|ze_asm_asr_)' --output-on-failure
# Optionally validate the local Qwen3-ASR-0.6B directory as well
ZERO_ASR_TEST_MODEL="$ASR_DIR" ctest --test-dir build -R '^qwen_asr_' --output-on-failure
```

The benchmark tools and their tests are C++ executables. The optional
HTTP benchmarks need development packages for libcurl and OpenSSL.
The standalone CPU reference additionally needs CPU LibTorch, libsndfile
and libsoxr development files. None of these reference dependencies are
linked into the engine. Point CMake at the LibTorch distribution if it is
outside the default search paths.

```bash
cmake -S . -B build -DZERO_BUILD_QWEN_ASR_TESTS=ON -DZERO_BUILD_ASR_REFERENCE=ON \
  -DCMAKE_PREFIX_PATH=/path/to/libtorch
cmake --build build --parallel 4 --target asr_reference asr_speech_fixture qwen_asr_generation_test
```

The [C++ reference](../../tests/asr/reference.cpp) reads the checkpoint
directly. Its frontend, encoder and decoder use independent CPU operations
and share the application's tokenizer and transcript parser. The reference
is a separate executable because LibTorch headers require exception support.
The engine and its tests keep their existing exception-free build.

The model directory also contains `config.json`, `generation_config.json`,
`preprocessor_config.json` and `model.safetensors`. The [configuration
checks](config.cpp) cover model, generation and feature settings.
[Weight validation](weights.cpp) checks the schema of all 612 BF16
tensors using the checked file spans from `SafeTensorsFile`. A successful
schema check cannot verify payload contents or establish weight tying.
Verify the full checkpoint hash separately when preparing the reference.
The optional model test also compares the embedding and output-head bytes;
storage can only be shared after the validated configuration and payloads
both permit it. The comparison reads mapped bytes without making a copy.

[WAV parsing](../audio/wav.cpp) returns a borrowed view of interleaved mono or
stereo PCM16 data in a RIFF/WAVE buffer at 8–192 kHz. Keep the original bytes alive
and unchanged for the duration of the view. The caller supplies the
maximum number of frames. Silence is valid and an empty stream fails.
`encoder_rows` takes the number of valid mel frames and returns the
number of audio pad tokens. Resampling, feature extraction and
transcription are separate stages.

## Mermaid traces

The standalone ASR frontend accepts 16 kHz mono or stereo PCM16 WAV input.
Build and trace it from the repository root with

```sh
cmake -S . -B build -DZERO_BUILD_QWEN_ASR_TESTS=ON
cmake --build build --parallel 4 --target asr_trace
scripts/trace_graph_asr.sh --audio "$WAV" --trace-graph build/trace
```

Open `build/trace/asr.mmd` in [the Mermaid viewer](../../scripts/mermaid_viewer.html).
The six GPU dispatches cover PCM conversion, STFT power, filter validation,
log-mel, peak reduction and scaling. The summary counts output mel frames.
Timing starts with device-resident input and ends with device-resident features.
With `--model "$ASR_DIR/model.safetensors"` the same batch continues through
the three convolutions, input projection and positional addition. Add
`--encoder` to continue through the first attention residual or `--block`
for the complete first block. Use `--tower` for all 18 blocks and the final
projection. Use `--first-token` for all 28 decoder layers and GPU selection, or `--decoder` to include prompt embedding and first-block
prefill. The trace groups convolution dispatches by chunk, encoder dispatches
by layer and window, and decoder dispatches by prefill chunk.
The script uses the same optional hardware counters as the text tracing scripts.
Set `ZERO_COUNTERS=0` for timestamps only, or run `build/asr_trace --audio "$WAV"`
for a stderr report alone.

For the [experimental resampler](resample-features.md), build its independent
comparison harness first. Set `ZERO_ASR_TRACE_GRAPH` to an output directory
to include the 44.1 or 48 kHz resampling stages in `asr.mmd`. For example,
with a one-second mono raw PCM16 file at 48 kHz, run

```sh
ZERO_ASR_TRACE_GRAPH=build/trace/48k scripts/bench_asr_resample_features.sh \
  48000 1 48000 "$PCM16" 1
```

This mode traces the original GPU input, runs the normal reference and replay
checks, and skips benchmark timing loops.

## Convolution and input projection

The [stem](stem.cpp) reads the device FP32 mel matrix in place. The first
convolution rounds inputs to BF16 and handles chunk padding during the load.
All three convolutions apply bias, round to BF16 and apply the reference
GELU before storing. A 6 KiB [lookup table](gelu_bits.inc) covers the nonlinear
range. The last convolution writes the projection order directly. Scratch
stays at 3,840,000 bytes across clip lengths. Convolutions one and three
share the larger of two buffers. Weights are packed once during upload.

The projection uses eight time steps per tile, reducing in 1,024-element
blocks. When the entire clip produces one row the pinned CPU model uses a
matrix-vector reduction instead. A dedicated kernel preserves that order.
The output is a device BF16 matrix of 896 values per live row.

Run the model comparison in the pinned CPU reference environment with at
least 11 seconds of speech. The test captures the actual inputs to encoder
layer 0 at twelve lengths from 1 to 1,100 frames, including both sides of
the 100- and 800-frame boundaries. It supplies the same FP32 mel matrix to
the GPU and checks the positioned rows bit for bit, including replay.

```sh
build/asr_reference stem --model "$ASR_DIR" "$WAV"
scripts/trace_graph_asr.sh --audio "$WAV" --model "$ASR_DIR/model.safetensors"
build/asr_trace --audio "$WAV" --model "$ASR_DIR/model.safetensors" --bench-runs 16
scripts/bench_asr_stem.sh build-base build "$ASR_DIR/model.safetensors" "$WAV"
```

The last two commands time unprofiled device PCM16 through device encoder
inputs. They exclude loading, recording and one warm replay. The comparison
script expects two builds with ASR tests enabled and alternates their order.
On Arc 140T with the 11-second JFK clip, the first native version measured
106.12 ms median (102.67–110.89 ms) and the tiled version measured 29.23 ms
(27.85–33.72 ms), 16 samples each. These are local stage measurements.
See the [full decoder](#full-decoder-and-greedy-selection) for later stages.

## First encoder attention

[Encoder](encoder.cpp) consumes device BF16 stem rows in independent
windows of up to 104 rows. Each window runs LayerNorm, a combined Q/K/V
projection, 14-head noncausal attention and the output projection with a
residual add. The last projection rounds to BF16 before the add.
The projections pack pairs of BF16 weights at upload. With one window per group, a 182 KiB buffer
holds normalized rows and then context, alongside 546 KiB of Q/K/V storage.
Attention keeps one query's scores and probabilities in local memory.
No recording-wide attention matrix or CPU handoff is needed.

The pinned CPU reference uses eager attention on each window separately.
This makes the boundary explicit even when eager attention ignores cumulative
lengths. The tests compare the three kernels on 1, 2, 13, 39, 103 and 104 rows.
They also compare the stem and first residual together on the twelve lengths
above, perturbing rows after the first window on a separate replay.
JFK and `asr_en` matched bit for bit with Torch CPU AVX2. The LayerNorm
reduction, softmax and single-row matmul depend on the reference arithmetic.

```sh
build/asr_reference stem --encoder --model "$ASR_DIR" "$WAV"
scripts/trace_graph_asr.sh --audio "$WAV" --model "$ASR_DIR/model.safetensors" --encoder
build/asr_trace --audio "$WAV" --model "$ASR_DIR/model.safetensors" --encoder-only --bench-runs 20
scripts/bench_asr_encoder.sh build-base build "$ASR_DIR/model.safetensors" "$WAV"
```

The comparison expects two builds with row 6 enabled. It alternates ABBA
and BAAB after a warm replay per process. Isolated runs start with stem
rows on the GPU. The complete graph starts with device PCM16. Both end
at the first attention residual. Times below are unprofiled Arc 140T medians
in milliseconds on 16 kHz prefixes of JFK. Each arm has 80 isolated and
16 complete samples per length.

| Audio | Rows | First exact attention | Optimized attention | First complete graph | Optimized complete graph |
|---|---:|---:|---:|---:|---:|
| 1 s | 13 | 0.468 | 0.252 | 3.44 | 3.32 |
| 8 s | 104 | 2.154 | 1.168 | 23.52 | 22.42 |
| 11 s | 104 + 39 | 2.596 | 1.596 | 31.76 | 30.82 |

The first exact version used serial statistics and softmax and reloaded
weights for each output row. The retained kernels parallelize the statistics
and exponentials and reuse projection weights across eight rows. A separate
head-major Q/K/V trial reduced isolated 104-row latency from 1.22 to 1.04 ms
but took 23.54 versus 22.63 ms through the complete graph. At 143 rows the
isolated times were both about 1.49 ms. Keep row-major views. These results
cover the first attention residual only.

## First complete encoder block

The second LayerNorm feeds an 896 → 3,584 → 896 feed-forward network.
The [Xe kernel](../../shaders/qwen-asr/asr_encoder_mlp/) rounds the biased
up projection to BF16 before GELU and the biased down projection to BF16
before adding the residual in place. Multi-row reductions sum at most
1,024 channels per partial to match the pinned CPU implementation. Single-row
tails use its matrix-vector order. The 728 KiB buffer for activated rows
also holds Q/K/V earlier in the window. One-window scratch is 910 KiB per
recording, independent of clip length.

The same `build/asr_reference stem --encoder` command checks the full block against
the pinned layer's forward pass. JFK and `asr_en` matched bit for bit at
all twelve lengths, including replay and the combined mel-to-block batch.

```sh
scripts/trace_graph_asr.sh --audio "$WAV" --model "$ASR_DIR/model.safetensors" --block
build/asr_trace --audio "$WAV" --model "$ASR_DIR/model.safetensors" --block-only --bench-runs 20
scripts/bench_asr_encoder.sh build-base build "$ASR_DIR/model.safetensors" "$WAV" block
```

Both builds need the block timing flags. The baseline ran separate GELU
and residual passes with scalar pair loads. The retained version combines
those writes with the projections, loads 16 input pairs at once and reuses
weights across eight rows. It uses SIMD8 and 128 GRFs without spills.
The comparison measures these changes together. It uses the same clips,
sample counts and alternating order as row 6. Times are unprofiled Arc 140T
medians in milliseconds.

| Audio | Rows | Baseline block | Optimized block | Baseline PCM through block | Optimized PCM through block |
|---|---:|---:|---:|---:|---:|
| 1 s | 13 | 1.187 | 0.531 | 4.46 | 3.64 |
| 8 s | 104 | 3.016 | 1.863 | 25.03 | 23.46 |
| 11 s | 104 + 39 | 4.277 | 2.515 | 33.39 | 31.90 |

## Grouped encoder windows

The [encoder](encoder.cpp) can process consecutive independent 104-row
windows as a group. It advances the group layer by layer and shares the first
and final norms, attention output projection, MLP and post-tower projections
across packed rows. QKV projection and attention still run separately for each
window of at most 104 rows. Each QKV view has its own plane stride, and
attention cannot cross a window boundary. A final one-row window runs separately to preserve the
single-row matrix arithmetic and its BF16 results. Partial windows with two or
more rows can share a group.

The production tower selects `Encoder::production_windows_per_group`.
The low-level encoder also supports one through four windows per group.
Scratch scales with this configured limit and is reused by all layers. For a
tower it is 910 KiB per configured window. Dispatches are counted per actual
group and its segments. Each layer has two dispatches per segment for QKV and
attention, plus five for the shared norms, output projection and MLP. The
three post-tower dispatches are shared per group. The one-window path remains
the comparison baseline.

The [encoder tests](encoder_test.cpp) compare grouped and single-window BF16
outputs on deterministic inputs, multiple windows, partial tails and replay.
With the optional model and reference captures configured, they also compare
the grouped tower with independent captures for 801 and 1100 mel frames.

The C++ benchmark loads both towers with the same model and kernels, prepares
identical deterministic GPU inputs and alternates their execution order. It
checks every output bit and guard on each run. Its CSV reports dispatches,
scratch bytes and unprofiled elapsed milliseconds. Model loading, command
recording and the initial warmup are outside timed samples.

```sh
cmake -S . -B build -DZERO_BUILD_QWEN_ASR_TESTS=ON
cmake --build build --parallel 4 --target asr_encoder_windows_bench
build/asr_encoder_windows_bench build/ze "$ASR_DIR/model.safetensors" 6 2 \
  52 104 105 143 208 209 312 390 416 884 >build/asr-encoder-windows.csv
```

Repeat with group sizes 3 and 4 and compare the same row counts and run
settings. The benchmark measures the encoder from resident stem rows. Use a
separate end-to-end transcription benchmark to assess the effect on audio
latency.

On Arc 140T, six unprofiled warm pairs per shape with real model weights and
deterministic BF16 inputs gave the following mean encoder times. The grouped
arm used two windows per group. These are isolated encoder measurements and
do not include model loading, stem processing or decoding.

| Rows | Serial mean | Grouped mean | Serial dispatches | Grouped dispatches |
|---|---:|---:|---:|---:|
| 143 | 48.678 ms | 44.273 ms | 258 | 165 |
| 208 | 68.256 ms | 64.211 ms | 258 | 165 |
| 312 | 99.753 ms | 100.051 ms | 387 | 294 |
| 390 | 130.779 ms | 120.877 ms | 516 | 330 |
| 884 | 291.658 ms | 265.616 ms | 1,161 | 789 |

The 312-row result was effectively flat in this sample despite fewer
dispatches. The two-window setting uses 1,863,680 bytes of scratch, compared
with 931,840 for one window, 2,795,520 for three and 3,727,360 for four.
Larger groups can save more dispatches but need more scratch. Group size two
is the selected production cap for now, with no universal winner established
across shapes and conditions.

An unprofiled end-to-end comparison used cold processes in ABBA order. Each
process ran four transcriptions and excluded the first. The remaining three
warm transcriptions per process gave six samples per arm. The command was
`asr_transcribe_bench MODEL_DIR AUDIO.wav 4 1024` with matching inputs and
settings. The before arm used one window and the after arm used the selected
two-window cap.

| Clip | Before mean wall time | After mean wall time |
|---|---:|---:|
| 4.2 s Chinese | 479.34 ms | 487.07 ms |
| 11 s JFK | 1,073.36 ms | 1,070.69 ms |
| 22 s | 2,008.44 ms | 2,035.11 ms |
| 50 s verify50 | 7,562.91 ms | 7,470.05 ms |

For the 50-second clip, mean first-token time went from 1,495.84 to
1,449.89 ms. The short clips showed no consistent gain. Transcripts, token
counts and chunk boundaries matched across arms.

## Complete audio encoder

`--tower` starts with 16 kHz PCM16 on the GPU and ends with BF16 audio
embeddings on the GPU. Each independent window runs 18 blocks, LayerNorm,
a biased 896-wide projection with GELU and a biased 1,024-wide projection.
With one window per group, that takes 129 encoder dispatches per window and
all layers share 910 KiB of scratch and one set of kernels. During processing
the 896-wide residuals occupy the beginning of each group's output allocation.
After the last LayerNorm consumes them, the decoder projection overwrites that
allocation. Output storage costs 2,048 bytes per live row.

The pinned `build/asr_reference stem --encoder` test also evaluates all 18 reference
layers and both projections independently per window. On JFK and `asr_en`,
all twelve lengths matched bit for bit from identical mel inputs. The
attention kernel refines the reciprocal of the softmax denominator before
rounding probabilities to BF16. A model-free regression checks a case
where the hardware estimate alone changes one probability by one BF16 step.

```sh
scripts/trace_graph_asr.sh --audio "$WAV" --model "$ASR_DIR/model.safetensors" --tower
build/asr_trace --audio "$WAV" --model "$ASR_DIR/model.safetensors" --tower-only --bench-runs 20
scripts/bench_asr_encoder.sh build-base build "$ASR_DIR/model.safetensors" "$WAV" tower
scripts/bench_asr_encoder.sh build build "$ASR_DIR/model.safetensors" "$WAV" tower --record-base
```

The measurements in this section and the preceding encoder sections use
one window at a time. See [grouped encoder windows](#grouped-encoder-windows)
for the current scheduling and its comparison harness.

The baseline used the original attention projections. The selected SIMD8
kernel processes 16 packed BF16 pairs per inner iteration and serves both
attention and final projection. It uses 128 GRFs without spills. The script
alternates two builds with tower support. After warm-up, each arm measures
80 isolated encoder runs from prepared stem rows and 16 runs from PCM.
The table gives unprofiled Arc 140T medians in milliseconds. Throughput
and peak process RSS refer to the optimized PCM path. RSS includes loading
the checkpoint and does not measure total GPU memory.

| Audio | Baseline encoder | Optimized encoder | Baseline from PCM | Optimized from PCM | Audio seconds/s | Peak RSS (MiB) |
|---|---:|---:|---:|---:|---:|---:|
| 1 s | 9.76 | 7.99 | 13.86 | 11.92 | 84.0 | 432.4 |
| 8 s | 36.96 | 30.87 | 60.50 | 57.20 | 139.9 | 432.6 |
| 11 s | 53.25 | 43.83 | 91.61 | 74.37 | 147.9 | 432.7 |

In a separate eight-second comparison, recording a new command list for
each run took 32.04 ms for the encoder and 52.16 ms from PCM. Replaying a
single prepared list took 31.02 and 51.84 ms respectively. The difference
from PCM was under 1%. Replay retains one recording for fixed buffers and
shape. Changing either requires recording again. No cross-request cache
is involved. These are native stage timings. See the [full decoder](#full-decoder-and-greedy-selection) for later stages.

## First causal decoder block

[Decoder](decoder.cpp) runs the first of 28 causal layers. The encoder
writes 1,024-wide BF16 rows into the prompt on the same device. The
embedding kernel fills only text and control positions. The benchmark uses
an empty context, automatic language selection and 15 fixed tokens around
the audio span. A cached step feeds token 9707 at the first new position.
This stage stops before the remaining layers and output head.

The [reference](../../tests/asr/decoder_reference.cpp) uses ATen operations
for the decoder layers, rotary embedding and dynamic cache. On JFK and `asr_en`,
prefill outputs, one cached output and the entire layer's K and V matched
bit for bit at 1, 13, 104 and 143 audio rows. Repeating real features up to
500 rows exercises the 515-position prompt across the local score limit.
The tests also cover split prefill, a discarded recording, changing audio
without changing shape, and replay after restoring the original input.

Run from the repository root with the optional ASR tests enabled and the
reference environment active. Use at least 11 seconds of 16 kHz speech for
the reference capture.

```bash
cmake --build build --parallel 4
cmake --build build --parallel 4 --target asr_decoder_bench
build/asr_reference stem --decoder --model "$ASR_DIR" \
  --save-projected build/asr-projected "$WAV"
model="$ASR_DIR/model.safetensors"
build/asr_decoder_bench "$model" build/asr-projected/800.tower.bf16 20
build/asr_trace --audio "$WAV" --model "$model" --decoder --bench-runs 20
build/asr_trace --audio "$WAV" --model "$model" --cached-step --bench-runs 20
scripts/trace_graph_asr.sh --audio "$WAV" --model "$model" --decoder
# Supply two decoder-enabled builds to alternate baseline, direct and copy runs.
scripts/bench_asr_decoder.sh build-base build "$model" "$WAV"
```

`asr_decoder_bench` restores projected rows before each timed prefill and
times the cached step separately. `--decoder` measures device PCM through
decoder prefill. `--decoder-only` starts with prepared stem rows and still
includes the entire encoder. `--copy-audio` makes the encoder write a
separate buffer that the embedding kernel copies. `--cached-step` runs
prefill once, releases the stem and encoder, then replays the same position.
The timers include command submission and synchronization. Loading weights,
preparing command lists and the first warmup are outside the timed interval.

The first version used eight-row projections, 128 registers and device
score scratch. The selected version groups weights by 64 output channels
at upload, reuses them over 16 rows with 256 registers and keeps scores
in local memory for up to 512 keys. Increasing the register budget alone
did not help. All five Xe kernels run at SIMD8 without spills. The first
layer reserves 4 KiB of KV per prompt or budgeted position.

Arc 140T medians in milliseconds on JFK prefixes. Each isolated prefill
and cached step has 40 unprofiled samples per version with direct placement.
Each PCM measurement has 32 samples per version and placement, over four
processes in alternating order. The baseline is the first native version
of this block. These timings do not establish external performance parity.

| Audio | Prompt positions | Prefill baseline → tuned | Cached step baseline → tuned | PCM baseline | PCM direct | PCM copy | Extra copy buffer |
|---|---:|---:|---:|---:|---:|---:|---:|
| 1 s | 28 | 1.32 → 1.12 | 0.592 → 0.545 | 11.87 | 11.72 | 11.94 | 26 KiB |
| 8 s | 119 | 4.96 → 3.38 | 0.726 → 0.570 | 56.64 | 55.34 | 55.13 | 208 KiB |
| 11 s | 158 | 6.93 → 4.89 | 0.643 → 0.612 | 79.44 | 77.52 | 77.69 | 286 KiB |

At 119 positions, prefill took 32% less time and decoder scratch fell
from 3,107,328 to 2,193,408 bytes. The complete timed path from PCM took
2.3% less time. Direct placement avoids the extra allocation and copy.
Neither placement won consistently on latency.

## Full decoder and greedy selection

The [decoder](decoder.cpp) owns 28 layers and one copy of the tied
embedding and output matrix. Loading checks both payloads before sharing.
Each layer writes rotated keys and values into its own device cache.
The combined BF16 KV allocation is 112 KiB per reserved position.
Long prefills submit at most four query tiles at a time. The score
workspace is bounded at 8 MiB. A cached step needs one query regardless
of the remaining output budget.

Only the final live row is normalized and projected. The [head](../../shaders/qwen-asr/asr_decoder_head.cl)
can retain all 151,936 BF16 logits for diagnostics or emit one maximum
and index per 16 vocabulary entries. The [GPU reduction](../../shaders/qwen-asr/asr_decoder_argmax.cl)
breaks ties in favor of the lowest ID. The next embedding lookup consumes
that ID on device. The host reads only selected IDs during transcription.

The following commands use an 11-second or longer reference fixture and
the reference environment described below. Keep tracing separate from timing.

```bash
cmake --build build --parallel 4 --target asr_generation_bench asr_transcribe_bench
build/asr_reference stem --encoder --model "$ASR_DIR" --save-projected build/asr-projected "$WAV"
build/asr_reference generation --model "$ASR_DIR" build/asr-projected
ZERO_ASR_TEST_MODEL="$ASR_DIR" ZERO_ASR_GENERATION_REFERENCE=build/asr-projected build/qwen_asr_generation_test
build/asr_generation_bench "$ASR_DIR/model.safetensors" build/asr-projected/800.tower.bf16 16
build/asr_transcribe_bench "$ASR_DIR" "$WAV" 6
scripts/trace_graph_asr.sh --audio "$WAV" --model "$ASR_DIR/model.safetensors" --first-token
```

On JFK and `asr_en`, the complete final hidden states and diagnostic
logits matched the independent eager reference bit for bit for prefill
and four cached steps at 1, 13, 104 and 143 audio rows. The comparison
caught a BF16 SiLU rounding error at 5.9375. After correcting that
midpoint, all finite BF16 gate inputs matched with a unit multiplier.

Arc 140T medians in milliseconds over 16 alternating, unprofiled runs per
mode on JFK prefixes. These start with projected rows and include GPU
submission, synchronization and ID readback. The step consumes the first
selected token. Both modes reuse prepared command lists.

| Prompt positions | Dense prefill | Tiled prefill | Dense step | Tiled step |
|---:|---:|---:|---:|---:|
| 28 | 32.26 | 32.15 | 21.89 | 21.58 |
| 119 | 97.39 | 97.31 | 24.82 | 24.47 |
| 158 | 134.38 | 134.68 | 26.20 | 26.19 |

The tiled path uses 75,968 bytes instead of 303,872 bytes with comparable
latency. It is the default. Grouping up to eight 32-channel tiles into
one upload reduced startup from 4.71 to 3.01 seconds in a four-process
alternating comparison. Staging is capped at 1 MiB per matrix.

The end-to-end benchmark above includes the audio frontend, encoder,
decoder, command recording and text assembly. On Arc 140T the 11-second
JFK recording returned 30 tokens including EOS. Initialization took 3.00 s.
The first transcription took 0.96 s. Over five further calls the median
was 1.06 s (range 1.02–1.19 s), or 10.4 times real time. Median time to
first token was 334 ms and subsequent decoding ran at 40.2 tokens/s.
These figures exclude model load and WAV mapping from transcription time.

## Native transcript comparison

```bash
build/asr_reference window --model "$ASR_DIR" /path/to/corpus/*.wav >build/asr-window.jsonl
build/asr_reference check-native --model "$ASR_DIR" --reference build/asr-window.jsonl /path/to/corpus/*.wav
```

The reference converts the checkpoint's audio window boundaries into an
explicit mask and sets the nested audio and text attention implementations
to eager. The top-level eager setting alone left both nested modules on
SDPA in the pinned environment. The native run receives the same normalized
waveform, verified by hash. All 18 clips in nine languages matched the
windowed eager reference in token IDs, language and text. With the window
mask and SDPA, one German clip had a different two-token spelling of the
same text. With the original unmasked reference, one English clip and one
Japanese clip also differed in wording or punctuation. These checks measure
agreement with specific inference settings. Human-reference accuracy and
external performance parity remain open.

## Feature and transcript comparison

The six feature kernels in `shaders/qwen-asr/` cover PCM conversion,
STFT power, the safety check for sparse filters,
log-mel, the clip maximum and in-place scaling. The OpenCL files are the
original compiler inputs. Subsequent assembly edits belong in the saved
`.text.*.asm` files.

The C++ reference follows the pinned Qwen3-ASR and Transformers 4.57.6
implementations and was checked with LibTorch 2.9.1 CPU and the local 0.6B
checkpoint. Run it from the repository root. Supply local audio
clips with different languages and speakers, including noisy and mixed
speech. No reference package is linked into Zero.

```sh
build/asr_reference compare --model "$ASR_DIR" \
  /path/to/corpus/*.wav > build/asr-transcript-comparison.jsonl
```

Each clip uses the same normalized waveform, prompt, frame mask, BF16 cast
and greedy reference model on both passes. Only the FP32 feature matrix
changes. The test reports the PCM hash, feature errors, generated tokens,
language and transcript for each clip. A failed feature check or a single
different token, language or transcript fails the run. This isolates the
GPU frontend. It does not validate a native encoder or decoder.

Allow a mean absolute error of at most `5e-7` per clip and require exact
silence. Each FP32 value must be within `4e-5`. A larger difference up to
`1e-4` is allowed only if both values round to the same BF16 encoder input.
These limits apply solely to the pinned reference comparison. Native
kernel variants must still match bit for bit.

The six initial fixtures (silence, three impulses, a tone and speech)
reached `2.60e-5` maximum and `2.62e-7` mean. Across 14 calibration clips
in nine languages, the largest difference was `3.16e-5`. Four additional
recordings exposed one larger error of `6.88e-5`. Both values rounded to
BF16 bits `0xbf03`. On all three clips with peaks above `3e-5`, Torch mel
processing on the GPU power matrix reproduced the native value at the
worst bin, localizing the difference to spectral power. All 18 generated
token sequences matched. This is a regression set, not a population-wide
accuracy estimate.
