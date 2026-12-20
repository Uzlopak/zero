#pragma once
#include "qwen-vl/image_format.hpp"
#include <memory>
#include <utility>

namespace zero::vl {
struct PixelView {
  ImageHeader header;
  uint32_t channels;
  size_t stride;
  std::span<const uint8_t> pixels;
};

// Scratch and pixel bytes are overwritten by the decoder before publication.
class DecodeBuffer {
 public:
  DecodeBuffer() = default;
  DecodeBuffer(const DecodeBuffer&) = delete;
  DecodeBuffer& operator=(const DecodeBuffer&) = delete;
  DecodeBuffer(DecodeBuffer&& other) noexcept { swap(other); }
  DecodeBuffer& operator=(DecodeBuffer&& other) noexcept { DecodeBuffer(std::move(other)).swap(*this); return *this; }
  // The caller retains the storage until this buffer is reset or destroyed.
  [[nodiscard]] Status borrow(std::span<uint8_t> bytes);
  [[nodiscard]] Status resize_uninitialized(size_t size);
  uint8_t* data() noexcept { return borrowed_ ? external_ : data_.get(); }
  const uint8_t* data() const noexcept { return borrowed_ ? external_ : data_.get(); }
  uint8_t* begin() noexcept { return data(); }
  const uint8_t* begin() const noexcept { return data(); }
  uint8_t* end() noexcept { return data() ? data() + size_ : nullptr; }
  const uint8_t* end() const noexcept { return data() ? data() + size_ : nullptr; }
  size_t size() const noexcept { return size_; }
  size_t capacity() const noexcept { return capacity_; }
 private:
  void swap(DecodeBuffer& other) noexcept {
    data_.swap(other.data_);
    std::swap(external_, other.external_);
    std::swap(borrowed_, other.borrowed_);
    std::swap(size_, other.size_);
    std::swap(capacity_, other.capacity_);
  }
  std::unique_ptr<uint8_t[]> data_;
  uint8_t* external_ = nullptr;
  bool borrowed_ = false;
  size_t size_ = 0, capacity_ = 0;
};

struct DecodeWorkspace {
  DecodeBuffer pixels, scratch;
  uint64_t last_png_scratch_max = 0;
};

// Called only on growth, once the codec has chosen RGB or straight RGBA.
struct PixelStorage {
  [[nodiscard]] virtual Status grow(DecodeBuffer& pixels, size_t bytes) = 0;
 protected:
  ~PixelStorage() = default;
};

// The view borrows the workspace until its next use. Count-only misses
// must also validate the full input, including a possible second frame.
[[nodiscard]] Result<PixelView> decode_image(std::span<const uint8_t> bytes, DecodeWorkspace& workspace,
                                             ImageLabels labels = {}, PixelStorage* storage = nullptr);
}
