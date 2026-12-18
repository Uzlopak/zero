#include "qwen-asr/config.hpp"
#include "core/test_support.hpp"

#include <array>
#include <fstream>
#include <iterator>

namespace {
using zero::asr::encoder_rows;
using zero::asr::validate_config;
using zero::test_ok;
using zero::test_require;
using zero::test_value;

// Essential fields from the published 0.6B metadata. Unrelated Transformers
// serialization details are omitted; the feature config does not publish a sample rate.
constexpr std::string_view kModel = R"json({
  "architectures": ["Qwen3ASRForConditionalGeneration"],
  "model_type": "qwen3_asr",
  "thinker_config": {
    "model_type": "qwen3_asr",
    "audio_start_token_id": 151669, "audio_end_token_id": 151670, "audio_token_id": 151676,
    "dtype": "bfloat16",
    "audio_config": {
      "model_type": "qwen3_asr_audio_encoder", "activation_function": "gelu",
      "d_model": 896, "encoder_attention_heads": 14, "encoder_ffn_dim": 3584,
      "encoder_layers": 18, "num_hidden_layers": 18, "max_source_positions": 1500,
      "n_window": 50, "n_window_infer": 800, "conv_chunksize": 500,
      "num_mel_bins": 128, "downsample_hidden_size": 480, "output_dim": 1024,
      "scale_embedding": false
    },
    "text_config": {
      "model_type": "qwen3", "attention_bias": false, "hidden_act": "silu",
      "head_dim": 128, "hidden_size": 1024, "intermediate_size": 3072,
      "max_position_embeddings": 65536, "num_attention_heads": 16,
      "num_key_value_heads": 8, "num_hidden_layers": 28, "rms_norm_eps": 1e-6,
      "rope_theta": 1000000, "rope_scaling": {
        "mrope_interleaved": true, "mrope_section": [24, 20, 20], "rope_type": "default",
        "interleaved": true, "type": "default"
      },
      "tie_word_embeddings": true, "use_cache": true, "vocab_size": 151936
    }
  }
})json";
constexpr std::string_view kGeneration = R"json({
  "eos_token_id": [151643, 151645], "pad_token_id": 151643, "do_sample": false,
  "temperature": 0.000001
})json";
constexpr std::string_view kPreprocessor = R"json({
  "feature_extractor_type": "WhisperFeatureExtractor", "processor_class": "Qwen3ASRProcessor",
  "feature_size": 128, "hop_length": 160, "n_fft": 400, "dither": 0.0, "chunk_length": 30,
  "n_samples": 480000, "nb_max_frames": 3000, "padding_value": 0.0, "padding_side": "right",
  "return_attention_mask": true
})json";

struct Mutation {
  std::string_view match, replacement;
};

std::string change(std::string_view json, Mutation mutation) {
  std::string result(json);
  const auto offset = result.find(mutation.match);
  test_require(offset != std::string::npos, "find the field to mutate");
  return result.replace(offset, mutation.match.size(), mutation.replacement);
}

void check_metadata() {
  test_ok(validate_config(kModel, kGeneration, kPreprocessor));
  test_ok(validate_config(kModel, kGeneration,
                          change(kPreprocessor, {"{", "{\"sampling_rate\":16000,"})));
  for (auto mutation : std::initializer_list<Mutation>{
           {"\"qwen3_asr\"", "\"qwen2_audio\""},
           {"\"thinker_config\"", "\"renamed_thinker_config\""},
           {"\"bfloat16\"", "\"float16\""},
           {"\"d_model\": 896", "\"d_model\": \"896\""},
           {"\"encoder_layers\": 18", "\"encoder_layers\": 19"},
           {"\"n_window_infer\": 800", "\"n_window_infer\": 799"},
           {"151676", "151675"},
           {"\"attention_bias\": false", "\"attention_bias\": true"},
           {"\"head_dim\": 128", "\"head_dim\": 64"},
           {"\"head_dim\": 128", "\"head_dim\": 128, \"head_dim\": 64"},
           {"65536", "32768"},
           {"1e-6", "0.00001"},
           {"[24, 20, 20]", "[20, 24, 20]"},
           {"[24, 20, 20]", "[24, 20, 20, 0]"},
           {"\"mrope_interleaved\": true", "\"mrope_interleaved\": false"},
           {"true, \"use_cache\"", "false, \"use_cache\""}})
    test_require(!validate_config(change(kModel, mutation), kGeneration, kPreprocessor),
                 mutation.replacement);

  for (auto mutation : std::initializer_list<Mutation>{
           {"151645", "151669"}, {"151645", "151645, 0"}, {"[151643, 151645]", "151643"},
           {"\"do_sample\": false", "\"do_sample\": true"}, {"\"pad_token_id\": 151643", "\"pad_token_id\": 0"}})
    test_require(!validate_config(kModel, change(kGeneration, mutation), kPreprocessor),
                 mutation.replacement);

  for (auto mutation : std::initializer_list<Mutation>{
           {"{", "{\"sampling_rate\":48000,"}, {"160", "320"}, {"400", "512"},
           {"\"dither\": 0.0", "\"dither\": 0.1"}, {"\"right\"", "\"left\""},
           {"true", "false"}})
    test_require(!validate_config(kModel, kGeneration, change(kPreprocessor, mutation)),
                 mutation.replacement);

  test_require(!validate_config("[]", kGeneration, kPreprocessor), "reject non-object config");
  test_require(!validate_config(kModel, "{}", kPreprocessor), "require generation fields");
  test_require(!validate_config(kModel, kGeneration, "{"), "reject malformed preprocessing JSON");
  test_require(!validate_config(std::string(kModel) + " {}", kGeneration, kPreprocessor),
               "reject trailing JSON");
}

void check_rows() {
  constexpr std::array cases{
      std::pair{0u, 0u}, std::pair{1u, 1u}, std::pair{8u, 1u}, std::pair{9u, 2u},
      std::pair{99u, 13u}, std::pair{100u, 13u}, std::pair{101u, 14u}, std::pair{799u, 104u},
      std::pair{800u, 104u}, std::pair{801u, 105u}, std::pair{UINT32_MAX, 558345748u}};
  for (const auto& [frames, rows] : cases)
    test_require(test_value(encoder_rows(frames)) == rows, "encoder row calculation");
}

std::string read_config(std::string path) {
  std::ifstream input(path);
  test_require(bool(input), "open " + path);
  return {std::istreambuf_iterator<char>(input), std::istreambuf_iterator<char>()};
}
}

int main() {
  check_metadata();
  check_rows();
  if (const char* path = std::getenv("ZERO_ASR_TEST_MODEL")) {
    const std::string directory = std::string(path) + "/";
    test_ok(validate_config(read_config(directory + "config.json"),
                            read_config(directory + "generation_config.json"),
                            read_config(directory + "preprocessor_config.json")));
  }
}
