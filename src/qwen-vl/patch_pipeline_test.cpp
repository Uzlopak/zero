#include "qwen-vl/patch.hpp"
#include "qwen-vl/patch_input.hpp"
#include "qwen-vl/weights.hpp"
#include "model/config.hpp"
#include "text/tokenizer.hpp"
#include "core/test_support.hpp"
#include "format/gguf.hpp"
#include "runner/kernel.hpp"
#include <algorithm>
#include <bit>
#include <fstream>
#include <cstring>
#include <cstdlib>
#include <vector>
using namespace zero;
using namespace zero::vl;
namespace {
std::vector<float> read(const std::string& path,size_t count) {
  std::ifstream in(path,std::ios::binary|std::ios::ate);
  test_require(in && in.tellg()==std::streamoff(count*4),"capture size");
  std::vector<float> data(count);
  test_require(bool(in.seekg(0).read(reinterpret_cast<char*>(data.data()),std::streamsize(count*4))),"capture read");
  return data;
}
}
int main(int argc,char** argv) {
  test_require(argc==7,"usage: patch_pipeline_test KERNELS MMPROJ PREFIX GRID_W GRID_H MODEL");
  auto w=test_value(parse_number<uint32_t>(argv[4],"grid width"));
  auto h=test_value(parse_number<uint32_t>(argv[5],"grid height"));
  test_require(w && h && uint64_t(w)*h<=1024,"grid size");
  const VisionGrid grid{w,h}; const size_t count=size_t(w)*h*4*1152;
  const size_t rows=size_t(w)*h*4;
  std::ifstream packed_file(std::string(argv[3])+".im2col.f16",std::ios::binary|std::ios::ate);
  test_require(packed_file && packed_file.tellg()==std::streamoff(rows*768*2),"im2col size");
  std::vector<uint16_t> raster(rows*768),packed(raster.size());
  test_require(bool(packed_file.seekg(0).read(reinterpret_cast<char*>(raster.data()),std::streamsize(raster.size()*2))),"im2col read");
  for (uint32_t ty=0;ty<h;++ty) for (uint32_t tx=0;tx<w;++tx)
    for (uint32_t dy=0;dy<2;++dy) for (uint32_t dx=0;dx<2;++dx) {
      size_t dst=((size_t(ty)*w+tx)*4+dy*2+dx)*768;
      size_t src=(size_t(ty*2+dy)*w*2+tx*2+dx)*768;
      std::memcpy(packed.data()+dst,raster.data()+src,768*2);
    }
  auto expected=read(std::string(argv[3])+".position_output.f32",count);
  auto file=test_value(GgufFile::open(argv[2],false));
  auto decoder=test_value(GgufFile::open(argv[6]));
  auto model=test_value(Qwen4Config::create(decoder));
  auto tokenizer=test_value(Tokenizer::create(decoder));
  auto ctx=test_value(ZeContext::create());
  auto weights=test_value(ProjectorWeights::load(*ctx,file,decoder,model,tokenizer,3*1024*1024));
  auto tensor=[&](std::string_view name) -> const ZeBuffer& {
    const auto* value=weights.find(name);
    test_require(value!=nullptr,"missing patch tensor");
    return *value;
  };
  const PatchWeights weights_gpu{tensor("v.patch_embd.weight"),tensor("v.patch_embd.weight.1"),
                                 tensor("v.patch_embd.bias"),tensor("v.position_embd.weight")};
  auto conv_kernel=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_patch_conv_post"));
  auto pos_kernel=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_patch_position_ir"));
  auto out=test_value(ZeBuffer::create(*ctx,count*4,ZeMemory::device_unfilled));
  auto packed_gpu=test_value(ZeBuffer::create(*ctx,packed.size()*2,ZeMemory::device_unfilled));
  std::ifstream rgb_file(std::string(argv[3])+".rgb8",std::ios::binary|std::ios::ate);
  const size_t rgb_size=size_t(w)*h*32*32*3;
  test_require(rgb_file && rgb_file.tellg()==std::streamoff(rgb_size),"RGB size");
  std::vector<uint8_t> rgb(rgb_size);
  test_require(bool(rgb_file.seekg(0).read(reinterpret_cast<char*>(rgb.data()),std::streamsize(rgb.size()))),"RGB read");
  auto rgb_gpu=test_value(ZeBuffer::create(*ctx,rgb.size(),ZeMemory::device_unfilled));
  auto input_kernel=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_patch_input"));
  test_ok(ctx->copy(rgb_gpu.mapped(),rgb.data(),rgb_gpu.size()));
  auto batch=test_value(ZeBatch::create(*ctx,3));
  test_ok(record_patch_input(*ctx,batch,input_kernel.kernel,grid,rgb_gpu,packed_gpu));
  test_require(!record_patch_embedding(*ctx,batch,grid,pos_kernel.kernel,conv_kernel.kernel,
                                       weights_gpu,packed_gpu,packed_gpu), "reject aliased patch output");
  test_ok(record_patch_embedding(*ctx,batch,grid,pos_kernel.kernel,conv_kernel.kernel,
                                 weights_gpu,packed_gpu,out));
  test_ok(batch.prepare());
  std::vector<float> actual(count);
  for (int repeat=0;repeat<2;++repeat) {
    test_ok(batch.run());
    std::vector<uint16_t> actual_packed(packed.size());
    test_ok(ctx->copy(actual_packed.data(),packed_gpu.mapped(),packed_gpu.size()));
    test_require(actual_packed==packed,"patch input mismatch");
    test_ok(ctx->copy(actual.data(),out.mapped(),out.size()));
    for (size_t i=0;i<count;++i)
      test_require(std::bit_cast<uint32_t>(actual[i])==std::bit_cast<uint32_t>(expected[i]),"patch pipeline mismatch");
  }
}
