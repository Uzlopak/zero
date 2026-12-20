#include "qwen-asr/device_weights.hpp"
#include "core/file_read.hpp"
#include "core/test_support.hpp"
#include "format/safetensors.hpp"
#include "ze/context.hpp"

#include <array>
#include <algorithm>
#include <cstdlib>
#include <fstream>
#include <vector>

int main() {
  using namespace zero;
  const char* directory = std::getenv("ZERO_ASR_TEST_MODEL");
  if (!directory) return 0;
  const std::string base(directory);
  const auto read = [&](std::string_view name) {
    std::ifstream input(base + "/" + std::string(name));
    return test_value(read_text(input, name));
  };
  const auto model = read("config.json");
  const auto generation = read("generation_config.json");
  const auto preprocessor = read("preprocessor_config.json");
  auto context = test_value(ZeContext::create());
  std::array<uint8_t, 64> expected{};
  auto weights = [&] {
    auto file = test_value(SafeTensorsFile::open(base + "/model.safetensors"));
    auto invalid = asr::DeviceWeights::load(*context, "{}", generation, preprocessor, file);
    test_require(!invalid, "invalid configuration must fail before upload");
    const auto source = test_value(file.find("thinker.audio_tower.conv2d1.weight"));
    std::copy_n(source->bytes.begin(), expected.size(), expected.begin());
    return test_value(asr::DeviceWeights::load(*context, model, generation, preprocessor, file));
  }();
  const auto embedding = test_value(weights.find("thinker.model.embed_tokens.weight"));
  const auto head = test_value(weights.find("thinker.lm_head.weight"));
  test_require(embedding->mapped() == head->mapped(), "equal tied weights share storage");
  test_require(weights.count() == 612 && weights.uploaded_bytes() < weights.logical_bytes(),
               "all names are present and tied weights are uploaded once");
  test_require(weights.reserved_bytes() >= weights.uploaded_bytes(), "arena accounts for reserved bytes");
  const auto missing = weights.find("not-a-tensor");
  test_require(!missing, "unknown tensor lookup fails");
  const auto device = test_value(weights.find("thinker.audio_tower.conv2d1.weight"));
  std::array<uint8_t, 64> result{};
  test_ok(context->copy(result.data(), device->mapped(), result.size()));
  test_require(result == expected, "uploaded bytes survive checkpoint unmapping");
  const auto file = test_value(SafeTensorsFile::open(base + "/model.safetensors"));
  std::vector<uint8_t> chunk(4 * 1024 * 1024);
  for (const auto& source : file.tensors()) {
    const auto tensor = test_value(weights.find(source.name));
    test_require(tensor->size() == source.bytes.size(), "device tensor size matches checkpoint");
    for (size_t offset = 0; offset < source.bytes.size(); offset += chunk.size()) {
      const size_t count = std::min(chunk.size(), source.bytes.size() - offset);
      test_ok(context->copy(chunk.data(), static_cast<const uint8_t*>(tensor->mapped()) + offset, count));
      test_require(std::ranges::equal(std::span(chunk).first(count), source.bytes.subspan(offset, count)),
                   "device tensor matches checkpoint bytes");
    }
  }
}
