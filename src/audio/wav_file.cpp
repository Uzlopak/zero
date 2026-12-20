#include "audio/wav_file.hpp"
#include <fcntl.h>
#include <sys/mman.h>
#include <sys/stat.h>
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
  const int fd=::open(path.c_str(), O_RDONLY | O_CLOEXEC | O_NONBLOCK);
  if(fd<0) return failure("cannot open WAV file: "+path,ErrorCode::io);
  struct stat st{};
  if(fstat(fd,&st)!=0 || !S_ISREG(st.st_mode) || st.st_size<12 || uint64_t(st.st_size)>uint64_t(UINT32_MAX)+8) {
    close(fd);
    return failure("invalid RIFF file or length: "+path,ErrorCode::validation);
  }
  const auto size=size_t(st.st_size);
  void* data=mmap(nullptr,size,PROT_READ,MAP_PRIVATE,fd,0);
  close(fd);
  if(data==MAP_FAILED) return failure("cannot map WAV file: "+path,ErrorCode::io);
  Mapping mapping(data,Unmap{size});
  ZERO_ASSIGN(pcm,parse_wav({static_cast<const uint8_t*>(data),size},UINT32_MAX));
  return WavFile(std::move(mapping),pcm);
}
}
