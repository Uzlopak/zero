#include "audio/wav_file.hpp"
#include <fcntl.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>

namespace zero::audio {
void WavFile::Unmap::operator()(void* data) const {
  munmap(data,bytes);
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
