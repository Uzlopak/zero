#pragma once
#include "core/status.hpp"
#include <cstddef>
#include <cstdint>
#include <iosfwd>
#include <span>
#include <string>
#include <string_view>
#include <sys/types.h>

namespace zero {
[[nodiscard]] Result<std::string> read_text(std::istream& input, std::string_view description);
using ReadAt=ssize_t(*)(int,void*,size_t,off_t);
[[nodiscard]] Status pread_exact(int fd,uint64_t offset,std::span<uint8_t> destination,ReadAt reader=nullptr);
}
