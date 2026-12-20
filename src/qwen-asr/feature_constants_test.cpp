#include "qwen-asr/feature_constants.hpp"
#include "core/test_support.hpp"

#include <bit>
#include <cstdlib>
#include <cstring>
#include <fstream>

namespace {
void check_file(std::string path, std::span<const float> values) {
  std::ifstream input(path, std::ios::binary | std::ios::ate);
  zero::test_require(bool(input) && input.tellg() == std::streamoff(values.size_bytes()), "reference constant size");
  input.seekg(0);
  std::vector<float> expected(values.size());
  input.read(reinterpret_cast<char*>(expected.data()), static_cast<std::streamsize>(values.size_bytes()));
  zero::test_require(bool(input) && std::memcmp(values.data(), expected.data(), values.size_bytes()) == 0,
                     "feature constants match pinned reference bit-for-bit");
}
}
int main() {
  using namespace zero;
  const auto hann = asr::hann_window();
  const auto mel = asr::mel_filters();
  test_require(hann.size() == 400 && std::bit_cast<uint32_t>(hann[1]) == 948002816u &&
                   hann[100] == 0.5f && hann[200] == 1.f, "periodic Hann constants");
  test_require(mel.size() == 201 * 128 && std::bit_cast<uint32_t>(mel[128]) == 1011530819u &&
                   std::bit_cast<uint32_t>(mel[129]) == 1022949844u, "Slaney mel constants");
  if (const char* path = std::getenv("ZERO_ASR_FEATURE_REFERENCE_DIR")) {
    check_file(std::string(path) + "/hann.f32", hann);
    check_file(std::string(path) + "/mel-filters.f32", mel);
  }
}
