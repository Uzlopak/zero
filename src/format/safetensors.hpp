#pragma once
#include "core/status.hpp"

#include <cstddef>
#include <cstdint>
#include <span>
#include <string>
#include <string_view>
#include <vector>

namespace zero {
struct SafeTensor {
  std::string name, dtype;
  std::vector<uint64_t> shape;
  // Little-endian row-major values inside the file mapping.
  std::span<const uint8_t> bytes;
  uint64_t elements() const;
};

// Read-only mmap of one SafeTensors file: an 8-byte header length, a JSON
// header and the tensor data. data_offsets count bytes from the end of the header. The file must not shrink while
// it is open: reading a mapped page past its new end raises SIGBUS.
class SafeTensorsFile {
 public:
  SafeTensorsFile() = default;
  ~SafeTensorsFile();
  SafeTensorsFile(const SafeTensorsFile&) = delete;
  SafeTensorsFile& operator=(const SafeTensorsFile&) = delete;
  SafeTensorsFile(SafeTensorsFile&&) noexcept;
  SafeTensorsFile& operator=(SafeTensorsFile&&) noexcept;
  [[nodiscard]] static Result<SafeTensorsFile> open(const std::string& path);
  // Sorted by name.
  const std::vector<SafeTensor>& tensors() const { return tensors_; }
  // The whole file, which every tensor's span lies in.
  std::span<const uint8_t> mapped() const { return {static_cast<const uint8_t*>(mapping_),size_}; }
  [[nodiscard]] Result<const SafeTensor*> find(std::string_view name) const;

 private:
  void release() noexcept;
  [[nodiscard]] Status parse();
  void* mapping_ = nullptr;
  size_t size_ = 0;
  std::vector<SafeTensor> tensors_;
};
}
