// Where the kernels are looked up. No GPU needed.
#include "ze/kernels.hpp"
#include "core/test_support.hpp"

#include <cstdlib>
#include <filesystem>

int main() {
  using namespace zero;
  const std::string beside=(std::filesystem::read_symlink("/proc/self/exe").parent_path()/"ze").string();
  test_require(unsetenv("ZERO_KERNELS")==0,"unsetenv");
  test_require(ze_kernel_directory()==beside,"unset: ze next to the executable");
  test_require(setenv("ZERO_KERNELS","",1)==0,"setenv");
  test_require(ze_kernel_directory()==beside,"an empty ZERO_KERNELS counts as unset");
  test_require(setenv("ZERO_KERNELS","/somewhere/ze",1)==0,"setenv");
  test_require(ze_kernel_directory()=="/somewhere/ze","ZERO_KERNELS wins");
  return 0;
}
