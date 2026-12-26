// Alternate full image pipelines with separate recording caches and shared resident weights.
#include "model/config.hpp"
#include "qwen-vl/vision_fixtures.hpp"
#include "qwen-vl/count.hpp"
#include "qwen-vl/pipeline.hpp"
#include "qwen-vl/weights.hpp"
#include "text/tokenizer.hpp"
#include <array>
#include <chrono>
#include <cstdio>

namespace {
using namespace zero;
using namespace zero::vl;
using Clock=std::chrono::steady_clock;

[[nodiscard]] Status run(int argc,char** argv) {
  if(argc<7 || argc>int(max_images)+5)
    return failure("usage: vision_batch_bench KERNELS MMPROJ MODEL RUNS IMAGE IMAGE [IMAGE ...]");
  ZERO_ASSIGN(runs,parse_number<unsigned>(argv[4],"runs"));
  if(!runs || runs>1000) return failure("expected 1..1000 runs");
  ZERO_ASSIGN(file,GgufFile::open(argv[2],false));
  ZERO_ASSIGN(decoder,GgufFile::open(argv[3]));
  ZERO_ASSIGN(model,Qwen4Config::create(decoder));
  ZERO_ASSIGN(tokenizer,Tokenizer::create(decoder));
  ZERO_ASSIGN(ctx,ZeContext::create(false));
  ZERO_ASSIGN(weights,ProjectorWeights::load(*ctx,file,decoder,model,tokenizer,3u<<20));
  ZERO_ASSIGN(serial,Pipeline::create(*ctx,weights,argv[1]));
  ZERO_ASSIGN(group,Pipeline::create(*ctx,weights,argv[1]));
  const size_t count=size_t(argc-5);
  std::array<ImageBytes,max_images> sources;
  std::array<std::array<ZeBuffer,max_images>,2> outputs;
  std::array<std::vector<PipelineImage>,2> inputs;
  size_t patches=0;
  for(size_t i=0;i<count;++i) {
    ZERO_ASSIGN(image,vision_fixture(argv[5+i]));
    sources[i]=std::move(image);
    ZERO_ASSIGN(header,inspect_image(sources[i]));
    ZERO_ASSIGN(grid,image_grid(header.width,header.height,1024));
    const auto cells=size_t(grid.width)*grid.height;
    patches+=cells*4;
    for(size_t arm=0;arm<2;++arm) {
      ZERO_ASSIGN(dst,ZeBuffer::create(*ctx,cells*2048*4,ZeMemory::device_unfilled));
      outputs[arm][i]=std::move(dst);
      inputs[arm].push_back({sources[i],grid,&outputs[arm][i]});
    }
  }
  std::puts("run,images,patches,serial_ms,group_ms,serial_bytes,group_bytes");
  for(unsigned n=0;n<=runs;++n) {
    std::array<double,2> ms{};
    for(unsigned j=0;j<2;++j) {
      const auto arm=(j+n)%2;
      const auto start=Clock::now();
      if(arm) ZERO_CHECK(group.encode_group(inputs[1],1024));
      else for(const auto& image:inputs[0]) ZERO_CHECK(serial.encode(image.bytes,1024,image.grid,*image.output));
      ms[arm]=std::chrono::duration<double,std::milli>(Clock::now()-start).count();
    }
    for(size_t i=0;i<count;++i) {
      std::vector<uint32_t> x(outputs[0][i].size()/4),y(x.size());
      ZERO_CHECK(ctx->copy(x.data(),outputs[0][i].mapped(),x.size()*4));
      ZERO_CHECK(ctx->copy(y.data(),outputs[1][i].mapped(),y.size()*4));
      if(x!=y) return failure("projected output differs for image "+std::to_string(i),ErrorCode::validation);
    }
    std::printf("%u,%zu,%zu,%.4f,%.4f,%zu,%zu\n",n,count,patches,ms[0],ms[1],
                serial.peak_retained_bytes(),group.peak_retained_bytes());
    std::fflush(stdout);
  }
  return {};
}
}
int main(int argc,char** argv) {
  auto status=run(argc,argv);
  if(!status) std::fprintf(stderr,"%s\n",status.error().message.c_str());
  return status?0:1;
}
