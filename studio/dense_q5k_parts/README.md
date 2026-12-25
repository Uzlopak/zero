# dense_q5k_parts

Copies of `dense_q5k_prefill` (as it was before copy-ahead) with one part removed, to see what each part costs. **Their results are wrong; only the time
counts.** `bench/m512-n8192.yaml`, run with `--kernels build/studio/dense_q5k_parts/whole`. Findings: `studio/dense_q5k_prefill/README.md`.

| Variant | What is removed or changed | ms (2026-12-25) |
|---|---|---:|
| `whole` | nothing | 1.317-1.325 |
| `no-stores` | the 64 result stores | 1.203-1.212 |
| `stores-one-line` | every store goes to one line per token (same messages) | 1.211-1.223 |
| `no-barrier` | barrier signal and wait | 1.259-1.267 |
| `no-barrier-no-sums` | also the two `dpas` that sum the activations | 1.237-1.253 |
| `no-weight-loads` | the six weight messages | 1.271-1.276 |
| `no-activation-loads` | the four activation messages | 1.277-1.280 |
| `compute-only` | all of the above but the sums | 1.118 |
| `direct-loads` | every thread reads x16 and x16lo itself, no shared local memory, no barrier | 1.77 |

`flush_probe.cpp` times one dispatch with its event signalled at host scope (as the studio does) and at no scope; see its first lines.
