#include "qwen-asr/decoder.hpp"
#include <algorithm>

namespace zero::asr {
namespace {
constexpr auto u = ZeArg::u32;
}
Status record_decoder_attention(ZeBatch& batch, const ZeKernel& kernel, const ZeBuffer& q, const ZeBuffer& keys,
                                const ZeBuffer& values, const ZeBuffer& out, const ZeBuffer& scores,
                                uint32_t first, uint32_t rows) {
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
                   {q, keys, values, out, scores, u(first), u(rows)});
}

uint32_t Decoder::prefill_dispatches(const DecoderState& s, uint32_t chunk) const {
  if (!chunk) return 0;
  chunk = std::min(chunk, s.tile_);
  return 1 + (step_dispatches - 1) * ((s.rows_ + chunk - 1) / chunk);
}
Status Decoder::record_prefill(ZeBatch& batch, const DecoderState& s, const ZeBuffer* copy, uint32_t chunk) const {
  if (!chunk || s.hidden_.allocation_context() != embedding_.allocation_context())
    return failure("invalid decoder chunk or context");
  if (copy) {
    auto x = uintptr_t(copy->mapped()), y = uintptr_t(s.hidden_.mapped());
    if (copy->allocation_context() != s.hidden_.allocation_context() || x % 4 || copy->size() != s.audio_ * 2048 ||
        (x <= y ? y - x < copy->size() : x - y < s.hidden_.size()))
      return failure("invalid decoder audio buffer");
  }
  batch.set_section("asr.decoder.input");
  ZERO_CHECK(batch.add("asr_decoder_embed", kernels_.at("embed").kernel,
                       {copy ? s.rows_ : s.rows_ - s.audio_, 1, 1}, {128, 1, 1},
                       {s.ids_, ZeArg(embedding_).traffic((s.rows_ - s.audio_) * 2048), copy ? *copy : s.hidden_,
                        s.hidden_, u(s.offset_), u(s.audio_), u(copy ? 1 : 0), u(0)}));
  chunk = std::min(chunk, s.tile_);
  for (uint32_t first = 0; first < s.rows_; first += chunk)
    ZERO_CHECK(block(batch, s, first, std::min(chunk, s.rows_ - first), false));
  return {};
}
Status Decoder::record_step(ZeBatch& batch, const DecoderState& s, uint32_t token) const {
  if (token >= 151705 || s.hidden_.allocation_context() != embedding_.allocation_context())
    return failure("invalid decoder token or context");
  batch.set_section("asr.decoder.step");
  ZERO_CHECK(batch.add(
      "asr_decoder_embed", kernels_.at("embed").kernel, {1, 1, 1}, {128, 1, 1},
      {s.ids_, ZeArg(embedding_).traffic(2048), s.hidden_, s.hidden_, u(s.rows_), u(0), u(2), u(token)}));
  return block(batch, s, s.rows_, 1, true);
}

Status Decoder::block(ZeBatch& batch, const DecoderState& s, uint32_t first, uint32_t rows, bool step) const {
  if (!step) batch.set_section("asr.decoder.0.prefill." + std::to_string(first));
  const auto norm = [&](const ZeBuffer& weight, uint32_t heads) -> Status {
    return batch.add(heads == 1 ? "asr_decoder_norm" : "asr_decoder_qk_rope", kernels_.at("norm").kernel,
                     {rows, heads, 1}, {64, 1, 1},
                     {s.hidden_, weight, kn_, s.temp_, s.work_, s.keys_, u(first), u(heads)});
  };
  const auto linear = [&](const char* name, const ZeBuffer& weight, uint32_t mode, uint32_t width) -> Status {
    return batch.add(name, kernels_.at("linear").kernel, {width / (step ? 8u : 64u), 1, (rows + 15) / 16},
                     {8, 8, 1},
                     {s.temp_, weight, s.work_, s.hidden_, s.values_, u(first), u(rows), u(mode), u(step)});
  };
  ZERO_CHECK(norm(norm_, 1));
  ZERO_CHECK(linear("asr_decoder_qkv", qkv_, 0, 4096));
  ZERO_CHECK(norm(qn_, 24));
  ZERO_CHECK(record_decoder_attention(batch, kernels_.at("attention").kernel, s.work_, s.keys_, s.values_, s.temp_,
                                      s.scores_.size() ? s.scores_ : s.temp_, first, rows));
  ZERO_CHECK(linear("asr_decoder_out", out_, 1, 1024));
  ZERO_CHECK(norm(post_, 1));
  ZERO_CHECK(linear("asr_decoder_gate_up", gate_up_, 2, 6144));
  ZERO_CHECK(batch.add("asr_decoder_silu", kernels_.at("silu").kernel, {rows * 6, 1, 1}, {128, 1, 1},
                       {s.work_, s.temp_}));
  return linear("asr_decoder_down", down_, 3, 1024);
}
} // namespace zero::asr
