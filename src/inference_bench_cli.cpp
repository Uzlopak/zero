#include "inference_bench_model.hpp"
#include "inference_bench_qwen35.hpp"
#include "inference_bench_qwen4.hpp"
#include "gguf.hpp"
#include "loading_progress.hpp"
#include "terminal.hpp"
#include "model_weights.hpp"
#include "model_prefill.hpp"
#include "source_identity.hpp"
#include <cstdlib>
#include <iostream>

namespace zero {
namespace {
std::string text(const GgufFile& file,const char* key) {
  const auto found=file.metadata().find(key);
  return found!=file.metadata().end() && found->second.type==8 ? std::string(found->second.text) : "unknown";
}
[[nodiscard]] Result<std::vector<InferenceBenchResult>> run_inkling(
    const GgufFile& file,const InferenceBenchOptions& o,InferenceBenchMetadata& metadata) {
  if (o.backend=="level-zero") return failure("this architecture runs on Vulkan only",ErrorCode::unsupported);
  if (o.kv!=KvCacheType::f32) return failure("this architecture has an FP32 KV cache only",ErrorCode::unsupported);
  if (!packed_prefill_width(o.ubatch))
    return failure("--ubatch-size must be a multiple of 64 from 64 through 1024",ErrorCode::unsupported);
  ZERO_ASSIGN(config,ModelConfig::create(file));
  ZERO_ASSIGN(capacity,inference_bench_capacity(o,config.context));
  ZERO_ASSIGN(policy,inference_bench_tokens(file,config.vocab));
  ZERO_ASSIGN(runner,ModelRunner::create(file,capacity,ModelRunner::Speculation::disabled,
      INKLING_PREFILL_BATCH,ModelRunner::DraftRouting::full,0,true,{},nullptr,
      INKLING_PREFILL_BATCH-1,o.ubatch));
  metadata.device=runner.device_description();
  metadata.context_capacity=capacity; metadata.vocab=policy.vocab; metadata.bos=policy.bos;
  InferenceBenchModel backend(runner);
  return run_inference_bench(o,policy,backend);
}
[[nodiscard]] Result<int> run(int argc,char** argv) {
  std::vector<std::string_view> args(argv+1,argv+argc);
  ZERO_ASSIGN(o,parse_inference_bench(args));
  if (o.help) {
    std::cout<<"Usage: zero bench -m FILE [options]\n"
        "  -p, --n-prompt N       independent prefill (default 512; 0 disables)\n"
        "  -n, --n-gen N          independent generation (default 128; 0 disables)\n"
        "  -pg P,G               combined prompt/generation; disables implicit pp/tg\n"
        "  -d, --n-depth N        untimed context preparation (default 0)\n"
        "  -b, --batch-size N     logical prompt batch (default 2048)\n"
        "  -ub, --ubatch-size N   physical graph capacity (Inkling: multiples of 64 up to 1024, default 512;\n"
        "                         Qwen3.5: 1 or multiples of 16 up to 256, default 256)\n"
        "  --backend NAME        auto, level-zero (Qwen3.5 only) or vulkan (default auto)\n"
        "  --ple FILE            Qwen4 engram table (Qwen4 prefills with -ub 1)\n"
        "  -ctk, --cache-type-k T Qwen4: KV cache type, f32 (default) or nvfp4\n"
        "  -ctv, --cache-type-v T the same type as -ctk: one cache holds keys and values\n"
        "  -r, --repetitions N    measured repetitions (default 5)\n"
        "  --seed N              reproducible uint64 seed (default 0)\n"
        "  -o, --output FORMAT    markdown or json (default markdown)\n"
        "See docs/inference-benchmark.md for timing, logits and batching contracts.\n";
    return 0;
  }
  LoadingBar loading(std::cerr, is_terminal(stderr));
  ZERO_ASSIGN(file,GgufFile::open(o.model));
  ZERO_ASSIGN(info,inference_bench_model_info(file.tensors()));
  InferenceBenchMetadata metadata;
  metadata.model_name=text(file,"general.name");
  metadata.architecture=text(file,"general.architecture");
  metadata.quantization=std::move(info.quantization);
  metadata.model_type=std::move(info.type_label);
  metadata.size_bytes=info.size_bytes; metadata.n_params=info.n_params;
  metadata.build=std::string(ZERO_SOURCE_REVISION)+" "+ZERO_SOURCE_TREE+"; C++23; "+__VERSION__+"; "+ZERO_BENCH_BUILD_TYPE;
  for (const char* key:{"VK_DRIVER_FILES","VK_ICD_FILENAMES","MESA_VK_DEVICE_SELECT","INTEL_DEBUG",
       "INTEL_SHADER_OPTIMIZER_PATH","MESA_SHADER_CACHE_DISABLE","MESA_SHADER_CACHE_DIR",
       "ZERO_GGUF_COPY_THREADS","ZERO_GGUF_RECLAIM_GIB","ZERO_COMPACT_SLIDING_DECODE",
       "ZERO_MOE_DECODE_XMX","ZERO_MOE_DECODE_XMX_WG"})
    metadata.settings.emplace_back(key,std::getenv(key)?std::getenv(key):"<unset>");
  std::vector<InferenceBenchResult> results;
  if (metadata.architecture.starts_with("qwen35")) {
    ZERO_ASSIGN(measured,run_qwen35_inference_bench(file,o,metadata));
    results=std::move(measured);
  } else if (metadata.architecture=="qwen4exp") {
    ZERO_ASSIGN(measured,run_qwen4_inference_bench(file,o,metadata));
    results=std::move(measured);
  } else {
    ZERO_ASSIGN(measured,run_inkling(file,o,metadata));
    results=std::move(measured);
  }
  write_inference_bench(std::cout,o,metadata,results);
  if (!std::cout) return failure("failed to write benchmark output",ErrorCode::io);
  return 0;
}
}
int run_inference_bench_cli(int argc,char** argv) {
  const auto result=run(argc,argv);
  if (result) return *result;
  std::cerr<<"inference benchmark failure: "<<result.error().message<<'\n';
  return 1;
}
}
