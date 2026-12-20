#pragma once
#include "model/vision.hpp"
#include "ze/batch.hpp"
namespace zero::vl {
// FP32 [grid.width*grid.height,2048]. Writes one uint32: 1 iff all values are finite.
// Borrowed buffers must remain live at fixed addresses through every replay.
[[nodiscard]] Status record_merger_finite(ZeContext&, ZeBatch&, const ZeKernel&, VisionGrid,
                                          const ZeBuffer& rows, const ZeBuffer& flag);
}
