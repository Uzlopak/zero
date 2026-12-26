#include "core/test_support.hpp"
#include "qwen-vl/vision_fixtures.hpp"
#include "qwen-vl/patch_input_reference.hpp"
#include "qwen-vl/preprocess.hpp"
#include "runner/kernel.hpp"
#include <algorithm>

using namespace zero;
using namespace zero::vl;

int main(int argc, char** argv) {
  test_require(argc == 2, "expected kernel directory");
  auto ctx = test_value(ZeContext::create());
  auto resize = test_value(Qwen4ZeKernel::load(*ctx, argv[1], "vl_resize"));
  auto pack = test_value(Qwen4ZeKernel::load(*ctx, argv[1], "vl_resize_patch"));
  test_require(pack.kernel.info().spill_bytes == 0, "resize and pack spills");
  ImagePreprocessor stage(*ctx, resize.kernel, &pack.kernel);
  ResizeWorkspace cpu;
  uint32_t seed = 41;
  for (auto [w,h] : {std::pair{640u,488u}, {488u,640u}, {500u,500u}, {500u,500u},
                     {1032u,1032u}, {512u,512u}, {67u,121u}, {296u,296u}, {296u,296u}}) {
    std::vector<uint8_t> rgb(size_t(w)*h*3);
    for (auto& x : rgb) x = uint8_t((seed = seed*1664525u+1013904223u) >> 24);
    test_require(!stage.prepare_rgb(std::span(rgb).subspan(1), w, h, 1024), "reject short RGB");
    auto result = test_value(stage.prepare_rgb(rgb, w, h, 1024));
    const auto grid = test_value(image_grid(w, h, 1024));
    auto resized = test_value(resize_cpu({{ImageFormat::png,w,h},3,size_t(w)*3,rgb},
                                         grid.width*32, grid.height*32, cpu));
    const bool packed = result.placement == ResizePlacement::record || result.placement == ResizePlacement::replay;
    test_require(result.packed == packed, "fuse only GPU resize");
    if (packed) {
      auto expected = test_fixture::patch_reference(grid, resized.pixels);
      std::vector<uint16_t> actual(expected.size());
      test_require(result.pixels.size() == actual.size()*2, "packed extent");
      test_ok(ctx->copy(actual.data(), result.pixels.mapped(), result.pixels.size()));
      test_require(actual == expected, "fused resize mismatch");
    } else {
      std::vector<uint8_t> actual(resized.pixels.size());
      test_require(result.pixels.size() == actual.size(), "RGB extent");
      test_ok(ctx->copy(actual.data(), result.pixels.mapped(), actual.size()));
      test_require(std::ranges::equal(actual,resized.pixels), "RGB fallback mismatch");
    }
  }
  auto gif = test_value(vision_fixture("tests/vision/single-frame.gif"));
  gif[6]=0xf4; gif[7]=1; gif[8]=0xf4; gif[9]=1;  // 500 × 500 logical screen.
  DecodeWorkspace decode;
  auto image=test_value(decode_image(gif,decode));
  auto resized=test_value(resize_cpu(image,512,512,cpu));
  auto result=test_value(stage.prepare(gif,1024));
  test_require(result.packed,"GPU resize produces convolution input");
  auto expected=test_fixture::patch_reference({16,16},resized.pixels);
  std::vector<uint16_t> actual(expected.size());
  test_ok(ctx->copy(actual.data(),result.pixels.mapped(),actual.size()*2));
  test_require(actual==expected,"palette image resize and packing");
}
