#include "qwen-vl/tower.hpp"
#include "model/config.hpp"
#include "text/tokenizer.hpp"
#include "core/test_support.hpp"
#include "format/gguf.hpp"
#include "runner/kernel.hpp"
#include <bit>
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
  test_require(argc==5,"usage: tower_gpu_test KERNELS MMPROJ MODEL CAPTURE_DIR");
  auto file=test_value(GgufFile::open(argv[2],false));
  auto decoder=test_value(GgufFile::open(argv[3]));
  auto model=test_value(Qwen4Config::create(decoder));
  auto tokenizer=test_value(Tokenizer::create(decoder));
  auto ctx=test_value(ZeContext::create());
  auto weights=test_value(ProjectorWeights::load(*ctx,file,decoder,model,tokenizer,3*1024*1024));
  auto norm=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_norm_pack256"));
  auto qkv=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_qkv_packed64_slm"));
  auto rope=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_vision_rope_joint"));
  const char* attention_name=std::getenv("TOWER_ATTENTION_KERNEL");
  if (!attention_name) attention_name="vl_attention_packed_out";
  const bool direct=std::string_view(attention_name)=="vl_attention_packed_out";
  test_require(direct || std::string_view(attention_name)=="vl_attention_interleaved_nr128" ||
               std::string_view(attention_name)=="vl_attention_interleaved_qslm","invalid attention kernel");
  auto attention=test_value(Qwen4ZeKernel::load(*ctx,argv[1],attention_name));
  auto interleave=test_value(Qwen4ZeKernel::load(*ctx,argv[1],direct?"vl_rope_interleave":"vl_attention_interleave_nr"));
  auto small_attention=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_attention_small_slm"));
  auto pack=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_attn_projection_pack"));
  auto project=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_attn_projection_packed"));
  auto up=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_mlp_up_fused"));
  auto down=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_mlp_down"));
  TowerKernels kernels{norm.kernel,qkv.kernel,rope.kernel,attention.kernel,pack.kernel,project.kernel,up.kernel,{},down.kernel,&interleave.kernel,&small_attention.kernel};
  test_require(!Tower::create(*ctx,weights,kernels,0),"reject zero cache capacity");
  auto tower=test_value(Tower::create(*ctx,weights,kernels,2));
  auto source=test_value(ZeBuffer::create(*ctx,48*1152*4,ZeMemory::device_unfilled));
  auto check=[&](const char* name,VisionGrid grid,size_t entries,uint32_t capacity,bool reuse=true) {
    const auto plan=test_value(plan_tower(grid));
    const std::string prefix=std::string(argv[4])+"/"+name;
    auto input=read(prefix+".input.f32",size_t(plan.rows)*1152);
    auto expected=read(prefix+".layer26.f32",input.size());
    test_ok(ctx->copy(source.mapped(),input.data(),size_t(plan.input_bytes)));
    const auto* output=test_value(tower.run(grid,source,reuse));
    std::vector<float> actual(input.size());
    test_ok(ctx->copy(actual.data(),output->mapped(),size_t(plan.residual_bytes)));
    for(size_t i=0;i<actual.size();++i)
      test_require(std::bit_cast<uint32_t>(actual[i])==std::bit_cast<uint32_t>(expected[i]),"tower output mismatch");
    test_require(tower.recording_count()==entries,"recording count");
    test_require(tower.capacity_rows()==capacity,"workspace capacity");
    test_require(tower.retained_bytes()==test_value(plan_tower({capacity/4,1},true,direct)).total_bytes,"retained workspace bytes");
  };
  check("small",{3,3},1,36);
  check("small2",{3,3},1,36);
  check("tall",{3,4},1,48);
  check("wide",{4,3},2,48);
  check("small",{3,3},2,48);
  check("tall",{3,4},2,48);
  check("wide",{4,3},2,48,false);
  test_require(!tower.run({0,1},source),"reject invalid grid");
  auto short_source=test_value(ZeBuffer::view(source,0,4));
  test_require(!tower.run({3,3},short_source),"reject short input");
  std::vector<float> synthetic(32*1152);
  for(size_t i=0;i<synthetic.size();++i) synthetic[i]=float(int(i%101)-50)*0.001f;
  auto min_input=test_value(ZeBuffer::create(*ctx,synthetic.size()*sizeof(float),ZeMemory::device_unfilled));
  test_ok(ctx->copy(min_input.mapped(),synthetic.data(),synthetic.size()*sizeof(float)));
  auto missing_small=test_value(Tower::create(*ctx,weights,{norm.kernel,qkv.kernel,rope.kernel,attention.kernel,
    pack.kernel,project.kernel,up.kernel,{},down.kernel,&interleave.kernel}));
  test_require(!missing_small.run({1,1},min_input),"small grid rejects missing small kernel");
  auto min_tower=test_value(Tower::create(*ctx,weights,kernels));
  const auto* optimized=test_value(min_tower.run({1,1},min_input));
  test_require(min_tower.retained_bytes()==test_value(plan_tower({1,1},true)).total_bytes,"minimum workspace padding");
  std::vector<float> actual(4*1152),expected(actual.size());
  test_ok(ctx->copy(expected.data(),optimized->mapped(),expected.size()*sizeof(float)));
  optimized=test_value(min_tower.run({1,1},min_input));
  test_ok(ctx->copy(actual.data(),optimized->mapped(),actual.size()*sizeof(float)));
  for(size_t i=0;i<actual.size();++i)
    test_require(std::bit_cast<uint32_t>(actual[i])==std::bit_cast<uint32_t>(expected[i]),"minimum-grid replay");
  optimized=test_value(min_tower.run({1,1},min_input,false));
  test_ok(ctx->copy(actual.data(),optimized->mapped(),actual.size()*sizeof(float)));
  for(size_t i=0;i<actual.size();++i)
    test_require(std::bit_cast<uint32_t>(actual[i])==std::bit_cast<uint32_t>(expected[i]),"minimum-grid fresh recording");
  synthetic[0]+=1.0f;
  test_ok(ctx->copy(min_input.mapped(),synthetic.data(),synthetic.size()*sizeof(float)));
  optimized=test_value(min_tower.run({1,1},min_input));
  test_ok(ctx->copy(actual.data(),optimized->mapped(),actual.size()*sizeof(float)));
  test_require(actual!=expected,"minimum-grid changed input");
  synthetic[0]-=1.0f;
  test_ok(ctx->copy(min_input.mapped(),synthetic.data(),synthetic.size()*sizeof(float)));
  for(VisionGrid grid: {VisionGrid{7,1},VisionGrid{8,1},VisionGrid{7,1}}) {
    const size_t count=size_t(grid.width)*grid.height*4*1152;
    std::vector<float> first(count),second(count);
    const auto* reused=test_value(min_tower.run(grid,min_input));
    test_ok(ctx->copy(first.data(),reused->mapped(),first.size()*sizeof(float)));
    const auto* fresh=test_value(min_tower.run(grid,min_input,false));
    test_ok(ctx->copy(second.data(),fresh->mapped(),second.size()*sizeof(float)));
    for(size_t i=0;i<count;++i) test_require(std::bit_cast<uint32_t>(first[i])==std::bit_cast<uint32_t>(second[i]),"boundary replay");
    synthetic[0]+=1.0f;
    test_ok(ctx->copy(min_input.mapped(),synthetic.data(),synthetic.size()*sizeof(float)));
    const auto* changed=test_value(min_tower.run(grid,min_input));
    test_ok(ctx->copy(second.data(),changed->mapped(),second.size()*sizeof(float)));
    test_require(first!=second,"boundary changed input");
    synthetic[0]-=1.0f;
    test_ok(ctx->copy(min_input.mapped(),synthetic.data(),synthetic.size()*sizeof(float)));
  }
  if(direct) {
    const std::string dir=argv[4];
    auto check_group=[&](std::vector<VisionGrid> grids,std::vector<std::string> names) {
      auto write=[&](size_t i,const ZeBuffer& dst)->Status {
        auto data=read(dir+"/"+names[i]+".input.f32",dst.size()/4);
        return ctx->copy(dst.mapped(),data.data(),dst.size());
      };
      auto* out=test_value(tower.run_group(grids,write));
      size_t offset=0;
      for(size_t i=0;i<grids.size();++i) {
        const size_t count=size_t(grids[i].width)*grids[i].height*4*1152;
        auto ref=read(dir+"/"+names[i]+".layer26.f32",count);
        std::vector<uint32_t> bits(count);
        test_ok(ctx->copy(bits.data(),out->data<uint32_t>()+offset,count*4));
        for(size_t j=0;j<count;++j) test_require(bits[j]==std::bit_cast<uint32_t>(ref[j]),"segmented tower output");
        offset+=count;
      }
      test_require(offset*4==out->size(),"no padding between segments");
    };
    check_group({{3,4},{4,3}},{"tall","wide"});
    check_group({{4,3},{3,4}},{"wide","tall"});
    check_group({{3,3},{3,3},{3,4}},{"small","small2","tall"});
    check_group({{3,3},{3,3},{3,4}},{"small2","small","tall"});
    check("small",{3,3},2,120);
  }
}
