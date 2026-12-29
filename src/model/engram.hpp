#pragma once
#include "format/gguf.hpp"
#include "model/config.hpp"
#include "model/engram_keeper.hpp"
#include <span>
#include <string>

namespace zero {
// The engram table given with --ple. It stays on disk; the CPU reads the rows
// each token selects. Move it into its final location before binding a reader;
// it must outlive that reader and must not be moved or replaced while bound.
class Qwen4Engram {
 public:
  [[nodiscard]] static Result<Qwen4Engram> open(const std::string& path, const Qwen4Config&);
  uint64_t rows() const { return rows_; }
  GgufType type() const { return type_; }
  uint32_t row_bytes() const { return row_bytes_; }
  uint64_t byte_offset() const { return byte_offset_; }  // of row 0 in the file
  // Copies the rows, row_bytes() each, in the order given.
  [[nodiscard]] Status read(std::span<const uint32_t> rows, std::span<uint8_t> out) const;
  const GgufFile& file() const { return file_; }
 private:
  Qwen4Engram()=default;
  GgufFile file_;
  GgufType type_=GgufType::Unknown;
  uint64_t rows_=0, byte_offset_=0;
  uint32_t row_bytes_=0;
  // Reads a random block of the table while lookups keep coming, so the drive does not doze between tokens. It holds
  // the file's descriptor: declared after file_, so it stops first.
  std::unique_ptr<EngramKeeper> keeper_;
};
}
