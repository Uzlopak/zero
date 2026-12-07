#pragma once
#include "gguf.hpp"
#include "qwen4_config.hpp"
#include <string>

namespace zero {
// The engram table given with --ple. It stays on disk; the CPU reads the rows
// each token selects.
class Qwen4Engram {
 public:
  [[nodiscard]] static Result<Qwen4Engram> open(const std::string& path, const Qwen4Config&);
  uint64_t rows() const { return rows_; }
  uint32_t row_bytes() const { return row_bytes_; }
  uint64_t byte_offset() const { return byte_offset_; }  // of row 0 in the file
  const GgufFile& file() const { return file_; }
 private:
  GgufFile file_;
  uint64_t rows_=0, byte_offset_=0;
  uint32_t row_bytes_=0;
};
}
