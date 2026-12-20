#include "qwen-asr/config.hpp"
#include "qwen-asr/weights.hpp"
#include "core/test_support.hpp"
#include "format/safetensors.hpp"

#include <array>
#include <cstdio>
#include <unistd.h>

namespace {
using zero::SafeTensorsFile;
using zero::asr::validate_weights;
using zero::test_ok;
using zero::test_require;
using zero::test_value;

struct PublishedTensor {
  std::string_view name, shape;
  uint64_t elements;
};

// Shape rows transcribed from the published SafeTensors header at
// 5eb144179a02acc5e5ba31e748d22b0cf3e303b0. N denotes the layer index.
constexpr PublishedTensor kFixtureTensors[] = {
    {"thinker.audio_tower.conv2d1.bias", "[480]", 480},
    {"thinker.audio_tower.conv2d1.weight", "[480,1,3,3]", 4320},
    {"thinker.audio_tower.conv2d2.bias", "[480]", 480},
    {"thinker.audio_tower.conv2d2.weight", "[480,480,3,3]", 2073600},
    {"thinker.audio_tower.conv2d3.bias", "[480]", 480},
    {"thinker.audio_tower.conv2d3.weight", "[480,480,3,3]", 2073600},
    {"thinker.audio_tower.conv_out.weight", "[896,7680]", 6881280},
    {"thinker.audio_tower.layers.N.fc1.bias", "[3584]", 3584},
    {"thinker.audio_tower.layers.N.fc1.weight", "[3584,896]", 3211264},
    {"thinker.audio_tower.layers.N.fc2.bias", "[896]", 896},
    {"thinker.audio_tower.layers.N.fc2.weight", "[896,3584]", 3211264},
    {"thinker.audio_tower.layers.N.final_layer_norm.bias", "[896]", 896},
    {"thinker.audio_tower.layers.N.final_layer_norm.weight", "[896]", 896},
    {"thinker.audio_tower.layers.N.self_attn.k_proj.bias", "[896]", 896},
    {"thinker.audio_tower.layers.N.self_attn.k_proj.weight", "[896,896]", 802816},
    {"thinker.audio_tower.layers.N.self_attn.out_proj.bias", "[896]", 896},
    {"thinker.audio_tower.layers.N.self_attn.out_proj.weight", "[896,896]", 802816},
    {"thinker.audio_tower.layers.N.self_attn.q_proj.bias", "[896]", 896},
    {"thinker.audio_tower.layers.N.self_attn.q_proj.weight", "[896,896]", 802816},
    {"thinker.audio_tower.layers.N.self_attn.v_proj.bias", "[896]", 896},
    {"thinker.audio_tower.layers.N.self_attn.v_proj.weight", "[896,896]", 802816},
    {"thinker.audio_tower.layers.N.self_attn_layer_norm.bias", "[896]", 896},
    {"thinker.audio_tower.layers.N.self_attn_layer_norm.weight", "[896]", 896},
    {"thinker.audio_tower.ln_post.bias", "[896]", 896},
    {"thinker.audio_tower.ln_post.weight", "[896]", 896},
    {"thinker.audio_tower.proj1.bias", "[896]", 896},
    {"thinker.audio_tower.proj1.weight", "[896,896]", 802816},
    {"thinker.audio_tower.proj2.bias", "[1024]", 1024},
    {"thinker.audio_tower.proj2.weight", "[1024,896]", 917504},
    {"thinker.lm_head.weight", "[151936,1024]", 155582464},
    {"thinker.model.embed_tokens.weight", "[151936,1024]", 155582464},
    {"thinker.model.layers.N.input_layernorm.weight", "[1024]", 1024},
    {"thinker.model.layers.N.mlp.down_proj.weight", "[1024,3072]", 3145728},
    {"thinker.model.layers.N.mlp.gate_proj.weight", "[3072,1024]", 3145728},
    {"thinker.model.layers.N.mlp.up_proj.weight", "[3072,1024]", 3145728},
    {"thinker.model.layers.N.post_attention_layernorm.weight", "[1024]", 1024},
    {"thinker.model.layers.N.self_attn.k_norm.weight", "[128]", 128},
    {"thinker.model.layers.N.self_attn.k_proj.weight", "[1024,1024]", 1048576},
    {"thinker.model.layers.N.self_attn.o_proj.weight", "[1024,2048]", 2097152},
    {"thinker.model.layers.N.self_attn.q_norm.weight", "[128]", 128},
    {"thinker.model.layers.N.self_attn.q_proj.weight", "[2048,1024]", 2097152},
    {"thinker.model.layers.N.self_attn.v_proj.weight", "[1024,1024]", 1048576},
    {"thinker.model.norm.weight", "[1024]", 1024},
};

enum class Change { none, missing, unexpected, layer_index, dtype, shape, bad_range };

struct Fixture {
  std::FILE* file = std::tmpfile();
  std::string path;

