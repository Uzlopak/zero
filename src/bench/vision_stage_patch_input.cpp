// Stage-only timings. Verify the complete path outside each timed interval.
#include "qwen-vl/vision_fixtures.hpp"
#include "qwen-vl/patch_input.hpp"
#include "qwen-vl/patch_input_reference.hpp"
#include "qwen-vl/preprocess.hpp"
#include "runner/kernel.hpp"
#include <algorithm>
#include <chrono>
#include <cstring>
#include <iostream>

namespace {
using namespace zero;
using namespace zero::vl;
using Clock = std::chrono::steady_clock;

[[nodiscard]] Result<std::vector<uint16_t>> oracle(const ImageBytes& bytes, const char* captured_rgb,
                                                   const char* captured_columns) {
  DecodeWorkspace decode;
  ResizeWorkspace resize;
  ZERO_ASSIGN(image, decode_image(bytes,decode));
  ZERO_ASSIGN(grid, image_grid(image.header.width,image.header.height,1024));
  ZERO_ASSIGN(rgb, resize_cpu(image,grid.width*32,grid.height*32,resize));
  if (captured_rgb) {
    ZERO_ASSIGN(captured, vision_fixture(captured_rgb));
    if (!std::ranges::equal(captured,rgb.pixels))
      return failure("resized pixels differ from the captured mtmd input", ErrorCode::validation);
  }
  auto expected = test_fixture::patch_reference(grid,rgb.pixels);
  if (captured_columns) {
    ZERO_ASSIGN(columns, vision_fixture(captured_columns));
    if (columns.size() != expected.size()*2) return failure("wrong im2col extent");
    // mtmd packs in raster order and rearranges after convolution. Zero packs in merge order.
    for (size_t row=0; row<expected.size()/768; ++row) {
      const auto x = (row/4%grid.width)*2 + row%2;
      const auto y = row/(grid.width*4)*2 + row/2%2;
      const auto raster = y*grid.width*2+x;
      if (std::memcmp(columns.data()+raster*1536, expected.data()+row*768, 1536))
        return failure("patch input differs from mtmd at row "+std::to_string(row), ErrorCode::validation);
    }
  }
  return expected;
}

[[nodiscard]] Status run(int argc, char** argv) {
  if (argc < 5 || argc > 7)
    return failure("usage: vision_stage_patch_input KERNELS IMAGE record|replay SAMPLES [MTMD_RGB8 [MTMD_IM2COL_F16]]");
  const std::string_view mode = argv[3];
  if (mode != "record" && mode != "replay") return failure("invalid patch benchmark mode");
  ZERO_ASSIGN(samples, parse_number<uint32_t>(argv[4],"sample count"));
  if (!samples || samples > 10000) return failure("invalid sample count");
  ZERO_ASSIGN(bytes, vision_fixture(argv[2]));
  ZERO_ASSIGN(expected, oracle(bytes,argc >= 6 ? argv[5] : nullptr,argc == 7 ? argv[6] : nullptr));
  std::vector<uint16_t> actual(expected.size());
  ZERO_ASSIGN(ctx, ZeContext::create());
  ZERO_ASSIGN(resize, Qwen4ZeKernel::load(*ctx,argv[1],"vl_resize"));
  ZERO_ASSIGN(patch, Qwen4ZeKernel::load(*ctx,argv[1],"vl_patch_input"));
  ImagePreprocessor pipeline(*ctx,resize.kernel);
  ZERO_ASSIGN(output, ZeBuffer::create(*ctx,expected.size()*2,ZeMemory::device_unfilled));
  std::optional<ZeBatch> batch;
  void* bound = nullptr;
  std::cout << "sample,mode,grid_width,grid_height,total_us,pack_us\n";
  for (uint32_t i=0; i<samples+2; ++i) {
    const auto start = Clock::now();
    ZERO_ASSIGN(image, pipeline.prepare(bytes,1024));
    const auto prepared = Clock::now();
    if (mode == "record" || !batch) {
      batch.reset();
      ZERO_ASSIGN(commands, ZeBatch::create(*ctx,1));
      ZERO_CHECK(record_patch_input(*ctx,commands,patch.kernel,image.grid,image.pixels,output));
      ZERO_CHECK(commands.prepare());
      batch.emplace(std::move(commands));
      bound = image.pixels.mapped();
    }
    if (bound != image.pixels.mapped()) return failure("fixed image changed storage during replay");
    ZERO_CHECK(batch->run());
    const auto end = Clock::now();
    ZERO_CHECK(ctx->copy(actual.data(),output.mapped(),output.size()));
    if (actual != expected) return failure("normalized patch bits differ",ErrorCode::validation);
    using Micros = std::chrono::duration<double,std::micro>;
    if (i>=2) std::cout << i-2 << ',' << mode << ',' << image.grid.width << ',' << image.grid.height
                        << ',' << Micros(end-start).count() << ',' << Micros(end-prepared).count() << '\n';
  }
  std::cerr << "workspace_bytes=" << pipeline.retained_bytes() << " packed_bytes=" << output.size() << '\n';
  return {};
}
}

int main(int argc, char** argv) {
  const auto status = run(argc,argv);
  if (!status) std::cerr << status.error().message << '\n';
  return status ? 0 : 1;
}
