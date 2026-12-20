#include "qwen-vl/patch.hpp"
#include "qwen-vl/patch_conv_post.hpp"
#include "qwen-vl/patch_position.hpp"

namespace zero::vl {
Status record_patch_embedding(ZeContext& ctx, ZeBatch& batch, VisionGrid grid,
                              const ZeKernel& interpolate, const ZeKernel& project,
                              PatchWeights weights, const ZeBuffer& packed,
                              const ZeBuffer& rows) {
  // Interpolation writes before convolution reads its operands. Neither write
  // may destroy an input needed by a later command or a subsequent replay.
  for (const ZeBuffer* input : {&packed, &weights.temporal0, &weights.temporal1,
                                &weights.bias, &weights.positions}) {
    const auto start = uintptr_t(input->mapped());
    const auto dst = uintptr_t(rows.mapped());
    if (start <= dst ? dst-start < input->size() : start-dst < rows.size())
      return failure("patch workspace overlaps a live input", ErrorCode::validation);
  }
  ZERO_CHECK(record_patch_position(ctx, batch, interpolate, grid, weights.positions, rows));
  return record_patch_convolution_post(ctx, batch, project, grid, packed, weights.temporal0,
                                       weights.temporal1, weights.bias, rows, rows);
}
}
