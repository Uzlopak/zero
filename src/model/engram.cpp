#include "model/engram.hpp"
#include "format/gguf_decode.hpp"

#include <fcntl.h>
#include <utility>

namespace zero {
Result<Qwen4Engram> Qwen4Engram::open(const std::string& path, const Qwen4Config& c) {
  ZERO_ASSIGN(file,GgufFile::open(path));
  for (const auto& tensor:file.tensors()) {
    if (tensor.name!="per_layer_token_embd.weight") continue;
    if (tensor.type!=GgufType::Q8_0 && tensor.type!=GgufType::BF16)
      return failure("--ple: the engram table must be Q8_0 or BF16",ErrorCode::unsupported);
    if (!c.ple.width || c.ple.width%32 || tensor.shape.size()!=2 || tensor.shape[0]!=c.ple.width || tensor.shape[1]<c.ple.rows())
      return failure("--ple: the engram table does not match the model",ErrorCode::validation);
    ZERO_ASSIGN(row_bytes,gguf_row_bytes(tensor.type,c.ple.width));
    if (row_bytes>UINT32_MAX)
      return failure("--ple: the engram row byte size exceeds 32 bits",ErrorCode::unsupported);
    Qwen4Engram engram;
    engram.type_=tensor.type;
    engram.rows_=tensor.shape[1];
    engram.byte_offset_=tensor.byte_offset;
    engram.row_bytes_=uint32_t(row_bytes);
    engram.file_=std::move(file);
    // A table of a few blocks (the tests') is in memory after its first reads: nothing to keep awake for.
    constexpr uint64_t block=4096;
    const uint64_t blocks=engram.rows_*row_bytes/block;
    if (blocks>16) {
      const int fd=engram.file_.descriptor();
      ZERO_ASSIGN(keeper,EngramKeeper::create([fd,start=engram.byte_offset_,blocks,at=uint64_t(0)]() mutable {
        // Any block will do; a different one each time, so that the drive and not the page cache answers.
        at+=0x9E3779B97F4A7C15ull;
        (void)posix_fadvise(fd,off_t(start+(at>>32)%blocks*block),off_t(block),POSIX_FADV_WILLNEED);
      }));
      engram.keeper_=std::move(keeper);
    }
    return engram;
  }
  return failure("--ple: no per_layer_token_embd.weight in "+path,ErrorCode::validation);
}

Status Qwen4Engram::read(std::span<const uint32_t> rows, std::span<uint8_t> out) const {
  if (out.size()/row_bytes_<rows.size()) return failure("Qwen4: engram destination too small");
  // A token's rows are scattered over the table: ask for all of them first (fadvise on the file: measured
  // faster than madvise on the mapping), so the disk serves them together rather than one at a time.
  for (const uint32_t row:rows) {
    if (row>=rows_) return failure("Qwen4: engram row out of range");
    ZERO_CHECK(file_.prefetch(byte_offset_+uint64_t(row)*row_bytes_,row_bytes_));
  }
  for (size_t i=0;i<rows.size();++i)
    ZERO_CHECK(file_.read_into(byte_offset_+uint64_t(rows[i])*row_bytes_,out.subspan(i*row_bytes_,row_bytes_)));
  if (keeper_) keeper_->used();
  return {};
}
}
