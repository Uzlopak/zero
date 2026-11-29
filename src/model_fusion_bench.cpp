#include "dispatch_graph.hpp"
#include "gguf.hpp"
#include "model_runner.hpp"
#include "model_weights.hpp"
#include "tokenizer.hpp"

#include <algorithm>
#include <charconv>
#include <cmath>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <iterator>
#include <map>
#include <stdexcept>
#include <string_view>

namespace {
using namespace zero;
struct Options { std::string gguf, prompt; uint32_t iterations = 3; };
Options parse(int argc, char** argv) {
  Options o;
  for (int i = 1; i < argc; ++i) {
    const std::string_view arg(argv[i]);
    if (i + 1 == argc) throw std::invalid_argument("Missing value for " + std::string(arg));
    const std::string_view value(argv[++i]);
    if (arg == "--gguf") o.gguf = value;
    else if (arg == "--prompt-file") o.prompt = value;
    else if (arg == "--iterations") {
      const auto [end, error] = std::from_chars(value.data(),value.data()+value.size(),o.iterations);
      if (error != std::errc{} || end != value.data()+value.size() || !o.iterations)
        throw std::invalid_argument("Iterations must be a positive uint32");
    } else throw std::invalid_argument("Unknown option: " + std::string(arg));
  }
  if (o.gguf.empty() || o.prompt.empty())
    throw std::invalid_argument("Usage: model_fusion_bench --gguf FILE --prompt-file FILE [--iterations N]");
  return o;
}

void check_logits(const ModelRunner& runner, std::span<const float> logits, size_t rows, size_t vocab) {
  const size_t stride = runner.logits_stride();
  // Decode/prefill return only the visible vocabulary; verify retains row padding.
  if (stride < vocab || (rows == 1 ? logits.size() < vocab || logits.size() > stride
                                     : logits.size() != rows * stride))
    throw std::runtime_error("Unexpected logits shape");
  for (size_t row = 0; row < rows; ++row)
    for (float v : logits.subspan(row * stride,vocab))
      if (!std::isfinite(v)) throw std::runtime_error("Nonfinite visible vocabulary logit");
}

void report(const char* mode, const ModelProfile& profile, uint32_t iterations) {
  if (profile.entries.empty() || !std::isfinite(profile.total_ms) || profile.total_ms <= 0 ||
      !profile_timestamps_sane(profile))
    throw std::runtime_error(std::string(mode) + " invalid Vulkan profiler timestamps");
  struct Total { double ms = 0; size_t count = 0; };
  std::map<std::string,Total> operations;
  for (const auto& e : profile.entries) {
    auto& op = operations[e.name];
    op.ms += e.gpu_ms; ++op.count;
  }
  for (const auto& [name, op] : operations) {
    if (op.count % iterations) throw std::runtime_error("Dispatch count varies across iterations");
    std::cout << "mode=" << mode << " operation=" << std::quoted(name)
              << " mean_ms=" << op.ms / iterations << " dispatches=" << op.count / iterations << '\n';
  }
  std::cout << "mode=" << mode << " operation=TOTAL mean_ms=" << profile.total_ms / iterations
            << " dispatches=" << profile.entries.size() / iterations
            << " total_gpu_ms=" << profile.total_ms / iterations << '\n';
}
}

int main(int argc, char** argv) {
  try {
    const auto options = parse(argc,argv);
    std::ifstream stream(options.prompt,std::ios::binary);
    if (!stream) throw std::runtime_error("Cannot open prompt file");
    const std::string text{std::istreambuf_iterator<char>(stream),std::istreambuf_iterator<char>()};
    if (stream.bad()) throw std::runtime_error("Cannot read prompt file");
    const auto file = zero::GgufFile::open(options.gguf);
    const zero::Tokenizer tokenizer(file);
    const zero::ModelConfig config(file);
    const auto encoded = tokenizer.encode(text);
    if (encoded.size() < 8) throw std::invalid_argument("Raw prompt must encode at least eight tokens");
    const std::vector<uint32_t> tokens(encoded.begin(),encoded.begin()+8);
    if (std::ranges::any_of(tokens,[&](uint32_t id) { return id >= tokenizer.size(); }))
      throw std::runtime_error("Prompt token is outside the tokenizer vocabulary");
    const uint32_t capacity = std::min(config.window,config.context);
    // M1 advances N rows, M4 is rewound after every iteration, M8 advances 8N.
    if (uint64_t(8) + uint64_t(9) * options.iterations > capacity)
      throw std::invalid_argument("Iterations exceed context capacity after the eight-token prefix");
    zero::ModelRunner runner(file,capacity,zero::ModelRunner::Speculation::ngram,4);
    runner.warmup(tokens.front()); // Load-time warmup is outside every measured profile.
    runner.prefill(tokens,false);
    if (runner.position() != 8 || runner.verification_width() != 4)
      throw std::runtime_error("Unexpected seeded runner position or verification width");
    std::cout << std::fixed << std::setprecision(6)
              << "benchmark=model_fusion scope=instrumented_vulkan_profiler throughput=not_measured"
              << " prompt_format=raw_bpe prefix_tokens=8 context=" << capacity
              << " iterations=" << options.iterations
              << " ms_scope=per_iteration dispatches_scope=per_iteration logits=1\n";
    runner.enable_profile();
    const auto measure = [&](const char* mode, uint32_t width, auto operation) {
      runner.clear_profile();
      for (uint32_t i = 0; i < options.iterations; ++i) {
        const uint32_t before = runner.position();
        check_logits(runner,operation(i),width == 4 ? 4 : 1,tokenizer.size());
        if (runner.position() != before + width || runner.position() > capacity)
          throw std::runtime_error("Unexpected runner cursor after measured operation");
        if (width == 4) runner.rewind(before);
        if (width == 4 && runner.position() != before)
          throw std::runtime_error("Verification rewind did not restore the cursor");
      }
      report(mode,runner.profile(),options.iterations);
    };
    measure("M1",1,[&](uint32_t i) { return runner.forward(tokens[i % tokens.size()]); });
    // recorded_graph() exposes decode only; never attribute these GRFs to M4/M8.
    std::map<std::string,uint32_t> registers;
    for (const auto& d : runner.recorded_graph().dispatches)
      registers[d.name] = std::max(registers[d.name],d.registers);
    for (const auto& [name, count] : registers)
      std::cout << "mode=M1 operation=" << std::quoted(name) << " max_grfs=" << count << '\n';
    measure("M4",4,[&](uint32_t) { return runner.verify(std::span(tokens).first(4)); });
    measure("M8",8,[&](uint32_t) { return runner.prefill(tokens); });
    return 0;
  } catch (const std::exception& e) {
    std::cerr << "model_fusion_bench: " << e.what() << '\n';
    return 1;
  }
}
