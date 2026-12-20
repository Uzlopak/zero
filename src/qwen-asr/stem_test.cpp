#include "qwen-asr/stem.hpp"
#include "qwen-asr/stem_layout.hpp"
#include "core/test_support.hpp"
#include "format/safetensors.hpp"
#include "ze/kernels.hpp"

#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <fstream>

namespace {
using namespace zero;
template<class T>
std::vector<T> read(const std::string& path, size_t count) {
  std::ifstream file(path,std::ios::binary|std::ios::ate);
  test_require(file && file.tellg()==std::streamoff(count*sizeof(T)),"stem capture size");
  std::vector<T> data(count);
  test_require(bool(file.seekg(0).read(reinterpret_cast<char*>(data.data()),std::streamsize(count*sizeof(T)))),"read stem capture");
  return data;
}

void check(ZeContext& ctx, const asr::Stem& stem, const std::string& base, uint32_t frames) {
  const auto plan=test_value(asr::stem_layout(frames,16));
  const size_t count=plan.output_rows*896;
  auto input=test_value(ZeBuffer::create(ctx,frames*128*4,ZeMemory::device_unfilled));
  auto output=test_value(ZeBuffer::create(ctx,(count+32)*2,ZeMemory::device_unfilled));
  auto batch=test_value(ZeBatch::create(ctx,uint32_t(4*plan.chunks.size())));
  test_ok(stem.record(batch,input,output,frames));
  test_ok(batch.prepare());
  const auto path=base+"/"+std::to_string(frames);
  const auto mel=read<float>(path+".mel.f32",frames*128);
  const auto expected=read<uint16_t>(path+".rows.bf16",count);
  std::vector<uint16_t> actual(count+32);
  for (int pass=0;pass<2;++pass) {
    test_ok(ctx.copy(input.mapped(),mel.data(),input.size()));
    std::ranges::fill(actual,0xa5a5u);
    test_ok(ctx.copy(output.mapped(),actual.data(),output.size()));
    test_ok(batch.run());
    test_ok(ctx.copy(actual.data(),output.mapped(),output.size()));
    size_t errors=0;
    for (size_t i=0;i<count;++i) if (actual[i]!=expected[i]) {
      if (errors<3) std::fprintf(stderr,"row %zu channel %zu got %04x expected %04x\n",i/896,i%896,actual[i],expected[i]);
      ++errors;
    }
    std::fprintf(stderr,"frames=%u pass=%d differences=%zu/%zu\n",frames,pass,errors,count);
    test_require(errors==0,"exact BF16 positioned encoder rows");
    test_require(std::all_of(actual.begin()+std::ptrdiff_t(count),actual.end(),[](auto n){return n==0xa5a5;}),"row guard");
  }
}
void synthetic(ZeContext& ctx,const std::string& dir) {
  // Route one frequency through three different channels, including the last
  // lane. At +8 the reference BF16 GELU is the identity.
  std::array<std::vector<uint16_t>,7> raw;
  asr::StemTensors tensors;
  constexpr size_t counts[]={480*9,480,480*480*9,480,480*480*9,480,896*7680};
  for (size_t i=0;i<raw.size();++i) {
    raw[i].resize(counts[i]);
    tensors[i]={reinterpret_cast<const uint8_t*>(raw[i].data()),counts[i]*2};
  }
  raw[0][479*9+4]=0x3f80;
  raw[2][(57*480+479)*9+4]=0x3f80;
  raw[4][(478*480+57)*9+4]=0x3f80;
  raw[6][478*16+15]=0x3f80;
  auto stem=test_value(asr::Stem::create(ctx,dir,tensors));
  test_require(stem.scratch_bytes()==3840000,"bounded scratch");
  std::vector<float> mel(128*101);
  std::vector<uint16_t> result(14*896+16);
  auto input=test_value(ZeBuffer::create(ctx,mel.size()*4,ZeMemory::device_unfilled));
  auto output=test_value(ZeBuffer::create(ctx,result.size()*2,ZeMemory::device_unfilled));
  auto batch=test_value(ZeBatch::create(ctx,8));
  test_ok(stem.record(batch,input,output,101));
  test_require(batch.size()==8,"four dispatches per chunk");
  test_ok(batch.prepare());
  for (uint32_t t:{0u,100u}) {
    std::ranges::fill(mel,0.f);
    mel[120*101+t]=8.001f;
    std::ranges::fill(result,0xa5a5u);
    test_ok(ctx.copy(input.mapped(),mel.data(),input.size()));
    test_ok(ctx.copy(output.mapped(),result.data(),output.size()));
    test_ok(batch.run());
    test_ok(ctx.copy(result.data(),output.mapped(),output.size()));
    for (size_t row:{0u,13u}) for (size_t c=0;c<896;++c) {
      const auto expected=(c==0 && row==(t==0 ? 0u : 13u)) ? 0x4100 : (c<448 ? 0 : 0x3f80);
      test_require(result[row*896+c]==expected,"replay updates live rows and resets positions");
    }
    test_require(result[896]==0x3f57,"second row uses BF16 sin(1)");
    test_require(result[14*896]==0xa5a5,"tail guard");
  }
  auto single=test_value(ZeBatch::create(ctx,4));
  test_ok(stem.record(single,input,output,1));
  test_ok(single.prepare());
  std::ranges::fill(mel,0.f);
  mel[120]=8.001f;
  test_ok(ctx.copy(input.mapped(),mel.data(),input.size()));
  test_ok(single.run());
  test_ok(ctx.copy(result.data(),output.mapped(),896*2));
  test_require(result[0]==0x4100 && result[448]==0x3f80,"single-row projection and position");
  auto tiny=test_value(ZeBuffer::create(ctx,64));
  auto invalid=test_value(ZeBatch::create(ctx,4));
  for (uint32_t frames:{0u,1u,101u,UINT32_MAX})
    test_require(!stem.record(invalid,tiny,output,frames),"invalid input rejected");
  test_require(!stem.record(invalid,input,tiny,101),"undersized output rejected");
  test_require(!stem.record(invalid,input,input,101),"overlap rejected");
  auto alias=test_value(ZeBuffer::view(input,64,input.size()-64));
  test_require(!stem.record(invalid,input,alias,101),"overlapping views rejected");
  test_require(invalid.size()==0,"invalid request recorded no dispatches");
}
}
int main() {
  using namespace zero;
  const auto dir=ze_kernel_directory();
  auto ctx=test_value(ZeContext::create(false));
  test_require(!asr::Stem::create(*ctx,dir,{}),"missing tensor bytes rejected");
  synthetic(*ctx,dir);
  const char* model=std::getenv("ZERO_ASR_TEST_MODEL");
  const char* reference=std::getenv("ZERO_ASR_STEM_REFERENCE");
  if (model && reference) {
    auto stem=[&] {
      auto file=test_value(SafeTensorsFile::open(std::string(model)+"/model.safetensors"));
      return test_value(asr::Stem::create(*ctx,dir,test_value(asr::stem_tensors(file))));
    }();
    for (uint32_t frames:{1u,8u,9u,99u,100u,101u,201u,246u,799u,800u,801u,1100u}) check(*ctx,stem,reference,frames);
  }
}
