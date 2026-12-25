#pragma once
// The HTTP API of the image server: the page, /v1/models, and OpenAI's POST /v1/images/generations. With "image" (a
// data URL, or a list of up to three) it changes or combines those pictures; /v1/images/edits is the same with "image"
// required. "cfg_scale" above 1 turns guidance on, away from "negative_prompt".
#include "serve/api.hpp"
#include <cstdint>
#include <functional>
#include <mutex>

namespace zero::serve {
// A diffusion model the page offers. Turbo's schedule has a fixed number of steps.
struct ImageModel {
  std::string name;
  uint32_t steps=8;
  bool fixed_steps=true;
};
struct ImageRequest {
  std::string prompt;
  uint32_t width=1024, height=1024;
  uint64_t seed=0;
  size_t model=0;  // index into the server's models
  uint32_t steps=0;
  std::vector<std::vector<uint8_t>> pictures{};  // the files to edit, as uploaded, in the order given
  std::string negative_prompt{};  // guidance, as in GenerateOptions
  float cfg_scale=1.0f;
};
class ImageApi {
 public:
  using Progress=std::function<bool(std::string_view stage, uint32_t step, uint32_t steps)>;
  // Returns a PNG file.
  using Generate=std::function<Result<std::vector<uint8_t>>(const ImageRequest&, const Progress&)>;
  // `models` has at least one; the first is the default. `edits`: pictures are taken.
  ImageApi(std::string page, std::vector<ImageModel> models, Generate generate, bool edits=false)
      : page_(std::move(page)), models_(std::move(models)), generate_(std::move(generate)), edits_(edits) {}
  // Beside a chat server: the page is at /image, and only /image and /v1/images/ are answered here. The chat server
  // checks who may call, so names other than localhost are taken when it listens beyond this computer.
  void beside_chat(bool local_only) { beside_chat_=true; local_only_=local_only; }
  bool takes(std::string_view path) const { return path=="/image" || path.starts_with("/v1/images/"); }
  // With "stream":true the answer is server-sent events: progress, then the image or an error.
  void handle(const HttpCall&, Responder&);
  size_t sequence_count() const { return 1; }
 private:
  void generations(const HttpCall&, Responder&);
  std::string page_;
  std::vector<ImageModel> models_;
  Generate generate_;
  bool edits_, beside_chat_=false, local_only_=true;
  std::mutex gpu_;  // one image at a time; the others wait
};
}
