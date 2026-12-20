#pragma once
#include "audio/wav.hpp"
#include <memory>

namespace zero::audio {
// The PCM view borrows the read-only mapping. Keep the file unchanged while it is in use.
class WavFile {
 public:
  [[nodiscard]] static Result<WavFile> open(const std::string& path);
  [[nodiscard]] Pcm16View pcm() const { return data_ ? pcm_ : Pcm16View{}; }
  [[nodiscard]] size_t pcm_offset() const {
    return data_ ? size_t(pcm_.bytes.data() - static_cast<const uint8_t*>(data_.get())) : 0;
  }
  [[nodiscard]] Status discard(size_t begin_frame, size_t end_frame) const;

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
