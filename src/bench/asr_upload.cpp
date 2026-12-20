#include "core/file_read.hpp"
#include "format/safetensors.hpp"
#include "qwen-asr/device_weights.hpp"
#include "ze/context.hpp"

#include <chrono>
#include <cstdio>
#include <fstream>
#include <sys/resource.h>

namespace {
using Clock = std::chrono::steady_clock;
double elapsed(Clock::time_point from, Clock::time_point to) {
  return std::chrono::duration<double, std::milli>(to - from).count();
}
[[nodiscard]] zero::Result<std::string> read_config(const std::string& base, std::string_view name) {
  std::ifstream input(base + "/" + std::string(name));
  if (!input) return zero::failure("cannot open " + std::string(name), zero::ErrorCode::io);
  return zero::read_text(input, name);
}
[[nodiscard]] zero::Status run(const std::string& base) {
  const auto start = Clock::now();
  ZERO_ASSIGN(model, read_config(base, "config.json"));
  ZERO_ASSIGN(generation, read_config(base, "generation_config.json"));
  ZERO_ASSIGN(preprocessor, read_config(base, "preprocessor_config.json"));
  ZERO_ASSIGN(file, zero::SafeTensorsFile::open(base + "/model.safetensors"));
  const auto mapped = Clock::now();
  ZERO_ASSIGN(context, zero::ZeContext::create(false));
  const auto created = Clock::now();
  ZERO_ASSIGN(weights, zero::asr::DeviceWeights::load(*context, model, generation, preprocessor, file));
  const auto finished = Clock::now();
  struct rusage usage{};
  if (getrusage(RUSAGE_SELF, &usage) != 0)
    return zero::failure("getrusage failed", zero::ErrorCode::io);
  std::printf("{\"device\":\"%s\",\"map_ms\":%.3f,\"context_ms\":%.3f,"
              "\"validate_and_upload_ms\":%.3f,\"total_ms\":%.3f,"
              "\"logical_bytes\":%zu,\"uploaded_bytes\":%zu,\"reserved_bytes\":%zu,"
              "\"peak_rss_kib\":%ld,\"tensor_count\":%zu}\n", context->name().c_str(),
              elapsed(start, mapped), elapsed(mapped, created), elapsed(created, finished),
              elapsed(start, finished), weights.logical_bytes(), weights.uploaded_bytes(),
              weights.reserved_bytes(), usage.ru_maxrss, weights.count());
  return {};
}
}

int main(int argc, char** argv) {
  if (argc != 2) { std::fprintf(stderr, "usage: asr_upload MODEL_DIR\n"); return 2; }
  auto result = run(argv[1]);
  if (!result) { std::fprintf(stderr, "%s\n", result.error().message.c_str()); return 1; }
}
