#include "core/test_support.hpp"
#include "cli/qwen4_prompt.hpp"
#include "model/projector.hpp"
#include "format/gguf.hpp"
#include "qwen-vl/merger_fused.hpp"
#include "qwen-vl/pipeline.hpp"
#include "qwen-vl/projection_cache.hpp"
#include "qwen-vl/weights.hpp"
#include "runner/ze.hpp"
#include "text/tokenizer.hpp"
#include <algorithm>
#include <cstring>
#include <fstream>

namespace zero {
struct VisionHandoffProbe {
  static ZeContext& context(Qwen4Ze& runner) { return *runner.context_; }
  static Status set(Qwen4Ze& runner, const VisionPrompt& prompt, const ZeBuffer& rows, const ZeContext& owner) {
    return runner.set_vision_rows(prompt, rows, owner);
  }
};
}
namespace {
using namespace zero;
using namespace zero::vl;
template<class T> std::vector<T> load(const std::string& path) {
  std::ifstream in(path, std::ios::binary | std::ios::ate);
  test_require(bool(in), "open capture");
  const auto size = in.tellg();
  test_require(size > 0 && size_t(size) % sizeof(T) == 0, "capture size");
  std::vector<T> data(size_t(size) / sizeof(T));
  test_require(bool(in.seekg(0).read(reinterpret_cast<char*>(data.data()), size)), "read capture");
  return data;
}
ZeBuffer tensor(ZeContext& ctx, const GgufFile& file, std::string_view name, GgufType type,
                std::vector<uint64_t> shape) {
  auto it = std::ranges::find(file.tensors(), name, &GgufTensor::name);
  test_require(it != file.tensors().end() && it->type == type && it->shape == shape, "merger tensor");
  std::vector<uint8_t> data(it->byte_size);
  test_ok(file.read_into(it->byte_offset, data));
  auto result = test_value(ZeBuffer::create(ctx, data.size(), ZeMemory::device_unfilled));
  test_ok(ctx.copy(result.mapped(), data.data(), data.size()));
  return result;
}
}
int main(int argc, char** argv) {
  test_require(argc == 9 || argc == 10, "usage: vision_native_handoff_test MODEL PLE MMPROJ KERNELS DECODE_PREFIX MERGER_PREFIX GRID_W GRID_H [IMAGE]");
  const std::string prefix = argv[5], merger = argv[6];
  const auto width = test_value(parse_number<uint32_t>(argv[7], "grid width"));
  const auto height = test_value(parse_number<uint32_t>(argv[8], "grid height"));
  test_require(width && height && uint64_t(width)*height <= 1024, "grid");
  VisionPrompt prompt;
  prompt.tokens = load<int32_t>(prefix + ".tokens.i32");
  prompt.positions = load<VisionPosition>(prefix + ".positions.u32");
  prompt.embeddings = load<float>(prefix + ".rows.f32");
  const auto expected = load<float>(prefix + ".logits.f32");
  const auto residual = load<float>(merger + ".residual.f32");
  test_require(residual.size() == size_t(width)*height*4608 && prompt.embeddings.size() == size_t(width)*height*2048, "fixture grid");
  constexpr uint32_t capacity = 2048;
  test_require(prompt.positions.size() >= capacity && prompt.tokens.size() < capacity, "capture context size");
  prompt.positions.resize(capacity);
  const std::vector<uint32_t> tokens(prompt.tokens.begin(), prompt.tokens.end());
  auto file = test_value(GgufFile::open(argv[1]));
  auto config = test_value(Qwen4Config::create(file));
  auto engram = test_value(Qwen4Engram::open(argv[2], config));
  Qwen4ZeOptions options;
  options.positions = capacity; options.max_expert_cache = 0; options.model_path = argv[1];
  options.paged_state=true; options.vision_server=true;
  auto runner = test_value(Qwen4Ze::create(file, engram, argv[4], options));
  test_require(runner->expert_cache_file().empty() && runner->expert_load_metrics()->loaded == uint64_t(config.layers)*config.experts, "all experts resident");
  auto& ctx = VisionHandoffProbe::context(*runner);
  auto mm = test_value(GgufFile::open(argv[3]));
  auto nw=tensor(ctx,mm,"v.post_ln.weight",GgufType::F32,{1152});
  auto nb=tensor(ctx,mm,"v.post_ln.bias",GgufType::F32,{1152});
  auto uw=tensor(ctx,mm,"mm.0.weight",GgufType::F16,{4608,4608});
  auto ub=tensor(ctx,mm,"mm.0.bias",GgufType::F32,{4608});
  auto dw=tensor(ctx,mm,"mm.2.weight",GgufType::F16,{4608,2048});
  auto db=tensor(ctx,mm,"mm.2.bias",GgufType::F32,{2048});
  auto norm=test_value(Qwen4ZeKernel::load(ctx,argv[4],"vl_layer_norm_simd8"));
  auto pack=test_value(Qwen4ZeKernel::load(ctx,argv[4],"vl_merger_pack"));
  auto mmkernel=test_value(Qwen4ZeKernel::load(ctx,argv[4],"vl_merger_matmul_packed"));
  auto init=test_value(Qwen4ZeKernel::load(ctx,argv[4],"vl_merger_input_pack_init"));
  auto final=test_value(Qwen4ZeKernel::load(ctx,argv[4],"vl_merger_bias_finite"));
  auto x=test_value(ZeBuffer::create(ctx,residual.size()*4,ZeMemory::device_unfilled));
  auto s0=test_value(ZeBuffer::create(ctx,residual.size()*4,ZeMemory::device_unfilled));
  auto s1=test_value(ZeBuffer::create(ctx,residual.size()*4,ZeMemory::device_unfilled));
  auto output=test_value(ZeBuffer::create(ctx,prompt.embeddings.size()*4,ZeMemory::device_unfilled));
  auto flag=test_value(ZeBuffer::create(ctx,4,ZeMemory::device_unfilled));
  test_ok(ctx.copy(x.mapped(),residual.data(),x.size()));
  auto batch=test_value(ZeBatch::create(ctx,7));
  test_ok(record_merger_fused(ctx,batch,{width,height},{norm.kernel,pack.kernel,mmkernel.kernel,init.kernel,final.kernel},
                              {nw,nb,uw,ub,dw,db},x,s0,s1,output,flag));
  test_ok(batch.prepare());
  test_ok(runner->set_vision(prompt));
  test_ok(runner->prefill(tokens));
  const auto host_token=test_value(runner->selected());
  auto host_logits=test_value(runner->logits());
  test_require(host_logits.size()==expected.size() && !std::memcmp(host_logits.data(),expected.data(),expected.size()*4), "host logits differ from saved baseline");
  VisionPrompt device_prompt=prompt; device_prompt.embeddings.clear();
  for(int replay=0; replay<2; ++replay) {
    runner->reset();
    test_ok(batch.run());
    std::vector<float> rows(prompt.embeddings.size()); uint32_t finite=0;
    test_ok(ctx.copy(rows.data(),output.mapped(),output.size()));
    test_ok(ctx.copy(&finite,flag.mapped(),4));
    test_require(finite==1 && !std::memcmp(rows.data(),prompt.embeddings.data(),output.size()), "native merger rows differ");
    {
      auto view=test_value(ZeBuffer::view(output,0,output.size()));
      test_ok(VisionHandoffProbe::set(*runner,device_prompt,view,ctx));
    }
    test_ok(runner->prefill(tokens));
    auto token=test_value(runner->selected()); auto logits=test_value(runner->logits());
    test_require(token==host_token && logits.size()==expected.size() && !std::memcmp(logits.data(),expected.data(),expected.size()*4), "native decoder output differs");
    test_require(!runner->expert_reads().experts, "expert read during handoff");
  }
  if (argc == 10) {
    auto image=load<uint8_t>(argv[9]);
    auto tokenizer=test_value(Tokenizer::create(file));
    {
      auto weights=test_value(ProjectorWeights::load(ctx,mm,file,config,tokenizer,3*1024*1024));
      auto pipeline=test_value(Pipeline::create(ctx,weights,argv[4]));
      for (int replay=0; replay<2; ++replay) {
        runner->reset();
        test_ok(pipeline.encode(image,1024,{width,height},output));
        std::vector<float> rows(prompt.embeddings.size());
        test_ok(ctx.copy(rows.data(),output.mapped(),output.size()));
        test_require(!std::memcmp(rows.data(),prompt.embeddings.data(),output.size()), "native pipeline rows differ");
        test_ok(VisionHandoffProbe::set(*runner,device_prompt,output,ctx));
        test_ok(runner->prefill(tokens));
        auto token=test_value(runner->selected()); auto logits=test_value(runner->logits());
        test_require(token==host_token && logits.size()==expected.size() && !std::memcmp(logits.data(),expected.data(),expected.size()*4), "pipeline decoder output differs");
        test_require(!runner->expert_reads().experts, "expert read during pipeline test");
      }
      runner->reset();
      auto cache=test_value(ProjectionCache::create(&ctx));
      auto key=std::make_shared<const ImageBytes>(image);
      auto pending=test_value(cache.make_device(key,{width,height}));
      test_ok(pipeline.encode(image,1024,{width,height},*pending.buffer()));
      // encode is synchronous and validates the GPU finite flag before returning.
      auto produced=test_value(std::move(pending).seal(1));
      test_ok(cache.publish({produced}));
      produced={};
      auto hit=cache.lookup(image);
      test_require(bool(hit) && hit.device_rows(), "device cache hit");
      test_ok(VisionHandoffProbe::set(*runner,device_prompt,*hit.device_rows(),ctx));
      cache.clear(); hit={};
      test_ok(runner->prefill(tokens));
      auto token=test_value(runner->selected()); auto logits=test_value(runner->logits());
      test_require(token==host_token && logits.size()==expected.size() && !std::memcmp(logits.data(),expected.data(),expected.size()*4), "cache hit decoder output differs");
      test_require(!runner->expert_reads().experts, "expert read during cache hit");
    }
    auto projector=test_value(Projector::open_device(argv[3],file,config,tokenizer,capacity,
                                                     runner->vision_context(),argv[4]));
    auto ids=test_value(qwen4_prompt(tokenizer,"Describe the details of the image in 200 words.",true,1));
    const std::vector<int32_t> input(ids.begin(),ids.end());
    for (int pass=0;pass<2;++pass) {
      runner->reset();
      auto lease=test_value(projector->prepare_lease(input,{image}));
      test_require(lease.prompt->device && lease.prompt->embeddings.empty() && lease.prompt->tokens==prompt.tokens &&
                   lease.prompt->positions==prompt.positions,"native projector layout differs from capture");
      test_require(projector->counters().projections==1,"repeat request must hit the device cache");
      if (pass) projector.reset();  // Simulate a queued lease outliving the entire cache.
      test_ok(runner->set_vision(*lease.prompt));
      lease.prompt.reset();
      test_ok(runner->prefill(tokens));
      const auto scores=test_value(runner->logits());
      test_require(test_value(runner->selected())==host_token && scores.size()==expected.size() &&
                   !std::memcmp(scores.data(),expected.data(),expected.size()*sizeof(float)),
                   "production image lease changed decoder logits or selection");
      test_require(!runner->expert_reads().experts,"expert read during native image prefill");
    }
  }
}
