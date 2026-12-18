# Level Zero page sharing on Arc 140T

**Direct sharing works with Intel's development driver on this machine.**
The installed release rejects it. With the development driver, mapping
one 32 or 64 MiB allocation was faster than a device copy through the
first GPU read and cleanup. Mapping those bytes in individual 2 MiB
pieces was slower at every size. For the [multi-agent cache](multi-agent-cache.md),
keep copying available and test long-lived shared prefixes before changing
the server.

## Which driver supports it?

Tested 2026-12-18 on a Core Ultra 7 265H, Arrow Lake-P Arc 140T
(`8086:7d51`), Linux `7.3.4-070304-generic`, kernel driver `xe`,
Level Zero loader `1.28.2-2`. The engine's 2 MiB page-size query returned
2 MiB. A separate system-call trace confirmed successful `DRM_IOCTL_XE_VM_BIND`
calls and the path of the driver loaded by the probe.

| Intel compute-runtime | Evidence |
| --- | --- |
| [26.40.40196.8](https://github.com/intel/compute-runtime/blob/26.40.40196.8/level_zero/core/source/context/context.cpp#L2466-L2476), installed | A second read-only mapping of the same device handle failed with `ZE_RESULT_ERROR_INVALID_ARGUMENT` (`0x78000004`). The driver checks for an existing mapping. |
| [26.44.40734.8](https://github.com/intel/compute-runtime/blob/26.44.40734.8/level_zero/core/source/context/context.cpp#L2510-L2519), release source reviewed | The same rejection is present. We did not install this release. |
| [22df608e9455](https://github.com/intel/compute-runtime/blob/22df608e9455b07cd8a003a50877c4b8a78deca5/level_zero/core/source/context/context.cpp#L2795-L2808), local build | Passed direct aliasing and replay with both backings retained. The [Linux capability check](https://github.com/intel/compute-runtime/blob/22df608e9455b07cd8a003a50877c4b8a78deca5/shared/source/os_interface/linux/drm_memory_manager.cpp#L1099-L1101) uses VM_BIND availability. |

[Intel's earlier guidance](https://github.com/intel/compute-runtime/issues/1024#issuecomment-6654123800)
describes the limitation as driver-specific and mentions Battlemage and
newer GPUs. The local result on Arrow Lake applies to this kernel and
runtime combination. Probe the actual deployment before enabling sharing.
No system packages or kernel changes were needed for the isolated build.

## Cost of one attachment

Median wall time in **microseconds** on the development driver, pooled
over three runs of 30 samples per cell. Each row has its own copy control.
The 2 MiB case uses one mapping in both runs and illustrates setup variance.

| Physical allocation layout | MiB | Map and record | Map and replay | Device copy | Already mapped read |
| --- | ---: | ---: | ---: | ---: | ---: |
| 2 MiB pieces | 2 | 858 | 763 | 190 | 122 |
| 2 MiB pieces | 8 | 2,553 | 2,154 | 574 | 327 |
| 2 MiB pieces | 32 | 5,108 | 5,355 | 2,096 | 1,194 |
| 2 MiB pieces | 64 | 11,487 | 11,894 | 4,095 | 2,233 |
| One allocation | 2 | 1,020 | 966 | 190 | 121 |
| One allocation | 8 | 1,249 | 1,039 | 575 | 333 |
| One allocation | 32 | 1,879 | 1,739 | 2,088 | 1,135 |
| One allocation | 64 | 3,099 | 2,952 | 4,030 | 2,174 |

For one 64 MiB allocation, the three replay medians were 2.94, 2.94 and
2.97 ms, versus 4.12, 3.95 and 3.94 ms for copying. One 32 MiB mapping
also won in all three runs. These are tested sizes, not a universal
crossover threshold. Combining already separate pages by first copying
them into a large allocation would add a cost missing from this table.

On the installed driver, importing a DMA-BUF per page through a new handle
passed the read checks. Including fresh recording and retirement, it took
693, 2,211, 6,782 and 11,840 µs for 2, 8, 32 and 64 MiB. The corresponding
copies took 185, 574, 2,102 and 4,002 µs. A diagnostic trace also showed
three failed `GEM_CLOSE` calls with `EINVAL` during the import experiment
despite successful API cleanup. Keep this workaround out of production.

## What was measured

- The [test](../src/bench/ze_alias_test.cpp) starts with one populated
  mapping and attaches two more at distinct addresses. It checks read-only
  attributes, GPU reads after a synchronized writer update, removal of
  the original mapping, independent sibling lifetime and remapping. It
  never writes through a read-only alias. Attribute queries alone cannot
  prove hardware enforcement. All submissions here are serialized.
- The [benchmark](../src/bench/ze_alias_bench.cpp) alternates two populated
  source buffers, rotates method order and drops six warmup iterations.
  Each method runs the same native GPU add kernel over the entire range
  and waits for completion. Output clearing and full CPU validation of
  every result happen outside the timer. Profiling and tracing are off.
- Direct timing includes binding, either creating a fresh batch or replaying
  a prepared one, the GPU operation, and retirement including unmapping.
  Both source allocations stay alive. Copy timing uses a synchronous
  device-to-device copy to an allocated destination and a prepared batch.
  The fixed control reads a source directly with no setup. Reservation,
  original allocation and initial population are outside all measurements.
- An early installed-driver experiment crashed during command replay after
  replacing a mapping and releasing backing. Intel [reproduced a related
  crash](https://github.com/intel/compute-runtime/issues/1077#issuecomment-7475154510)
  on the same release on a different GPU and published a
  [residency fix](https://github.com/intel/compute-runtime/commit/00e17015a44d3026efee6c1d3d55e3f46746b7fa).
  The passing replay case here retains both allocations. Test Intel's
  [remap reproducer](https://github.com/intel/compute-runtime/blob/00e17015a44d3026efee6c1d3d55e3f46746b7fa/level_zero/core/test/black_box_tests/zello_vmm_remap.cpp)
  before relying on replay after physical destruction.
- There is no model in this experiment. It does not measure NVFP4
  attention, concurrent requests, total memory savings or token throughput.
  Gate adoption on exact output, retained bytes, time to first token and
  repeated unprofiled prefill and generation runs from the cache plan.

## Reproduce

Build the opt-in targets from the repository root. Direct mode returns
a checked error on an unsupported driver. Run each driver in its own
process. The optional `--dma-buf` mode is for diagnosis only.

```bash
cmake -S . -B build
cmake --build build --parallel 4 --target ze_alias_test ze_alias_bench
./build/ze_alias_test build/ze/add.bin
```

For the development build, follow [Intel's local build instructions](https://github.com/intel/compute-runtime/blob/22df608e9455b07cd8a003a50877c4b8a78deca5/documentation/BUILD.md)
at commit `22df608e9455b07cd8a003a50877c4b8a78deca5`. Use a private prefix
and build the `ze_intel_gpu` target with `BUILD_WITH_L0=ON`,
`COMPILE_BUILT_INS=ON`, `NEO_DISABLE_LTO=ON` and Release `-O2 -DNDEBUG`.
An initial build without built-ins crashed on the first buffer copy.
This run used GmmLib 22.10.2, Level Zero headers v1.37.0, Intel IGC 2.42.6
and the [state save header](https://github.com/intel/intel-graphics-compiler/blob/809674648b4b23d3ac553c8583ebb5eebbdccda1/IGC/common/StateSaveAreaHeader.h)
from the runtime's pinned IGC revision. Only the probe process needs the
new library. Set the directory below to the actual build output.

```bash
(
  driver="$PWD/build/kv-alias/neo/out/bin"
  test -f "$driver/libze_intel_gpu.so.1" || exit 1
  export LD_LIBRARY_PATH="$driver${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
  set -e
  out=$(mktemp -d build/alias-results.XXXXXXXX)
  echo "$out"
  for mode in direct contiguous; do
    flags=()
    if [ "$mode" = contiguous ]; then flags=(--contiguous); fi
    ./build/ze_alias_test build/ze/add.bin "${flags[@]}"
    for run in 1 2 3; do
      ./build/ze_alias_bench build/ze/add.bin "${flags[@]}" > "$out/$mode-$run.csv"
    done
  done
)
```

Group CSV rows by mode, byte count and method. Take the median of
`total_us` directly. The individual stage medians need not sum to it.
