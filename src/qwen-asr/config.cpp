#include "qwen-asr/config.hpp"

#include <initializer_list>
#include <simdjson.h>
#include <unordered_set>

namespace zero::asr {
namespace {
using simdjson::dom::object;

std::unexpected<Error> invalid(std::string_view reason) {
  return failure(std::string(reason), ErrorCode::validation);
}

[[nodiscard]] Result<object> unique_object(simdjson::simdjson_result<simdjson::dom::element> value,
                                          std::string_view name) {
  object result;
  if (const auto error = value.get_object().get(result))
    return invalid(std::string(name) + ": " + simdjson::error_message(error));
  std::unordered_set<std::string_view> keys;
  for (const auto field : result)
    if (!keys.insert(field.key).second)
      return invalid(std::string(name) + " has duplicate field " + std::string(field.key));
  return result;
}

template<class T>
[[nodiscard]] Status check_fields(object source,
                                  std::initializer_list<std::pair<std::string_view, T>> fields) {
  for (const auto& [key, expected] : fields) {
    T actual{};
    if (const auto error = source[key].get(actual))
      return invalid(std::string(key) + ": " + simdjson::error_message(error));
    if (actual != expected) return invalid("unexpected value for " + std::string(key));
  }
  return {};
}

template<class T>
[[nodiscard]] Status check_array(object source, std::string_view key,
                                 std::initializer_list<T> expected) {
  simdjson::dom::array actual;
  if (const auto error = source[key].get_array().get(actual))
    return invalid(std::string(key) + ": " + simdjson::error_message(error));
  if (actual.size() != expected.size())
    return invalid("unexpected item count for " + std::string(key));
  auto want = expected.begin();
  for (auto item : actual) {
    T value{};
    if (item.get(value) || value != *want++)
      return invalid("unexpected item in " + std::string(key));
  }
  return {};
}

[[nodiscard]] Status check_audio(object audio) {
  ZERO_CHECK(check_fields<std::string_view>(audio, {
      {"model_type", "qwen3_asr_audio_encoder"}, {"activation_function", "gelu"},
  }));
  ZERO_CHECK(check_fields<uint64_t>(audio, {
      {"d_model", 896}, {"encoder_layers", 18}, {"num_hidden_layers", 18},
      {"encoder_attention_heads", 14}, {"encoder_ffn_dim", 3584},
      {"num_mel_bins", 128}, {"downsample_hidden_size", 480}, {"output_dim", 1024},
      {"n_window", 50}, {"n_window_infer", 800}, {"conv_chunksize", 500},
      {"max_source_positions", 1500},
  }));
  return check_fields<bool>(audio, {{"scale_embedding", false}});
}

[[nodiscard]] Status check_text(object text) {
  ZERO_CHECK(check_fields<std::string_view>(text, {{"model_type", "qwen3"}, {"hidden_act", "silu"}}));
  ZERO_CHECK(check_fields<uint64_t>(text, {
      {"head_dim", 128}, {"hidden_size", 1024}, {"intermediate_size", 3072},
      {"max_position_embeddings", 65536}, {"num_attention_heads", 16},
      {"num_key_value_heads", 8}, {"num_hidden_layers", 28}, {"vocab_size", 151936},
  }));
  ZERO_CHECK(check_fields<double>(text, {{"rope_theta", 1000000}, {"rms_norm_eps", 1e-6}}));
  ZERO_CHECK(check_fields<bool>(text, {
      {"attention_bias", false}, {"tie_word_embeddings", true}, {"use_cache", true},
  }));
  ZERO_ASSIGN(rope, unique_object(text["rope_scaling"], "rope_scaling"));
  ZERO_CHECK(check_fields<std::string_view>(rope, {{"rope_type", "default"}, {"type", "default"}}));
  ZERO_CHECK(check_fields<bool>(rope, {{"interleaved", true}, {"mrope_interleaved", true}}));
  return check_array<uint64_t>(rope, "mrope_section", {24, 20, 20});
}

[[nodiscard]] Status check_model(object model) {
  ZERO_CHECK(check_fields<std::string_view>(model, {{"model_type", "qwen3_asr"}}));
  ZERO_CHECK(check_array<std::string_view>(model, "architectures",
                                          {"Qwen3ASRForConditionalGeneration"}));
  ZERO_ASSIGN(thinker, unique_object(model["thinker_config"], "thinker_config"));
  ZERO_CHECK(check_fields<std::string_view>(thinker, {
      {"model_type", "qwen3_asr"}, {"dtype", "bfloat16"},
  }));
  ZERO_CHECK(check_fields<uint64_t>(thinker, {
      {"audio_start_token_id", 151669}, {"audio_end_token_id", 151670}, {"audio_token_id", 151676},
  }));
  ZERO_ASSIGN(audio, unique_object(thinker["audio_config"], "audio_config"));
  ZERO_ASSIGN(text, unique_object(thinker["text_config"], "text_config"));
  ZERO_CHECK(check_audio(audio));
  return check_text(text);
}

[[nodiscard]] Status check_generation(object generation) {
  ZERO_CHECK(check_array<uint64_t>(generation, "eos_token_id", {151643, 151645}));
  ZERO_CHECK(check_fields<uint64_t>(generation, {{"pad_token_id", 151643}}));
  return check_fields<bool>(generation, {{"do_sample", false}});
}

[[nodiscard]] Status check_preprocessor(object preprocessor) {
  ZERO_CHECK(check_fields<std::string_view>(preprocessor, {
      {"feature_extractor_type", "WhisperFeatureExtractor"}, {"processor_class", "Qwen3ASRProcessor"},
      {"padding_side", "right"},
  }));
  ZERO_CHECK(check_fields<uint64_t>(preprocessor, {
      {"feature_size", 128}, {"hop_length", 160}, {"n_fft", 400},
      {"chunk_length", 30}, {"n_samples", 480000}, {"nb_max_frames", 3000},
  }));
  ZERO_CHECK(check_fields<double>(preprocessor, {{"dither", 0}, {"padding_value", 0}}));
  ZERO_CHECK(check_fields<bool>(preprocessor, {{"return_attention_mask", true}}));
  // The published preprocessor uses Whisper's default sample rate.
  if (preprocessor["sampling_rate"].error() != simdjson::NO_SUCH_FIELD)
    ZERO_CHECK(check_fields<uint64_t>(preprocessor, {{"sampling_rate", 16000}}));
  return {};
}

[[nodiscard]] Status check_document(std::string_view json, std::string_view name,
                                    Status (*check)(object)) {
  if (json.empty()) return invalid(std::string(name) + " is empty");
  simdjson::dom::parser parser;
  ZERO_ASSIGN(content, unique_object(parser.parse(json.data(), json.size()), name));
  auto status = check(content);
  if (!status) return invalid(std::string(name) + ": " + status.error().message);
  return {};
}
}

Status validate_config(std::string_view model, std::string_view generation,
                       std::string_view preprocessor) {
  ZERO_CHECK(check_document(model, "config.json", check_model));
  ZERO_CHECK(check_document(generation, "generation_config.json", check_generation));
  return check_document(preprocessor, "preprocessor_config.json", check_preprocessor);
}

Result<uint32_t> encoder_rows(uint32_t mel_frames) {
  // Each 100-frame group independently applies three stride-two convolutions.
  return 13 * (mel_frames / 100) + (mel_frames % 100 + 7) / 8;
}
}
