#include "bench/media_process.hpp"
#include "decoder_reference.hpp"
#include "encoder_reference.hpp"
#include "format/safetensors.hpp"
#include "qwen-asr/config.hpp"
#include "reference_io.hpp"
#include <ATen/Parallel.h>
#include <cstdlib>
#include <fstream>
#include <iostream>

namespace asr_ref {
TempDir::TempDir(const fs::path& build) {
  auto pattern = (fs::absolute(build) / "asr-reference-XXXXXX").string();
  TORCH_CHECK(mkdtemp(pattern.data()), "cannot create temporary directory under ", build);
  path = pattern;
}
TempDir::~TempDir() {
  std::error_code ec;
  fs::remove_all(path, ec);
}
void execute(const fs::path& tool, const Environment& env, const std::string& arg) {
  std::vector<std::string> command{tool};
  if (!arg.empty())
    command.push_back(arg);
  auto child = checked(zero::media::run(command, env));
  std::cerr << child.err;
  std::cout << child.out;
  TORCH_CHECK(child.code == 0, tool, " failed with exit code ", child.code);
}
void save(const fs::path& path, const void* data, size_t bytes) {
  std::ofstream out(path, std::ios::binary);
  out.write(static_cast<const char*>(data), std::streamsize(bytes));
  out.close();
  TORCH_CHECK(out, "cannot write ", path);
}
void save_bf16(const fs::path& path, const Tensor& t) {
  TORCH_CHECK(t.scalar_type() == at::kBFloat16, "expected BF16 tensor");
  auto copy = t.contiguous();
  save(path, copy.data_ptr(), copy.nbytes());
}
Tensor read_bf16(const fs::path& path, int64_t width) {
  const auto bytes = fs::file_size(path);
  TORCH_CHECK(bytes && bytes % (size_t(width) * 2) == 0 && bytes <= 65536 * 2048, "invalid tower data ",
              path);
  auto tensor = at::empty({int64_t(bytes) / 2 / width, width}, at::kBFloat16);
  std::ifstream input(path, std::ios::binary);
  TORCH_CHECK(input.read(static_cast<char*>(tensor.data_ptr()), std::streamsize(bytes)), "short read ", path);
  return tensor;
}
namespace {
Options parse(int argc, char** argv) {
  TORCH_CHECK(argc > 1, "usage: asr_reference stem|generation|compare|window|stream|check-native --model DIR "
                        "[options] FILE...");
  Options o;
  o.action = argv[1];
  for (int i = 2; i < argc; ++i) {
    std::string key = argv[i];
    if (key == "--encoder")
      o.encoder = true;
    else if (key == "--decoder")
      o.encoder = o.decoder = true;
    else if (!key.starts_with("--"))
      o.clips.emplace_back(key);
    else {
      TORCH_CHECK(++i < argc, "missing value for ", key);
      if (key == "--build")
        o.build = argv[i];
      else if (key == "--model")
        o.model = argv[i];
      else if (key == "--language")
        o.language = argv[i];
      else if (key == "--reference")
        o.reference = argv[i];
      else if (key == "--native-features")
        o.native_features = argv[i];
      else if (key == "--save-projected")
        o.projected = argv[i];
      else
        TORCH_CHECK(false, "unknown flag ", key);
    }
  }
  TORCH_CHECK(!o.model.empty() && !o.clips.empty(), "provide --model DIR and input paths");
  TORCH_CHECK(o.action == "stem" || o.action == "generation" || o.action == "compare" ||
                  o.action == "window" || o.action == "stream" || o.action == "check-native",
              "unknown action");
  TORCH_CHECK(o.action != "check-native" || !o.reference.empty(), "provide --reference JSONL");
  TORCH_CHECK(o.projected.empty() || o.encoder, "--save-projected requires --encoder or --decoder");
  TORCH_CHECK(o.action == "stem" || !o.encoder, "encoder and decoder flags require stem");
  TORCH_CHECK(o.action == "stream" || (o.native_features.empty() && o.language.empty()),
              "stream-only arguments");
  TORCH_CHECK((o.action != "stem" && o.action != "generation") || o.clips.size() == 1, "expected one input");
  return o;
}
void stem(const Options& o, const Weights& weights) {
  TempDir tmp(o.build);
  auto mel = features(waveform(o.clips.front(), false));
  TORCH_CHECK(mel.size(1) >= 1100, "use at least 11 seconds of speech");
  capture_encoder(weights, mel, tmp.path, o.encoder);
  Environment env{{"ZERO_ASR_TEST_MODEL", o.model}, {"ZERO_ASR_STEM_REFERENCE", tmp.path}};
  execute(o.build / "qwen_asr_stem_test", env);
  if (!o.encoder)
    return;
  env["ZERO_ASR_ROW6_REFERENCE"] = tmp.path;
  for (auto op : {"norm", "linear", "attention"})
    execute(o.build / ("qwen_asr_encoder_" + std::string(op) + "_test"), env, o.build / "ze");
  execute(o.build / "qwen_asr_encoder_test", env);
  if (o.decoder) {
    capture_decoder(weights, tmp.path);
    execute(o.build / "qwen_asr_decoder_test", env);
  }
  if (!o.projected.empty()) {
    fs::create_directories(o.projected);
    for (auto n : {1, 100, 800, 1100}) {
      auto name = std::to_string(n) + ".tower.bf16";
      fs::copy_file(tmp.path / name, o.projected / name, fs::copy_options::overwrite_existing);
    }
  }
}
} // namespace
bool run(const Options& o) {
  c10::InferenceMode guard;
  at::set_num_threads(4);
  unsetenv("ZERO_ASR_FEATURE_DUMP");
  if (o.action == "check-native")
    return transcripts(o, {});
  auto file = checked(zero::SafeTensorsFile::open(o.model / "model.safetensors"));
  const auto valid = zero::asr::validate_weights(file);
  TORCH_CHECK(valid, valid.error().message);
  const Weights weights = [&](const std::string& name) {
    const auto* t = checked(file.find(name));
    TORCH_CHECK(t->dtype == "BF16", "expected BF16 ", name);
    std::vector<int64_t> shape(t->shape.begin(), t->shape.end());
    // ATen borrows the read-only mapping for this invocation. Weight operations are out of place.
    return at::from_blob(const_cast<uint8_t*>(t->bytes.data()), shape, at::kBFloat16);
  };
  if (o.action == "stem")
    stem(o, weights);
  else if (o.action == "generation")
    capture_generation(weights, o.clips.front());
  else
    return transcripts(o, weights);
  return true;
}
} // namespace asr_ref
int main(int argc, char** argv) {
  try {
    return asr_ref::run(asr_ref::parse(argc, argv)) ? 0 : 1;
  } catch (const std::exception& e) {
    std::cerr << e.what() << '\n';
    return 1;
  }
}