  explicit Fixture(Change change) {
    test_require(file != nullptr, "create a temporary sparse checkpoint");
    std::string json = "{\"__metadata__\":{\"format\":\"pt\"}";
    uint64_t cursor = 0;
    const auto append = [&](const PublishedTensor& row, std::string name) {
      constexpr std::string_view target = "thinker.model.layers.27.self_attn.k_norm.weight";
      std::string_view dtype = "BF16", shape = row.shape;
      if (name == target) {
        if (change == Change::missing) return;
        if (change == Change::layer_index) name.replace(name.find(".27."), 4, ".28.");
        if (change == Change::dtype) dtype = "F16";
        if (change == Change::shape) shape = "[1,128]";
      }
      const uint64_t end = cursor + row.elements * 2;
      const uint64_t declared_end = name == target && change == Change::bad_range ? end + 2 : end;
      json += ",\"" + name + "\":{\"dtype\":\"" + std::string(dtype) +
              "\",\"shape\":" + std::string(shape) + ",\"data_offsets\":[" +
              std::to_string(cursor) + "," + std::to_string(declared_end) + "]}";
      cursor = end;
    };
    for (const auto& row : kFixtureTensors) {
      const auto index = row.name.find(".N.");
      if (index == std::string_view::npos) {
        append(row, std::string(row.name));
        continue;
      }
      const int layers = row.name.starts_with("thinker.audio_tower.") ? 18 : 28;
      for (int layer = 0; layer < layers; ++layer) {
        std::string name(row.name);
        name.replace(index + 1, 1, std::to_string(layer));
        append(row, std::move(name));
      }
    }
    if (change == Change::unexpected) append({"thinker.extra", "[1]", 1}, "thinker.extra");
    json += '}';
    std::array<uint8_t, 8> length{};
    for (size_t i = 0; i < length.size(); ++i)
      length[i] = uint8_t(uint64_t(json.size()) >> (8 * i));
    test_require(std::fwrite(length.data(), 1, length.size(), file) == length.size() &&
                     std::fwrite(json.data(), 1, json.size(), file) == json.size() &&
                     std::fflush(file) == 0 &&
                     ftruncate(fileno(file), static_cast<off_t>(length.size() + json.size() + cursor)) == 0,
                 "write sparse checkpoint header and set file length");
    path = "/proc/self/fd/" + std::to_string(fileno(file));
  }
  ~Fixture() { std::fclose(file); }
};

void check_schema() {
  const Fixture good(Change::none);
  const auto file = test_value(SafeTensorsFile::open(good.path));
  test_require(file.tensors().size() == 612, "published tensor count");
  test_ok(validate_weights(file));
  for (const auto change : {Change::missing, Change::unexpected, Change::layer_index,
                             Change::dtype, Change::shape}) {
    const Fixture fixture(change);
    const auto wrong = test_value(SafeTensorsFile::open(fixture.path));
    const auto status = validate_weights(wrong);
    test_require(!status && status.error().code == zero::ErrorCode::validation,
                 "reject structurally valid but incompatible tensor schema");
  }

  const Fixture corrupt(Change::bad_range);
  const auto wrong = SafeTensorsFile::open(corrupt.path);
  test_require(!wrong && wrong.error().code == zero::ErrorCode::validation,
               "reject inconsistent tensor offsets before checking schema");
}

void check_vocabulary_payloads() {
  std::FILE* file = std::tmpfile();
  test_require(file != nullptr, "create vocabulary fixture");
  const std::string header = R"({"thinker.model.embed_tokens.weight":{"dtype":"BF16","shape":[2],"data_offsets":[0,4]},"thinker.lm_head.weight":{"dtype":"BF16","shape":[2],"data_offsets":[4,8]}})";
  std::array<uint8_t, 8> length{};
  for (size_t i = 0; i < length.size(); ++i) length[i] = uint8_t(uint64_t(header.size()) >> (8 * i));
  const std::array<uint8_t, 8> bytes = {1, 2, 3, 4, 1, 2, 3, 4};
  test_require(std::fwrite(length.data(), 1, length.size(), file) == length.size() &&
                   std::fwrite(header.data(), 1, header.size(), file) == header.size() &&
                   std::fwrite(bytes.data(), 1, bytes.size(), file) == bytes.size() &&
                   std::fflush(file) == 0, "write vocabulary fixture");
  const std::string path = "/proc/self/fd/" + std::to_string(fileno(file));
  {
    const auto tensors = test_value(SafeTensorsFile::open(path));
    test_require(test_value(zero::asr::vocabulary_payloads_equal(tensors)), "equal vocabulary payloads");
  }
  test_require(pwrite(fileno(file), "\x05", 1, static_cast<off_t>(8 + header.size() + 7)) == 1,
               "change vocabulary payload");
  {
    const auto tensors = test_value(SafeTensorsFile::open(path));
    test_require(!test_value(zero::asr::vocabulary_payloads_equal(tensors)), "different vocabulary payloads");
  }
  std::fclose(file);
}
}

int main() {
  check_schema();
  check_vocabulary_payloads();
  if (const char* path = std::getenv("ZERO_ASR_TEST_MODEL")) {
    const auto file = test_value(SafeTensorsFile::open(std::string(path) + "/model.safetensors"));
    test_ok(validate_weights(file));
    std::printf("Vocabulary checkpoint payloads: %s\n",
                test_value(zero::asr::vocabulary_payloads_equal(file)) ? "equal" : "different");
  }
}
