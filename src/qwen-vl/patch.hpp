#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"

namespace zero::vl {
struct PatchWeights {
  const ZeBuffer& temporal0;
  const ZeBuffer& temporal1;
  const ZeBuffer& bias;
  const ZeBuffer& positions;
};

// The packed F16 input is shared between the two temporal projections.
// The FP32 rows hold interpolated positions until the projection overwrites them.
// All buffers must stay live and at fixed addresses through the last replay.
[[nodiscard]] Status record_patch_embedding(ZeContext&, ZeBatch&, VisionGrid,
                                             const ZeKernel& interpolate, const ZeKernel& project,
                                             PatchWeights, const ZeBuffer& packed,
                                             const ZeBuffer& rows);
}
