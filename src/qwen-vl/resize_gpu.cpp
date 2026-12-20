#include "qwen-vl/resize_gpu.hpp"
#include <functional>
#include <limits>

namespace zero::vl {
namespace {
bool overlap(const ZeBuffer& a, const ZeBuffer& b) {
  const auto* ap = static_cast<const uint8_t*>(a.mapped());
  const auto* bp = static_cast<const uint8_t*>(b.mapped());
  const std::less<const uint8_t*> before;
  return before(ap, bp + b.size()) && before(bp, ap + a.size());
}
}
Status resize_gpu_identity(ZeContext& ctx, const ZeBuffer& input, const ZeBuffer& output,
                           uint32_t width, uint32_t height, uint32_t stride, uint32_t channels) {
  const uint64_t pixels = uint64_t(width)*height;
  const uint64_t bytes = pixels*3;
  if (!width || !height || pixels > 32'000'000 || channels != 3 || stride != uint64_t(width)*3 ||
      bytes > input.size() || bytes > output.size() || input.allocation_context() != ctx.context() ||
      output.allocation_context() != ctx.context() || overlap(input,output))
    return failure("invalid identity GPU resize buffers", ErrorCode::validation);
  return ctx.copy(output.mapped(),input.mapped(),size_t(bytes));
}

Status record_resize_pass(ZeContext& ctx, ZeBatch& batch, const ZeKernel& kernel, const ZeBuffer& input,
                          const ZeBuffer& output, const ZeBuffer& bounds, const ZeBuffer& weights,
                          ResizeGpuPass p) {
  if (!p.input_width || !p.input_height || !p.output_width || !p.output_height ||
      (p.input_channels != 3 && p.input_channels != 4) || !p.coefficient_stride ||
      (p.vertical ? p.input_width != p.output_width : p.input_height != p.output_height) ||
      uint64_t(p.input_width) * p.input_height > 32'000'000 ||
      uint64_t(p.output_width) * p.output_height > 32'000'000 ||
      p.input_stride < uint64_t(p.input_width) * p.input_channels)
    return failure("invalid GPU resize dimensions", ErrorCode::validation);
  const uint64_t input_bytes = uint64_t(p.input_height - 1) * p.input_stride +
                               uint64_t(p.input_width) * p.input_channels;
  const uint64_t elements = uint64_t(p.output_width) * p.output_height * 3;
  const bool pack = kernel.info().name == "vl_resize_patch";
  if (pack && (p.output_width%32 || p.output_height%32 || uintptr_t(output.mapped())%2 ||
               elements > 1024u*32*32*3))
    return failure("invalid packed resize layout", ErrorCode::validation);
  const uint64_t output_bytes = elements * (pack ? 2 : 1);
  const uint32_t axis = p.vertical ? p.output_height : p.output_width;
  if (input_bytes > input.size() || output_bytes > output.size() ||
      input_bytes > std::numeric_limits<uint32_t>::max() ||
      uint64_t(axis) * p.coefficient_stride > std::numeric_limits<uint32_t>::max() ||
      uint64_t(axis) * 2 * sizeof(int32_t) > bounds.size() ||
      uint64_t(axis) * p.coefficient_stride * sizeof(int32_t) > weights.size())
    return failure("GPU resize buffer is too small", ErrorCode::validation);
  for (const ZeBuffer* b : {&input, &output, &bounds, &weights})
    if (b->allocation_context() != ctx.context()) return failure("GPU resize buffer belongs to another context");
  if (overlap(input, output) || overlap(bounds, output) || overlap(weights, output))
    return failure("GPU resize output overlaps an input", ErrorCode::validation);
  auto u = ZeArg::u32;
  return batch.add(kernel.info().name + (p.vertical ? "_vertical" : "_horizontal"), kernel,
                   {uint32_t((elements + 127) / 128), 1, 1}, {128, 1, 1},
                   {input, output, bounds, weights, u(p.input_width), u(p.input_height),
                    u(p.output_width), u(p.output_height), u(p.input_stride), u(p.input_channels),
                    u(p.coefficient_stride), u(p.vertical ? 1 : 0)});
}

Status resize_gpu_pass(ZeContext& ctx, const ZeKernel& kernel, const ZeBuffer& input,
                       const ZeBuffer& output, const ZeBuffer& bounds, const ZeBuffer& weights,
                       ResizeGpuPass p) {
  if (kernel.info().name != "vl_resize_patch" && p.input_width == p.output_width && p.input_height == p.output_height &&
      p.input_channels == 3 && p.input_stride == p.input_width * 3)
    return resize_gpu_identity(ctx,input,output,p.input_width,p.input_height,p.input_stride,p.input_channels);
  ZERO_ASSIGN(batch, ZeBatch::create(ctx, 1));
  ZERO_CHECK(record_resize_pass(ctx,batch,kernel,input,output,bounds,weights,p));
  ZERO_CHECK(batch.prepare());
  return batch.run();
}
}
