#include "qwen-asr/decoder.hpp"
#include <algorithm>
#include <array>

namespace zero::asr {
namespace {
constexpr auto u = ZeArg::u32;
}
Status record_decoder_attention(ZeBatch& batch, const ZeKernel& kernel, const ZeBuffer& q, const ZeBuffer& keys,
                                const ZeBuffer& values, const ZeBuffer& out, const ZeBuffer& scores,
                                uint32_t first, uint32_t rows, bool wait) {
  if (!rows || rows > 128 || first > 65536 - rows || kernel.info().name != "asr_decoder_attention")
    return failure("invalid decoder attention range");
  const auto end = first + rows;
  const auto overlaps = [](const ZeBuffer& a, const ZeBuffer& b) {
    auto x = uintptr_t(a.mapped()), y = uintptr_t(b.mapped());
    return x <= y ? y - x < a.size() : x - y < b.size();
  };
  if (q.size() < rows * 6144 || keys.size() < end * 2048 || values.size() < end * 2048 ||
      out.size() < rows * 4096 || !q.allocation_context() ||
      (end > 512 &&
       (scores.size() < size_t(end) * rows * 16 * 4 || uintptr_t(scores.mapped()) % 4 || overlaps(scores, out))))
    return failure("invalid attention scratch or KV extent");
  for (auto b : {&q, &keys, &values, &out, &scores}) {
    if (b->allocation_context() != q.allocation_context() || b->size() > UINT32_MAX || uintptr_t(b->mapped()) % 2)
      return failure("invalid attention buffer");
    if (b != &scores && b != &out && (overlaps(*b, out) || (end > 512 && overlaps(*b, scores))))
      return failure("attention buffers overlap");
  }
  return batch.add("asr_decoder_attention", kernel, {rows, 16, 1}, {128, 1, 1},
                   {q, keys, values, out, scores, u(first), u(rows)}, wait);
}

uint32_t Decoder::prefill_dispatches(const DecoderState& s, uint32_t chunk) const {
  if (!chunk) return 0;
  chunk = std::min(chunk, s.tile_);
  return 1 + (layers_.size() > 1 ? 3 : 0) +
         uint32_t(layers_.size()) * (step_dispatches - 1) * ((s.rows_ + chunk - 1) / chunk);
}
Status Decoder::record_prefill(ZeBatch& batch, const DecoderState& s, const ZeBuffer* copy, uint32_t chunk) const {
  return record_range(batch, s, 0, s.rows_, copy, chunk);
}
Status Decoder::record_range(ZeBatch& batch, const DecoderState& s, uint32_t begin, uint32_t count,
                             const ZeBuffer* copy, uint32_t chunk) const {
  if (!count || begin >= s.rows_ || count > s.rows_ - begin || (copy && begin))
    return failure("invalid ASR prefill range");
  const auto end = begin + count;
  if (!chunk || s.kv_.size() != layers_.size() ||
      s.hidden_.allocation_context() != embedding_.allocation_context())
    return failure("invalid decoder chunk or context");
  if (copy) {
    auto x = uintptr_t(copy->mapped()), y = uintptr_t(s.hidden_.mapped());
    if (copy->allocation_context() != s.hidden_.allocation_context() || x % 4 || copy->size() != s.audio_ * 2048 ||
        (x <= y ? y - x < copy->size() : x - y < s.hidden_.size()))
      return failure("invalid decoder audio buffer");
  }
  if (!begin || begin == s.resume_) {
    batch.set_section("asr.decoder.input");
    ZERO_CHECK(batch.add("asr_decoder_embed", kernels_.at("embed").kernel,
                         {copy ? s.rows_ : s.rows_ - s.audio_, 1, 1}, {128, 1, 1},
                         {s.ids_, ZeArg(embedding_).traffic((s.rows_ - s.audio_) * 2048), copy ? *copy : s.hidden_,
                          s.hidden_, u(s.offset_), u(s.audio_), u(copy ? 1 : 0), u(0)}));
  }
  chunk = std::min(chunk, s.tile_);
  for (uint32_t first = begin; first < end; first += chunk)
    for (uint32_t i = 0; i < layers_.size(); ++i)
      ZERO_CHECK(block(batch, s, first, std::min(chunk, end - first), false, i));
  if (end == s.rows_ && layers_.size() > 1) return select(batch, s, 0);
  return {};
}
Status Decoder::record_step(ZeBatch& batch, const DecoderState& s, uint32_t token) const {
  if (layers_.size() != 1 || s.kv_.size() != 1 || token >= 151705 ||
      s.hidden_.allocation_context() != embedding_.allocation_context())
    return failure("invalid decoder token or context");
  batch.set_section("asr.decoder.step");
  ZERO_CHECK(batch.add(
      "asr_decoder_embed", kernels_.at("embed").kernel, {1, 1, 1}, {128, 1, 1},
      {s.ids_, ZeArg(embedding_).traffic(2048), s.hidden_, s.hidden_, u(s.rows_), u(0), u(2), u(token)}));
  return block(batch, s, s.rows_, 1, true, 0);
}

Status Decoder::block(ZeBatch& batch, const DecoderState& s, uint32_t first, uint32_t rows, bool step,
                      uint32_t index, const DecoderState* peer, uint32_t other) const {
  const auto& l = layers_[index];
  if (!step) batch.set_section("asr.decoder." + std::to_string(index) + ".prefill." + std::to_string(first));
  // Leave the first private dispatch unfenced, then wait for both before consuming their output.
  // Attention and rotary positions always address one sequence. Only projections
  // with the same weights and reduction order share a dispatch.
  const auto each = [&](const auto& record) -> Status {
    ZERO_CHECK(record(s, first, s.kv_[index], !peer));
    if (peer) return record(*peer, other, peer->kv_[index], true);
    return {};
  };
  const auto norm = [&](const ZeBuffer& weight, uint32_t heads) -> Status {
    return each([&](const DecoderState& state, uint32_t pos, const auto& kv, bool wait) {
      return batch.add(heads == 1 ? "asr_decoder_norm" : "asr_decoder_qk_rope", kernels_.at("norm").kernel,
                       {rows, heads, 1}, {64, 1, 1},
                       {state.hidden_, weight, l.kn, state.temp_, state.work_, kv.keys, u(pos), u(heads)}, wait);
    });
  };
  const auto linear = [&](const char* name, const ZeBuffer& weight, uint32_t mode, uint32_t width) -> Status {
    if (peer)
      return batch.add(std::string(name) + "_pair", kernels_.at("linear_pair").kernel, {width / 8, 1, 1},
                       {8, 8, 1}, {s.temp_, peer->temp_, weight, s.work_, s.hidden_, s.kv_[index].values, u(first),
                                   peer->work_, peer->hidden_, peer->kv_[index].values, u(other), u(mode)});
    // Prompts have their own kernel with the row tiles as the fastest grid axis, so that neighbouring groups share
    // the weights; generating takes one row and splits the channels finer.
    const std::array<uint32_t, 3> grid =
        step ? std::array<uint32_t, 3>{width / 8, 1, 1} : std::array<uint32_t, 3>{(rows + 15) / 16, 1, width / 64};
    return batch.add(name, kernels_.at(step ? "linear" : "linear_prefill").kernel, grid, {8, 8, 1},
                     {s.temp_, weight, s.work_, s.hidden_, s.kv_[index].values, u(first), u(rows), u(mode), u(step)});
  };
  ZERO_CHECK(norm(l.norm, 1));
  ZERO_CHECK(linear("asr_decoder_qkv", l.qkv, 0, 4096));
  ZERO_CHECK(norm(l.qn, 24));
  ZERO_CHECK(each([&](const DecoderState& state, uint32_t pos, const auto& kv, bool wait) {
    return record_decoder_attention(batch, kernels_.at("attention").kernel, state.work_, kv.keys, kv.values,
                                    state.temp_, state.scores_.size() ? state.scores_ : state.temp_, pos, rows, wait);
  }));
  ZERO_CHECK(linear("asr_decoder_out", l.out, 1, 1024));
  ZERO_CHECK(norm(l.post, 1));
  ZERO_CHECK(linear("asr_decoder_gate_up", l.gate_up, 2, 6144));
  ZERO_CHECK(each([&](const DecoderState& state, uint32_t, const auto&, bool wait) {
    return batch.add("asr_decoder_silu", kernels_.at("silu").kernel, {rows * 6, 1, 1}, {128, 1, 1},
                     {state.work_, state.temp_}, wait);
  }));
  return linear("asr_decoder_down", l.down, 3, 1024);
}
} // namespace zero::asr
