#include "qwen-vl/tower.hpp"
#include "model/config.hpp"
#include "text/tokenizer.hpp"
#include "core/test_support.hpp"
#include "format/gguf.hpp"
#include "runner/kernel.hpp"
#include <bit>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <string>
#include <vector>
using namespace zero;
using namespace zero::vl;
namespace {
std::vector<float> read(const std::string& path, size_t count) {
  std::ifstream in(path,std::ios::binary|std::ios::ate);
  test_require(in && in.tellg()==std::streamoff(count*sizeof(float)),"capture size");
  std::vector<float> data(count);
  test_require(bool(in.seekg(0).read(reinterpret_cast<char*>(data.data()),std::streamsize(count*sizeof(float)))),"capture read");
  return data;
}
}
int main(int argc,char** argv) {
  test_require(argc==9,"usage: vision_tower_bench KERNELS MMPROJ MODEL PREFIX WIDTH HEIGHT SAMPLES fresh|reuse");
  auto file=test_value(GgufFile::open(argv[2],false));
  auto decoder=test_value(GgufFile::open(argv[3]));
  auto model=test_value(Qwen4Config::create(decoder));
  auto tokenizer=test_value(Tokenizer::create(decoder));
  auto ctx=test_value(ZeContext::create());
  auto weights=test_value(ProjectorWeights::load(*ctx,file,decoder,model,tokenizer,3*1024*1024));
  auto norm=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_layer_norm_pack"));
  auto qkv=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_qkv_packed64_slm"));
  auto rope=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_vision_rope_joint"));
  const char* attention_name=std::getenv("TOWER_ATTENTION_KERNEL");
  if (!attention_name) attention_name="vl_attention_interleaved_qslm";
  test_require(std::string_view(attention_name)=="vl_attention_interleaved_nr128" ||
               std::string_view(attention_name)=="vl_attention_interleaved_qslm","invalid attention kernel");
  auto attention=test_value(Qwen4ZeKernel::load(*ctx,argv[1],attention_name));
  auto interleave=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_attention_interleave_nr"));
  auto small_attention=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_attention_small_slm"));
  auto pack=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_attn_projection_pack"));
  auto project=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_attn_projection_packed"));
  auto up=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_mlp_up_fused"));
  auto gelu=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_mlp_gelu_pack"));
  auto down=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_mlp_down"));
  TowerKernels kernels{norm.kernel,qkv.kernel,rope.kernel,attention.kernel,pack.kernel,project.kernel,up.kernel,gelu.kernel,down.kernel,&interleave.kernel,&small_attention.kernel};
  test_require(!Tower::create(*ctx,weights,kernels,0),"reject zero cache capacity");
  auto tower=test_value(Tower::create(*ctx,weights,kernels,2));
  const VisionGrid grid{test_value(parse_number<uint32_t>(argv[5],"width")),test_value(parse_number<uint32_t>(argv[6],"height"))};
  const auto samples=test_value(parse_number<uint32_t>(argv[7],"samples"));
  const std::string mode=argv[8];
  test_require(samples>0 && (mode=="fresh" || mode=="reuse"),"invalid benchmark mode");
  const auto plan=test_value(plan_tower(grid));
  const std::string prefix=argv[4];
  auto input=read(prefix+".input.f32",size_t(plan.rows)*1152);
  auto expected=read(prefix+".layer26.f32",input.size());
  auto source=test_value(ZeBuffer::create(*ctx,size_t(plan.input_bytes),ZeMemory::device_unfilled));
  test_ok(ctx->copy(source.mapped(),input.data(),size_t(plan.input_bytes)));
  const ZeBuffer* output=nullptr;
  for(uint32_t i=0;i<samples+1;++i) {
    auto start=std::chrono::steady_clock::now();
    output=test_value(tower.run(grid,source,mode=="reuse"));
    auto end=std::chrono::steady_clock::now();
    const double ms=std::chrono::duration<double,std::milli>(end-start).count();
    std::printf("%s,%u,%.6f,%zu,%zu\n",mode.c_str(),i,ms,tower.retained_bytes(),tower.recording_count());
  }
  std::vector<float> actual(input.size());
  test_ok(ctx->copy(actual.data(),output->mapped(),size_t(plan.residual_bytes)));
  for(size_t i=0;i<actual.size();++i)
    test_require(std::bit_cast<uint32_t>(actual[i])==std::bit_cast<uint32_t>(expected[i]),"tower output mismatch");
  if(std::getenv("TOWER_COPY_TIMING")) {
    auto destination=test_value(ZeBuffer::create(*ctx,size_t(plan.input_bytes),ZeMemory::device_unfilled));
    for(unsigned i=0;i<6;++i) {
      auto start=std::chrono::steady_clock::now();
      test_ok(ctx->copy(destination.mapped(),source.mapped(),size_t(plan.input_bytes)));
      auto end=std::chrono::steady_clock::now();
      std::fprintf(stderr,"copy,%u,%.6f\n",i,std::chrono::duration<double,std::milli>(end-start).count());
    }
  }
}
