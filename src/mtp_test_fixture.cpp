#include "mtp_test_fixture.hpp"

#include <bit>
#include <filesystem>
#include <fstream>
#include <random>
#include <unistd.h>

namespace zero::mtp_test {
namespace {
struct Writer {
  std::string header = "{";
  std::vector<uint16_t> data;
  std::mt19937 rng{41};

  // BF16 values around `center` with the given spread.
  void add(const std::string& name, std::initializer_list<uint64_t> shape, float spread, float center = 0) {
    uint64_t count = 1;
    std::string dims;
    for (const auto size : shape) {
      count *= size;
      dims += (dims.empty() ? "" : ",") + std::to_string(size);
    }
    const auto begin = data.size() * 2;
    std::normal_distribution<float> normal(center, spread);
    for (uint64_t i = 0; i < count; ++i)
      data.push_back(uint16_t(std::bit_cast<uint32_t>(normal(rng)) >> 16));
    header += (header.size() > 1 ? "," : "") + std::string("\"") + name +
        "\":{\"dtype\":\"BF16\",\"shape\":[" + dims + "],\"data_offsets\":[" + std::to_string(begin) +
        "," + std::to_string(data.size() * 2) + "]}";
  }
};
}

SyntheticSpeculator::SyntheticSpeculator(const Shape& s) {
  const uint64_t h = s.hidden, q = uint64_t(s.q_heads) * 128, kv = uint64_t(s.kv_heads) * 128,
                 i = s.intermediate, r = s.rank;
  Writer w;
  w.add("fuse_weight", {s.layers + 1ull, kMtpTaps}, 1.0f);
  w.add("mask_embed", {h}, 1.0f);
  w.add("norm.weight", {h}, 0.2f, 1.0f);
  for (uint32_t l = 0; l < s.layers; ++l) {
    const auto p = "layers." + std::to_string(l) + ".", a = p + "self_attn.", m = p + "mlp.";
    for (const auto* name : {"input_layernorm", "post_attention_layernorm", "dflare_norm"})
      w.add(p + name + ".weight", {h}, 0.2f, 1.0f);
    for (const auto* name : {"q_norm", "k_norm", "k_norm_ctx"}) w.add(a + name + ".weight", {128}, 0.2f, 1.0f);
    w.add(a + "q_proj.weight", {q, h}, 0.15f);
    for (const auto* name : {"k_proj", "v_proj", "k_proj_ctx", "v_proj_ctx"})
      w.add(a + name + ".weight", {kv, h}, 0.15f);
    w.add(a + "o_proj.weight", {h, q}, 0.05f);
    w.add(m + "gate_proj.weight", {i, h}, 0.15f);
    w.add(m + "up_proj.weight", {i, h}, 0.15f);
    w.add(m + "down_proj.weight", {h, i}, 0.15f);
  }
  w.add("markov_head.dflare_norm.weight", {h}, 0.2f, 1.0f);
  w.add("markov_head.markov_w1.weight", {s.vocab, r}, 1.0f);
  w.add("markov_head.rnn_proj.weight", {3 * r, 2 * r + 2 * h}, 0.2f);
  w.add("markov_head.rnn_proj.bias", {3 * r}, 0.2f);
  w.add("markov_head.hidden_out.weight", {h, r}, 0.5f);
  w.add("markov_head.hidden_out.bias", {h}, 0.2f);
  w.header += "}";
  while (w.header.size() % 8) w.header += ' ';

  char pattern[] = "/tmp/zero-mtp-fixture-XXXXXX";
  test_require(mkdtemp(pattern) != nullptr, "temporary speculator directory");
  directory_ = pattern;
  path_ = directory_ + "/mtp.safetensors";
  std::ofstream file(path_, std::ios::binary);
  const uint64_t length = w.header.size();
  file.write(reinterpret_cast<const char*>(&length), sizeof(length));
  file.write(w.header.data(), std::streamsize(w.header.size()));
  file.write(reinterpret_cast<const char*>(w.data.data()), std::streamsize(w.data.size() * 2));
  file.close();
  std::ofstream config(directory_ + "/config.json");
  config << "{\"mtp_config\":{\"sliding_window_size\":" << s.window << "}}";
  config.close();
  test_require(file.good() && config.good(), "writing the synthetic speculator");
}

SyntheticSpeculator::~SyntheticSpeculator() {
  std::error_code ignored;
  std::filesystem::remove_all(directory_, ignored);
}
}
