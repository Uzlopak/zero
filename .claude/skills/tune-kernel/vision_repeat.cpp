// Build: compile with the flags of the target qwen_vl_pipeline_test (build/CMakeFiles/<target>.dir/flags.make) and link with its link.txt,
// this object in place of its own. For the old side, link copies of the old build's libraries: they hold its group counts.
// Vision soak and timing for a kernel swap: vision_repeat KERNELS MMPROJ MODEL soak|time ROUNDS
// soak: every case once a round, sizes interleaved so that scratch buffers hold another size's data; the output is poisoned
// before each encode and guarded behind. Prints each case's output hashes: one build must give one hash, both builds the same.
#include "qwen-vl/pipeline.hpp"
#include "qwen-vl/weights.hpp"
#include "model/config.hpp"
#include "text/tokenizer.hpp"
#include "format/gguf.hpp"
#include "ze/context.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <chrono>
#include <cstdio>
#include <map>
#include <string>
#include <vector>
using namespace zero;
using namespace zero::vl;
namespace {
struct Cells { uint32_t w,h; };
std::vector<uint8_t> ppm(uint32_t w,uint32_t h,uint32_t seed) {
  const std::string head="P6\n"+std::to_string(w*32)+" "+std::to_string(h*32)+"\n255\n";
  std::vector<uint8_t> out(head.begin(),head.end());
  uint64_t s=(seed+1)*0x9E3779B97F4A7C15ull;
  for(size_t i=0;i<size_t(w)*32*h*32*3;++i) { s^=s<<13; s^=s>>7; s^=s<<17; out.push_back(uint8_t(s>>24)); }
  return out;
}
uint64_t fnv(const uint32_t* v,size_t n,uint64_t h=1469598103934665603ull) {
  for(size_t i=0;i<n;++i) { h^=v[i]; h*=1099511628211ull; }
  return h;
}
}
int main(int argc,char** argv) {
  test_require(argc==6,"usage: vision_repeat KERNELS MMPROJ MODEL soak|time ROUNDS");
  const bool soak=std::string(argv[4])=="soak";
  const int rounds=std::stoi(argv[5]);
  auto file=test_value(GgufFile::open(argv[2],false));
  auto decoder=test_value(GgufFile::open(argv[3]));
  auto model=test_value(Qwen4Config::create(decoder));
  auto tokenizer=test_value(Tokenizer::create(decoder));
  auto ctx=test_value(ZeContext::create());
  auto weights=test_value(ProjectorWeights::load(*ctx,file,decoder,model,tokenizer,3*1024*1024));
  auto pipeline=test_value(Pipeline::create(*ctx,weights,argv[1]));

  const std::vector<std::vector<Cells>> cases={
    {{4,2}},{{3,3}},{{17,1}},{{8,8}},{{15,5}},{{16,16}},{{20,15}},{{33,16}},{{32,32}},
    {{4,2},{15,5},{16,16}},{{16,16},{20,15}}};
  struct Image { Cells cells; std::vector<uint8_t> bytes; ZeBuffer whole,view; size_t size; };
  std::vector<std::vector<Image>> images(cases.size());
  uint32_t seed=0;
  for(size_t c=0;c<cases.size();++c) for(const Cells cells:cases[c]) {
    Image image; image.cells=cells; image.bytes=ppm(cells.w,cells.h,seed++); image.size=size_t(cells.w)*cells.h*2048*4;
    image.whole=test_value(ZeBuffer::create(*ctx,image.size+256,ZeMemory::device_unfilled));
    image.view=test_value(ZeBuffer::view(image.whole,0,image.size));
    images[c].push_back(std::move(image));
  }
  std::vector<std::map<uint64_t,int>> hashes(cases.size());
  std::vector<std::vector<double>> times(cases.size());
  std::vector<uint32_t> host;
  for(int round=0;round<rounds+(soak?0:1);++round) {
    for(size_t c=0;c<cases.size();++c) {
      std::vector<PipelineImage> group;
      for(auto& image:images[c]) {
        if(soak) { host.assign((image.size+256)/4,0x7fc00000u); test_ok(ctx->copy(image.whole.mapped(),host.data(),image.size+256)); }
        group.push_back({image.bytes,{image.cells.w,image.cells.h},&image.view});
      }
      const auto start=std::chrono::steady_clock::now();
      const auto status=pipeline.encode_group(group,1024);
      const auto end=std::chrono::steady_clock::now();
      if(!status) { std::printf("FAILED round %d case %zu: %s\n",round,c,status.error().message.c_str()); return 1; }
      if(!soak) { if(round) times[c].push_back(std::chrono::duration<double,std::milli>(end-start).count()); continue; }
      uint64_t h=1469598103934665603ull;
      for(auto& image:images[c]) {
        host.resize((image.size+256)/4);
        test_ok(ctx->copy(host.data(),image.whole.mapped(),image.size+256));
        for(size_t i=image.size/4;i<host.size();++i) test_require(host[i]==0x7fc00000u,"output guard overwritten");
        h=fnv(host.data(),image.size/4,h);
      }
      ++hashes[c][h];
    }
    if(soak && (round+1)%20==0) { std::printf("round %d\n",round+1); std::fflush(stdout); }
  }
  for(size_t c=0;c<cases.size();++c) {
    uint32_t rows=0;
    for(const auto& image:images[c]) rows+=image.cells.w*image.cells.h*4;
    if(soak) {
      std::printf("case rows=%u images=%zu distinct=%zu hashes=",rows,images[c].size(),hashes[c].size());
      for(const auto& [h,n]:hashes[c]) std::printf("%016llx:%d ",static_cast<unsigned long long>(h),n);
      std::printf("\n");
    } else {
      std::sort(times[c].begin(),times[c].end());
      std::printf("case rows=%u images=%zu median_ms=%.2f min_ms=%.2f\n",rows,images[c].size(),times[c][times[c].size()/2],times[c].front());
    }
  }
  return 0;
}
