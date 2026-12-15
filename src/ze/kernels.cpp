#include "ze/kernels.hpp"

#include <cstdlib>
#include <filesystem>
#include <system_error>

namespace zero {
std::string ze_kernel_directory_from(
    std::string_view override_path, const std::filesystem::path& executable) {
  if (!override_path.empty()) return std::string(override_path);
  return executable.empty()?std::string("build/ze"):(executable.parent_path()/"ze").string();
}

std::string ze_kernel_directory() {
  if (const char* env=std::getenv("ZERO_KERNELS"); env && *env)
    return ze_kernel_directory_from(env,{});
  std::error_code error;
  const auto exe=std::filesystem::read_symlink("/proc/self/exe",error);
  return ze_kernel_directory_from({},error?std::filesystem::path{}:exe);
}
}
