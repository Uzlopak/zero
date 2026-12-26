// Development-only capture of mtmd's final projector boundary.
#include "bench/vision_mtmd_projector.hpp"
#include "cli/qwen4_prompt.hpp"
#include "format/gguf.hpp"
#include "model/config.hpp"
#include "qwen-vl/vision_fixtures.hpp"
#include <cstring>
#include <fstream>
#include <iostream>

namespace {
using namespace zero;
template<class T> [[nodiscard]] Status save(const std::string& path, const std::vector<T>& values) {
  std::ofstream out(path, std::ios::binary);
  if (!out || !out.write(reinterpret_cast<const char*>(values.data()),
                          static_cast<std::streamsize>(values.size() * sizeof(T))))
    return failure("cannot write " + path, ErrorCode::io);
  return {};
}
[[nodiscard]] Status run(int argc, char** argv) {
  if (argc != 5) return failure("usage: vision_capture MODEL MMPROJ IMAGE OUTPUT_PREFIX");
  ZERO_ASSIGN(file, GgufFile::open(argv[1]));
  ZERO_ASSIGN(config, Qwen4Config::create(file));
  ZERO_ASSIGN(tokenizer, Tokenizer::create(file));
  ZERO_ASSIGN(projector, open_mtmd_projector(argv[2], argv[1], file, config, tokenizer, 4096));
  ZERO_ASSIGN(image, vision_fixture(argv[3]));
  ZERO_ASSIGN(ids, qwen4_prompt(tokenizer, "Describe the details of the image in 200 words.", true, 1));
  const std::vector<int32_t> input(ids.begin(), ids.end());
  ZERO_ASSIGN(first, projector->prepare(input, {&image, 1}, true));
  // Reopen to ensure the second result does not come from the row cache.
  projector.reset();
  ZERO_ASSIGN(second_projector, open_mtmd_projector(argv[2], argv[1], file, config, tokenizer, 4096));
  ZERO_ASSIGN(second, second_projector->prepare(input, {&image, 1}, true));
  if (first.tokens != second.tokens || first.positions != second.positions ||
      first.embeddings.size() != second.embeddings.size() ||
      std::memcmp(first.embeddings.data(), second.embeddings.data(), first.embeddings.size() * sizeof(float)))
    return failure("capture is not deterministic", ErrorCode::validation);
  const std::string prefix = argv[4];
  ZERO_CHECK(save(prefix + ".rows.f32", first.embeddings));
  ZERO_CHECK(save(prefix + ".tokens.i32", first.tokens));
  ZERO_CHECK(save(prefix + ".positions.u32", first.positions));
  std::cout << "rows=" << first.embeddings.size() / config.hidden << " width=" << config.hidden
            << " tokens=" << first.tokens.size() << '\n';
  return {};
}
}
int main(int argc, char** argv) {
  const auto status = run(argc, argv);
  if (!status) std::cerr << status.error().message << '\n';
  return status ? 0 : 1;
}
