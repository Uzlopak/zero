#include "bench/qwen4.hpp"
#include "bench/generation.hpp"
#include "cli/penalty_help.hpp"
#include "format/gguf.hpp"
#include "core/loading_progress.hpp"
#include "core/terminal.hpp"
#include "source_identity.hpp"
#include <cstdlib>
#include <iostream>

namespace zero {
namespace {
std::string text(const GgufFile& file,const char* key) {
  const auto found=file.metadata().find(key);
  return found!=file.metadata().end() && found->second.type==GgufMetadata::String ? std::string(found->second.text) : "unknown";
}
[[nodiscard]] Result<int> run(int argc,char** argv) {
  std::vector<std::string_view> args(argv+1,argv+argc);
  if (!args.empty() && args.front()=="--generate")
    return run_generation_bench(std::span<const std::string_view>(args).subspan(1));
  ZERO_ASSIGN(o,parse_inference_bench(args));
  if (o.help) {
    std::cout<<"Usage: zero bench -m FILE [options]\n"
        "       zero bench --generate --help  real speculative generation and sweeps\n"
        "  -p, --n-prompt N       independent prefill (default 512; 0 disables)\n"
        "  -n, --n-gen N          independent generation (default 128; 0 disables)\n"
        "  -pg P,G               combined prompt/generation; disables implicit pp/tg\n"
        "  -d, --n-depth N        untimed context preparation (default 0)\n"
        "  -b, --batch-size N     logical prompt batch (default 2048)\n"
        "  -ub, --ubatch-size N   physical graph capacity\n"
        "  --ple FILE            Qwen4 Q8_0 or BF16 engram table (1024-token physical chunks)\n"
        "  --expert-cache-max-slots N       cache up to N experts per layer (auto-detect MODEL.experts/, default 0 keeps all resident)\n"
        "  --expert-cache-unpacked-path DIR  reuse packed experts or create them in a new or empty directory\n"
        "  --expert-cache-idle-timeout SEC  evict cached experts after SEC seconds of inactivity (default 300, 0 disables idle eviction)\n"
        "  --expert-cache-idle-core N       keep the N most used experts per layer at the idle timeout (default 0)\n"
        "  --expert-cache-core-idle-timeout SEC  release the idle core after SEC seconds (default 3600)\n"
        "  --expert-cache-memory-reserve-mib N  target available memory in MiB (default 2048, 0 disables pressure eviction)\n"
        "  --expert-cache-read-threads N  disk reader threads (1 to 768, default 16)\n"
        "  --draft               maintain MTP caches, without speculative generation\n"
        "  -ctk, --cache-type-k T Qwen4: KV cache type, f32 (default) or nvfp4\n"
        "  -ctv, --cache-type-v T the same type as -ctk: one cache holds keys and values\n"
        "  -r, --repetitions N    measured repetitions (default 5)\n"
        "  --seed N              reproducible uint64 seed (default 0)\n"
        "  --top-k K --min-p P --typical-p P --xtc-probability P --xtc-threshold P --samplers LIST\n"
        "  --dry-multiplier N --dry-base N --dry-allowed-length N --dry-penalty-last-n N --dry-sequence-breaker STR\n"
        "  --temp T              GPU sampling temperature (default 0, greedy)\n"
        "  --top-p P             GPU nucleus cutoff (default 0.9; 1 unrestricted)\n"
        <<penalty_help<<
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
  for (const char* key:{"ZERO_KERNELS"})
    metadata.settings.emplace_back(key,std::getenv(key)?std::getenv(key):"<unset>");
  std::vector<InferenceBenchResult> results;
  if (metadata.architecture=="qwen4exp") {
    ZERO_ASSIGN(measured,run_qwen4_inference_bench(file,o,metadata));
    results=std::move(measured);
  } else {
    return failure("unsupported model architecture: "+metadata.architecture,ErrorCode::unsupported);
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
