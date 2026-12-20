#pragma once
#include "qwen-asr/config.hpp"
#include "qwen-asr/prompt.hpp"
#include "runner/kernel.hpp"
#include "ze/batch.hpp"
#include <map>

namespace zero::asr {
// Empty system context and automatic language, for the standalone trace.
[[nodiscard]] Result<Prompt> decoder_prompt(uint32_t audio_rows);

// Q occupies the first 2048 channels in each 3072-wide Q/K row.
[[nodiscard]] Status record_decoder_attention(ZeBatch& batch, const ZeKernel& kernel, const ZeBuffer& q,
                                              const ZeBuffer& keys, const ZeBuffer& values, const ZeBuffer& out,
                                              const ZeBuffer& scores, uint32_t first, uint32_t rows);

class DecoderState {
public:
  [[nodiscard]] static Result<DecoderState> create(ZeContext& ctx, const Prompt& prompt, uint32_t audio_rows,
                                                   uint32_t budget, uint32_t capacity);
  [[nodiscard]] Result<ZeBuffer> audio_view() const;
  const ZeBuffer& hidden() const { return hidden_; }
  const ZeBuffer& keys() const { return keys_; }
  const ZeBuffer& values() const { return values_; }
  size_t kv_bytes() const { return keys_.size() + values_.size(); }
  size_t scratch_bytes() const { return work_.size() + temp_.size() + scores_.size(); }
  uint32_t prompt_rows() const { return rows_; }

private:
  friend class Decoder;
  DecoderState() = default;
  uint32_t offset_, audio_, rows_, tile_;
  ZeBuffer ids_, hidden_, keys_, values_, work_, temp_, scores_;
};

// Recordings borrow the weights and state. Submit prefill before its dependent
// step and serialize runs sharing state. A fresh prefill overwrites the prefix.
class Decoder {
public:
  [[nodiscard]] static Result<Decoder> load(ZeContext& ctx, const std::string& dir, const SafeTensorsFile& file);
  static constexpr uint32_t step_dispatches = 10;
  uint32_t prefill_dispatches(const DecoderState& s, uint32_t chunk = 128) const;
  // With no copy source the encoder must write audio_view() before each run.
  [[nodiscard]] Status record_prefill(ZeBatch& batch, const DecoderState& s, const ZeBuffer* copy = nullptr,
                                      uint32_t chunk = 128) const;
  [[nodiscard]] Status record_step(ZeBatch& batch, const DecoderState& s, uint32_t token) const;

private:
  Decoder() = default;
  [[nodiscard]] Status block(ZeBatch& batch, const DecoderState& s, uint32_t first, uint32_t rows,
                             bool step) const;
  std::map<std::string, Qwen4ZeKernel> kernels_;
  ZeBuffer embedding_, qkv_, out_, gate_up_, down_, norm_, post_, qn_, kn_;
};
} // namespace zero::asr
