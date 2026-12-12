#include "dflash2/dflash2_model.hpp"
#include "core/test_support.hpp"

#include <cmath>
#include <cstdlib>
#include <filesystem>
#include <fstream>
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
  const std::string directory = zero::weights_directory();
  if (!std::filesystem::exists(directory + "/model.safetensors")) {
    std::cerr << "SKIP dflash2_model: no checkpoint in " << directory << " (set ZERO_DFLASH2_DIR)\n";
    return 0;
  }
  zero::released_checkpoint(directory);
  zero::unsupported(directory);
}
