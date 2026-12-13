#include "dflash2/model.hpp"
#include "core/test_support.hpp"

#include <cmath>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <map>
#include <sstream>
#include <unistd.h>

namespace zero {
namespace {
namespace fs = std::filesystem;
std::string weights_directory() {
  const char* overridden = std::getenv("ZERO_DFLASH2_DIR");
  return overridden ? overridden : "/home/aras/models/Qwen4-35B-A3B-DFlash2";
}

void released_checkpoint(const std::string& directory) {
  const auto model = test_value(Dflash2Model::open(directory));
  const auto& c = model.config();
  test_require(c.hidden == 2048 && c.layers == 5 && c.heads == 16 && c.kv_heads == 2 && c.head_dim == 128 &&
               c.ff == 6144 && c.vocab == 248320 && c.window == 2048 && c.block == 8 && c.mask_id == 248077 &&
               c.conv_kernel == 2 && c.conv_group == 16 && c.rank == 256 && c.top_k == 16 && c.causal &&
               c.targets == std::vector<uint32_t>{19, 23, 27, 31, 35}, "released configuration");
  const auto books = test_value(model.codebooks());
  test_require(books.rank == 256 && books.predecessor.size() == 248320ull * 256 &&
               books.successor.size() == 248320ull * 256, "codebook sizes");
  const auto w = test_value(model.weights());
  test_require(w.fc.size() == 2048ull * 10240 && w.hidden_norm.size() == 2048 && w.norm.size() == 2048 &&
               w.selector_gate.size() == 256ull * 2048 && w.layers.size() == 5, "backbone sizes");
  const auto& l = w.layers[4];
  test_require(l.q.size() == 2048ull * 2048 && l.k.size() == 256ull * 2048 && l.v.size() == 256ull * 2048 &&
               l.o.size() == 2048ull * 2048 && l.gate.size() == 6144ull * 2048 && l.down.size() == 2048ull * 6144 &&
               l.q_norm.size() == 128 && l.attention_base.size() == 2 * 2 * 2048 &&
               l.attention_projection.size() == 512ull * 2048 && l.mlp_projection.size() == 512ull * 2048,
               "layer sizes");
  for (const float value : w.norm) test_require(std::isfinite(value), "finite norm");
}

// A checkpoint of the smallest geometry, written here: what open() and codebooks() refuse needs no release.
void small_checkpoint() {
  const fs::path temp = fs::temp_directory_path() / ("zero_dflash2_small_" + std::to_string(::getpid()));
  fs::create_directories(temp);
  const auto write = [&](uint16_t codebook_value) {
    std::string header = "{", data;
    const auto add = [&](const std::string& name, std::vector<uint64_t> shape, uint16_t value = 0x3f80) {
      uint64_t count = 1;
      std::string dims;
      for (const uint64_t d : shape) count *= d, dims += (dims.empty() ? "" : ",") + std::to_string(d);
      header += (header.size() > 1 ? "," : "") + ("\"" + name + "\":{\"dtype\":\"BF16\",\"shape\":[" + dims) +
                "],\"data_offsets\":[" + std::to_string(data.size()) + "," + std::to_string(data.size() + 2 * count) + "]}";
      for (uint64_t i = 0; i < count; ++i) data += {char(value & 0xff), char(value >> 8)};
    };
    // hidden 4, ff 6, vocab 4, rank 2; 2 heads and 1 key head of 2; one layer, one target layer.
    add("norm.weight", {4});
    add("hidden_norm.weight", {4});
    add("fc.weight", {4, 4});
    add("candidate_selector.hidden_projection.weight", {2, 4});
    add("candidate_selector.predecessor_codebook", {4, 2});
    add("candidate_selector.successor_codebook", {4, 2}, codebook_value);
    add("layers.0.self_attn.q_norm.weight", {2});
    add("layers.0.self_attn.q_proj.weight", {4, 4});
    add("layers.0.self_attn.k_proj.weight", {2, 4});
    add("layers.0.mlp.gate_proj.weight", {6, 4});
    add("layers.0.attention_conv.kernel_projection.weight", {8, 4});
    add("layers.0.mlp_conv.base_kernel", {2, 2, 4});
    header += "}";
    std::ofstream file(temp / "model.safetensors", std::ios::binary | std::ios::trunc);
    const uint64_t length = header.size();
    file.write(reinterpret_cast<const char*>(&length), sizeof length);
    file << header << data;
  };
  const auto open = [&](const std::string& field = "", uint32_t value = 0) {
    std::map<std::string, uint32_t> top{{"hidden_size", 4}, {"num_hidden_layers", 1}, {"num_attention_heads", 2},
        {"num_key_value_heads", 1}, {"head_dim", 2}, {"intermediate_size", 6}, {"vocab_size", 4}, {"block_size", 2}};
    std::map<std::string, uint32_t> inner{{"conv_kernel_size", 2}, {"conv_group_size", 2}, {"selector_rank", 2},
        {"selector_top_k", 2}};
    if (!field.empty()) (top.contains(field) ? top : inner)[field] = value;
    std::ofstream config(temp / "config.json", std::ios::trunc);
    config << "{";
    for (const auto& [key, v] : top) config << '"' << key << "\":" << v << ",";
    config << "\"dflash_config\":{\"target_layer_ids\":[1]";
    for (const auto& [key, v] : inner) config << ",\"" << key << "\":" << v;
    config << "}}";
    config.close();
    return Dflash2Model::open(temp.string());
  };
  write(0x3f80);
  test_require(bool(test_value(open()).codebooks()), "the small checkpoint was refused");
  // A size that disagrees with the tensors fails at open, not later in weights().
  for (const auto& [field, value] : std::initializer_list<std::pair<const char*, uint32_t>>{
           {"num_attention_heads", 4}, {"num_key_value_heads", 2}, {"intermediate_size", 8}, {"selector_rank", 4}})
    test_require(!open(field, value), std::string("open accepted a wrong ") + field);
  for (const uint16_t bad : {uint16_t(0x7f80), uint16_t(0xff80), uint16_t(0x7fc0)}) {
    write(bad);
    test_require(!test_value(open()).codebooks(), "a codebook with a value that is not finite was accepted");
  }
  fs::remove_all(temp);
}

// A copy of the config with one field changed, beside a link to the weights.
void unsupported(const std::string& directory) {
  std::ifstream in(directory + "/config.json");
  std::stringstream text;
  text << in.rdbuf();
  const std::string original = text.str();
  const fs::path temp = fs::temp_directory_path() / ("zero_dflash2_" + std::to_string(::getpid()));
  fs::create_directories(temp);
  fs::create_symlink(directory + "/model.safetensors", temp / "model.safetensors");
  const auto attempt = [&](const std::string& from, const std::string& to) {
    const auto at = original.find(from);
    test_require(at != std::string::npos, "config contains " + from);
    std::string edited = original;
    edited.replace(at, from.size(), to);
    std::ofstream(temp / "config.json") << edited;
    return Dflash2Model::open(temp.string());
  };
  test_require(!attempt("\"attention_sink_bias\": false", "\"attention_sink_bias\": true"), "attention sinks");
  test_require(!attempt("\"hidden_size\": 2048", "\"hidden_size\": 2049"), "a width the tensors disagree with");
  test_require(!attempt("\"conv_kernel_size\": 2", "\"conv_kernel_size\": 3"), "a kernel the tensors disagree with");
  test_require(!Dflash2Model::open((temp / "missing").string()), "missing directory");
  fs::remove_all(temp);
}
}
}
int main() {
  zero::small_checkpoint();
  const std::string directory = zero::weights_directory();
  if (!std::filesystem::exists(directory + "/model.safetensors")) {
    std::cerr << "SKIP dflash2_model: no checkpoint in " << directory << " (set ZERO_DFLASH2_DIR)\n";
    return 0;
  }
  zero::released_checkpoint(directory);
  zero::unsupported(directory);
}
