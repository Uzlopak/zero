// Separate-process startup comparison; run the two modes in alternating order.
#include "bench/vision_mtmd_projector.hpp"
#include "format/gguf.hpp"
#include "model/config.hpp"
#include "model/projector.hpp"
#include "qwen-vl/weights.hpp"
#include "text/tokenizer.hpp"
#include <chrono>
#include <iostream>

namespace {
using namespace zero;
[[nodiscard]] Status run(int argc, char** argv) {
  if (argc != 5) return failure("usage: vision_stage_weights native|mtmd MODEL MMPROJ STAGING_BYTES");
  const std::string_view mode = argv[1];
  if (mode != "native" && mode != "mtmd") return failure("expected native or mtmd");
  ZERO_ASSIGN(staging, parse_number<size_t>(argv[4], "staging bytes"));
  if (!staging) return failure("staging bytes must be positive");
  ZERO_ASSIGN(decoder, GgufFile::open(argv[2]));
  ZERO_ASSIGN(config, Qwen4Config::create(decoder));
  ZERO_ASSIGN(tokenizer, Tokenizer::create(decoder));
  using Clock = std::chrono::steady_clock;
  const auto start = Clock::now();
  size_t reserved = 0, staging_used = 0;
  uint64_t payload = 0;
  if (mode == "native") {
    ZERO_ASSIGN(context, ZeContext::create());
    ZERO_ASSIGN(projector, GgufFile::open(argv[3]));
    ZERO_ASSIGN(weights, vl::ProjectorWeights::load(*context, projector, decoder, config, tokenizer, staging));
    const auto end = Clock::now();
    reserved = weights.reserved_bytes();
    staging_used = weights.staging_bytes();
    payload = weights.payload_bytes();
    std::cout << mode << ',' << std::chrono::duration<double, std::milli>(end - start).count() << ','
              << payload << ',' << reserved << ',' << staging_used << '\n';
  } else {
    ZERO_ASSIGN(projector, open_mtmd_projector(argv[3], argv[2], decoder, config, tokenizer, 1024));
    const auto end = Clock::now();
    std::cout << mode << ',' << std::chrono::duration<double, std::milli>(end - start).count()
              << ",unknown,unknown,unknown\n";
  }
  return {};
}
}
int main(int argc, char** argv) {
  const auto status = run(argc, argv);
  if (!status) std::cerr << status.error().message << '\n';
  return status ? 0 : 1;
}
