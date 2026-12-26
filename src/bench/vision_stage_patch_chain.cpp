// Timed source can be compressed bytes, decoded RGB, or device-ready resized RGB.
#include "qwen-vl/patch.hpp"
#include "qwen-vl/patch_input.hpp"
#include "qwen-vl/patch_bias.hpp"
#include "qwen-vl/patch_position.hpp"
#include "qwen-vl/preprocess.hpp"
#include "qwen-vl/vision_fixtures.hpp"
#include "qwen-vl/patch_conv.hpp"
#include "qwen-vl/patch_conv_post.hpp"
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
[[nodiscard]] Status run(int argc,char** argv) {
  if (argc!=8) return failure("usage: vision_stage_patch_chain KERNELS MMPROJ PREFIX GRID_W GRID_H record|replay SAMPLES");
  ZERO_ASSIGN(w,parse_number<uint32_t>(argv[4],"grid width"));
  ZERO_ASSIGN(h,parse_number<uint32_t>(argv[5],"grid height"));
  ZERO_ASSIGN(samples,parse_number<uint32_t>(argv[7],"samples"));
  const std::string_view mode=argv[6];
  if (!w || !h || uint64_t(w)*h>1024 || !samples || samples>10000 || (mode!="record" && mode!="replay"))
    return failure("invalid benchmark arguments");
  const VisionGrid grid{w,h};
  const size_t patches=size_t(w)*h*4;
  ZERO_ASSIGN(expected,read<float>(std::string(argv[3])+".position_output.f32",patches*kWidth));
  ZERO_ASSIGN(rgb,read<uint8_t>(std::string(argv[3])+".rgb8",size_t(w)*h*32*32*3));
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
  const auto pos_it=std::ranges::find(file.tensors(),"v.position_embd.weight",&GgufTensor::name);
  if (pos_it==file.tensors().end() || pos_it->type!=GgufType::F32 || pos_it->shape!=std::vector<uint64_t>{1152,2304})
    return failure("invalid position weight");
  std::vector<float> positions(48*48*1152);
  ZERO_CHECK(file.read_into(pos_it->byte_offset,{reinterpret_cast<uint8_t*>(positions.data()),positions.size()*4}));
  const auto bias_it=std::ranges::find(file.tensors(),"v.patch_embd.bias",&GgufTensor::name);
  if (bias_it==file.tensors().end() || bias_it->type!=GgufType::F32 || bias_it->shape!=std::vector<uint64_t>{kWidth})
    return failure("invalid patch bias");
  std::vector<float> bias(kWidth);
  ZERO_CHECK(file.read_into(bias_it->byte_offset,{reinterpret_cast<uint8_t*>(bias.data()),bias.size()*4}));
  ZERO_ASSIGN(ctx,ZeContext::create());
  const char* compressed=std::getenv("ZERO_VL_PATCH_IMAGE");
  const char* raw=std::getenv("ZERO_VL_PATCH_RGB");
  std::vector<uint8_t> source;
  uint32_t sw=0,sh=0;
  if (compressed && *compressed) {
    if (raw && *raw) return failure("select one source");
    ZERO_ASSIGN(bytes,vision_fixture(compressed));
    source=std::move(bytes);
  } else if (raw && *raw) {
    const char* width=std::getenv("ZERO_VL_SOURCE_W");
    const char* height=std::getenv("ZERO_VL_SOURCE_H");
    if (!width || !height) return failure("missing source dimensions");
    ZERO_ASSIGN(rw,parse_number<uint32_t>(width,"source width"));
    ZERO_ASSIGN(rh,parse_number<uint32_t>(height,"source height"));
    if (!rw || !rh || uint64_t(rw)*rh>32'000'000) return failure("invalid source dimensions");
    sw=rw; sh=rh;
    ZERO_ASSIGN(bytes,read<uint8_t>(raw,size_t(sw)*sh*3));
    source=std::move(bytes);
  }
  ZERO_ASSIGN(resize_kernel,Qwen4ZeKernel::load(*ctx,argv[1],"vl_resize"));
  ZERO_ASSIGN(pack_kernel,Qwen4ZeKernel::load(*ctx,argv[1],"vl_resize_patch"));
  const char* pack_mode=std::getenv("ZERO_VL_RESIZE_PACK");
  ImagePreprocessor preprocessor(*ctx,resize_kernel.kernel,pack_mode && *pack_mode ? &pack_kernel.kernel : nullptr);
  auto prepare=[&]() {
    return sw ? preprocessor.prepare_rgb(source,sw,sh,1024) : preprocessor.prepare(source,1024);
  };
  std::optional<PreparedImage> prepared;
  if (!source.empty()) {
    // Allow a second occurrence to select the steady-state resize placement.
    ZERO_ASSIGN(initial,prepare());
    (void)initial;
    ZERO_ASSIGN(first,prepare());
    prepared.emplace(std::move(first));
    if (prepared->grid.width!=w || prepared->grid.height!=h) return failure("image grid differs from capture");
  }
  const bool direct=prepared && prepared->packed;
  const bool fused=std::getenv("ZERO_VL_PATCH_FUSED") && *std::getenv("ZERO_VL_PATCH_FUSED");
  const char* kernel_name=std::getenv("ZERO_VL_PATCH_KERNEL");
  const char* post_name=std::getenv("ZERO_VL_PATCH_POST_KERNEL");
  ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(*ctx,argv[1],fused?(post_name?post_name:"vl_patch_conv_post"):(kernel_name?kernel_name:"vl_patch_conv_xmx32_128")));
  ZERO_ASSIGN(input_kernel,Qwen4ZeKernel::load(*ctx,argv[1],"vl_patch_input"));
  ZERO_ASSIGN(bias_kernel,Qwen4ZeKernel::load(*ctx,argv[1],"vl_patch_bias"));
  ZERO_ASSIGN(pos_kernel,Qwen4ZeKernel::load(*ctx,argv[1],"vl_patch_position_ir"));
  ZERO_ASSIGN(add_kernel,Qwen4ZeKernel::load(*ctx,argv[1],"add"));
  ZeBuffer input;
  if (!direct) {
    ZERO_ASSIGN(storage,ZeBuffer::create(*ctx,patches*kDepth*2,ZeMemory::device_unfilled));
    input=std::move(storage);
  }
  ZERO_ASSIGN(a,ZeBuffer::create(*ctx,w0.size()*2,ZeMemory::device_unfilled));
  ZERO_ASSIGN(b,ZeBuffer::create(*ctx,w1.size()*2,ZeMemory::device_unfilled));
  ZERO_ASSIGN(out,ZeBuffer::create(*ctx,expected.size()*4,ZeMemory::device_unfilled));
  ZeBuffer image;
  if (!prepared) {
    ZERO_ASSIGN(storage,ZeBuffer::create(*ctx,rgb.size(),ZeMemory::device_unfilled));
    image=std::move(storage);
    ZERO_CHECK(ctx->copy(image.mapped(),rgb.data(),image.size()));
  }
  ZERO_ASSIGN(bias_gpu,ZeBuffer::create(*ctx,bias.size()*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(pos_weight,ZeBuffer::create(*ctx,positions.size()*4,ZeMemory::device_unfilled));
  ZeBuffer pos;
  const char* separate=std::getenv("ZERO_VL_SEPARATE_POSITIONS");
  const bool separate_positions=separate && *separate;
  if (!fused || separate_positions) {
    ZERO_ASSIGN(storage,ZeBuffer::create(*ctx,expected.size()*4,ZeMemory::device_unfilled));
    pos=std::move(storage);
  }
  ZERO_CHECK(ctx->copy(bias_gpu.mapped(),bias.data(),bias_gpu.size()));
  ZERO_CHECK(ctx->copy(pos_weight.mapped(),positions.data(),pos_weight.size()));
  ZERO_CHECK(ctx->copy(a.mapped(),w0.data(),a.size()));
  ZERO_CHECK(ctx->copy(b.mapped(),w1.data(),b.size()));
  auto record=[&](ZeBatch& commands,const ZeBuffer& rgb_source)->Status {
    if (!direct) ZERO_CHECK(record_patch_input(*ctx,commands,input_kernel.kernel,grid,rgb_source,input));
    const auto& packed=direct ? rgb_source : input;
    if (fused && !separate_positions) {
      ZERO_CHECK(record_patch_embedding(*ctx,commands,grid,pos_kernel.kernel,kernel.kernel,
                                        {a,b,bias_gpu,pos_weight},packed,out));
    } else if (fused) {
      ZERO_CHECK(record_patch_position(*ctx,commands,pos_kernel.kernel,grid,pos_weight,pos));
      ZERO_CHECK(record_patch_convolution_post(*ctx,commands,kernel.kernel,grid,packed,a,b,bias_gpu,pos,out));
    } else {
      ZERO_CHECK(record_patch_position(*ctx,commands,pos_kernel.kernel,grid,pos_weight,pos));
      ZERO_CHECK(record_patch_convolution(*ctx,commands,kernel.kernel,grid,packed,a,b,out));
      ZERO_CHECK(record_patch_bias(*ctx,commands,bias_kernel.kernel,grid,out,bias_gpu,out));
      ZERO_CHECK(commands.add("add",add_kernel.kernel,{uint32_t(expected.size()/128),1,1},{128,1,1},{out,pos,out}));
    }
    return commands.prepare();
  };
  ZERO_ASSIGN(batch,ZeBatch::create(*ctx,5));
  std::cerr << "packed_by_resize=" << direct << " workspace_bytes="
            << preprocessor.retained_bytes()+input.size()+image.size()+pos.size()+out.size() << '\n';
  const void* bound=prepared ? prepared->pixels.mapped() : image.mapped();
  if (mode=="replay") {
    ZERO_CHECK(record(batch,prepared ? prepared->pixels : image));
  }
  std::vector<float> actual(expected.size());
  const bool sync_io=std::getenv("ZERO_VL_PATCH_SYNC_IO") && *std::getenv("ZERO_VL_PATCH_SYNC_IO");
  std::cout << "sample,mode,patches,microseconds\n";
  for (uint32_t sample=0;sample<samples+2;++sample) {
    const auto start=Clock::now();
    if (sync_io && source.empty()) ZERO_CHECK(ctx->copy(image.mapped(),rgb.data(),image.size()));
    if (!source.empty()) {
      ZERO_ASSIGN(next,prepare());
      prepared.emplace(std::move(next));
      if (prepared->grid.width!=w || prepared->grid.height!=h || prepared->packed!=direct) return failure("image layout changed");
      if (mode=="replay" && prepared->pixels.mapped()!=bound) return failure("image storage changed during replay");
    }
    if (mode=="replay") ZERO_CHECK(batch.run());
    else {
      ZERO_ASSIGN(fresh,ZeBatch::create(*ctx,5));
      ZERO_CHECK(record(fresh,prepared ? prepared->pixels : image));
      ZERO_CHECK(fresh.run());
    }
    if (sync_io) ZERO_CHECK(ctx->copy(actual.data(),out.mapped(),out.size()));
    const auto end=Clock::now();
    if (!sync_io) ZERO_CHECK(ctx->copy(actual.data(),out.mapped(),out.size()));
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
