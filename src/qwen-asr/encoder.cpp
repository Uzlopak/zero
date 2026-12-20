#include "qwen-asr/encoder.hpp"
#include "qwen-asr/encoder_ops.hpp"
#include <algorithm>

namespace zero::asr {
namespace {
uint32_t group_rows(uint32_t remaining, uint32_t windows, uint32_t window) {
  const uint32_t n = std::min(remaining, window * windows);
  return n > 1 && n % window == 1 ? n - 1 : n;
}
} // namespace

uint32_t Encoder::dispatches(uint32_t rows) const {
  if (rows > 65536) return 0;
  uint32_t count = 0;
  while (rows) {
    const uint32_t n = group_rows(rows, windows_per_group_, window);
    const uint32_t segments = (n + window - 1) / window;
    count += uint32_t(layers_.size()) * (2 * segments + 2 + (mlp_ ? 3 : 0)) + (project_ ? 3 : 0);
    rows -= n;
  }
  return count;
}

Status Encoder::record(ZeBatch& batch, const ZeBuffer& input, const ZeBuffer& output, uint32_t rows) const {
  if (!rows || rows > 65536) return failure("invalid ASR encoder length", ErrorCode::validation);
  const size_t in_stride = 896 * 2, out_stride = output_width() * 2;
  const auto x = uintptr_t(input.mapped()), y = uintptr_t(output.mapped());
  if ((x <= y ? y - x < rows * in_stride : x - y < rows * out_stride) || input.size() < rows * in_stride ||
      output.size() < rows * out_stride)
    return failure("invalid ASR encoder extent or alias", ErrorCode::validation);
  for (const auto* b : {&input, &output})
    if (b->allocation_context() != hidden_.allocation_context() || uintptr_t(b->mapped()) % 2 ||
        b->size() > UINT32_MAX)
      return failure("invalid ASR encoder buffer", ErrorCode::validation);

  for (uint32_t first = 0; first < rows;) {
    const auto n = group_rows(rows - first, windows_per_group_, window);
    const auto suffix = std::to_string(first / window);
    ZERO_ASSIGN(src, ZeBuffer::view(input, first * in_stride, n * in_stride));
    ZERO_ASSIGN(dst, ZeBuffer::view(output, first * out_stride, n * out_stride));
    // The final 1024-wide destination has room for this window's dense
    // 896-wide residuals. Every subsequent layer updates them in place.
    const uint32_t groups = n == 1 ? 112 : 14;
    for (size_t i = 0; i < layers_.size(); ++i) {
      const auto& layer = layers_[i];
      const auto& residual = i == 0 ? src : dst;
      const auto prefix = "asr.encoder." + std::to_string(i);
      batch.set_section(prefix + ".window." + suffix);
      ZERO_CHECK(
          record_encoder_norm(batch, norm_.kernel, residual, layer.norm.weight, layer.norm.bias, hidden_, 0, n));
      for (uint32_t offset = 0; offset < n; offset += window) {
        const uint32_t segment = std::min(n - offset, window);
        ZERO_ASSIGN(segment_hidden, ZeBuffer::view(hidden_, offset * in_stride, segment * in_stride));
        ZERO_ASSIGN(segment_qkv, ZeBuffer::view(workspace_, 0, 3 * segment * in_stride));
        ZERO_CHECK(record_encoder_linear(batch, linear_.kernel, segment_hidden, layer.qkv.weight, layer.qkv.bias,
                                         nullptr, segment_qkv, 0, segment));
        ZERO_CHECK(record_encoder_attention(batch, attention_.kernel, segment_qkv, segment_hidden, segment));
      }
      ZERO_CHECK(record_encoder_linear(batch, linear_.kernel, hidden_, layer.out.weight, layer.out.bias, &residual,
                                       dst, 0, n));
      if (!mlp_) continue;
      batch.set_section(prefix + ".mlp." + suffix);
      ZERO_CHECK(record_encoder_norm(batch, norm_.kernel, dst, layer.final_norm.weight, layer.final_norm.bias,
                                     hidden_, 0, n));
      // The activated expansion replaces QKV after its last read.
      ZERO_CHECK(batch.add("asr_encoder_up", mlp_->kernel, {4 * groups, 1, (n + 7) / 8}, {8, 8, 1},
                           {hidden_, layer.up.weight, layer.up.bias, gelu_, workspace_, ZeArg::u32(0),
                            ZeArg::u32(n), ZeArg::u32(0)}));
      ZERO_CHECK(batch.add("asr_encoder_down", mlp_->kernel, {groups, 1, (n + 7) / 8}, {8, 8, 1},
                           {workspace_, layer.down.weight, layer.down.bias, gelu_, dst, ZeArg::u32(0),
                            ZeArg::u32(n), ZeArg::u32(1)}));
    }
    if (project_) {
      batch.set_section("asr.encoder.output." + suffix);
      ZERO_CHECK(record_encoder_norm(batch, norm_.kernel, dst, post_.weight, post_.bias, hidden_, 0, n));
      ZERO_CHECK(record_encoder_projection(batch, linear_.kernel, hidden_, proj1_.weight, proj1_.bias, &gelu_,
                                           workspace_, n));
      ZERO_CHECK(
          record_encoder_projection(batch, linear_.kernel, workspace_, proj2_.weight, proj2_.bias, nullptr, dst, n));
    }
    first += n;
  }
  return {};
}
} // namespace zero::asr
