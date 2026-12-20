#include "qwen-vl/patch_input.hpp"
#include "qwen-vl/patch_input_reference.hpp"
#include "core/test_support.hpp"
#include "runner/kernel.hpp"
#include <algorithm>
#include <vector>

namespace {
using namespace zero;
using namespace zero::vl;


void check(ZeContext& ctx, const ZeKernel& kernel, VisionGrid grid) {
  const size_t bytes = size_t(grid.width)*grid.height*32*32*3;
  ImageBytes rgb(bytes);
  auto source = test_value(ZeBuffer::create(ctx,bytes,ZeMemory::device_unfilled));
  auto destination = test_value(ZeBuffer::create(ctx,bytes*2+128,ZeMemory::device_unfilled));
  auto packed = test_value(ZeBuffer::view(destination,64,bytes*2));
  auto batch = test_value(ZeBatch::create(ctx,1));
  test_require(!record_patch_input(ctx,batch,kernel,{0,1},source,packed), "reject empty grid");
  test_require(!record_patch_input(ctx,batch,kernel,{1025,1},source,packed), "bound merged grid");
  test_require(!record_patch_input(ctx,batch,kernel,grid,packed,packed), "reject aliasing");
  auto short_input = test_value(ZeBuffer::view(source,0,bytes-1));
  auto short_output = test_value(ZeBuffer::view(packed,0,bytes*2-1));
  test_require(!record_patch_input(ctx,batch,kernel,grid,short_input,packed), "reject short RGB input");
  test_require(!record_patch_input(ctx,batch,kernel,grid,source,short_output), "reject short packed output");
  test_ok(record_patch_input(ctx,batch,kernel,grid,source,packed));
  test_ok(batch.prepare());
  for (uint32_t seed : {0u,219u}) {
    for (size_t i=0;i<bytes;++i) rgb[i] = uint8_t(i*73 + (i/256)*17 + (i/4096)*3 + seed);
    const auto expected = test_fixture::patch_reference(grid,rgb);
    std::vector<uint16_t> actual(bytes+64,0xa55a);
    test_ok(ctx.copy(destination.mapped(),actual.data(),destination.size()));
    test_ok(ctx.copy(source.mapped(),rgb.data(),bytes));
    test_ok(batch.run());
    test_ok(ctx.copy(actual.data(),destination.mapped(),destination.size()));
    test_require(std::ranges::equal(expected,std::span(actual).subspan(32,bytes)), "exact normalized patch bits");
    for (size_t i=0; i<32; ++i)
      test_require(actual[i]==0xa55a && actual[bytes+32+i]==0xa55a, "patch output guards");
  }
}
}

int main(int argc, char** argv) {
  test_require(argc == 2, "expected kernel directory");
  auto ctx = test_value(ZeContext::create());
  auto kernel = test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_patch_input"));
  test_require(kernel.kernel.info().spill_bytes == 0, "patch input must not spill registers");
  for (auto grid : {VisionGrid{1,1}, VisionGrid{3,5}, VisionGrid{5,3}, VisionGrid{32,32}})
    check(*ctx,kernel.kernel,grid);
}
