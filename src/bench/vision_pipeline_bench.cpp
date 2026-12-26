#include "qwen-vl/pipeline.hpp"
#include "qwen-vl/weights.hpp"
#include "model/config.hpp"
#include "qwen-vl/vision_fixtures.hpp"
#include "text/tokenizer.hpp"
#include "core/test_support.hpp"
#include "format/gguf.hpp"
#include <bit>
#include <chrono>
#include <cstdio>
#include <fstream>
#include <vector>
using namespace zero;
using namespace zero::vl;
int main(int argc,char** argv) {
  test_require(argc==9,"usage: vision_pipeline_bench KERNELS MMPROJ MODEL IMAGE REFERENCE WIDTH HEIGHT SAMPLES");
  auto w=test_value(parse_number<uint32_t>(argv[6],"width")),h=test_value(parse_number<uint32_t>(argv[7],"height"));
  auto samples=test_value(parse_number<uint32_t>(argv[8],"samples"));
  test_require(w && h && uint64_t(w)*h<=1024 && samples && samples<1000,"arguments");
  const size_t count=size_t(w)*h*2048;
  std::ifstream in(argv[5],std::ios::binary|std::ios::ate); test_require(in && in.tellg()==std::streamoff(count*4),"reference size");
  std::vector<float> expected(count); test_require(bool(in.seekg(0).read(reinterpret_cast<char*>(expected.data()),std::streamsize(count*4))),"reference read");
  auto bytes=test_value(vision_fixture(argv[4]));
  auto file=test_value(GgufFile::open(argv[2],false)),decoder=test_value(GgufFile::open(argv[3]));
  auto model=test_value(Qwen4Config::create(decoder)); auto tokenizer=test_value(Tokenizer::create(decoder));
  auto ctx=test_value(ZeContext::create()); auto weights=test_value(ProjectorWeights::load(*ctx,file,decoder,model,tokenizer,3*1024*1024));
  auto pipeline=test_value(Pipeline::create(*ctx,weights,argv[1]));
  auto output=test_value(ZeBuffer::create(*ctx,count*4,ZeMemory::device_unfilled));
  for(uint32_t i=0;i<samples+1;++i) {
    const auto start=std::chrono::steady_clock::now(); test_ok(pipeline.encode(bytes,1024,{w,h},output));
    const auto end=std::chrono::steady_clock::now();
    std::printf("native,%u,%.6f,%zu,%zu\n",i,std::chrono::duration<double,std::milli>(end-start).count(),pipeline.retained_bytes(),pipeline.peak_retained_bytes());
  }
  std::vector<float> actual(count); test_ok(ctx->copy(actual.data(),output.mapped(),count*4));
  for(size_t i=0;i<count;++i) test_require(std::bit_cast<uint32_t>(actual[i])==std::bit_cast<uint32_t>(expected[i]),"pipeline mismatch");
}
