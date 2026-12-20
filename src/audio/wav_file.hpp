#pragma once
#include "audio/wav.hpp"
#include <memory>

namespace zero::audio {
// The PCM view borrows the read-only mapping. Keep the file unchanged while it is in use.
class WavFile {
 public:
  [[nodiscard]] static Result<WavFile> open(const std::string& path);
  [[nodiscard]] Pcm16View pcm() const { return pcm_; }

 private:
  struct Unmap {
    size_t bytes;
    void operator()(void* data) const;
  };
  using Mapping = std::unique_ptr<void,Unmap>;
  WavFile(Mapping data,Pcm16View pcm) : data_(std::move(data)),pcm_(pcm) {}
  Mapping data_;
  Pcm16View pcm_;
};
}
