// Where the kernels are looked up. No GPU needed.
#include "ze/kernels.hpp"
#include "core/test_support.hpp"

#include <cstdlib>
#include <filesystem>
#include <optional>
#include <string>
#include <string_view>
#include <system_error>

namespace {
class ScopedKernelEnvironment {
 public:
  ScopedKernelEnvironment() {
    if (const char* value=std::getenv("ZERO_KERNELS")) original_=value;
  }
  ~ScopedKernelEnvironment() {
    const int result=original_?setenv("ZERO_KERNELS",original_->c_str(),1)
                              :unsetenv("ZERO_KERNELS");
    zero::test_require(result==0,"restore ZERO_KERNELS");
  }
  ScopedKernelEnvironment(const ScopedKernelEnvironment&)=delete;
  ScopedKernelEnvironment& operator=(const ScopedKernelEnvironment&)=delete;

 private:
  std::optional<std::string> original_;
};

void test_directory_selection() {
  using namespace zero;
  test_require(ze_kernel_directory_from({},"/opt/zero/bin/zero")=="/opt/zero/bin/ze",
               "no override: ze next to the executable");
  test_require(ze_kernel_directory_from("","/opt/zero/bin/zero")=="/opt/zero/bin/ze",
               "empty override counts as unset");
  test_require(ze_kernel_directory_from({}, {})=="build/ze",
               "missing executable uses the build fallback");
  test_require(ze_kernel_directory_from({},"/missing/bin/zero")=="/missing/bin/ze",
               "executable lookup does not require the target to exist");
  test_require(ze_kernel_directory_from({},"/opt/renamed/zero")=="/opt/renamed/ze",
               "renamed executable uses its current directory");
  test_require(ze_kernel_directory_from({},"/opt/zero/bin/zero (deleted)")=="/opt/zero/bin/ze",
               "Linux deleted executable suffix leaves the directory intact");
  test_require(ze_kernel_directory_from({},"bin/zero")=="bin/ze",
               "relative executable keeps its relative directory");
}
void test_environment_selection() {
  using namespace zero;
  // This test mutates the environment only on its single main thread.
  ScopedKernelEnvironment environment;
  std::error_code error;
  const auto executable=std::filesystem::read_symlink("/proc/self/exe",error);
  const std::string beside=error || executable.empty()?"build/ze"
      :(executable.parent_path()/"ze").string();
  test_require(unsetenv("ZERO_KERNELS")==0,"unsetenv");
  test_require(ze_kernel_directory()==beside,"unset: ze next to the executable");
  test_require(setenv("ZERO_KERNELS","",1)==0,"setenv");
  test_require(ze_kernel_directory()==beside,"an empty ZERO_KERNELS counts as unset");

  constexpr std::string_view overrides[]={
      "/somewhere/ze", "relative/ze", "../ze", "/somewhere/ze/", "relative//ze/",
      "/path with spaces/ze", " /path/ze ", " \t ", "symlink/../ze"};
  for (const auto override_path:overrides) {
    test_require(ze_kernel_directory_from(override_path,executable)==override_path,
                 "explicit override is preserved verbatim");
    test_require(ze_kernel_directory_from(override_path,{})==override_path,
                 "explicit override wins without an executable");
    test_require(setenv("ZERO_KERNELS",override_path.data(),1)==0,"setenv override");
    test_require(ze_kernel_directory()==override_path,"ZERO_KERNELS wins verbatim");
  }
}
}

int main() {
  test_directory_selection();
  std::optional<std::string> original;
  if (const char* value=std::getenv("ZERO_KERNELS")) original=value;
  test_environment_selection();
  const char* restored=std::getenv("ZERO_KERNELS");
  zero::test_require(original?restored && *original==restored:restored==nullptr,
                     "environment tests restore the original ZERO_KERNELS");
  return 0;
}
