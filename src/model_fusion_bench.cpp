#include "dispatch_graph.hpp"
#include "gguf.hpp"
#include "model_runner.hpp"
#include "model_weights.hpp"
#include "tokenizer.hpp"

#include <algorithm>
#include <cmath>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <iterator>
#include <map>
#include <string_view>

namespace {
using namespace zero;
struct Options { std::string gguf, prompt; uint32_t iterations = 3; };
Result<Options> parse(int argc, char** argv) {
  Options o;
  for (int i = 1; i < argc; ++i) {
    const std::string_view arg(argv[i]);
    if (i + 1 == argc) return failure("Missing value for " + std::string(arg));
    const std::string_view value(argv[++i]);
    if (arg == "--gguf") o.gguf = value;
    else if (arg == "--prompt-file") o.prompt = value;
    else if (arg == "--iterations") {
      ZERO_ASSIGN(iterations, parse_number<uint32_t>(value, "iterations"));
      if (!iterations) return failure("Iterations must be a positive uint32");
      o.iterations = iterations;
    } else return failure("Unknown option: " + std::string(arg));
  }
  if (o.gguf.empty() || o.prompt.empty())
    return failure("Usage: model_fusion_bench --gguf FILE --prompt-file FILE [--iterations N]");
  return o;
}

Status check_logits(const ModelRunner& runner, std::span<const float> logits, size_t rows, size_t vocab) {
  const size_t stride = runner.logits_stride();
  // Decode/prefill return only the visible vocabulary; verify retains row padding.
  if (stride < vocab || !rows || (rows == 1 ? logits.size() < vocab || logits.size() > stride
                                     : stride > SIZE_MAX / rows || logits.size() != rows * stride))
    return failure("Unexpected logits shape", ErrorCode::validation);
  for (size_t row = 0; row < rows; ++row)
    for (float v : logits.subspan(row * stride, vocab))
      if (!std::isfinite(v)) return failure("Nonfinite visible vocabulary logit", ErrorCode::validation);
  return {};
}

Status report(const char* mode, const ModelProfile& profile, uint32_t iterations) {
  if (profile.entries.empty() || !std::isfinite(profile.total_ms) || profile.total_ms <= 0 ||
      !profile_timestamps_sane(profile))
    return failure(std::string(mode) + " invalid Vulkan profiler timestamps", ErrorCode::validation);
  struct Total { double ms = 0; size_t count = 0; };
  std::map<std::string, Total> operations;
  for (const auto& e : profile.entries) {
    auto& op = operations[e.name];
    op.ms += e.gpu_ms; ++op.count;
  }
  for (const auto& [name, op] : operations) {
    if (op.count % iterations) return failure("Dispatch count varies across iterations", ErrorCode::validation);
    std::cout << "mode=" << mode << " operation=" << std::quoted(name)
              << " mean_ms=" << op.ms / iterations << " dispatches=" << op.count / iterations << '\n';
  }
  std::cout << "mode=" << mode << " operation=TOTAL mean_ms=" << profile.total_ms / iterations
            << " dispatches=" << profile.entries.size() / iterations
            << " total_gpu_ms=" << profile.total_ms / iterations << '\n';
  return {};
}

Status run(int argc, char** argv) {
  ZERO_ASSIGN(options, parse(argc, argv));
  std::ifstream stream(options.prompt, std::ios::binary);
  if (!stream) return failure("Cannot open prompt file", ErrorCode::io);
  const std::string text{std::istreambuf_iterator<char>(stream), std::istreambuf_iterator<char>()};
  if (stream.bad()) return failure("Cannot read prompt file", ErrorCode::io);
  ZERO_ASSIGN(file, GgufFile::open(options.gguf));
  ZERO_ASSIGN(tokenizer, Tokenizer::create(file));
  ZERO_ASSIGN(config, ModelConfig::create(file));
  ZERO_ASSIGN(encoded, tokenizer.encode(text));
  if (encoded.size() < 8) return failure("Raw prompt must encode at least eight tokens");
  const std::vector<uint32_t> tokens(encoded.begin(), encoded.begin() + 8);
  if (std::ranges::any_of(tokens, [&](uint32_t id) { return id >= tokenizer.size(); }))
    return failure("Prompt token is outside the tokenizer vocabulary");
  const uint32_t capacity = std::min(config.window, config.context);
  // M1 advances N rows, M4 is rewound after every iteration, M8 advances 8N.
  if (uint64_t(8) + uint64_t(9) * options.iterations > capacity)
    return failure("Iterations exceed context capacity after the eight-token prefix");
  ZERO_ASSIGN(runner, ModelRunner::create(file, capacity, ModelRunner::Speculation::ngram, 4));
  ZERO_CHECK(runner.warmup(tokens.front())); // Load-time warmup is outside every measured profile.
  ZERO_CHECK(runner.prefill(tokens, false));
  if (runner.position() != 8 || runner.verification_width() != 4)
    return failure("Unexpected seeded runner position or verification width", ErrorCode::validation);
  std::cout << std::fixed << std::setprecision(6)
            << "benchmark=model_fusion scope=instrumented_vulkan_profiler throughput=not_measured"
            << " prompt_format=raw_bpe prefix_tokens=8 context=" << capacity
            << " iterations=" << options.iterations
            << " ms_scope=per_iteration dispatches_scope=per_iteration logits=1\n";
  runner.enable_profile();
  const auto measure = [&](const char* mode, uint32_t width, auto operation) -> Status {
    runner.clear_profile();
    for (uint32_t i = 0; i < options.iterations; ++i) {
      const uint32_t before = runner.position();
      ZERO_ASSIGN(logits, operation(i));
      ZERO_CHECK(check_logits(runner, logits, width == 4 ? 4 : 1, tokenizer.size()));
      if (runner.position() != before + width || runner.position() > capacity)
        return failure("Unexpected runner cursor after measured operation", ErrorCode::validation);
      if (width == 4) ZERO_CHECK(runner.rewind(before));
      if (width == 4 && runner.position() != before)
        return failure("Verification rewind did not restore the cursor", ErrorCode::validation);
    }
    return report(mode, runner.profile(), options.iterations);
  };
  ZERO_CHECK(measure("M1", 1, [&](uint32_t i) { return runner.forward(tokens[i % tokens.size()]); }));
  // recorded_graph() exposes decode only; never attribute these GRFs to M4/M8.
  std::map<std::string, uint32_t> registers;
  ZERO_ASSIGN(graph, runner.recorded_graph());
  for (const auto& d : graph->dispatches)
    registers[d.name] = std::max(registers[d.name], d.registers);
  for (const auto& [name, count] : registers)
    std::cout << "mode=M1 operation=" << std::quoted(name) << " max_grfs=" << count << '\n';
  ZERO_CHECK(measure("M4", 4, [&](uint32_t) { return runner.verify(std::span(tokens).first(4)); }));
  ZERO_CHECK(measure("M8", 8, [&](uint32_t) { return runner.prefill(tokens); }));
  return {};
}
}

int main(int argc, char** argv) {
  const auto result = run(argc, argv);
  if (result) return 0;
  std::cerr << "model_fusion_bench: " << result.error().message << '\n';
  return 1;
}
