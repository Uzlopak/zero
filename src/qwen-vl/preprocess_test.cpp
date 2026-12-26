#include "qwen-vl/preprocess.hpp"
#include "core/test_support.hpp"
#include "qwen-vl/vision_fixtures.hpp"
#include "runner/kernel.hpp"
#include <algorithm>

namespace {
using namespace zero;
using namespace zero::vl;

ImageBytes canvas(uint16_t w, uint16_t h, uint8_t red) {
  auto bytes = test_value(vision_fixture("tests/vision/single-frame.gif"));
  // Keep the 2x1 frame and change the logical screen, offset and first palette entry.
  bytes[6] = uint8_t(w); bytes[7] = uint8_t(w >> 8);
  bytes[8] = uint8_t(h); bytes[9] = uint8_t(h >> 8);
  bytes[28] = 45; bytes[30] = 70;
  bytes[13] = red;
  return bytes;
}

void check(ZeContext& ctx, ImagePreprocessor& pipeline, const ImageBytes& bytes,
           ResizePlacement expected, uint32_t context = 1024) {
  DecodeWorkspace decode;
  ResizeWorkspace cpu;
  const auto image = test_value(decode_image(bytes, decode));
  const auto grid = test_value(image_grid(image.header.width, image.header.height, context));
  const auto oracle = test_value(resize_cpu(image, grid.width*32, grid.height*32, cpu));
  const auto result = test_value(pipeline.prepare(bytes, context));
  test_require(result.placement == expected, "expected resize placement");
  test_require(result.grid.width == grid.width && result.grid.height == grid.height, "prepared grid");
  test_require(result.pixels.size() == oracle.pixels.size(), "exact device RGB extent after reuse");
  ImageBytes readback(result.pixels.size());
  test_ok(ctx.copy(readback.data(), result.pixels.mapped(), readback.size()));
  test_require(std::ranges::equal(readback, oracle.pixels), "device-ready RGB matches CPU oracle");
}

void exercise(ZeContext& ctx, const ZeKernel& kernel) {
  using enum ResizePlacement;
  ImagePreprocessor pipeline(ctx, kernel);
  check(ctx, pipeline, test_value(vision_fixture("tests/vision/red.png")), direct);
  check(ctx, pipeline, test_value(vision_fixture("tests/vision/alpha-pattern.png")), cpu);
  check(ctx, pipeline, canvas(296, 296, 10), cpu);
  check(ctx, pipeline, canvas(296, 296, 20), record);
  check(ctx, pipeline, canvas(296, 296, 30), replay);
  const auto first = canvas(529, 511, 100);
  check(ctx, pipeline, first, record);
  check(ctx, pipeline, canvas(529, 511, 255), replay);
  test_require(!pipeline.prepare(test_value(vision_fixture("tests/vision/two-frame.gif")), 1024),
               "reject animations before dispatch");
  test_require(!pipeline.prepare(first, 0), "reject invalid context");
  check(ctx, pipeline, canvas(511, 529, 200), record);
  check(ctx, pipeline, canvas(512, 512, 201), record);
  check(ctx, pipeline, canvas(512, 512, 202), replay);
  check(ctx, pipeline, canvas(512, 513, 203), record);
  check(ctx, pipeline, canvas(513, 512, 204), record);
  check(ctx, pipeline, first, record);
  check(ctx, pipeline, first, cpu, 128);
  auto larger = canvas(1025, 1025, 100);
  larger.pop_back();
  test_require(!pipeline.prepare(larger, 1024), "reject truncated frame after growing input");
  check(ctx, pipeline, first, record);
  check(ctx, pipeline, first, replay);
}
}

int main(int argc, char** argv) {
  test_require(argc == 2, "expected kernel directory");
  auto ctx = test_value(ZeContext::create());
  auto kernel = test_value(Qwen4ZeKernel::load(*ctx, argv[1], "vl_resize"));
  exercise(*ctx, kernel.kernel);
}
