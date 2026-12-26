#pragma once
// A weight matrix as a layer binds it.
#include "layers/need.hpp"

namespace zero {
class Qwen4ZeMatrix {
 public:
  // q8: Q8_0 words and scales, as pack_q8_interleaved and pack_q8_tiles give them. q5k, q6k: K-quant blocks as
  // qwen4_ze_pack gives them, which carry their scales.
  enum class Format : uint8_t { q8, q5k, q6k };
  [[nodiscard]] static Qwen4ZeMatrix q8(const ZeBuffer& words, const ZeBuffer& scales) {
    return {Format::q8,words,&scales};
  }
  [[nodiscard]] static Qwen4ZeMatrix q5k(const ZeBuffer& words) { return {Format::q5k,words,nullptr}; }
  [[nodiscard]] static Qwen4ZeMatrix q6k(const ZeBuffer& words) { return {Format::q6k,words,nullptr}; }
  Format format() const { return format_; }
  const ZeBuffer& words() const { return *words_; }
  // Null unless the format is q8.
  const ZeBuffer* scales() const { return scales_; }
  // Refuses buffers too short for `rows` rows of `width` values.
  [[nodiscard]] Status holds(const char* layer, const char* name, uint64_t rows, uint64_t width) const {
    if (format_==Format::q8)
      return qwen4_ze_need(layer,{{name,*words_,qwen4_ze_bytes(rows,width)},
          {name,*scales_,qwen4_ze_bytes(rows,width/32,2)}});  // an FP16 scale per 32 values
    const uint64_t block=format_==Format::q5k?176:212;  // bytes of 256 values
    return qwen4_ze_need(layer,{{name,*words_,qwen4_ze_bytes(rows,width/256,block)}});
  }

 private:
  Qwen4ZeMatrix(Format format, const ZeBuffer& words, const ZeBuffer* scales)
      : words_(&words), scales_(scales), format_(format) {}
  const ZeBuffer* words_;
  const ZeBuffer* scales_;
  Format format_;
};
}
