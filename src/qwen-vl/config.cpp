#include "qwen-vl/config.hpp"
#include "format/gguf.hpp"
#include "model/config.hpp"
#include "text/tokenizer.hpp"
#include <algorithm>
#include <cmath>

namespace zero::vl {
namespace {
using Config = ProjectorConfig;
enum MetadataType : uint32_t { U32 = 4, F32 = 6, Bool = 7, String = 8, Array = 9 };
constexpr std::array<int32_t, 4> kRopeSections{11, 11, 10, 0};
constexpr std::string_view kSectionsKey = "qwen4exp.rope.dimension_sections";
constexpr std::string_view kStart = "<|vision_start|>", kPad = "<|image_pad|>", kEnd = "<|vision_end|>";

std::unexpected<Error> invalid(std::string_view key, std::string_view detail) {
  return failure("Qwen-VL " + std::string(key) + ": " + std::string(detail), ErrorCode::validation);
}

const GgufMetadata* metadata(const GgufFile& file, std::string_view key) {
  const auto it = file.metadata().find(std::string(key));
  return it == file.metadata().end() ? nullptr : &it->second;
}

template <auto Member, class T>
[[nodiscard]] Status require_metadata(const GgufFile& file, std::string_view key,
                                      MetadataType type, T expected) {
  const auto* field = metadata(file, key);
  if (!field || field->type != type || field->*Member != expected)
    return invalid(key, "missing or incompatible value");
  return {};
}

[[nodiscard]] Result<std::array<float, 3>> channels(const GgufFile& file, std::string_view key) {
  const auto* field = metadata(file, key);
  std::array<float, 3> values{};
  if (!field || field->array_size != values.size()) return invalid(key, "expected three F32 channels");
  for (size_t i = 0; i < values.size(); ++i) {
    const auto value = field->float32_at(i);
    if (!value || !std::isfinite(*value)) return invalid(key, "expected three finite F32 channels");
    values[i] = *value;
  }
  return values;
}

[[nodiscard]] Status decoder_compatibility(const DecoderVisionConfig& decoder) {
  if (decoder.rope_dims != 64) return invalid("decoder rotary dimensions", "expected 64");
  if (decoder.rope_sections != kRopeSections) return invalid(kSectionsKey, "expected [11,11,10,0]");
  const auto [start, pad, end] = decoder.tokens;
  for (const auto& [id, token] : {std::pair{start, kStart}, {pad, kPad}, {end, kEnd}}) {
    if (id < 0 || uint32_t(id) >= decoder.vocab) return invalid(token, "missing or outside the decoder vocabulary");
  }
  if (start == pad || start == end || pad == end) return invalid("decoder vision tokens", "expected distinct IDs");
  if (uint32_t(pad) != decoder.ple_image_id) return invalid(kPad, "does not match the PLE image ID");
  return {};
}

[[nodiscard]] Status validate_tensors(const GgufFile& file) {
  std::unordered_map<std::string_view, const GgufTensor*> remaining;
  for (const auto& tensor : file.tensors()) remaining.emplace(tensor.name, &tensor);
  const auto require = [&](std::string_view name, GgufType type, std::initializer_list<uint64_t> shape) -> Status {
    const auto it = remaining.find(name);
    if (it == remaining.end()) return invalid(name, "required tensor is missing");
    const auto& tensor = *it->second;
    if (tensor.type != type || !std::ranges::equal(tensor.shape, shape))
      return invalid(name, "unexpected tensor type or shape");
    if (tensor.relative_offset % file.alignment()) return invalid(name, "unaligned tensor span");
    remaining.erase(it);
    return {};
  };
  using enum GgufType;
  constexpr uint64_t width = Config::width, patch = Config::patch, grid = Config::position_grid;
  constexpr uint64_t ffn = Config::feed_forward_width, merged = width * Config::merge * Config::merge;
  const auto norm = [&](const std::string& base) -> Status {
    ZERO_CHECK(require(base + ".weight", F32, {width}));
    return require(base + ".bias", F32, {width});
  };
  const auto linear = [&](const std::string& base, uint64_t in, uint64_t out) -> Status {
    ZERO_CHECK(require(base + ".weight", F16, {in, out}));
    return require(base + ".bias", F32, {out});
  };
  ZERO_CHECK(require("v.patch_embd.weight", F16, {patch, patch, 3, width}));
  ZERO_CHECK(require("v.patch_embd.weight.1", F16, {patch, patch, 3, width}));
  ZERO_CHECK(require("v.patch_embd.bias", F32, {width}));
  ZERO_CHECK(require("v.position_embd.weight", F32, {width, grid * grid}));
  for (uint32_t i = 0; i < Config::layers; ++i) {
    const auto base = "v.blk." + std::to_string(i) + '.';
    ZERO_CHECK(norm(base + "ln1"));
    ZERO_CHECK(norm(base + "ln2"));
    ZERO_CHECK(linear(base + "attn_qkv", width, 3 * width));
    ZERO_CHECK(linear(base + "attn_out", width, width));
    ZERO_CHECK(linear(base + "ffn_up", width, ffn));
    ZERO_CHECK(linear(base + "ffn_down", ffn, width));
  }
  ZERO_CHECK(norm("v.post_ln"));
  ZERO_CHECK(linear("mm.0", merged, merged));
  ZERO_CHECK(linear("mm.2", merged, Config::output_width));
  if (!remaining.empty()) return invalid(remaining.begin()->first, "unexpected projector tensor");

  // GgufFile already enforces bounds and unique names. Reject aliased payload spans here.
  std::vector<const GgufTensor*> ordered;
  ordered.reserve(file.tensors().size());
  for (const auto& tensor : file.tensors()) ordered.push_back(&tensor);
  std::ranges::stable_sort(ordered, {}, [](const auto* tensor) { return tensor->byte_offset; });
  uint64_t previous_end = file.data_offset();
  for (const auto* tensor : ordered) {
    if (tensor->byte_offset < previous_end) return invalid(tensor->name, "overlapping tensor span");
    previous_end = tensor->byte_offset + tensor->byte_size;
  }
  return {};
}
}

Result<ProjectorConfig> validate_projector(const GgufFile& file, const DecoderVisionConfig& decoder) {
  ZERO_CHECK(decoder_compatibility(decoder));
  ZERO_CHECK(require_metadata<&GgufMetadata::text>(file, "general.architecture", String, "clip"));
  ZERO_CHECK(require_metadata<&GgufMetadata::text>(file, "general.type", String, "mmproj"));
  ZERO_CHECK(require_metadata<&GgufMetadata::text>(file, "clip.projector_type", String, "qwen3vl_merger"));
  ZERO_CHECK(require_metadata<&GgufMetadata::boolean>(file, "clip.has_vision_encoder", Bool, true));
  ZERO_CHECK(require_metadata<&GgufMetadata::boolean>(file, "clip.use_gelu", Bool, true));
  constexpr std::string_view audio = "clip.has_audio_encoder";
  if (metadata(file, audio))
    ZERO_CHECK(require_metadata<&GgufMetadata::boolean>(file, audio, Bool, false));

  constexpr std::pair<std::string_view, uint32_t> dimensions[] = {
      {"clip.vision.spatial_merge_size", Config::merge}, {"clip.vision.block_count", Config::layers},
      {"clip.vision.attention.head_count", Config::heads}, {"clip.vision.embedding_length", Config::width},
      {"clip.vision.feed_forward_length", Config::feed_forward_width}, {"clip.vision.patch_size", Config::patch},
      {"clip.vision.image_size", Config::patch * Config::position_grid},
      {"clip.vision.projection_dim", Config::output_width}};
  for (const auto& [key, expected] : dimensions)
    ZERO_CHECK(require_metadata<&GgufMetadata::integer>(file, key, U32, expected));
  if (decoder.hidden != Config::output_width)
    return invalid("clip.vision.projection_dim", "differs from decoder hidden width");

  constexpr std::string_view deep_key = "clip.vision.is_deepstack_layers";
  const auto* deep = metadata(file, deep_key);
  if (!deep || deep->type != Array || deep->array_type != Bool || deep->array_size != Config::layers ||
      deep->array_bytes.size() != Config::layers || std::ranges::any_of(deep->array_bytes, [](auto b) { return b != 0; }))
    return invalid(deep_key, "expected 27 false Boolean flags");

  constexpr std::string_view epsilon_key = "clip.vision.attention.layer_norm_epsilon";
  const auto* epsilon = metadata(file, epsilon_key);
  if (!epsilon || epsilon->type != F32 || epsilon->real != 1e-6f)
    return invalid(epsilon_key, "expected F32 epsilon 1e-6");

  constexpr std::string_view std_key = "clip.vision.image_std";
  ZERO_ASSIGN(mean, channels(file, "clip.vision.image_mean"));
  ZERO_ASSIGN(stddev, channels(file, std_key));
  for (size_t i = 0; i < stddev.size(); ++i) {
    // The deployed resize and layer normalization kernels bake in these constants.
    if (mean[i] != 0.5f) return invalid("clip.vision.image_mean", "expected 0.5 for each channel");
    if (stddev[i] != 0.5f) return invalid(std_key, "expected 0.5 for each channel");
  }
  ZERO_CHECK(validate_tensors(file));
  return ProjectorConfig{decoder.tokens, mean, stddev, static_cast<float>(epsilon->real)};
}

Result<ProjectorConfig> validate_projector(const GgufFile& projector, const GgufFile& decoder,
                                          const Qwen4Config& config, const Tokenizer& tokenizer) {
  const auto start = tokenizer.special_id(kStart), pad = tokenizer.special_id(kPad), end = tokenizer.special_id(kEnd);
  if (!start) return invalid(kStart, "missing from decoder tokenizer");
  if (!pad) return invalid(kPad, "missing from decoder tokenizer");
  if (!end) return invalid(kEnd, "missing from decoder tokenizer");
  const auto* sections = metadata(decoder, kSectionsKey);
  std::array<int32_t, 4> values{};
  if (!sections || sections->array_size != values.size()) return invalid(kSectionsKey, "expected four I32 sections");
  for (size_t i = 0; i < values.size(); ++i) {
    const auto section = sections->int32_at(i);
    if (!section) return invalid(kSectionsKey, section.error().message);
    values[i] = *section;
  }
  return validate_projector(projector, {config.hidden, config.vocab, config.rope_dims, config.ple.image,
                                       {*start, *pad, *end}, values});
}
}
