#include "qwen-asr/decoder.hpp"

namespace zero::asr {
namespace {
constexpr auto u = ZeArg::u32;
}
Status Decoder::record_next(ZeBatch& batch, const DecoderState& s, uint32_t i) const {
  return next(batch, s, i, nullptr, 0);
}
Status Decoder::record_pair(ZeBatch& batch, const DecoderState& a, uint32_t i, const DecoderState& b,
                            uint32_t j) const {
  if (&a == &b || a.mode_ != b.mode_) return failure("ASR pair needs distinct compatible states");
  return next(batch, a, i, &b, j);
}
Status Decoder::next(ZeBatch& batch, const DecoderState& s, uint32_t i, const DecoderState* peer, uint32_t j) const {
  const auto valid = [&](const DecoderState& state, uint32_t index) {
    return index && index < state.selected_.size() / 4 && state.kv_.size() == 28 &&
           state.hidden_.allocation_context() == embedding_.allocation_context();
  };
  if (layers_.size() != 28 || !valid(s, i) || (peer && !valid(*peer, j)))
    return failure("invalid ASR generation position or context");
  batch.set_section("asr.decoder.step." + std::to_string(i));
  const auto embed = [&](const DecoderState& state, uint32_t index) {
    const auto pos = state.rows_ + index - 1;
    return batch.add("asr_decoder_embed", kernels_.at("embed").kernel, {1, 1, 1}, {128, 1, 1},
                     {ZeArg(state.selected_, (index - 1) * 4), ZeArg(embedding_).traffic(2048), state.hidden_,
                      ZeArg(state.hidden_, pos * 2048), u(1), u(0), u(0), u(0)});
  };
  ZERO_CHECK(embed(s, i));
  if (peer) ZERO_CHECK(embed(*peer, j));
  for (uint32_t layer = 0; layer < layers_.size(); ++layer)
    ZERO_CHECK(block(batch, s, s.rows_ + i - 1, 1, true, layer, peer, peer ? peer->rows_ + j - 1 : 0));
  return select(batch, s, i, peer, j);
}

Status Decoder::select(ZeBatch& batch, const DecoderState& s, uint32_t index, const DecoderState* peer,
                       uint32_t other) const {
  const auto tiled = u(s.mode_ == DecoderMode::tiled);
  batch.set_section("asr.decoder.output." + std::to_string(index));
  const auto normalize = [&](const DecoderState& state, uint32_t i) {
    return batch.add("asr_decoder_final_norm", kernels_.at("norm").kernel, {1, 1, 1}, {64, 1, 1},
                     {state.hidden_, final_, state.work_, state.temp_, state.work_, state.kv_.front().keys,
                      u(state.rows_ + i - 1), u(1)});
  };
  ZERO_CHECK(normalize(s, index));
  if (peer) {
    ZERO_CHECK(normalize(*peer, other));
    ZERO_CHECK(batch.add("asr_decoder_head_pair", kernels_.at("head_pair").kernel, {151936 / 16, 1, 1},
                         {128, 1, 1}, {s.temp_, peer->temp_, embedding_, s.output_, peer->output_, tiled}));
  } else {
    ZERO_CHECK(batch.add("asr_decoder_head", kernels_.at("head").kernel, {151936 / 16, 1, 1}, {128, 1, 1},
                         {s.temp_, embedding_, s.output_, tiled}));
  }
  const auto argmax = [&](const DecoderState& state, uint32_t i) {
    return batch.add("asr_decoder_argmax", kernels_.at("argmax").kernel, {1, 1, 1}, {256, 1, 1},
                     {state.output_, state.selected_, tiled, u(i)});
  };
  ZERO_CHECK(argmax(s, index));
  if (peer) return argmax(*peer, other);
  return {};
}
} // namespace zero::asr
