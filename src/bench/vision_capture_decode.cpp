// Replay captured mtmd rows through the production decoder and set_vision path.
#include "format/gguf.hpp"
#include "runner/ze.hpp"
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
  if (argc < 5 || argc > 7)
    return failure("usage: vision_capture_decode MODEL PLE KERNELS CAPTURE_PREFIX [--profile] [--device-first]");
  bool profiling = false, device_first = false;
  for (int i = 5; i < argc; ++i) {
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
  const size_t row_bytes = prompt.embeddings.size() * sizeof(float);
  ZERO_ASSIGN(device_rows, ZeBuffer::create(context, row_bytes, ZeMemory::device_unfilled));
  ZERO_CHECK(context.copy(device_rows.mapped(), prompt.embeddings.data(), row_bytes));
  VisionPrompt device_prompt;
  device_prompt.tokens = prompt.tokens;
  device_prompt.positions = prompt.positions;
  ZERO_ASSIGN(expected, read<float>(prefix + ".logits.f32"));
  int32_t expected_token = -1;
  std::cout << "mode,sample,rows,tokens,handoff_ms,prefill_ms,selected,row_copy_bytes\n";
  for (int sample = 0; sample < (profiling ? 3 : 7); ++sample) {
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
                << ',' << tokens.size() << ',' << ms(uploaded - start) << ',' << ms(complete - uploaded) << ','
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
