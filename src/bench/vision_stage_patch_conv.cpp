// Development timing for the captured F16 patch input through temporal projection.
#include "qwen-vl/patch_conv.hpp"
#include "format/gguf.hpp"
#include "runner/kernel.hpp"
#include <algorithm>
#include <bit>
#include <chrono>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iostream>
#include <vector>

namespace {
using namespace zero;
using namespace zero::vl;
using Clock=std::chrono::steady_clock;
constexpr size_t kDepth=768, kWidth=1152;

template<class T> [[nodiscard]] Result<std::vector<T>> read(const std::string& path,size_t count) {
  std::ifstream in(path,std::ios::binary|std::ios::ate);
  if (!in || in.tellg()!=std::streamoff(count*sizeof(T))) return failure("invalid capture "+path,ErrorCode::io);
  std::vector<T> v(count);
  if (!in.seekg(0).read(reinterpret_cast<char*>(v.data()),std::streamsize(v.size()*sizeof(T)))) return failure("capture read failed",ErrorCode::io);
  return v;
}
template<class T> [[nodiscard]] Status save(const std::string& path,const std::vector<T>& v) {
  std::ofstream out(path,std::ios::binary);
  if (!out || !out.write(reinterpret_cast<const char*>(v.data()),std::streamsize(v.size()*sizeof(T)))) return failure("capture write failed",ErrorCode::io);
  return {};
}
[[nodiscard]] Status run(int argc,char** argv) {
  if (argc!=8) return failure("usage: vision_stage_patch_conv KERNELS MMPROJ PREFIX GRID_W GRID_H record|replay SAMPLES");
  ZERO_ASSIGN(w,parse_number<uint32_t>(argv[4],"grid width"));
  ZERO_ASSIGN(h,parse_number<uint32_t>(argv[5],"grid height"));
  ZERO_ASSIGN(samples,parse_number<uint32_t>(argv[7],"samples"));
  const std::string_view mode=argv[6];
  if (!w || !h || uint64_t(w)*h>1024 || !samples || samples>10000 || (mode!="record" && mode!="replay"))
    return failure("invalid benchmark arguments");
  const VisionGrid grid{w,h};
  const size_t patches=size_t(w)*h*4;
  ZERO_ASSIGN(raster,read<uint16_t>(std::string(argv[3])+".im2col.f16",patches*kDepth));
  ZERO_ASSIGN(expected,read<float>(std::string(argv[3])+".patch.f32",patches*kWidth));
  std::vector<uint16_t> packed(raster.size());
  for (uint32_t ty=0;ty<h;++ty) for (uint32_t tx=0;tx<w;++tx) for (uint32_t dy=0;dy<2;++dy) for (uint32_t dx=0;dx<2;++dx) {
    const size_t dst=((size_t(ty)*w+tx)*4+dy*2+dx)*kDepth;
    const size_t src=(size_t(ty*2+dy)*(w*2)+tx*2+dx)*kDepth;
    std::memcpy(packed.data()+dst,raster.data()+src,kDepth*sizeof(uint16_t));
  }
  ZERO_ASSIGN(file,GgufFile::open(argv[2]));
  auto weight=[&](std::string_view name)->Result<std::vector<uint16_t>> {
    const auto it=std::ranges::find(file.tensors(),name,&GgufTensor::name);
    if (it==file.tensors().end() || it->type!=GgufType::F16 || it->shape!=std::vector<uint64_t>{16,16,3,kWidth})
      return failure("invalid patch weight "+std::string(name));
    std::vector<uint16_t> v(kWidth*kDepth);
    ZERO_CHECK(file.read_into(it->byte_offset,{reinterpret_cast<uint8_t*>(v.data()),v.size()*sizeof(uint16_t)}));
    return v;
  };
  ZERO_ASSIGN(w0,weight("v.patch_embd.weight"));
  ZERO_ASSIGN(w1,weight("v.patch_embd.weight.1"));
  if (const char* dump=std::getenv("ZERO_VL_PATCH_DUMP")) {
    ZERO_CHECK(save(std::string(dump)+".input.f16",packed));
    ZERO_CHECK(save(std::string(dump)+".weight0.f16",w0));
    ZERO_CHECK(save(std::string(dump)+".weight1.f16",w1));
  }
  ZERO_ASSIGN(ctx,ZeContext::create());
  const char* kernel_name=std::getenv("ZERO_VL_PATCH_KERNEL");
  ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(*ctx,argv[1],kernel_name?kernel_name:"vl_patch_conv_xmx32_128"));
  ZERO_ASSIGN(input,ZeBuffer::create(*ctx,packed.size()*2,ZeMemory::device_unfilled));
  ZERO_ASSIGN(a,ZeBuffer::create(*ctx,w0.size()*2,ZeMemory::device_unfilled));
  ZERO_ASSIGN(b,ZeBuffer::create(*ctx,w1.size()*2,ZeMemory::device_unfilled));
  ZERO_ASSIGN(out,ZeBuffer::create(*ctx,expected.size()*4,ZeMemory::device_unfilled));
  ZERO_CHECK(ctx->copy(input.mapped(),packed.data(),input.size()));
  ZERO_CHECK(ctx->copy(a.mapped(),w0.data(),a.size()));
  ZERO_CHECK(ctx->copy(b.mapped(),w1.data(),b.size()));
  ZERO_ASSIGN(batch,ZeBatch::create(*ctx,1));
  if (mode=="replay") {
    ZERO_CHECK(record_patch_convolution(*ctx,batch,kernel.kernel,grid,input,a,b,out));
    ZERO_CHECK(batch.prepare());
  }
  std::vector<float> actual(expected.size());
  std::cout << "sample,mode,patches,microseconds\n";
  for (uint32_t sample=0;sample<samples+2;++sample) {
    const auto start=Clock::now();
    if (mode=="replay") ZERO_CHECK(batch.run());
    else {
      ZERO_ASSIGN(fresh,ZeBatch::create(*ctx,1));
      ZERO_CHECK(record_patch_convolution(*ctx,fresh,kernel.kernel,grid,input,a,b,out));
      ZERO_CHECK(fresh.prepare());
      ZERO_CHECK(fresh.run());
    }
    const auto end=Clock::now();
    ZERO_CHECK(ctx->copy(actual.data(),out.mapped(),out.size()));
    for (size_t i=0;i<actual.size();++i)
      if (std::bit_cast<uint32_t>(actual[i])!=std::bit_cast<uint32_t>(expected[i]))
        return failure("patch output mismatch at "+std::to_string(i),ErrorCode::validation);
    if (sample>=2) std::cout << sample-2 << ',' << mode << ',' << patches << ','
                             << std::chrono::duration<double,std::micro>(end-start).count() << '\n';
  }
  return {};
}
}
int main(int argc,char** argv) {
  const auto status=run(argc,argv);
  if (!status) std::cerr << status.error().message << '\n';
  return status?0:1;
}
