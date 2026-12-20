#include "qwen-vl/resize_gpu.hpp"
#include "qwen-vl/resize.hpp"
#include "core/test_support.hpp"
#include "runner/kernel.hpp"
#include <algorithm>
#include <array>
#include <cstring>
#include <vector>

namespace {
using namespace zero;
using namespace zero::vl;

void check_passes(ZeContext& ctx, const ZeKernel& kernel) {
  constexpr std::array<uint8_t, 16> rgba{0,40,255,1, 255,60,0,2, 10,20,30,3, 20,30,40,4};
  constexpr std::array<int32_t, 2> bounds{0,2};
  constexpr std::array<int32_t, 2> weights{1 << 21,1 << 21};
  auto source = test_value(ZeBuffer::create(ctx, rgba.size(), ZeMemory::host));
  auto coeff = test_value(ZeBuffer::create(ctx, sizeof(weights), ZeMemory::host));
  auto ranges = test_value(ZeBuffer::create(ctx, sizeof(bounds), ZeMemory::host));
  auto horizontal = test_value(ZeBuffer::create(ctx, 6, ZeMemory::device_unfilled));
  auto output = test_value(ZeBuffer::create(ctx, 3, ZeMemory::device_unfilled));
  std::memcpy(source.mapped(), rgba.data(), rgba.size());
  std::memcpy(coeff.mapped(), weights.data(), sizeof(weights));
  std::memcpy(ranges.mapped(), bounds.data(), sizeof(bounds));
  ResizeGpuPass h{2,2,1,2,8,4,2,false};
  test_ok(resize_gpu_pass(ctx, kernel, source, horizontal, ranges, coeff, h));
  std::array<uint8_t, 6> got{};
  test_ok(ctx.copy(got.data(), horizontal.mapped(), got.size()));
  test_require(got == std::array<uint8_t,6>{128,50,128,15,25,35}, "horizontal exact bytes");
  auto replay = test_value(ZeBatch::create(ctx,1));
  test_ok(record_resize_pass(ctx,replay,kernel,source,horizontal,ranges,coeff,h));
  test_ok(replay.prepare());
  test_ok(replay.run());
  static_cast<uint8_t*>(source.mapped())[0] = 2;
  test_ok(replay.run());
  test_ok(ctx.copy(got.data(),horizontal.mapped(),got.size()));
  test_require(got == std::array<uint8_t,6>{129,50,128,15,25,35}, "prepared replay reads changed input");
  std::memcpy(source.mapped(), rgba.data(), rgba.size());
  test_ok(resize_gpu_pass(ctx, kernel, source, horizontal, ranges, coeff, h));
  ResizeGpuPass v{1,2,1,1,3,3,2,true};
  test_ok(resize_gpu_pass(ctx, kernel, horizontal, output, ranges, coeff, v));
  std::array<uint8_t,3> final{};
  test_ok(ctx.copy(final.data(), output.mapped(), final.size()));
  test_require(final == std::array<uint8_t,3>{72,38,82}, "vertical rounded bytes");
  test_ok(resize_gpu_pass(ctx, kernel, source, horizontal, ranges, coeff, h));
  test_ok(ctx.copy(got.data(), horizontal.mapped(), got.size()));
  test_require(got == std::array<uint8_t,6>{128,50,128,15,25,35}, "repeat is bit exact");
  h.input_stride = 7;
  test_require(!resize_gpu_pass(ctx, kernel, source, horizontal, ranges, coeff, h), "reject short stride");
  h.input_stride = 8;
  h.coefficient_stride = 3;
  test_require(!resize_gpu_pass(ctx, kernel, source, horizontal, ranges, coeff, h), "reject short coefficients");
  h.coefficient_stride = 2;
  test_require(!resize_gpu_pass(ctx, kernel, source, source, ranges, coeff, h), "reject overlapping input and output");
  auto foreign_ctx = test_value(ZeContext::create());
  auto foreign = test_value(ZeBuffer::create(*foreign_ctx, rgba.size(), ZeMemory::host));
  test_require(!resize_gpu_pass(ctx, kernel, foreign, horizontal, ranges, coeff, h), "reject foreign allocation");
  ZeKernel unused;
  ResizeGpuPass identity{1,2,1,2,3,3,2,false};
  test_ok(resize_gpu_pass(ctx, unused, horizontal, source, ranges, coeff, identity));
  test_require(std::memcmp(source.mapped(), got.data(), got.size()) == 0,
               "packed identity pass copies without dispatch");
  test_ok(resize_gpu_identity(ctx,horizontal,source,1,2,3,3));
  test_require(std::memcmp(source.mapped(),got.data(),got.size()) == 0, "identity image copies exact RGB");
  test_require(!resize_gpu_identity(ctx,horizontal,horizontal,1,2,3,3), "identity copy rejects alias");
  test_require(!resize_gpu_identity(ctx,horizontal,source,1,2,4,4), "identity copy rejects RGBA");
  test_require(!resize_gpu_identity(ctx,foreign,source,1,2,3,3), "identity copy rejects foreign allocation");
  test_require(!resize_gpu_identity(ctx,horizontal,source,1,3,3,3), "identity copy rejects short input");
}

void check_mtmd_plans(ZeContext& ctx, const ZeKernel& kernel) {
  struct Shape { uint32_t w, h, ow, oh; };
  constexpr Shape shapes[]{{1,1,32,32}, {2,3,7,11}, {7,11,2,3}, {31,17,64,32},
                            {81,129,64,128}, {123,57,32,96}, {512,293,64,96}, {17,17,17,17}};
  for (auto s : shapes) {
    std::vector<uint8_t> rgb(size_t(s.w)*s.h*3);
    for (uint32_t y=0; y<s.h; ++y) for (uint32_t x=0; x<s.w; ++x) {
      const size_t i=(size_t(y)*s.w+x)*3;
      rgb[i]=uint8_t(x*71+y*53+19); rgb[i+1]=uint8_t(x*13+y*97+127); rgb[i+2]=uint8_t(x*199+y*31+3);
    }
    const PixelView view{{ImageFormat::png,s.w,s.h},3,size_t(s.w)*3,rgb};
    ResizeWorkspace cpu_h, cpu_full, plan_ws;
    auto expected_h = test_value(resize_cpu(view,s.ow,s.h,cpu_h));
    auto expected = test_value(resize_cpu(view,s.ow,s.oh,cpu_full));
    auto host = test_value(ZeBuffer::create(ctx,rgb.size(),ZeMemory::host));
    auto device = test_value(ZeBuffer::create(ctx,rgb.size(),ZeMemory::device_unfilled));
    auto temp = test_value(ZeBuffer::create(ctx,expected_h.pixels.size(),ZeMemory::device_unfilled));
    auto result = test_value(ZeBuffer::create(ctx,expected.pixels.size(),ZeMemory::device_unfilled));
    std::memcpy(host.mapped(),rgb.data(),rgb.size());
    test_ok(ctx.copy(device.mapped(),host.mapped(),rgb.size()));
    std::vector<uint8_t> readback(expected_h.pixels.size());
    auto run = [&](const ZeBuffer& source) {
      auto hp = test_value(resize_coefficients(s.w,s.ow,plan_ws));
      auto hb = test_value(ZeBuffer::create(ctx,hp.bounds.size_bytes(),ZeMemory::host));
      auto hw = test_value(ZeBuffer::create(ctx,hp.weights.size_bytes(),ZeMemory::host));
      std::memcpy(hb.mapped(),hp.bounds.data(),hp.bounds.size_bytes());
      std::memcpy(hw.mapped(),hp.weights.data(),hp.weights.size_bytes());
      ResizeGpuPass horizontal{s.w,s.h,s.ow,s.h,s.w*3,3,hp.stride,false};
      test_ok(resize_gpu_pass(ctx,kernel,source,temp,hb,hw,horizontal));
      test_ok(ctx.copy(readback.data(),temp.mapped(),readback.size()));
      test_require(std::ranges::equal(readback,expected_h.pixels), "mtmd horizontal parity");
      auto vp = test_value(resize_coefficients(s.h,s.oh,plan_ws));
      auto vb = test_value(ZeBuffer::create(ctx,vp.bounds.size_bytes(),ZeMemory::host));
      auto vw = test_value(ZeBuffer::create(ctx,vp.weights.size_bytes(),ZeMemory::host));
      std::memcpy(vb.mapped(),vp.bounds.data(),vp.bounds.size_bytes());
      std::memcpy(vw.mapped(),vp.weights.data(),vp.weights.size_bytes());
      ResizeGpuPass vertical{s.ow,s.h,s.ow,s.oh,s.ow*3,3,vp.stride,true};
      test_ok(resize_gpu_pass(ctx,kernel,temp,result,vb,vw,vertical));
      std::vector<uint8_t> output(expected.pixels.size());
      test_ok(ctx.copy(output.data(),result.mapped(),output.size()));
      test_require(std::ranges::equal(output,expected.pixels), "mtmd final parity");
    };
    run(host);
    run(device);
  }
}

void check_clipping(ZeContext& ctx, const ZeKernel& kernel) {
  constexpr std::array<uint8_t,12> pixels{0,255,0, 0,255,0, 255,0,255, 255,0,255};
  const PixelView view{{ImageFormat::png,4,1},3,12,pixels};
  ResizeWorkspace cpu;
  const auto expected = test_value(resize_cpu(view,20,1,cpu));
  test_require(std::ranges::find(expected.pixels,uint8_t(0)) != expected.pixels.end() &&
               std::ranges::find(expected.pixels,uint8_t(255)) != expected.pixels.end(),
               "clipping fixture covers both byte boundaries");
  auto input = test_value(ZeBuffer::create(ctx,pixels.size(),ZeMemory::host));
  auto output = test_value(ZeBuffer::create(ctx,expected.pixels.size(),ZeMemory::device_unfilled));
  ResizeWorkspace plan;
  const auto coeff = test_value(resize_coefficients(4,20,plan));
  auto bounds = test_value(ZeBuffer::create(ctx,coeff.bounds.size_bytes(),ZeMemory::host));
  auto weights = test_value(ZeBuffer::create(ctx,coeff.weights.size_bytes(),ZeMemory::host));
  std::memcpy(bounds.mapped(),coeff.bounds.data(),coeff.bounds.size_bytes());
  std::memcpy(weights.mapped(),coeff.weights.data(),coeff.weights.size_bytes());
  std::memcpy(input.mapped(),pixels.data(),pixels.size());
  test_ok(resize_gpu_pass(ctx,kernel,input,output,bounds,weights,{4,1,20,1,12,3,coeff.stride,false}));
  std::array<uint8_t,60> actual{};
  test_ok(ctx.copy(actual.data(),output.mapped(),actual.size()));
  test_require(std::ranges::equal(actual,expected.pixels), "GPU clips overshoot like mtmd");
}
}

int main(int argc, char** argv) {
  test_require(argc == 2, "expected kernel directory");
  auto ctx = test_value(ZeContext::create());
  auto kernel = test_value(Qwen4ZeKernel::load(*ctx, argv[1], "vl_resize"));
  check_passes(*ctx, kernel.kernel);
  check_mtmd_plans(*ctx, kernel.kernel);
  check_clipping(*ctx, kernel.kernel);
}
