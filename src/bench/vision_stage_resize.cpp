// Compressed bytes through synchronous device-ready RGB. Readback is untimed.
#include "qwen-vl/vision_fixtures.hpp"
#include "qwen-vl/count.hpp"
#include "qwen-vl/preprocess.hpp"
#include "qwen-vl/resize_gpu.hpp"
#include "runner/kernel.hpp"
#include <algorithm>
#include <chrono>
#include <iostream>

#ifdef ZERO_VL_MTMD_REFERENCE
extern "C" bool resize_mtmd_reference(const uint8_t*, size_t, uint32_t, uint32_t,
                                      uint32_t, uint32_t, uint8_t*);
#endif

namespace {
using namespace zero;
using namespace zero::vl;
using Clock = std::chrono::steady_clock;

void sample_time(uint32_t index, std::string_view mode, uint32_t width, uint32_t height,
                 Clock::time_point start, Clock::time_point finish) {
  if (index < 2) return;
  std::cout << index-2 << ',' << mode << ',' << width << ',' << height << ','
            << std::chrono::duration<double,std::micro>(finish-start).count() << '\n';
}

[[nodiscard]] Status run(int argc, char** argv) {
  if (argc != 5) return failure("usage: vision_stage_resize KERNELS IMAGE MODE SAMPLES");
  std::string_view mode = argv[3];
  ZERO_ASSIGN(samples, parse_number<uint32_t>(argv[4], "samples"));
  if (!samples || samples > 10000) return failure("invalid sample count");
  ZERO_ASSIGN(bytes, vision_fixture(argv[2]));
  DecodeWorkspace decode;
  std::cout << "sample,mode,width,height,microseconds\n";
  if (mode == "count") {
    for (uint32_t i=0; i<samples+2; ++i) {
      const auto start = Clock::now();
      ZERO_ASSIGN(grid, count_image(bytes, 1024, decode));
      sample_time(i,mode,grid.width,grid.height,start,Clock::now());
    }
    return {};
  }
  ZERO_ASSIGN(first, decode_image(bytes, decode));
  ZERO_ASSIGN(grid, image_grid(first.header.width, first.header.height, 1024));
  const uint32_t width = grid.width*32, height = grid.height*32;
  const ResizeShape shape{first.header.width, first.header.height, width, height,
                          uint32_t(first.stride), first.channels};
  ResizeWorkspace cpu;
  ZERO_ASSIGN(reference, resize_cpu(first,width,height,cpu));
  const ImageBytes expected(reference.pixels.begin(), reference.pixels.end());
  ImageBytes actual(expected.size());
  ZERO_ASSIGN(ctx, ZeContext::create());
  ZERO_ASSIGN(kernel, Qwen4ZeKernel::load(*ctx, argv[1], "vl_resize"));
  auto verify = [&](const ZeBuffer& output) -> Status {
    if (output.size() != expected.size()) return failure("wrong prepared extent");
    ZERO_CHECK(ctx->copy(actual.data(), output.mapped(), actual.size()));
    if (actual != expected) return failure("resized pixels differ from CPU oracle", ErrorCode::validation);
    return {};
  };
  if (mode == "reuse" || mode == "fresh") {
    cpu = {};
    decode = {};
    std::optional<ImagePreprocessor> pipeline;
    for (uint32_t i=0; i<samples+2; ++i) {
      if (mode == "fresh") pipeline.reset();
      const auto start = Clock::now();
      if (!pipeline) pipeline.emplace(*ctx, kernel.kernel);
      ZERO_ASSIGN(prepared, pipeline->prepare(bytes,1024));
      sample_time(i,mode,width,height,start,Clock::now());
      ZERO_CHECK(verify(prepared.pixels));
    }
    std::cerr << "retained_bytes=" << pipeline->retained_bytes() << '\n';
    return {};
  }

  // Force individual strategies with stable allocations for crossover trials.
  ZERO_ASSIGN(choice, select_resize(shape));
  if (mode == "auto")
    mode = choice == ResizePlacement::direct ? "direct" : choice == ResizePlacement::cpu ? "cpu" : "record";
  if (mode == "direct" && choice != ResizePlacement::direct) return failure("expected unchanged packed RGB");
  ZERO_ASSIGN(output, ZeBuffer::create(*ctx, expected.size(), ZeMemory::device_unfilled));
  ZeBuffer host, device;
  if (mode == "cpu") {
    ZERO_ASSIGN(upload, ZeBuffer::create(*ctx, expected.size(), ZeMemory::host));
    host = std::move(upload);
    ZERO_CHECK(cpu.output.borrow({host.data<uint8_t>(),host.size()}));
  } else if (mode != "mtmd") {
    ZERO_ASSIGN(input, ZeBuffer::create(*ctx, first.pixels.size(), ZeMemory::host));
    host = std::move(input);
    ZERO_CHECK(decode.pixels.borrow({host.data<uint8_t>(),host.size()}));
  }
  if (mode == "device") {
    ZERO_ASSIGN(input, ZeBuffer::create(*ctx,host.size(),ZeMemory::device_unfilled));
    device = std::move(input);
  }
  ResizeRecording recording;
  if (mode == "replay" || mode == "host" || mode == "device")
    ZERO_CHECK(recording.record(*ctx,kernel.kernel,shape,mode == "device" ? device : host,output));
#ifdef ZERO_VL_MTMD_REFERENCE
  ImageBytes staging(expected.size());
#endif
  auto run_once = [&]() -> Status {
    if (mode == "mtmd") {
#ifdef ZERO_VL_MTMD_REFERENCE
      if (!resize_mtmd_reference(bytes.data(), bytes.size(), shape.source_width, shape.source_height,
                                 width, height, staging.data()))
        return failure("mtmd reference decode or resize failed");
      return ctx->copy(output.mapped(),staging.data(),staging.size());
#else
      return failure("mtmd reference support is not built");
#endif
    }
    ZERO_ASSIGN(image, decode_image(bytes,decode));
    if (mode == "cpu") {
      ZERO_ASSIGN(resized, resize_cpu(image,width,height,cpu));
      return ctx->copy(output.mapped(),resized.pixels.data(),resized.pixels.size());
    }
    if (mode == "direct")
      return resize_gpu_identity(*ctx,host,output,width,height,shape.stride,shape.channels);
    if (mode == "device") ZERO_CHECK(ctx->copy(device.mapped(),host.mapped(),image.pixels.size()));
    if (mode == "record") ZERO_CHECK(recording.record(*ctx,kernel.kernel,shape,host,output));
    if (!recording.shape()) return failure("invalid resize benchmark mode");
    return recording.run();
  };
  for (uint32_t i=0; i<samples+2; ++i) {
    const auto start = Clock::now();
    ZERO_CHECK(run_once());
    sample_time(i,mode,width,height,start,Clock::now());
    ZERO_CHECK(verify(output));
  }
  return {};
}
}

int main(int argc, char** argv) {
  const auto status = run(argc,argv);
  if (!status) std::cerr << status.error().message << '\n';
  return status ? 0 : 1;
}
