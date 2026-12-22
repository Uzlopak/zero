#pragma once
// The directory's file names, and an owned descriptor that accepts only this user's private files.
#include <charconv>
#include <cstdint>
#include <cstdio>
#include <optional>
#include <string>
#include <string_view>
#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>

namespace zero {
struct File {
  int fd=-1;
  File()=default;
  explicit File(int descriptor):fd(descriptor) {}
  File(File&& other) noexcept:fd(other.fd) { other.fd=-1; }
  File& operator=(File&&)=delete;
  ~File() { if (fd>=0) close(fd); }
  std::string path() const { return "/proc/self/fd/"+std::to_string(fd); }
  bool regular(struct stat& st) const {
    return fd>=0 && !fstat(fd,&st) && S_ISREG(st.st_mode) && st.st_uid==geteuid() &&
           !(st.st_mode&0077) && st.st_nlink==1;
  }
};

inline bool nonce(std::string_view name) {
  return name.size()==6 &&
         name.find_first_not_of("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789")==std::string_view::npos;
}
inline std::optional<uint64_t> hex16(std::string_view text) {
  uint64_t value=0;
  const auto [end,error]=std::from_chars(text.data(),text.data()+text.size(),value,16);
  if (text.size()!=16 || error!=std::errc{} || end!=text.data()+text.size()) return {};
  return value;
}
inline std::string hex_name(uint64_t value) {
  char text[17]{};
  std::snprintf(text,sizeof text,"%016llx",static_cast<unsigned long long>(value));
  return text;
}
// "zero-<layout>-<nonce>.qzc"
inline std::optional<uint64_t> state_layout(std::string_view name) {
  if (name.size()!=32 || !name.starts_with("zero-") || name[21]!='-' || !name.ends_with(".qzc") ||
      !nonce(name.substr(22,6))) return {};
  return hex16(name.substr(5,16));
}
// "zero-seg-<id>.qzr"
inline std::optional<uint64_t> segment_id(std::string_view name) {
  if (name.size()!=29 || !name.starts_with("zero-seg-") || !name.ends_with(".qzr")) return {};
  return hex16(name.substr(9,16));
}
// A stage left by a write that did not finish: the state's, or a segment's temporary.
inline bool interrupted(std::string_view name) {
  if (name.starts_with("zero-seg-"))
    return name.size()==40 && name.substr(29,5)==".tmp." && nonce(name.substr(34));
  constexpr std::string_view stage=".zero-stage-";
  if (!name.starts_with(stage)) return false;
  name.remove_prefix(stage.size());
  if (!nonce(name.substr(0,6))) return false;
  return name.size()==6 || (name.size()==17 && name.substr(6,5)==".tmp." && nonce(name.substr(11)));
}
}
