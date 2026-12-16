#include "runner/expert_file.hpp"
#include <algorithm>
#include <cerrno>
#include <climits>
#include <cstring>
#include <fcntl.h>
#include <unistd.h>

namespace zero {
namespace {
[[nodiscard]] Status read_vectors(int fd,uint64_t base,std::span<iovec> dst) {
  size_t done=0;
#ifdef RWF_DONTCACHE
  bool discard=true;
#else
  constexpr bool discard=false;
#endif
  while (!dst.empty()) {
    ssize_t n;
#ifdef RWF_DONTCACHE
    if (discard) {
      n=preadv2(fd,dst.data(),int(dst.size()),off_t(base+done),RWF_DONTCACHE);
      if (n<0 && (errno==EOPNOTSUPP || errno==EINVAL || errno==ENOSYS)) {
        discard=false;
        continue;
      }
    } else
#endif
    {
      n=preadv(fd,dst.data(),int(dst.size()),off_t(base+done));
    }
    if (n<0 && errno==EINTR) continue;
    if (n<0) return failure("cannot read into expert slots",ErrorCode::io,errno);
    if (!n) return failure("short read into expert slots",ErrorCode::io);
    done+=size_t(n);
    size_t consumed=size_t(n);
    while (!dst.empty() && consumed>=dst.front().iov_len) {
      consumed-=dst.front().iov_len;
      dst=dst.subspan(1);
    }
    if (consumed && !dst.empty()) {
      auto& v=dst.front();
      v.iov_base=static_cast<uint8_t*>(v.iov_base)+consumed;
      v.iov_len-=consumed;
    }
  }
  if (!discard) (void)posix_fadvise(fd,off_t(base),off_t(done),POSIX_FADV_DONTNEED);
  return {};
}
}

Status ExpertFile::scatter(uint32_t layer,uint32_t id,std::span<const iovec> dst,size_t piece,size_t parts,
                           std::span<uint8_t> scratch) const {
  const size_t pages=header_.record/4096;
  if (layer>=header_.layers || id>=header_.experts || dst.empty() || dst.size()>IOV_MAX ||
      piece>=parts || parts>pages)
    return failure("invalid packed expert scatter");
  const size_t start=pages*piece/parts*4096,end=pages*(piece+1)/parts*4096;
  // A slice may start or end inside any projection or physical page.
  // Clip a private vector so short reads never mutate another worker's view.
  std::array<iovec,IOV_MAX> slice;
  size_t at=0,count=0;
  for (const auto& v:dst) {
    if (!v.iov_base || !v.iov_len || v.iov_len>header_.record-at) return failure("invalid expert destination");
    const auto lo=std::max(at,start),hi=std::min(at+v.iov_len,end);
    if (lo<hi) slice[count++]={static_cast<uint8_t*>(v.iov_base)+(lo-at),hi-lo};
    at+=v.iov_len;
  }
  if (at!=header_.record) return failure("short expert destination");
  const auto base=sizeof(header_)+(layer*header_.experts+id)*header_.record;
  auto vectors=std::span(slice).first(count);
  if (!scratch.empty()) {
    if (scratch.size()<end-start) return failure("short direct I/O scratch");
    // The driver cannot pin DMA-BUF mappings for O_DIRECT. Each worker
    // copies its own slice as soon as the read completes.
    ZERO_ASSIGN(done,try_direct(base+start,scratch.first(end-start)));
    if (done) {
      for (auto v:vectors) {
        std::memcpy(v.iov_base,scratch.data(),v.iov_len);
        scratch=scratch.subspan(v.iov_len);
      }
      return {};
    }
  }
  return read_vectors(parts>1 && random_>=0?random_:fd_,base+start,vectors);
}
}
