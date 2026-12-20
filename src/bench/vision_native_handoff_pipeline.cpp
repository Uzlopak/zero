// Replay captured mtmd rows through the production decoder and set_vision path.
#include "format/gguf.hpp"
#include "runner/ze.hpp"
#include "qwen-vl/merger_fused.hpp"
#include "qwen-vl/pipeline.hpp"
#include "qwen-vl/weights.hpp"
#include "text/tokenizer.hpp"
#include <algorithm>
#include <chrono>
#include <cstring>
#include <fstream>
#include <iostream>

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
[[nodiscard]] Result<ZeBuffer> tensor(ZeContext& ctx, const GgufFile& file, std::string_view name,
                                      GgufType type, std::vector<uint64_t> shape) {
  auto it = std::ranges::find(file.tensors(), name, &GgufTensor::name);
  if (it == file.tensors().end() || it->type != type || it->shape != shape) return failure("merger tensor");
  std::vector<uint8_t> data(it->byte_size);
  ZERO_CHECK(file.read_into(it->byte_offset, data));
  ZERO_ASSIGN(buffer, ZeBuffer::create(ctx, data.size(), ZeMemory::device_unfilled));
  ZERO_CHECK(ctx.copy(buffer.mapped(), data.data(), data.size()));
  return buffer;
}
template<class T> [[nodiscard]] Result<std::vector<T>> read(const std::string& path) {
  std::ifstream in(path, std::ios::binary | std::ios::ate);
  if (!in) return failure("cannot open " + path, ErrorCode::io);
  const auto size = in.tellg();
  if (size <= 0 || size_t(size) % sizeof(T)) return failure("invalid capture " + path);
  std::vector<T> values(size_t(size) / sizeof(T));
  in.seekg(0);
  if (!in.read(reinterpret_cast<char*>(values.data()), size)) return failure("cannot read " + path, ErrorCode::io);
  return values;
}
[[nodiscard]] Status run(int argc, char** argv) {
  if (argc < 10 || argc > 11)
    return failure("usage: vision_native_handoff_pipeline MODEL PLE KERNELS CAPTURE_PREFIX MMPROJ MERGER_PREFIX GRID_W GRID_H IMAGE [--device-first]");
  bool profiling = false, device_first = false;
  for (int i = 10; i < argc; ++i) {
    const std::string_view option = argv[i];
    if (option == "--profile" && !profiling) profiling = true;
    else if (option == "--device-first" && !device_first) device_first = true;
    else return failure("invalid or duplicate option");
  }
  const std::string prefix = argv[4];
  ZERO_ASSIGN(rows, read<float>(prefix + ".rows.f32"));
  ZERO_ASSIGN(ids, read<int32_t>(prefix + ".tokens.i32"));
  ZERO_ASSIGN(positions, read<VisionPosition>(prefix + ".positions.u32"));
  constexpr uint32_t capacity = 2048;
  if (ids.size() >= capacity || positions.size() < capacity || rows.size() % 2048)
    return failure("capture does not fit the decoder");
  positions.resize(capacity);
  VisionPrompt prompt;
  prompt.tokens = std::move(ids);
  prompt.positions = std::move(positions);
  prompt.embeddings = std::move(rows);
  const std::vector<uint32_t> tokens(prompt.tokens.begin(), prompt.tokens.end());
  ZERO_ASSIGN(file, GgufFile::open(argv[1]));
  ZERO_ASSIGN(config, Qwen4Config::create(file));
  ZERO_ASSIGN(engram, Qwen4Engram::open(argv[2], config));
  Qwen4ZeOptions options;
  options.positions = capacity;
  options.max_expert_cache = 0;
  options.model_path = argv[1];
  ZERO_ASSIGN(gpu, Qwen4Ze::create(file, engram, argv[3], options));
  if (!gpu->expert_cache_file().empty() || gpu->expert_load_metrics()->loaded != uint64_t(config.layers) * config.experts)
    return failure("the benchmark requires all experts in memory");
  gpu->enable_profile(profiling);
  auto& context = VisionHandoffProbe::context(*gpu);
  ZERO_ASSIGN(width, parse_number<uint32_t>(argv[7], "width"));
  ZERO_ASSIGN(height, parse_number<uint32_t>(argv[8], "height"));
  if (!width || !height || uint64_t(width)*height > 1024) return failure("invalid grid");
  ZERO_ASSIGN(residual, read<float>(std::string(argv[6]) + ".residual.f32"));
  if (residual.size() != size_t(width)*height*4608 || prompt.embeddings.size() != size_t(width)*height*2048)
    return failure("capture grid mismatch");
  ZERO_ASSIGN(mm, GgufFile::open(argv[5]));
  ZERO_ASSIGN(image, read<uint8_t>(argv[9]));
  ZERO_ASSIGN(tokenizer, Tokenizer::create(file));
  ZERO_ASSIGN(weights, ProjectorWeights::load(context,mm,file,config,tokenizer,3*1024*1024));
  ZERO_ASSIGN(pipeline, Pipeline::create(context,weights,argv[3]));
  ZERO_ASSIGN(nw,tensor(context,mm,"v.post_ln.weight",GgufType::F32,{1152}));
  ZERO_ASSIGN(nb,tensor(context,mm,"v.post_ln.bias",GgufType::F32,{1152}));
  ZERO_ASSIGN(uw,tensor(context,mm,"mm.0.weight",GgufType::F16,{4608,4608}));
  ZERO_ASSIGN(ub,tensor(context,mm,"mm.0.bias",GgufType::F32,{4608}));
  ZERO_ASSIGN(dw,tensor(context,mm,"mm.2.weight",GgufType::F16,{4608,2048}));
  ZERO_ASSIGN(db,tensor(context,mm,"mm.2.bias",GgufType::F32,{2048}));
  ZERO_ASSIGN(norm,Qwen4ZeKernel::load(context,argv[3],"vl_layer_norm_simd8"));
  ZERO_ASSIGN(pack,Qwen4ZeKernel::load(context,argv[3],"vl_merger_pack"));
  ZERO_ASSIGN(matmul,Qwen4ZeKernel::load(context,argv[3],"vl_merger_matmul_packed"));
  ZERO_ASSIGN(init,Qwen4ZeKernel::load(context,argv[3],"vl_merger_input_pack_init"));
  ZERO_ASSIGN(final,Qwen4ZeKernel::load(context,argv[3],"vl_merger_bias_finite"));
  ZERO_ASSIGN(x,ZeBuffer::create(context,residual.size()*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(s0,ZeBuffer::create(context,residual.size()*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(s1,ZeBuffer::create(context,residual.size()*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(flag,ZeBuffer::create(context,4,ZeMemory::device_unfilled));
  ZERO_CHECK(context.copy(x.mapped(),residual.data(),x.size()));
  const size_t row_bytes = prompt.embeddings.size() * sizeof(float);
  ZERO_ASSIGN(device_rows, ZeBuffer::create(context, row_bytes, ZeMemory::device_unfilled));
  ZERO_ASSIGN(merger_batch,ZeBatch::create(context,7));
  ZERO_CHECK(record_merger_fused(context,merger_batch,{width,height},
      {norm.kernel,pack.kernel,matmul.kernel,init.kernel,final.kernel},{nw,nb,uw,ub,dw,db},x,s0,s1,device_rows,flag));
  ZERO_CHECK(merger_batch.prepare());
  ZERO_CHECK(merger_batch.run());
  std::vector<float> actual(prompt.embeddings.size()); uint32_t finite=0;
  ZERO_CHECK(context.copy(actual.data(),device_rows.mapped(),row_bytes));
  ZERO_CHECK(context.copy(&finite,flag.mapped(),4));
  if (finite != 1 || std::memcmp(actual.data(),prompt.embeddings.data(),row_bytes)) return failure("native rows differ");
  VisionPrompt device_prompt;
  device_prompt.tokens = prompt.tokens;
  device_prompt.positions = prompt.positions;
  ZERO_ASSIGN(expected, read<float>(prefix + ".logits.f32"));
  int32_t expected_token = -1;
  std::cout << "mode,sample,rows,tokens,pipeline_ms,handoff_ms,prefill_ms,selected,row_copy_bytes\n";
  for (int sample = 0; sample < (profiling ? 3 : 7); ++sample) {
    const auto merger_start = std::chrono::steady_clock::now();
    ZERO_CHECK(pipeline.encode(image,1024,{width,height},device_rows));
    const auto merger_end = std::chrono::steady_clock::now();
    ZERO_CHECK(context.copy(actual.data(),device_rows.mapped(),row_bytes));
    if (std::memcmp(actual.data(),prompt.embeddings.data(),row_bytes)) return failure("pipeline rows differ");
    for (int turn = 0; turn < 2; ++turn) {
      const bool use_device = ((sample + turn) % 2 != 0) != device_first;
      gpu->reset();
      if (profiling) gpu->clear_profile();
      const auto start = std::chrono::steady_clock::now();
      if (use_device) ZERO_CHECK(VisionHandoffProbe::set(*gpu, device_prompt, device_rows, context));
      else ZERO_CHECK(gpu->set_vision(prompt));
      const auto uploaded = std::chrono::steady_clock::now();
      ZERO_CHECK(gpu->prefill(tokens));
      const auto complete = std::chrono::steady_clock::now();
      ZERO_ASSIGN(token, gpu->selected());
      ZERO_ASSIGN(logits, gpu->logits());
      if (expected_token < 0) expected_token = token;
      if (token != expected_token || logits.size() != expected.size() ||
          std::memcmp(logits.data(), expected.data(), expected.size() * sizeof(float)))
        return failure("decoder output differs from saved baseline", ErrorCode::validation);
      if (gpu->expert_reads().experts) return failure("expert disk read during benchmark");
      if (profiling) for (const auto& [name, cost] : gpu->profile())
        std::cerr << (use_device ? "device" : "host") << ',' << sample << ',' << name << ','
                  << cost.ms << ',' << cost.weight_bytes << '\n';
      const auto ms = [](auto d) { return std::chrono::duration<double, std::milli>(d).count(); };
      std::cout << (use_device ? "device" : "host") << ',' << sample << ',' << prompt.embeddings.size() / 2048
                << ',' << tokens.size() << ',' << ms(merger_end - merger_start) << ',' << ms(uploaded - start) << ',' << ms(complete - uploaded) << ','
                << token << ',' << row_bytes << std::endl;
    }
  }
  return {};
}
}
int main(int argc, char** argv) {
  const auto status = run(argc, argv);
  if (!status) std::cerr << status.error().message << '\n';
  return status ? 0 : 1;
}
