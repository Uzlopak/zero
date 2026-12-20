#include "qwen-vl/config.hpp"
#include "core/test_support.hpp"
#include "format/gguf.hpp"
#include "model/config.hpp"
#include "text/tokenizer.hpp"
#include <bit>
#include <limits>
#include <unistd.h>

namespace {
using namespace zero;
using namespace zero::vl;
using Bytes = std::vector<uint8_t>;

constexpr DecoderVisionConfig kDecoder{
    .hidden = 2048, .vocab = 100, .rope_dims = 64, .ple_image_id = 42,
    .tokens = {41, 42, 43}, .rope_sections = {11, 11, 10, 0}};

struct Tensor {
  std::string name;
  GgufType type;
  std::vector<uint64_t> shape;
};
enum class Fault {
  none, no_architecture, wrong_projector, audio, no_gelu, wrong_merge, wrong_output,
  deepstack_element, deepstack_type, deepstack_count, std_zero, std_nan, mean_inf, std_other, mean_other, epsilon_other,
  missing_tensor, duplicate_tensor, wrong_type, wrong_shape, unexpected_tensor,
  unaligned_tensor, overlapping_tensors, outside_file,
};

void number(Bytes& b, uint64_t value, unsigned width) {
  for (unsigned i = 0; i < width; ++i) b.push_back(uint8_t(value >> (i * 8)));
}
void string(Bytes& b, std::string_view s) {
  number(b, s.size(), 8);
  b.insert(b.end(), s.begin(), s.end());
}

std::vector<Tensor> tensors(Fault fault) {
  using enum GgufType;
  std::vector<Tensor> ts{
      {"v.patch_embd.weight", F16, {16, 16, 3, 1152}},
      {"v.patch_embd.weight.1", F16, {16, 16, 3, 1152}},
      {"v.patch_embd.bias", F32, {1152}}, {"v.position_embd.weight", F32, {1152, 2304}},
      {"v.post_ln.weight", F32, {1152}}, {"v.post_ln.bias", F32, {1152}},
      {"mm.0.weight", F16, {4608, 4608}}, {"mm.0.bias", F32, {4608}},
      {"mm.2.weight", F16, {4608, 2048}}, {"mm.2.bias", F32, {2048}},
  };
  for (int i = 0; i < 27; ++i) {
    const auto prefix = "v.blk." + std::to_string(i) + '.';
    for (const auto* norm : {"ln1.", "ln2."}) {
      ts.push_back({prefix + norm + "weight", F32, {1152}});
      ts.push_back({prefix + norm + "bias", F32, {1152}});
    }
    const auto linear = [&](const char* name, uint64_t in, uint64_t out) {
      ts.push_back({prefix + name + ".weight", F16, {in, out}});
      ts.push_back({prefix + name + ".bias", F32, {out}});
    };
    linear("attn_qkv", 1152, 3456);
    linear("attn_out", 1152, 1152);
    linear("ffn_up", 1152, 4304);
    linear("ffn_down", 4304, 1152);
  }
  if (fault == Fault::missing_tensor) ts.erase(ts.begin());
  if (fault == Fault::duplicate_tensor) ts.push_back(ts.front());
  if (fault == Fault::wrong_type) ts.front().type = F32;
  if (fault == Fault::wrong_shape) ts.front().shape[2] = 4;
  if (fault == Fault::unexpected_tensor) ts.push_back({"mm.extra", F32, {32}});
  return ts;
}

Result<GgufFile> fixture(Fault fault = Fault::none) {
  Bytes metadata;
  uint64_t count = 0;
  const auto key = [&](std::string_view name, uint32_t type) {
    ++count;
    string(metadata, name);
    number(metadata, type, 4);
  };
  const auto text = [&](std::string_view name, std::string_view value) {
    key(name, 8);
    string(metadata, value);
  };
  const auto uint = [&](std::string_view name, uint32_t value) {
    key(name, 4);
    number(metadata, value, 4);
  };
  const auto boolean = [&](std::string_view name, bool value) {
    key(name, 7);
    number(metadata, value, 1);
  };
  const auto array = [&](std::string_view name, uint32_t type, uint64_t size) {
    key(name, 9);
    number(metadata, type, 4);
    number(metadata, size, 8);
  };
  if (fault != Fault::no_architecture) text("general.architecture", "clip");
  text("general.type", "mmproj");
  text("clip.projector_type", fault == Fault::wrong_projector ? "qwen2vl_merger" : "qwen3vl_merger");
  boolean("clip.has_vision_encoder", true);
  if (fault == Fault::audio) boolean("clip.has_audio_encoder", true);
  boolean("clip.use_gelu", fault != Fault::no_gelu);
  uint("clip.vision.spatial_merge_size", fault == Fault::wrong_merge ? 3 : 2);
  uint("clip.vision.projection_dim", fault == Fault::wrong_output ? 2049 : 2048);
  uint("clip.vision.image_size", 768);
  uint("clip.vision.patch_size", 16);
  uint("clip.vision.embedding_length", 1152);
  uint("clip.vision.feed_forward_length", 4304);
  uint("clip.vision.block_count", 27);
  uint("clip.vision.attention.head_count", 16);
  key("clip.vision.attention.layer_norm_epsilon", 6);
  number(metadata, std::bit_cast<uint32_t>(fault == Fault::epsilon_other ? 1e-5f : 1e-6f), 4);
  const uint64_t layers = fault == Fault::deepstack_count ? 26 : 27;
  array("clip.vision.is_deepstack_layers", fault == Fault::deepstack_type ? 0 : 7, layers);
  for (uint64_t i = 0; i < layers; ++i) number(metadata, i == 7 && fault == Fault::deepstack_element, 1);
  const auto color = [&](std::string_view name, float first) {
    array(name, 6, 3);
    for (const float x : {first, 0.5f, 0.5f}) number(metadata, std::bit_cast<uint32_t>(x), 4);
  };
  color("clip.vision.image_mean", fault == Fault::mean_inf ? std::numeric_limits<float>::infinity() : fault == Fault::mean_other ? 0.4f : 0.5f);
  color("clip.vision.image_std", fault == Fault::std_zero ? 0.0f :
      fault == Fault::std_nan ? std::numeric_limits<float>::quiet_NaN() : fault == Fault::std_other ? 0.6f : 0.5f);

  const auto ts = tensors(fault);
  Bytes b{'G', 'G', 'U', 'F'};
  number(b, 3, 4);
  number(b, ts.size(), 8);
  number(b, count, 8);
  b.insert(b.end(), metadata.begin(), metadata.end());
  uint64_t offset = 0;
  for (size_t i = 0; i < ts.size(); ++i) {
    const auto& t = ts[i];
    string(b, t.name);
    number(b, t.shape.size(), 4);
    uint64_t size = t.type == GgufType::F16 ? 2 : 4;
    for (uint64_t dim : t.shape) {
      number(b, dim, 8);
      size *= dim;
    }
    number(b, uint32_t(t.type), 4);
    const auto location = i == 1 && fault == Fault::overlapping_tensors ? offset - 32 :
        i == 1 && fault == Fault::unaligned_tensor ? offset + 1 : offset;
    number(b, location, 8);
    offset += size;
  }
  b.resize((b.size() + 31) / 32 * 32);
  struct File {
    char path[sizeof("/tmp/zero-vl-projector-XXXXXX")] = "/tmp/zero-vl-projector-XXXXXX";
    int fd = mkstemp(path);
    ~File() { if (fd >= 0) { close(fd); unlink(path); } }
  } file;
  // Sparse fixture: only the metadata and tensor directory consume physical pages.
  if (file.fd < 0 || write(file.fd, b.data(), b.size()) != static_cast<ssize_t>(b.size()) ||
      ftruncate(file.fd, off_t(b.size() + offset - (fault == Fault::outside_file))) != 0)
    return failure("cannot create sparse projector fixture", ErrorCode::io);
  return GgufFile::open(file.path);
}

void reject(const auto& result, std::string_view message) {
  test_require(!result, message);
  test_require(result.error().message.find(message) != std::string::npos, result.error().message);
}

void check_schema() {
  const auto valid = test_value(fixture());
  const auto config = test_value(validate_projector(valid, kDecoder));
  test_require(config.tokens.pad == 42 && config.mean[1] == 0.5f && config.stddev[2] == 0.5f &&
               config.epsilon == 1e-6f, "validated projector configuration");
  using enum Fault;
  const std::pair<Fault, std::string_view> failures[] = {
      {no_architecture, "general.architecture"}, {wrong_projector, "clip.projector_type"},
      {audio, "clip.has_audio_encoder"}, {no_gelu, "clip.use_gelu"},
      {wrong_merge, "clip.vision.spatial_merge_size"}, {wrong_output, "clip.vision.projection_dim"},
      {deepstack_element, "clip.vision.is_deepstack_layers"}, {deepstack_type, "clip.vision.is_deepstack_layers"},
      {deepstack_count, "clip.vision.is_deepstack_layers"}, {std_zero, "clip.vision.image_std"},
      {std_nan, "clip.vision.image_std"}, {mean_inf, "clip.vision.image_mean"},
      {mean_other, "clip.vision.image_mean"}, {std_other, "clip.vision.image_std"},
      {epsilon_other, "clip.vision.attention.layer_norm_epsilon"},
      {missing_tensor, "v.patch_embd.weight"}, {wrong_type, "v.patch_embd.weight"},
      {wrong_shape, "v.patch_embd.weight"}, {unexpected_tensor, "mm.extra"},
      {unaligned_tensor, "v.patch_embd.weight.1"}, {overlapping_tensors, "v.patch_embd.weight.1"},
  };
  for (const auto& [fault, key] : failures)
    reject(validate_projector(test_value(fixture(fault)), kDecoder), key);
  reject(fixture(duplicate_tensor), "duplicate GGUF tensor name: v.patch_embd.weight");
  reject(fixture(outside_file), "GGUF tensor size outside file");

  auto decoder = kDecoder;
  decoder.hidden = 4096;
  reject(validate_projector(valid, decoder), "clip.vision.projection_dim");
  decoder = kDecoder;
  decoder.rope_sections[3] = 1;
  reject(validate_projector(valid, decoder), "rope.dimension_sections");
  decoder = kDecoder;
  decoder.rope_dims = 36;
  reject(validate_projector(valid, decoder), "rotary dimensions");
  decoder = kDecoder;
  decoder.ple_image_id = 43;
  reject(validate_projector(valid, decoder), "PLE image ID");
  decoder = kDecoder;
  decoder.tokens.start = -1;
  reject(validate_projector(valid, decoder), "<|vision_start|>");
  decoder = kDecoder;
  decoder.tokens.end = decoder.tokens.start;
  reject(validate_projector(valid, decoder), "distinct");
}
}  // namespace

int main(int argc, char** argv) {
  check_schema();
  if (argc >= 2) {
    const auto file = test_value(zero::GgufFile::open(argv[1]));
    uint64_t bytes = 0;
    for (const auto& tensor : file.tensors()) bytes += tensor.byte_size;
    zero::test_require(file.tensor_count() == 334 && bytes == 899263424, "real fixture tensor sizes");
    (void)zero::test_value(zero::vl::validate_projector(file, kDecoder));
    if (argc == 3) {
      const auto decoder = zero::test_value(zero::GgufFile::open(argv[2]));
      const auto config = zero::test_value(zero::Qwen4Config::create(decoder));
      const auto tokenizer = zero::test_value(zero::Tokenizer::create(decoder));
      (void)zero::test_value(zero::vl::validate_projector(file, decoder, config, tokenizer));
    }
  }
}
