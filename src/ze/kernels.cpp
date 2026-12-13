#include "ze/kernels.hpp"

#include <cstdlib>
#include <filesystem>
#include <system_error>

namespace zero {
std::string ze_kernel_directory() {
  if (const char* env=std::getenv("ZERO_KERNELS"); env && *env) return env;
  std::error_code error;
  const auto exe=std::filesystem::read_symlink("/proc/self/exe",error);
  return error || exe.empty()?std::string("build/ze"):(exe.parent_path()/"ze").string();
}
}
