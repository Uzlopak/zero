#pragma once
#include "core/status.hpp"
#include "core/unique_fd.hpp"
#include <cstddef>
#include <cstdint>
#include <iosfwd>
#include <span>
#include <string>
#include <string_view>
#include <sys/types.h>

namespace zero {
[[nodiscard]] Result<std::string> read_text(std::istream& input, std::string_view description);
struct OpenFile {
  UniqueFd fd;
  uint64_t size=0;
};
// Opens a regular file for reading. It does not wait, as opening a pipe would.
[[nodiscard]] Result<OpenFile> open_regular_file(const std::string& path);
using ReadAt=ssize_t(*)(int,void*,size_t,off_t);
[[nodiscard]] Status pread_exact(int fd,uint64_t offset,std::span<uint8_t> destination,ReadAt reader=nullptr);
}
