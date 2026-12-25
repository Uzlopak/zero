#pragma once
// Reads a large file past the page cache (O_DIRECT), a set of ranges ahead of its use. The loader reads the
// whole model once, more than the cache can hold beside the GPU's copy of it, and filling the cache cost the
// loading thread more CPU time than anything else.
#include "core/status.hpp"

#include <cstdint>
#include <memory>
#include <span>
#include <string>
#include <vector>

namespace zero {
struct FileRange {
  uint64_t offset=0, bytes=0;
};
// A descriptor for create() of a file by name.
[[nodiscard]] Result<int> open_read_only(const std::string& path);

class ReadAhead {
 public:
  // Reads the open file `fd`, through a descriptor of its own; buffered where the file system has no O_DIRECT.
  // max_workers limits each batch of reads. Zero uses the available CPU threads.
  [[nodiscard]] static Result<ReadAhead> create(int fd, size_t max_workers=0);
  ~ReadAhead();
  ReadAhead(ReadAhead&&) noexcept;
  ReadAhead& operator=(ReadAhead&&) noexcept;
  // Starts reading the ranges in the background. The two latest sets are kept: this one takes the buffer of the
  // one before the last, whose spans end here.
  [[nodiscard]] Status ahead(const std::vector<FileRange>&);
  // The bytes of a range: from a set read ahead, else read now into a buffer that the next such call reuses.
  [[nodiscard]] Result<std::span<const uint8_t>> get(FileRange);

 private:
  struct State;
  ReadAhead() noexcept;
  std::unique_ptr<State> state_;
};

// The tensors of a mapped model file, read past the page cache: a span of the mapping only names the bytes to
// read, and its pages are never touched.
class TensorReader {
 public:
  [[nodiscard]] static Result<TensorReader> create(int fd, std::span<const uint8_t> mapping);
  [[nodiscard]] static Result<TensorReader> open(const std::string& path, std::span<const uint8_t> mapping);
  // As ReadAhead::ahead: starts reading these tensors, and keeps the two latest sets.
  [[nodiscard]] Status ahead(std::span<const std::span<const uint8_t>> tensors);
  // The tensor's bytes: from a set read ahead, else read now and kept until the next such call.
  [[nodiscard]] Result<std::span<const uint8_t>> get(std::span<const uint8_t> tensor);

 private:
  TensorReader(ReadAhead reader, std::span<const uint8_t> mapping) : reader_(std::move(reader)), mapping_(mapping) {}
  [[nodiscard]] Result<FileRange> range(std::span<const uint8_t> tensor) const;
  ReadAhead reader_;
  std::span<const uint8_t> mapping_;
};

// A tensor's bytes through `from`; without one the tensor is held in memory and comes back as it is.
[[nodiscard]] Result<std::span<const uint8_t>> read_tensor(TensorReader* from, std::span<const uint8_t> tensor);
}
