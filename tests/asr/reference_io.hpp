#pragma once
#include "core/status.hpp"
#include "reference.hpp"
#include <map>
#include <vector>

namespace asr_ref {
namespace fs = std::filesystem;
using at::Tensor;
struct Options {
  std::string action, language;
  fs::path model, build = "build", projected, native_features, reference;
  std::vector<fs::path> clips;
  bool encoder = false, decoder = false;
};
struct TempDir {
  explicit TempDir(const fs::path& build);
  ~TempDir();
  TempDir(const TempDir&) = delete;
  TempDir& operator=(const TempDir&) = delete;
  fs::path path;
};
template <class T> T checked(zero::Result<T> result) {
  TORCH_CHECK(result, result.error().message);
  return std::move(*result);
}
using Environment = std::map<std::string, std::string>;
void execute(const fs::path& tool, const Environment& env, const std::string& arg = {});
void save(const fs::path&, const void*, size_t);
Tensor waveform(const fs::path&, bool streaming);
Tensor features(const Tensor& pcm);
std::pair<Tensor, bool> native_mel(const fs::path& build, const Tensor& pcm, const Tensor& mel);
std::string checksum(const Tensor&);
bool transcripts(const Options&, const Weights&);
} // namespace asr_ref
