#include "qwen-vl/pipeline.hpp"
#include "qwen-vl/weights.hpp"
#include "qwen-vl/vision_fixtures.hpp"
#include "model/config.hpp"
#include "text/tokenizer.hpp"
#include "format/gguf.hpp"
#include "core/test_support.hpp"
#include <bit>
#include <fstream>
#include <limits>
#include <vector>
using namespace zero;
using namespace zero::vl;
namespace {
std::vector<float> read(const char* path,size_t count) {
  std::ifstream in(path,std::ios::binary|std::ios::ate);
  test_require(in && in.tellg()==std::streamoff(count*4),"pipeline reference size");
  std::vector<float> out(count);
  test_require(bool(in.seekg(0).read(reinterpret_cast<char*>(out.data()),std::streamsize(count*4))),"pipeline reference read");
  return out;
}
}
int main(int argc,char** argv) {
  test_require(argc==8,"usage: pipeline_test KERNELS MMPROJ MODEL JPEG PNG JPEG_OUTPUT PNG_OUTPUT");
  auto file=test_value(GgufFile::open(argv[2],false));
  auto decoder=test_value(GgufFile::open(argv[3]));
  auto model=test_value(Qwen4Config::create(decoder));
  auto tokenizer=test_value(Tokenizer::create(decoder));
  auto ctx=test_value(ZeContext::create());
  auto weights=test_value(ProjectorWeights::load(*ctx,file,decoder,model,tokenizer,3*1024*1024));
  test_require(!Pipeline::create(*ctx,weights,"/nonexistent-qwen-vl-kernels"),"reject missing kernel directory");
  auto pipeline=test_value(Pipeline::create(*ctx,weights,argv[1]));
  auto jpeg=test_value(vision_fixture(argv[4])), png=test_value(vision_fixture(argv[5]));
  auto guarded=test_value(ZeBuffer::create(*ctx,300*2048*4+128,ZeMemory::device_unfilled));
  auto output=test_value(ZeBuffer::view(guarded,64,300*2048*4));
  std::vector<uint32_t> guard(guarded.size()/4,0xdeadbeef);
  test_ok(ctx->copy(guarded.mapped(),guard.data(),guarded.size()));
  auto check=[&](const ImageBytes& image,VisionGrid grid,const char* reference) {
    auto expected=read(reference,size_t(grid.width)*grid.height*2048);
    test_ok(pipeline.encode(image,1024,grid,output));
    std::vector<float> actual(expected.size()); test_ok(ctx->copy(actual.data(),output.mapped(),actual.size()*4));
    for(size_t i=0;i<actual.size();++i)
      test_require(std::bit_cast<uint32_t>(actual[i])==std::bit_cast<uint32_t>(expected[i]),"pipeline mtmd mismatch");
  };
  check(jpeg,{20,15},argv[6]);
  check(jpeg,{20,15},argv[6]);
  check(png,{16,16},argv[7]);
  auto second=test_value(ZeBuffer::create(*ctx,256*2048*4,ZeMemory::device_unfilled));
  std::array<PipelineImage,2> pair{{{jpeg,{20,15},&output},{png,{16,16},&second}}};
  test_ok(pipeline.encode_group(pair,1024));
  for(size_t i=0;i<2;++i) {
    auto expected=read(argv[6+i],pair[i].output->size()/4);
    std::vector<uint32_t> bits(expected.size());
    test_ok(ctx->copy(bits.data(),pair[i].output->mapped(),bits.size()*4));
    for(size_t j=0;j<bits.size();++j)
      test_require(bits[j]==std::bit_cast<uint32_t>(expected[j]),"packed pipeline changed projected row");
  }
  pair[1].output=&output;
  test_require(!pipeline.encode_group(pair,1024),"reject overlapping output ranges");
  pair[1].output=&second;
  pair[1].bytes={};
  test_require(!pipeline.encode_group(pair,1024),"second image decode failure");
  check(jpeg,{20,15},argv[6]);
  test_require(pipeline.peak_retained_bytes()>=pipeline.retained_bytes(),"tracked memory high-water mark");
  test_require(!pipeline.encode(jpeg,0,{20,15},output),"reject zero context");
  test_require(!pipeline.encode(jpeg,1024,{15,20},output),"reject mismatched grid");
  auto short_output=test_value(ZeBuffer::view(output,0,4));
  test_require(!pipeline.encode(jpeg,1024,{20,15},short_output),"reject short output");
  test_require(!pipeline.encode({},1024,{20,15},output),"reject empty image");
  auto other=test_value(ZeContext::create());
  auto foreign=test_value(ZeBuffer::create(*other,output.size(),ZeMemory::device_unfilled));
  test_require(!pipeline.encode(jpeg,1024,{20,15},foreign),"reject foreign output");
  auto shared=test_value(ZeBuffer::create(*ctx,output.size(),ZeMemory::shared));
  test_require(!pipeline.encode(jpeg,1024,{20,15},shared),"reject shared output");
  const auto* bias=weights.find("mm.2.bias"); test_require(bias!=nullptr,"merger bias");
  float saved=0,inf=std::numeric_limits<float>::infinity();
  test_ok(ctx->copy(&saved,bias->mapped(),sizeof(saved)));
  test_ok(ctx->copy(bias->mapped(),&inf,sizeof(inf)));
  test_require(!pipeline.encode(jpeg,1024,{20,15},output),"reject nonfinite output");
  test_ok(ctx->copy(bias->mapped(),&saved,sizeof(saved)));
  check(jpeg,{20,15},argv[6]);
  test_ok(ctx->copy(guard.data(),guarded.mapped(),guarded.size()));
  for(size_t i=0;i<16;++i)
    test_require(guard[i]==0xdeadbeef && guard[guard.size()-1-i]==0xdeadbeef,"output guard");
  const auto* tower_weight=weights.find("v.blk.0.attn_qkv.weight");
  test_require(tower_weight && !pipeline.encode(jpeg,1024,{20,15},*tower_weight),"reject output aliasing projector weights");
}
