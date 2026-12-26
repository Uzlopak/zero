#include "core/file_read.hpp"
#include <algorithm>
#include <cerrno>
#include <fcntl.h>
#include <istream>
#include <limits>
#include <sys/stat.h>
#include <system_error>
#include <unistd.h>

namespace zero {
Result<std::string> read_text(std::istream& input, std::string_view description) {
  std::string text;
  char chunk[8192];
  while (input.read(chunk, sizeof(chunk))) text.append(chunk, sizeof(chunk));
  if (input.bad() || !input.eof()) return failure("cannot read " + std::string(description), ErrorCode::io);
  text.append(chunk, size_t(input.gcount()));
  return text;
}

Result<OpenFile> open_regular_file(const std::string& path) {
  const auto refused=[&](const char* what) {
    const int error=errno;
    return failure(std::string(what)+" "+path+": "+std::generic_category().message(error),ErrorCode::io,error);
  };
  // O_NONBLOCK changes nothing for a regular file.
  UniqueFd fd(::open(path.c_str(),O_RDONLY|O_CLOEXEC|O_NONBLOCK));
  if (fd.get()<0) return refused("cannot open");
  struct stat status{};
  if (fstat(fd.get(),&status)!=0) return refused("cannot stat");
  if (!S_ISREG(status.st_mode)) return failure("not a regular file: "+path,ErrorCode::io);
  return OpenFile{std::move(fd),uint64_t(status.st_size)};
}

Status pread_exact(int fd,uint64_t offset,std::span<uint8_t> destination,ReadAt reader) {
  constexpr auto limit=uint64_t(std::numeric_limits<off_t>::max());
  if (fd<0 || offset>limit || destination.size()>limit-offset ||
      (!destination.empty() && !destination.data())) return failure("invalid pread range");
  if (!reader) reader=::pread;
  size_t done=0;
  while (done<destination.size()) {
    const auto request=std::min(destination.size()-done,size_t(std::numeric_limits<ssize_t>::max()));
    const auto count=reader(fd,destination.data()+done,request,off_t(offset+done));
    if (count<0) {
      if (errno==EINTR) continue;
      return failure("pread failed at "+std::to_string(offset+done)+": "+std::generic_category().message(errno),ErrorCode::io);
    }
    if (!count) return failure("unexpected EOF at "+std::to_string(offset+done),ErrorCode::io);
    if (uint64_t(count)>request) return failure("pread returned an invalid byte count",ErrorCode::io);
    done+=size_t(count);
  }
  return {};
}
}
