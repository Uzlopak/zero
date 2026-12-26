#include "audio/wav_file.hpp"
#include <cerrno>
#include <fcntl.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <system_error>
#include <unistd.h>

namespace zero::audio {
void WavFile::Unmap::operator()(void* data) const {
  munmap(data,bytes);
}

Status WavFile::discard(size_t begin_frame, size_t end_frame) const {
  if (!data_ || begin_frame > end_frame || end_frame > pcm_.frames)
    return failure("invalid WAV discard interval");
  if (begin_frame == end_frame) return {};
  const long page = sysconf(_SC_PAGESIZE);
  if (page <= 0) return failure("cannot determine system page size", ErrorCode::io);
  // Keep the page shared with the next chunk until that chunk has been consumed.
  const auto base = reinterpret_cast<uintptr_t>(pcm_.bytes.data());
  const auto begin = (base + begin_frame * pcm_.stride) / size_t(page) * size_t(page);
  const auto limit = base + end_frame * pcm_.stride;
  const auto end = end_frame == pcm_.frames ? limit : limit / size_t(page) * size_t(page);
  if (end > begin && madvise(reinterpret_cast<void*>(begin), end - begin, MADV_DONTNEED))
    return failure("cannot discard completed WAV pages", ErrorCode::io);
  return {};
}

Result<WavFile> WavFile::open(const std::string& path) {
  // Read errno before building the message, which may change it.
  const auto system_failure=[&](std::string_view what) {
    const int error=errno;
    return failure(std::string(what)+": "+path+": "+std::generic_category().message(error),ErrorCode::io,error);
  };
  const int fd=::open(path.c_str(), O_RDONLY | O_CLOEXEC | O_NONBLOCK);
  if(fd<0) return system_failure("cannot open WAV file");
  struct stat st{};
  if(fstat(fd,&st)!=0) {
    auto refused=system_failure("cannot stat WAV file");
    close(fd);
    return refused;
  }
  if(!S_ISREG(st.st_mode)) {
    close(fd);
    return failure("WAV input is not a regular file: "+path,ErrorCode::validation);
  }
  if(st.st_size<12 || uint64_t(st.st_size)>uint64_t(UINT32_MAX)+8) {
    close(fd);
    return failure("invalid RIFF file or length: "+path,ErrorCode::validation);
  }
  const auto size=size_t(st.st_size);
  void* data=mmap(nullptr,size,PROT_READ,MAP_PRIVATE,fd,0);
  if(data==MAP_FAILED) {
    auto refused=system_failure("cannot map WAV file");
    close(fd);
    return refused;
  }
  close(fd);
  Mapping mapping(data,Unmap{size});
  auto pcm=parse_wav({static_cast<const uint8_t*>(data),size},UINT32_MAX);
  if(!pcm) return failure(pcm.error().message+": "+path,pcm.error().code);
  return WavFile(std::move(mapping),*pcm);
}
}
