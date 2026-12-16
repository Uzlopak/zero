#pragma once
// Qwen4's n-gram embedding input on Level Zero for one token. The CPU only reads
// the selected table rows from disk into `rows`.
#include "format/qwen4_decode.hpp"
#include "runner/kernel.hpp"
#include "ze/batch.hpp"

#include <string>
#include <vector>

namespace zero {
inline const char* qwen4_ple_decoder(GgufType type) {
  return type==GgufType::BF16?"ple_decode_bf16":"ple_decode";
}
struct Qwen4ZePleShape { uint32_t hidden, streams, taps, dilation; float epsilon; };
class Qwen4ZePle {
 public:
  [[nodiscard]] static Result<Qwen4ZePle> create(ZeContext&, const std::string& kernel_directory, GgufType);
  struct Weights {
    const ZeBuffer &key, &value;                          // BF16, as stored
    const ZeBuffer &norm_key, &norm_query, &norm_conv;    // F32 [streams][hidden]
    const ZeBuffer &conv;                                 // F32 [streams*hidden][taps]
  };
  // embedding, value: hidden; key, key_normed, query, gated, normed: streams * hidden.
  struct Scratch { const ZeBuffer &embedding, &key, &key_normed, &value, &query, &gated, &normed; };
  // `rows`: hidden Q8_0 or BF16 values as read from the engram. `history`, which carries
  // the sequence: [(taps-1)*dilation][streams*hidden]. Adds into `residual`.
  [[nodiscard]] Status record(ZeBatch&, const Qwen4ZePleShape&, const ZeBuffer& residual, const ZeBuffer& rows,
                              const Weights&, const ZeBuffer& history, const Scratch&) const;
 private:
  Qwen4ZePle() = default;
  GgufType type_=GgufType::Unknown;
  std::vector<Qwen4ZeKernel> kernels_;
};
}
