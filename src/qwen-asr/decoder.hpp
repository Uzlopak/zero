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
                                              const ZeBuffer& scores, uint32_t first, uint32_t rows, bool wait = true);

enum class DecoderMode { block, logits, tiled };

class DecoderState {
  struct KV {
    ZeBuffer keys, values;
  };

  // Only the owning stream can prove that the PCM and prompt prefix are unchanged.
  friend class Transcriber;
  class Storage {
    friend class DecoderState;
    std::vector<KV> layers_;
    uint32_t audio_rows_ = 0;
  };
  void release_kv(Storage& storage) {
    storage.layers_ = std::move(kv_);
    storage.audio_rows_ = audio_;
  }
  bool restored() const { return previous_audio_ != 0; }
  [[nodiscard]] Status prepare_kv(ZeContext& ctx, uint32_t reused_rows);
  uint32_t resume_position() const { return resume_; }
  [[nodiscard]] static Result<DecoderState> create(ZeContext& ctx, const Prompt& prompt, uint32_t audio_rows,
                                                   uint32_t budget, uint32_t capacity, DecoderMode mode,
                                                   Storage* storage);

public:
  [[nodiscard]] static Result<DecoderState> create(ZeContext& ctx, const Prompt& prompt, uint32_t audio_rows,
                                                   uint32_t budget, uint32_t capacity,
                                                   DecoderMode mode = DecoderMode::block) {
    return create(ctx, prompt, audio_rows, budget, capacity, mode, nullptr);
  }
  [[nodiscard]] Result<ZeBuffer> audio_view() const;
  const ZeBuffer& hidden() const { return hidden_; }
  std::span<const KV> layers() const { return kv_; }
  const ZeBuffer& keys() const { return kv_[0].keys; }
  const ZeBuffer& values() const { return kv_[0].values; }
  size_t kv_bytes() const { return kv_.empty() ? 0 : kv_.size() * (keys().size() + values().size()); }
  size_t scratch_bytes() const { return work_.size() + temp_.size() + scores_.size(); }
  const ZeBuffer& output() const { return output_; }
  [[nodiscard]] Result<uint32_t> token(ZeContext& ctx, uint32_t index) const;
  uint32_t tile_rows() const { return tile_; }
  uint32_t prompt_rows() const { return rows_; }

private:
  friend class Decoder;
  DecoderState() = default;
  uint32_t offset_, audio_, rows_, tile_;
  uint32_t slots_ = 0, previous_audio_ = 0;
  uint32_t resume_ = 0;
  std::vector<KV> kv_;
  DecoderMode mode_;
  ZeBuffer ids_, hidden_, work_, temp_, scores_, output_, selected_;
};

// Recordings borrow the weights and state. Submit prefill before its dependent
// step and serialize runs sharing state. A fresh prefill overwrites the prefix.
class Decoder {
public:
  [[nodiscard]] static Result<Decoder> load(ZeContext& ctx, const std::string& dir, const SafeTensorsFile& file,
                                            bool full = false);
  static constexpr uint32_t step_dispatches = 10;
  static constexpr uint32_t next_dispatches = 1 + 28 * 9 + 3;
  static constexpr uint32_t pair_dispatches = 2 * next_dispatches - 28 * 4 - 1;
  [[nodiscard]] Status record_pair(ZeBatch&, const DecoderState&, uint32_t i, const DecoderState&, uint32_t j) const;
  // Step i consumes the GPU selection at i-1. Submit in order starting at one.
  [[nodiscard]] Status record_next(ZeBatch& batch, const DecoderState& s, uint32_t i) const;
  uint32_t prefill_dispatches(const DecoderState& s, uint32_t chunk = 128) const;
  // With no copy source the encoder must write audio_view() before each run.
  [[nodiscard]] Status record_prefill(ZeBatch& batch, const DecoderState& s, const ZeBuffer* copy = nullptr,
                                      uint32_t chunk = 128) const;
  // Submit consecutive prefill ranges in order. Only the last one selects a token.
  [[nodiscard]] Status record_range(ZeBatch&, const DecoderState&, uint32_t first, uint32_t count,
                                    const ZeBuffer* copy = nullptr, uint32_t chunk = 128) const;
  [[nodiscard]] Status record_step(ZeBatch& batch, const DecoderState& s, uint32_t token) const;

private:
  Decoder() = default;
  [[nodiscard]] Status next(ZeBatch&, const DecoderState&, uint32_t, const DecoderState*, uint32_t) const;
  [[nodiscard]] Status block(ZeBatch& batch, const DecoderState& s, uint32_t first, uint32_t rows, bool step,
                             uint32_t index, const DecoderState* peer = nullptr, uint32_t other = 0) const;
  [[nodiscard]] Status select(ZeBatch&, const DecoderState&, uint32_t index, const DecoderState* peer = nullptr,
                              uint32_t other = 0) const;
  std::map<std::string, Qwen4ZeKernel> kernels_;
  struct Layer {
    ZeBuffer qkv, out, gate_up, down, norm, post, qn, kn;
  };
  std::vector<Layer> layers_;
  ZeBuffer embedding_, final_;
};
} // namespace zero::asr
