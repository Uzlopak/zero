#pragma once
// The HTTP API of the image server: the page, and OpenAI's POST /v1/images/generations.
#include "serve/api.hpp"
#include <cstdint>
#include <functional>
#include <mutex>

namespace zero::serve {
struct ImageRequest {
  std::string prompt;
  uint32_t width=1024, height=1024;
  uint64_t seed=0;
};
class ImageApi {
 public:
  using Progress=std::function<bool(std::string_view stage, uint32_t step, uint32_t steps)>;
  // Returns a PNG file.
  using Generate=std::function<Result<std::vector<uint8_t>>(const ImageRequest&, const Progress&)>;
  ImageApi(std::string page, Generate generate) : page_(std::move(page)), generate_(std::move(generate)) {}
  // With "stream":true the answer is server-sent events: progress, then the image or an error.
  void handle(const HttpCall&, Responder&);
  size_t sequence_count() const { return 1; }
 private:
  void generations(const HttpCall&, Responder&);
  std::string page_;
  Generate generate_;
  std::mutex gpu_;  // one image at a time; the others wait
};
}
