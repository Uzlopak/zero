#include "mtp_model.hpp"
#include "mtp_test_fixture.hpp"
#include "test_support.hpp"

#include <algorithm>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <numeric>
#include <utility>
#include <unistd.h>

namespace zero {
namespace {
std::string weights_path() {
  const char* overridden = std::getenv("ZERO_MTP_WEIGHTS");
  return overridden ? overridden : "/home/aras/models/inkling-2-mini-dspark/mtp.safetensors";
}

void check_released_weights(const std::string& path) {
  const auto file = test_value(SafeTensorsFile::open(path));
  test_require(file.tensors().size() == 54 &&
               std::ranges::all_of(file.tensors(), [](const auto& t) { return t.dtype == "BF16"; }),
               "expected 54 BF16 tensors");
  const auto model = test_value(MtpModel::open(path));
  const auto& c = model.config();
  test_require(c.hidden == 2304 && c.layers == 3 && c.q_heads == 24 && c.kv_heads == 8 &&
               c.head_dim == 128 && c.intermediate == 9216 && c.vocab == 201024 && c.rank == 256 &&
               c.block == 8 && c.window == 1024 && c.is_local(0) && !c.is_local(1) && c.is_local(2) &&
               c.target_layers == std::array<uint32_t, 4>{5, 23, 41, 48}, "mtp_config");
  const auto weights = test_value(model.weights());
  // Every tensor is consumed exactly once by the widened weights.
  size_t used = weights.fuse.size() + weights.mask.size() + weights.norm.size() +
      weights.markov_norm.size() + weights.w1.size() + weights.rnn.size() + weights.rnn_bias.size() +
      weights.hidden_out.size() + weights.hidden_out_bias.size();
  for (const auto& l : weights.layers)
    for (const auto* part : {&l.input_norm, &l.post_norm, &l.dflare_norm, &l.q_norm, &l.k_norm,
                             &l.k_norm_ctx, &l.q, &l.k, &l.v, &l.o, &l.k_ctx, &l.v_ctx, &l.gate, &l.up, &l.down})
      used += part->size();
  const auto total = std::accumulate(file.tensors().begin(), file.tensors().end(), size_t(0),
      [](size_t n, const auto& t) { return n + t.elements(); });
  test_require(used == total, "unused speculator tensors");
  test_require(!model.floats("norm.weight", {1, 2304}) && !model.floats("absent", {1}),
               "shape or name mismatch accepted");
}

// A config.json beside the weights overrides the released defaults and must
// agree with the tensor shapes. A link supplies the weights.
void check_config_file(const std::string& path) {
  char pattern[] = "/tmp/zero-mtp-XXXXXX";
  test_require(mkdtemp(pattern) != nullptr, "temporary directory");
  const std::string directory = pattern, link = directory + "/mtp.safetensors",
                    config = directory + "/config.json";
  test_require(symlink(std::filesystem::absolute(path).c_str(), link.c_str()) == 0, "weight link");
  const auto write = [&](std::string_view text) { std::ofstream(config) << text; };
  test_require(!test_value(MtpModel::open(link)).has_config_file(), "unexpected config file");
  write("{\"mtp_config\":{\"hidden_size\":2304,\"sliding_window_size\":512,\"local_layer_ids\":[0],"
        "\"rope_theta\":10000,\"rms_norm_eps\":1e-5,\"target_layer_ids\":[1,2,3,48],"
        "\"markov_head_type\":\"rnn_hidden\"}}");
  const auto model = test_value(MtpModel::open(link));
  const auto& c = model.config();
  test_require(model.has_config_file() && c.window == 512 && c.is_local(0) && !c.is_local(2) &&
               c.rope_theta == 10000.0 && c.epsilon == 1e-5f && c.target_layers[0] == 1 && c.block == 8,
               "config.json values");
  for (const std::string_view bad : {"{", "{}", "{\"mtp_config\":{\"hidden_size\":64}}",
           "{\"mtp_config\":{\"markov_head_type\":\"gated\"}}",
           "{\"mtp_config\":{\"sliding_window_size\":\"wide\"}}",
           "{\"mtp_config\":{\"target_layer_ids\":[5,23,48]}}",
           "{\"mtp_config\":{\"sample_from_anchor\":true}}",
           "{\"mtp_config\":{\"sample_from_anchor\":\"false\"}}",
           "{\"mtp_config\":{\"has_markov_context\":false}}",
           "{\"mtp_config\":{\"has_markov_context\":\"true\"}}",
           "{\"mtp_config\":{\"local_layer_ids\":[3,999]}}",
           "{\"mtp_config\":{\"local_layer_ids\":[0,0]}}"}) {
    write(bad);
    const auto rejected = MtpModel::open(link);
    test_require(!rejected && rejected.error().code == ErrorCode::validation,
                 "bad config accepted: " + std::string(bad));
  }
  write("{\"mtp_config\":{\"sample_from_anchor\":false,\"has_markov_context\":true,\"local_layer_ids\":[0,2]}}");
  test_require(MtpModel::open(link).has_value(),"supported mask-row Markov variant was rejected");
  std::error_code ignored;
  std::filesystem::remove_all(directory, ignored);
}

void check_optional_config_types() {
  const mtp_test::SyntheticSpeculator fixture({64,32});
  const auto config=std::filesystem::path(fixture.path()).parent_path()/"config.json";
  const auto write=[&](std::string_view fields) {
    std::ofstream out(config);
    out << "{\"mtp_config\":{" << fields << "}}";
    out.close();
    test_require(out.good(),"write optional MTP config fixture");
  };
  const MtpConfig defaults;
  write("");
  const auto missing=test_value(MtpModel::open(fixture.path()));
  test_require(missing.has_config_file() && missing.config().rope_theta==defaults.rope_theta &&
               missing.config().epsilon==defaults.epsilon,"absent optional fields lost defaults");
  const std::array<std::pair<std::string_view,std::string_view>,3> fields{{
      {"markov_head_type","\"rnn_hidden\""},{"rope_theta","10000"},{"rms_norm_eps","1e-5"}}};
  for (const auto& [key,valid] : fields) {
    std::string others;
    for (const auto& [other,value] : fields) if (other!=key) {
      if (!others.empty()) others+=',';
      others+='"'; others+=other; others+="\":"; others+=value;
    }
    write(others);
    const auto absent=test_value(MtpModel::open(fixture.path()));
    test_require(absent.config().rope_theta==(key=="rope_theta"?defaults.rope_theta:10000.0) &&
                 absent.config().epsilon==(key=="rms_norm_eps"?defaults.epsilon:1e-5f),
                 "missing optional MTP field was not allowed");
    const auto field=[&](std::string_view value) {
      return others+",\""+std::string(key)+"\":"+std::string(value);
    };
    write(field(valid));
    test_require(MtpModel::open(fixture.path()).has_value(),"correct optional MTP type rejected");
    for (const std::string_view bad : {"null","false","[]","{}","\"10000\"","42"}) {
      if ((key=="markov_head_type" && bad=="\"10000\"") ||
          (key!="markov_head_type" && bad=="42")) continue;
      write(field(bad));
      const auto rejected=MtpModel::open(fixture.path());
      test_require(!rejected && rejected.error().code==ErrorCode::validation,
                   "MTP accepted wrong JSON type for "+std::string(key)+": "+std::string(bad));
    }
  }
}
}

bool run_mtp_model_tests() {
  check_optional_config_types();
  const auto path = weights_path();
  if (access(path.c_str(), R_OK) != 0) {
    std::cout << "SKIP mtp_model: " << path << " is absent\n";
    std::exit(77);
  }
  check_released_weights(path);
  check_config_file(path);
  std::cout << "PASS mtp_model\n";
  return true;
}
}
