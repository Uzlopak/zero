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
}
