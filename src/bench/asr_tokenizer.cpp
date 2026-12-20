#include "core/file_read.hpp"
#include "qwen-asr/prompt.hpp"
#include "qwen-asr/tokenizer.hpp"

#include <algorithm>
#include <chrono>
#include <cstdio>
#include <fstream>
#include <sys/resource.h>

namespace {
using Clock = std::chrono::steady_clock;
[[nodiscard]] zero::Result<std::string> read(const std::string& base, std::string_view name) {
  std::ifstream input(base + "/" + std::string(name));
  if (!input) return zero::failure("cannot open " + std::string(name), zero::ErrorCode::io);
  return zero::read_text(input, name);
}
[[nodiscard]] zero::Status run(const std::string& base) {
  ZERO_ASSIGN(vocab, read(base, "vocab.json"));
  ZERO_ASSIGN(merges, read(base, "merges.txt"));
  ZERO_ASSIGN(config, read(base, "tokenizer_config.json"));
  const auto start = Clock::now();
  ZERO_ASSIGN(tokenizer, zero::asr::load_tokenizer(vocab, merges, config));
  const double load_ms = std::chrono::duration<double, std::milli>(Clock::now() - start).count();
  for (const size_t repetitions : {size_t(0), size_t(16), size_t(128), size_t(512)}) {
    std::string context;
    for (size_t i = 0; i < repetitions; ++i) context += "Grüße aus Köln. ";
    std::vector<double> samples;
    std::vector<int32_t> ids;
    size_t tokens = 0;
    for (int i = 0; i < 31; ++i) {
      const auto begin = Clock::now();
      ZERO_ASSIGN(prompt, zero::asr::prepare_prompt(tokenizer, context, "", 104, 256));
      samples.push_back(std::chrono::duration<double, std::milli>(Clock::now() - begin).count());
      tokens = prompt.ids.size();
      if (i == 30) ids = std::move(prompt.ids);
    }
    std::ranges::sort(samples);
    std::printf("{\"context_bytes\":%zu,\"prompt_tokens\":%zu,\"samples\":%zu,"
                "\"median_ms\":%.6f,\"min_ms\":%.6f,\"max_ms\":%.6f,\"tokenizer_load_ms\":%.3f,\"ids\":[",
                context.size(), tokens, samples.size(), samples[samples.size()/2], samples.front(),
                samples.back(), load_ms);
    for (size_t i = 0; i < ids.size(); ++i) std::printf("%s%d", i ? "," : "", ids[i]);
    std::puts("]}");
  }
  return {};
}
}
int main(int argc, char** argv) {
  if (argc != 2) { std::fprintf(stderr, "usage: asr_tokenizer MODEL_DIR\n"); return 2; }
  auto result = run(argv[1]);
  if (!result) { std::fprintf(stderr, "%s\n", result.error().message.c_str()); return 1; }
}
