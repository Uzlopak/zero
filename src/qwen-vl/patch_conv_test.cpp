#include "qwen-vl/patch_conv.hpp"
#include "core/test_support.hpp"
#include "format/gguf.hpp"
#include "runner/kernel.hpp"
#include <algorithm>
#include <bit>
#include <cmath>
#include <cstring>
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <sstream>
#include <vector>

namespace {
using namespace zero;
using namespace zero::vl;
constexpr uint32_t kWidth=1152, kDepth=768;

template<class T> Result<std::vector<T>> read(const std::string& path, size_t count) {
  std::ifstream in(path,std::ios::binary|std::ios::ate);
  if (!in || in.tellg()!=std::streamoff(count*sizeof(T))) return failure("invalid capture "+path,ErrorCode::io);
  std::vector<T> values(count);
  if (!in.seekg(0).read(reinterpret_cast<char*>(values.data()),std::streamsize(values.size()*sizeof(T))))
    return failure("cannot read "+path,ErrorCode::io);
  return values;
}

void synthetic(ZeContext& ctx, const ZeKernel& kernel) {
  constexpr VisionGrid grid{1,1};
  constexpr size_t patches=4;
  std::vector<uint16_t> input(patches*kDepth), w0(size_t(kWidth)*kDepth), w1(w0.size());
  for (size_t p=0;p<patches;++p) {
    input[p*kDepth]=0x3c00; input[p*kDepth+1]=0x3800; input[p*kDepth+2]=0xbc00;
  }
  for (size_t c=0;c<kWidth;++c) {
    w0[c*kDepth]=0x4000; w0[c*kDepth+1]=0x3c00;
    w1[c*kDepth]=0xbc00; w1[c*kDepth+2]=0x4000;
  }
  auto x=test_value(ZeBuffer::create(ctx,input.size()*2,ZeMemory::device_unfilled));
  auto a=test_value(ZeBuffer::create(ctx,w0.size()*2,ZeMemory::device_unfilled));
  auto b=test_value(ZeBuffer::create(ctx,w1.size()*2,ZeMemory::device_unfilled));
  auto guard=test_value(ZeBuffer::create(ctx,patches*kWidth*4+128,ZeMemory::device_unfilled));
  auto out=test_value(ZeBuffer::view(guard,64,patches*kWidth*4));
  test_ok(ctx.copy(x.mapped(),input.data(),x.size()));
  test_ok(ctx.copy(a.mapped(),w0.data(),a.size()));
  test_ok(ctx.copy(b.mapped(),w1.data(),b.size()));
  auto batch=test_value(ZeBatch::create(ctx,1));
  test_require(!record_patch_convolution(ctx,batch,kernel,{0,1},x,a,b,out),"reject empty grid");
  auto short_weight=test_value(ZeBuffer::view(a,0,a.size()-2));
  test_require(!record_patch_convolution(ctx,batch,kernel,grid,x,short_weight,b,out),"reject short weight");
  auto short_input=test_value(ZeBuffer::view(x,0,x.size()-2));
  test_require(!record_patch_convolution(ctx,batch,kernel,grid,short_input,a,b,out),"reject short input");
  test_require(!record_patch_convolution(ctx,batch,kernel,grid,x,a,b,x),"reject overlapping output");
  test_ok(record_patch_convolution(ctx,batch,kernel,grid,x,a,b,out));
  test_ok(batch.prepare());
  std::vector<uint32_t> actual(patches*kWidth+32,0xdeadbeef);
  test_ok(ctx.copy(guard.mapped(),actual.data(),guard.size()));
  test_ok(batch.run());
  test_ok(ctx.copy(actual.data(),guard.mapped(),guard.size()));
  for (size_t i=0;i<patches*kWidth;++i)
    test_require(actual[i+16]==std::bit_cast<uint32_t>(-0.5f),"independent temporal sums and final add");
  for (size_t i=0;i<16;++i)
    test_require(actual[i]==0xdeadbeef && actual[patches*kWidth+16+i]==0xdeadbeef,"output guards");
  input[0]=0x4000;
  test_ok(ctx.copy(x.mapped(),input.data(),x.size()));
  test_ok(batch.run());
  test_ok(ctx.copy(actual.data(),guard.mapped(),guard.size()));
  test_require(actual[16]==std::bit_cast<uint32_t>(0.5f),"replay reads changed input");
}

Status real_capture(ZeContext& ctx, const ZeKernel& kernel, const char* model, const char* prefix, VisionGrid grid) {
  const size_t patches=size_t(grid.width)*grid.height*4;
  ZERO_ASSIGN(raster,read<uint16_t>(std::string(prefix)+".im2col.f16",patches*kDepth));
  ZERO_ASSIGN(expected,read<float>(std::string(prefix)+".patch.f32",patches*kWidth));
  std::vector<uint16_t> packed(raster.size());
  for (uint32_t ty=0;ty<grid.height;++ty) for (uint32_t tx=0;tx<grid.width;++tx)
    for (uint32_t dy=0;dy<2;++dy) for (uint32_t dx=0;dx<2;++dx) {
      const size_t dst=((size_t(ty)*grid.width+tx)*4+dy*2+dx)*kDepth;
      const size_t src=(size_t(ty*2+dy)*(grid.width*2)+tx*2+dx)*kDepth;
      std::memcpy(packed.data()+dst,raster.data()+src,kDepth*sizeof(uint16_t));
    }
  ZERO_ASSIGN(file,GgufFile::open(model));
  const auto find=[&](std::string_view name)->Result<std::vector<uint16_t>> {
    auto it=std::ranges::find(file.tensors(),name,&GgufTensor::name);
    if (it==file.tensors().end() || it->type!=GgufType::F16 ||
        it->shape!=std::vector<uint64_t>{16,16,3,kWidth} || it->byte_size!=size_t(kWidth)*kDepth*2)
      return failure("invalid patch weight "+std::string(name));
    std::vector<uint16_t> weight(size_t(kWidth)*kDepth);
    ZERO_CHECK(file.read_into(it->byte_offset,{reinterpret_cast<uint8_t*>(weight.data()),weight.size()*2}));
    return weight;
  };
  ZERO_ASSIGN(w0,find("v.patch_embd.weight"));
  ZERO_ASSIGN(w1,find("v.patch_embd.weight.1"));
  ZERO_ASSIGN(x,ZeBuffer::create(ctx,packed.size()*2,ZeMemory::device_unfilled));
  ZERO_ASSIGN(a,ZeBuffer::create(ctx,w0.size()*2,ZeMemory::device_unfilled));
  ZERO_ASSIGN(b,ZeBuffer::create(ctx,w1.size()*2,ZeMemory::device_unfilled));
  ZERO_ASSIGN(out,ZeBuffer::create(ctx,expected.size()*4,ZeMemory::device_unfilled));
  ZERO_CHECK(ctx.copy(x.mapped(),packed.data(),x.size()));
  ZERO_CHECK(ctx.copy(a.mapped(),w0.data(),a.size()));
  ZERO_CHECK(ctx.copy(b.mapped(),w1.data(),b.size()));
  ZERO_ASSIGN(batch,ZeBatch::create(ctx,1));
  ZERO_CHECK(record_patch_convolution(ctx,batch,kernel,grid,x,a,b,out));
  ZERO_CHECK(batch.prepare());
  ZERO_CHECK(batch.run());
  std::vector<float> actual(expected.size());
  ZERO_CHECK(ctx.copy(actual.data(),out.mapped(),out.size()));
  size_t mismatches=0, first=0;
  for (size_t i=0;i<expected.size();++i) if (std::bit_cast<uint32_t>(actual[i])!=std::bit_cast<uint32_t>(expected[i])) {
    if (!mismatches) first=i;
    ++mismatches;
  }
  if (mismatches) {
    std::ostringstream message;
    message << "real patch mismatches=" << mismatches << '/' << expected.size() << " first=" << first
            << " actual_bits=0x" << std::hex << std::bit_cast<uint32_t>(actual[first])
            << " expected_bits=0x" << std::bit_cast<uint32_t>(expected[first]);
    return failure(message.str(),ErrorCode::validation);
  }
  if (const char* temporal=std::getenv("ZERO_VL_TEMPORAL_PREFIX")) {
    ZERO_ASSIGN(temporal0,read<float>(std::string(temporal)+".temporal0.f32",expected.size()));
    ZERO_ASSIGN(second,read<float>(std::string(temporal)+".temporal1.f32",expected.size()));
    std::vector<uint16_t> zero(w0.size());
    for (unsigned which=0;which<2;++which) {
      ZERO_CHECK(ctx.copy(a.mapped(),which==0?w0.data():zero.data(),a.size()));
      ZERO_CHECK(ctx.copy(b.mapped(),which==0?zero.data():w1.data(),b.size()));
      ZERO_CHECK(batch.run());
      ZERO_CHECK(ctx.copy(actual.data(),out.mapped(),out.size()));
      const auto& reference=which==0?temporal0:second;
      for (uint32_t ty=0;ty<grid.height;++ty) for (uint32_t tx=0;tx<grid.width;++tx)
        for (uint32_t dy=0;dy<2;++dy) for (uint32_t dx=0;dx<2;++dx) {
          const size_t row=(size_t(ty)*grid.width+tx)*4+dy*2+dx;
          const size_t raster_row=size_t(ty*2+dy)*(grid.width*2)+tx*2+dx;
          for (size_t c=0;c<kWidth;++c) {
            const size_t i=row*kWidth+c;
            if (std::bit_cast<uint32_t>(actual[i])!=std::bit_cast<uint32_t>(reference[c*patches+raster_row]))
              return failure("temporal "+std::to_string(which)+" mismatch at "+std::to_string(i),ErrorCode::validation);
          }
        }
    }
  }
  return {};
}
}

int main(int argc,char** argv) {
  test_require(argc==2 || argc==6,"usage: patch_conv_test KERNELS [MMPROJ PREFIX GRID_W GRID_H]");
  auto ctx=test_value(ZeContext::create());
  const char* name=std::getenv("ZERO_VL_PATCH_KERNEL");
  auto kernel=test_value(Qwen4ZeKernel::load(*ctx,argv[1],name ? name : "vl_patch_conv_xmx32_128"));
  test_require(kernel.kernel.info().spill_bytes==0,"patch convolution must not spill");
  synthetic(*ctx,kernel.kernel);
  if (argc==6) {
    const auto w=test_value(parse_number<uint32_t>(argv[4],"grid width"));
    const auto h=test_value(parse_number<uint32_t>(argv[5],"grid height"));
    test_ok(real_capture(*ctx,kernel.kernel,argv[2],argv[3],{w,h}));
  }
}
