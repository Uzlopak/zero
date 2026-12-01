#pragma once
#include "status.hpp"
#include <cstdint>
#include <span>
#include <sys/types.h>

namespace zero {
using ReadAt=ssize_t(*)(int,void*,size_t,off_t);
[[nodiscard]] Status pread_exact(int fd,uint64_t offset,std::span<uint8_t>,ReadAt reader=nullptr);
}
