#include "qwen-asr/decoder.hpp"

namespace zero::asr {
namespace {
constexpr auto u = ZeArg::u32;
}
Status Decoder::record_next(ZeBatch& batch, const DecoderState& s, uint32_t i) const {
  if (!i || i >= s.selected_.size() / 4 || layers_.size() != 28 || s.kv_.size() != 28 ||
      s.hidden_.allocation_context() != embedding_.allocation_context())
    return failure("invalid ASR generation position or context");
  const auto pos = s.rows_ + i - 1;
  batch.set_section("asr.decoder.step." + std::to_string(i));
  // Read the preceding GPU selection directly. Mode zero embeds one text row.
  ZERO_CHECK(batch.add("asr_decoder_embed", kernels_.at("embed").kernel, {1, 1, 1}, {128, 1, 1},
                       {ZeArg(s.selected_, (i - 1) * 4), ZeArg(embedding_).traffic(2048), s.hidden_,
                        ZeArg(s.hidden_, pos * 2048), u(1), u(0), u(0), u(0)}));
  for (uint32_t layer = 0; layer < layers_.size(); ++layer) ZERO_CHECK(block(batch, s, pos, 1, true, layer));
  return select(batch, s, i);
}
Status Decoder::select(ZeBatch& batch, const DecoderState& s, uint32_t index) const {
  const auto pos = s.rows_ + index - 1;
  const auto tiled = u(s.mode_ == DecoderMode::tiled);
  batch.set_section("asr.decoder.output." + std::to_string(index));
  ZERO_CHECK(batch.add("asr_decoder_final_norm", kernels_.at("norm").kernel, {1, 1, 1}, {64, 1, 1},
                       {s.hidden_, final_, s.work_, s.temp_, s.work_, s.kv_.front().keys, u(pos), u(1)}));
  ZERO_CHECK(batch.add("asr_decoder_head", kernels_.at("head").kernel, {151936 / 16, 1, 1}, {128, 1, 1},
                       {s.temp_, embedding_, s.output_, tiled}));
  return batch.add("asr_decoder_argmax", kernels_.at("argmax").kernel, {1, 1, 1}, {256, 1, 1},
                   {s.output_, s.selected_, tiled, u(index)});
}
} // namespace zero::asr
