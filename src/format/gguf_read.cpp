#include "format/gguf.hpp"
#include "core/file_read.hpp"
#include <fcntl.h>
#include <unistd.h>

namespace zero {
Status GgufFile::read_into(uint64_t offset,std::span<uint8_t> destination) const {
  if (fd_<0 || offset>size_ || destination.size()>size_-offset)
    return failure("GGUF pread outside file");
  ZERO_CHECK(pread_exact(fd_,offset,destination));
  const long page_size=sysconf(_SC_PAGESIZE);
  if (page_size<=0) return failure("cannot determine read-cache page size",ErrorCode::io);
  const auto page=static_cast<uint64_t>(page_size);
  // The destination owns a completed copy. Release full consumed file pages
  // before the GPU uses staging; retain border pages shared with another span.
  const auto first=(offset+page-1)/uint64_t(page)*uint64_t(page);
  const auto end=(offset+destination.size())/uint64_t(page)*uint64_t(page);
  if (end>first) {
    const int error=posix_fadvise(fd_,off_t(first),off_t(end-first),POSIX_FADV_DONTNEED);
    if (error) return failure("pread cache release failed: "+std::to_string(error),ErrorCode::io);
  }
  return {};
}

Status GgufFile::prefetch(uint64_t offset,size_t bytes) const {
  if (fd_<0 || offset>size_ || bytes>size_-offset) return failure("GGUF prefetch outside file");
  if (!bytes) return {};   // posix_fadvise reads a length of 0 as "to the end of the file"
  const int error=posix_fadvise(fd_,off_t(offset),off_t(bytes),POSIX_FADV_WILLNEED);
  if (error) return failure("GGUF prefetch failed: "+std::to_string(error),ErrorCode::io);
  return {};
}
}
