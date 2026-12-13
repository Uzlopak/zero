#pragma once
// Qwen4 tensors in Level Zero device memory, repacked once at load into the
// layouts the kernels read. Owns every buffer it returns: views into one arena of 2 MiB-paged
// device memory (see ze_arena.hpp).
#include "format/gguf.hpp"
#include "ze/arena.hpp"

#include <cstdint>
#include <deque>
#include <span>
#include <string>
#include <unordered_map>
#include <utility>
#include <vector>

namespace zero {
struct Qwen4ZeQ8 { const ZeBuffer *words=nullptr, *scales=nullptr; };
class Qwen4ZeWeights {
 public:
  Qwen4ZeWeights(ZeContext&, const GgufFile&);
  Qwen4ZeWeights(const Qwen4ZeWeights&) = delete;  // the graphs hold pointers into it (no moves either)
  Qwen4ZeWeights& operator=(const Qwen4ZeWeights&) = delete;
  // The tensor's bytes as stored (FP32, BF16).
  [[nodiscard]] Result<const ZeBuffer*> plain(const std::string& name, GgufType, size_t rows, size_t width);
  // Expert rows interleaved in groups of eight for the expert kernels: Q4_K (qwen4_ze_interleave_q4k,
  // down) or IQ4_XS (qwen4_ze_interleave_iq4xs, gate and up).
  [[nodiscard]] Result<const ZeBuffer*> grouped(const std::string& name, GgufType, size_t rows, size_t width);
  // Q4_K, Q5_K, Q6_K or IQ4_XS blocks as qwen4_ze_pack gives them.
  [[nodiscard]] Result<const ZeBuffer*> packed(const std::string& name, GgufType, size_t rows, size_t width);
  [[nodiscard]] Result<Qwen4ZeQ8> q8(const std::string& name, size_t rows, size_t width);
  // An FP16 tensor widened to FP32.
  [[nodiscard]] Result<const ZeBuffer*> widened(const std::string& name, size_t rows, size_t width);
  // Sequence state shared by the graphs; cache() finds one made earlier.
  [[nodiscard]] Result<const ZeBuffer*> state(const std::string& name, size_t bytes);
  [[nodiscard]] Result<const ZeBuffer*> cache(const std::string& name) const;
  // Every buffer state() made, in creation order: what a saved sequence consists of.
  const std::vector<std::pair<std::string,const ZeBuffer*>>& states() const noexcept { return states_; }
  // A zeroed device buffer for sequence state or activations.
  [[nodiscard]] Result<const ZeBuffer*> zeros(size_t bytes);
  size_t device_bytes() const noexcept { return total_; }
  // The tensor's bytes in the GGUF, for packers that read it on the CPU.
  [[nodiscard]] Result<std::span<const uint8_t>> source(const std::string& name, GgufType, size_t rows,
                                                        size_t width) const;

 private:
  [[nodiscard]] Result<const ZeBuffer*> upload(std::span<const uint8_t>);
  ZeContext& context_;
  ZeArena arena_;
  const GgufFile& file_;
  std::unordered_map<std::string,const GgufTensor*> tensors_;
  std::deque<ZeBuffer> buffers_;  // views into arena_, so declared after it: destroyed first
  std::unordered_map<std::string,const ZeBuffer*> named_;
  std::vector<std::pair<std::string,const ZeBuffer*>> states_;
  ZeBuffer staging_;
  size_t total_=0;
};
}
