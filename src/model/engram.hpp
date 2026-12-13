#pragma once
#include "format/gguf.hpp"
#include "model/config.hpp"
#include <span>
#include <string>
#include <vector>

namespace zero {
// Appends the table rows (ple.heads() per token) of tokens[first..]; earlier
// tokens are context, and anything before an EOS or the start reads as EOS.
[[nodiscard]] Status qwen4_ple_rows(const Qwen4Ple&, std::span<const uint32_t> tokens, size_t first,
                                    std::vector<uint32_t>& rows);

// The engram table given with --ple. It stays on disk; the CPU reads the rows
// each token selects.
class Qwen4Engram {
 public:
  [[nodiscard]] static Result<Qwen4Engram> open(const std::string& path, const Qwen4Config&);
  uint64_t rows() const { return rows_; }
  uint32_t row_bytes() const { return row_bytes_; }
  uint64_t byte_offset() const { return byte_offset_; }  // of row 0 in the file
  // Copies the rows, row_bytes() each, in the order given.
  [[nodiscard]] Status read(std::span<const uint32_t> rows, std::span<uint8_t> out) const;
  const GgufFile& file() const { return file_; }
 private:
  Qwen4Engram()=default;
  GgufFile file_;
  uint64_t rows_=0, byte_offset_=0;
  uint32_t row_bytes_=0;
};
}
