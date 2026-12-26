#pragma once
#include <cmath>
#include <cstdint>
#include <cstring>
#include <functional>
#include <span>
#include <string>
#include <vector>

namespace zero::opcodes {
// The two input buffers of a family, as dwords.
struct Inputs { std::vector<uint32_t> a, b; };

// One instruction form. Its result is `words` dwords from byte 32*slot of a thread's output.
struct Probe {
  std::string name;
  uint32_t slot=0, words=8;
  std::function<void(const Inputs&, uint32_t thread, uint32_t* out)> expect;
  float tolerance=0;  // relative, for FP32 results the hardware may round its own way; 0: equal bits
};

// One probe kernel, opcodes_<name>, and the other encodings under studio/_opcodes/<name>/variants/.
struct Family {
  std::string name;
  uint32_t threads=1;       // of its one workgroup; dpasw needs the two threads of a fused pair
  uint32_t thread_bytes=0;  // from one thread's output to the next
  Inputs inputs;
  std::vector<Probe> probes;
  bool on_request=false;    // outside the documentation, may hang the GPU: runs only when named
  uint32_t image=0;         // side of a square R32_UINT image filled from a and bound as the fourth argument; 0: none
};

// Whether `got` is what the probe expects.
[[nodiscard]] inline bool matches(const Probe& probe, std::span<const uint32_t> got, std::span<const uint32_t> want) {
  if (got.size()!=want.size()) return false;
  for (size_t i=0;i<got.size();++i) {
    if (got[i]==want[i]) continue;
    float x,y;
    std::memcpy(&x,&got[i],4);
    std::memcpy(&y,&want[i],4);
    if (probe.tolerance==0 || !(std::abs(x-y)<=probe.tolerance*std::abs(y))) return false;
  }
  return true;
}

[[nodiscard]] Family dpas_family();
[[nodiscard]] Family dpasw_family();
// `dpas` at systolic depth 1, 2, 4 and 8, one depth a kernel.
[[nodiscard]] std::vector<Family> depth_families();
// Macros ({Atomic}) whose second `dpas`/`dpasw` reads another src1 than the first, which the manual forbids.
[[nodiscard]] std::vector<Family> macro_families();
// One `dpas.8x8` whose type fields a script rewrites to the codes without a name.
[[nodiscard]] Family forced_dpas_family();
// The type fields of a `dpas` source: the 3-bit type code and the 2-bit field of the narrow integers.
struct DpasCode { uint32_t type, sub; };
// The 64 words forced_dpas gives for these codes, `real` the float bit of the instruction: the rule the GPU follows.
[[nodiscard]] std::vector<uint32_t> dpas_rule(const Inputs& in, bool real, DpasCode one, DpasCode two);
[[nodiscard]] Family bits_family();
[[nodiscard]] Family rounding_family();
[[nodiscard]] Family math_family();
[[nodiscard]] Family multiword_family();
[[nodiscard]] Family mad_family();
[[nodiscard]] std::vector<Family> int64_families();
// The ALU forms no shipped kernel runs, one a kernel.
[[nodiscard]] std::vector<Family> alu_suspects();
[[nodiscard]] Family types_family();
[[nodiscard]] Family alu_family();
// The division and root Intel's compiler emits for Xe2 (invm, rsqtm and madm), on this GPU.
[[nodiscard]] Family xe2_divide_family();
// Kernels whose placeholder mov is replaced by an instruction the assembler refuses (scripts/studio_opcodes_splice.sh).
[[nodiscard]] std::vector<Family> spliced_families();
// The message kernels: LSC loads, stores and atomics, fences, barriers, typed reads and writes.
[[nodiscard]] std::vector<Family> message_families();
// Jumps and the other instructions no probe had run, one group a kernel: if, loops, goto, calls, halt, brd.
[[nodiscard]] std::vector<Family> flow_families();
// One form a kernel, so that a hang says which.
[[nodiscard]] std::vector<Family> cross_families();
// Source regions the chip reads another way than written, and what `mac` with dword sources multiplies.
[[nodiscard]] std::vector<Family> region_families();
}
